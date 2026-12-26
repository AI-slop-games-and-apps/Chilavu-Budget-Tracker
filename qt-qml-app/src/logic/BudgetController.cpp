#include "BudgetController.h"

#include <QDate>
#include <QDateTime>
#include <QJSEngine>
#include <QUuid>
#include <QVariantMap>

#include <algorithm>
#include <cmath>

namespace chilavu {

BudgetController *BudgetController::s_instance = nullptr;

BudgetController::BudgetController(QObject *parent)
    : QObject(parent)
{
    const QDate today = QDate::currentDate();
    m_todayDateKey = BudgetLogic::toDateKey(today);
    m_todayYear = today.year();
    m_todayMonth = today.month();
    m_monthYear = m_todayYear;
    m_monthNumber = m_todayMonth;
    m_analysisMonthYear = m_todayYear;
    m_analysisMonthNumber = m_todayMonth;

    m_state = m_storage.loadState(m_todayDateKey);
    recompute();
}

void BudgetController::setInstance(BudgetController *instance) {
    s_instance = instance;
}

BudgetController *BudgetController::create(QQmlEngine *, QJSEngine *) {
    if (s_instance) {
        QJSEngine::setObjectOwnership(s_instance, QJSEngine::CppOwnership);
        return s_instance;
    }
    return new BudgetController(nullptr);
}

bool BudgetController::isCurrentAnalysisPeriod() const {
    if (m_analysisPeriod == QLatin1String("week")) {
        return m_analysisWeekOffset == 0;
    }
    return m_analysisMonthYear == m_todayYear && m_analysisMonthNumber == m_todayMonth;
}

int BudgetController::monthlyPercentUsed() const {
    if (m_state.limits.monthly <= 0.0) {
        return 0;
    }
    return static_cast<int>(std::lround((m_currentMonthStats.totalSpent / m_state.limits.monthly) * 100.0));
}

QString BudgetController::monthHighestDayLabel() const {
    if (!m_selectedMonthStats.hasHighestDay) {
        return QStringLiteral("No entries");
    }
    return m_selectedMonthStats.highestDay.weekdayShort + QStringLiteral(", ") +
           BudgetLogic::formatShortDate(m_selectedMonthStats.highestDay.date);
}

QString BudgetController::monthHighestWeekLabel() const {
    if (!m_selectedMonthStats.hasHighestWeek) {
        return QStringLiteral("No entries");
    }
    return m_selectedMonthStats.highestWeek.label + QStringLiteral(" (") +
           m_selectedMonthStats.highestWeek.rangeLabel + QStringLiteral(")");
}

void BudgetController::setCurrency(const QString &currency) {
    if (m_state.currency == currency) {
        return;
    }
    if (currency != QLatin1String("AED") && currency != QLatin1String("USD") &&
        currency != QLatin1String("EUR") && currency != QLatin1String("GBP") &&
        currency != QLatin1String("INR")) {
        return;
    }
    m_state.currency = currency;
    persistAndRecompute();
}

void BudgetController::setCategoryFilter(const QString &filter) {
    if (m_categoryFilter == filter) {
        return;
    }
    if (filter != QLatin1String("all") && filter != QLatin1String("food") &&
        filter != QLatin1String("travel") && filter != QLatin1String("others")) {
        return;
    }
    m_categoryFilter = filter;
    recompute();
    emit stateChanged();
}

void BudgetController::setWeekOffset(int offset) {
    if (m_weekOffset == offset) {
        return;
    }
    m_weekOffset = offset;
    recompute();
    emit stateChanged();
}

void BudgetController::setMonthShowWeeksOnly(bool weeksOnly) {
    if (m_monthShowWeeksOnly == weeksOnly) {
        return;
    }
    m_monthShowWeeksOnly = weeksOnly;
    emit stateChanged();
}

void BudgetController::setAnalysisPeriod(const QString &period) {
    if (m_analysisPeriod == period) {
        return;
    }
    if (period != QLatin1String("week") && period != QLatin1String("month")) {
        return;
    }
    m_analysisPeriod = period;
    recompute();
    emit stateChanged();
}

bool BudgetController::completeInitialSetup(double daily, double weekly, double monthly) {
    if (!(daily > 0.0 && weekly > 0.0 && monthly > 0.0)) {
        return false;
    }
    m_state.limits = {
        BudgetLogic::roundMoney(daily),
        BudgetLogic::roundMoney(weekly),
        BudgetLogic::roundMoney(monthly)
    };
    m_state.setupCompleted = true;
    persistAndRecompute();
    return true;
}

bool BudgetController::updateLimits(double daily, double weekly, double monthly) {
    if (!(daily > 0.0 && weekly > 0.0 && monthly > 0.0)) {
        return false;
    }
    m_state.limits = {
        BudgetLogic::roundMoney(daily),
        BudgetLogic::roundMoney(weekly),
        BudgetLogic::roundMoney(monthly)
    };
    persistAndRecompute();
    return true;
}

bool BudgetController::addExpense(const QString &name, const QString &category, double amount, const QString &dateKey) {
    const QString trimmed = name.trimmed();
    if (trimmed.isEmpty() || !(amount > 0.0)) {
        return false;
    }
    const QString validCat = (category == QLatin1String("food") ||
                              category == QLatin1String("travel") ||
                              category == QLatin1String("others"))
        ? category
        : QStringLiteral("others");

    const QString validDate = BudgetLogic::toDateKey(BudgetLogic::parseDateKey(dateKey));

    Expense exp;
    exp.id = QUuid::createUuid().toString(QUuid::WithoutBraces);
    exp.name = trimmed;
    exp.category = validCat;
    exp.amount = BudgetLogic::roundMoney(amount);
    exp.date = validDate;
    exp.createdAt = QDateTime::currentMSecsSinceEpoch();

    m_state.expenses.prepend(std::move(exp));
    persistAndRecompute();
    return true;
}

void BudgetController::deleteExpense(const QString &id) {
    const auto oldSize = m_state.expenses.size();
    m_state.expenses.erase(
        std::remove_if(m_state.expenses.begin(), m_state.expenses.end(), [&](const Expense &e) {
            return e.id == id;
        }),
        m_state.expenses.end());
    if (m_state.expenses.size() != oldSize) {
        persistAndRecompute();
    }
}

void BudgetController::clearDemoData() {
    const auto cleaned = BudgetLogic::removeDemoExpenses(m_state.expenses);
    if (cleaned.size() != m_state.expenses.size()) {
        m_state.expenses = cleaned;
        persistAndRecompute();
    }
}

void BudgetController::resetAllExpenses() {
    m_state.expenses.clear();
    persistAndRecompute();
}

void BudgetController::restoreSampleData() {
    m_state.expenses = StorageService::createSeedExpenses(m_todayDateKey);
    persistAndRecompute();
}

QString BudgetController::exportCsv() {
    return m_storage.exportCsvToDevice(m_state.expenses, m_state.currency, m_todayDateKey);
}

QString BudgetController::exportXlsx() {
    return m_storage.exportXlsxToDevice(m_state.expenses, m_state.currency, m_state.limits, m_todayDateKey);
}

void BudgetController::stepWeek(int delta) {
    setWeekOffset(m_weekOffset + delta);
}

void BudgetController::resetWeek() {
    setWeekOffset(0);
}

void BudgetController::stepMonth(int delta) {
    const QDate next = QDate(m_monthYear, m_monthNumber, 1).addMonths(delta);
    m_monthYear = next.year();
    m_monthNumber = next.month();
    recompute();
    emit stateChanged();
}

void BudgetController::resetMonth() {
    m_monthYear = m_todayYear;
    m_monthNumber = m_todayMonth;
    recompute();
    emit stateChanged();
}

void BudgetController::stepAnalysisPeriod(int delta) {
    if (m_analysisPeriod == QLatin1String("week")) {
        m_analysisWeekOffset += delta;
    } else {
        const QDate next = QDate(m_analysisMonthYear, m_analysisMonthNumber, 1).addMonths(delta);
        m_analysisMonthYear = next.year();
        m_analysisMonthNumber = next.month();
    }
    recompute();
    emit stateChanged();
}

void BudgetController::resetAnalysisPeriod() {
    if (m_analysisPeriod == QLatin1String("week")) {
        m_analysisWeekOffset = 0;
    } else {
        m_analysisMonthYear = m_todayYear;
        m_analysisMonthNumber = m_todayMonth;
    }
    recompute();
    emit stateChanged();
}

QString BudgetController::formatMoney(double amount, bool compact) const {
    return BudgetLogic::formatCurrency(amount, m_state.currency, compact);
}

QString BudgetController::formatDateLabel(const QString &dateKey) const {
    return BudgetLogic::formatDisplayDate(dateKey);
}

QString BudgetController::formatShortDateLabel(const QString &dateKey) const {
    return BudgetLogic::formatShortDate(dateKey);
}

QString BudgetController::formatMonthTitle(int year, int month) const {
    return BudgetLogic::formatMonthHeading(year, month);
}

QString BudgetController::applyKeypadKey(const QString &current, const QString &key) const {
    return BudgetLogic::applyKeypadKey(current, key);
}

double BudgetController::parseKeypadAmount(const QString &raw) const {
    return BudgetLogic::parseKeypadAmount(raw);
}

QVariantList BudgetController::suggestionsFor(const QString &query, const QString &selectedCategory) const {
    const auto list = BudgetLogic::getExpenseSuggestions(query, m_state.expenses, selectedCategory);
    QVariantList out;
    out.reserve(list.size());
    for (const auto &s : list) {
        QVariantMap map;
        map.insert(QStringLiteral("label"), s.label);
        map.insert(QStringLiteral("category"), s.category);
        map.insert(QStringLiteral("categoryLabel"), BudgetLogic::categoryLabel(s.category));
        map.insert(QStringLiteral("source"), s.source);
        out.append(map);
    }
    return out;
}

QString BudgetController::inferCategory(const QString &name, const QString &fallback) const {
    return BudgetLogic::inferCategoryFromName(name, fallback);
}

QVariantList BudgetController::calendarGrid(int year, int month) const {
    const auto cells = BudgetLogic::buildCalendarGrid(year, month);
    QVariantList out;
    out.reserve(cells.size());
    for (const auto &c : cells) {
        QVariantMap map;
        map.insert(QStringLiteral("date"), c.date);
        map.insert(QStringLiteral("day"), c.day);
        map.insert(QStringLiteral("inCurrentMonth"), c.inCurrentMonth);
        out.append(map);
    }
    return out;
}

int BudgetController::yearOfDate(const QString &dateKey) const {
    return BudgetLogic::parseDateKey(dateKey).year();
}

int BudgetController::monthOfDate(const QString &dateKey) const {
    return BudgetLogic::parseDateKey(dateKey).month();
}

void BudgetController::persistAndRecompute() {
    m_storage.saveState(m_state);
    recompute();
    emit stateChanged();
}

QVariantList BudgetController::expensesToVariantList(const QVector<Expense> &items) const {
    QVariantList out;
    out.reserve(items.size());
    for (const Expense &exp : items) {
        QVariantMap map;
        map.insert(QStringLiteral("id"), exp.id);
        map.insert(QStringLiteral("name"), exp.name);
        map.insert(QStringLiteral("category"), exp.category);
        map.insert(QStringLiteral("categoryLabel"), BudgetLogic::categoryLabel(exp.category));
        map.insert(QStringLiteral("amount"), exp.amount);
        map.insert(QStringLiteral("date"), exp.date);
        out.append(map);
    }
    return out;
}

void BudgetController::recompute() {
    const QVector<Expense> filtered = BudgetLogic::filterExpensesByCategory(m_state.expenses, m_categoryFilter);

    // 1. Overview: current month stats (filtered and unfiltered for category bar)
    const auto curMonthDaysFiltered = BudgetLogic::buildMonthDaySummaries(
        filtered, m_todayYear, m_todayMonth, m_state.limits.daily);
    const auto curMonthWeeksFiltered = BudgetLogic::buildMonthWeekSummaries(
        curMonthDaysFiltered, m_state.limits.weekly);
    m_currentMonthStats = BudgetLogic::computeMonthStats(
        curMonthDaysFiltered, curMonthWeeksFiltered, m_todayDateKey);

    const auto curMonthDaysAll = BudgetLogic::buildMonthDaySummaries(
        m_state.expenses, m_todayYear, m_todayMonth, m_state.limits.daily);
    const auto curMonthWeeksAll = BudgetLogic::buildMonthWeekSummaries(
        curMonthDaysAll, m_state.limits.weekly);
    m_unfilteredCurrentMonthStats = BudgetLogic::computeMonthStats(
        curMonthDaysAll, curMonthWeeksAll, m_todayDateKey);
    m_overviewShares = BudgetLogic::computeCategoryShares(
        m_unfilteredCurrentMonthStats.foodTotal,
        m_unfilteredCurrentMonthStats.travelTotal,
        m_unfilteredCurrentMonthStats.othersTotal);

    // Current week total (always offset 0 for overview KPI)
    const auto thisWeekDates = BudgetLogic::getWeekDates(m_todayDateKey, 0);
    const auto thisWeekSummaries = BudgetLogic::buildWeekDaySummaries(filtered, thisWeekDates, m_state.limits.daily);
    m_currentWeekTotal = 0.0;
    for (const auto &d : thisWeekSummaries) {
        m_currentWeekTotal = BudgetLogic::roundMoney(m_currentWeekTotal + d.total);
    }

    // Selected week for bar chart
    const auto chartWeekDates = BudgetLogic::getWeekDates(m_todayDateKey, m_weekOffset);
    const auto chartWeekSummaries = BudgetLogic::buildWeekDaySummaries(filtered, chartWeekDates, m_state.limits.daily);
    m_weeklyChartTotal = 0.0;
    m_weeklyDaysModel.clear();
    m_weeklyDaysModel.reserve(chartWeekSummaries.size());
    for (const auto &d : chartWeekSummaries) {
        m_weeklyChartTotal = BudgetLogic::roundMoney(m_weeklyChartTotal + d.total);
        QVariantMap map;
        map.insert(QStringLiteral("date"), d.date);
        map.insert(QStringLiteral("dayOfMonth"), d.dayOfMonth);
        map.insert(QStringLiteral("weekdayShort"), d.weekdayShort);
        map.insert(QStringLiteral("weekdayLong"), d.weekdayLong);
        map.insert(QStringLiteral("total"), d.total);
        map.insert(QStringLiteral("count"), d.count);
        map.insert(QStringLiteral("overLimit"), d.overLimit);
        map.insert(QStringLiteral("percentOfLimit"), d.percentOfLimit);
        m_weeklyDaysModel.append(map);
    }
    m_weeklyRangeLabel = chartWeekDates.size() == 7
        ? (BudgetLogic::formatShortDate(chartWeekDates.first()) + QStringLiteral(" – ") +
           BudgetLogic::formatShortDate(chartWeekDates.last()))
        : QString();

    // Today's expenses (filtered)
    QVector<Expense> todayItems;
    m_todayTotal = 0.0;
    for (const Expense &exp : filtered) {
        if (exp.date == m_todayDateKey) {
            todayItems.append(exp);
            m_todayTotal = BudgetLogic::roundMoney(m_todayTotal + exp.amount);
        }
    }
    std::sort(todayItems.begin(), todayItems.end(), [](const Expense &a, const Expense &b) {
        return a.createdAt > b.createdAt;
    });
    m_todayExpensesModel = expensesToVariantList(todayItems);

    // 2. Month View: selected month days & weeks (filtered)
    const auto monthDays = BudgetLogic::buildMonthDaySummaries(
        filtered, m_monthYear, m_monthNumber, m_state.limits.daily);
    const auto monthWeeks = BudgetLogic::buildMonthWeekSummaries(
        monthDays, m_state.limits.weekly);
    m_selectedMonthStats = BudgetLogic::computeMonthStats(
        monthDays, monthWeeks, m_todayDateKey);

    m_monthDaysModel.clear();
    m_monthDaysModel.reserve(monthDays.size());
    for (const auto &d : monthDays) {
        QVariantMap map;
        map.insert(QStringLiteral("date"), d.date);
        map.insert(QStringLiteral("dayOfMonth"), d.dayOfMonth);
        map.insert(QStringLiteral("weekdayShort"), d.weekdayShort);
        map.insert(QStringLiteral("shortDate"), BudgetLogic::formatShortDate(d.date));
        map.insert(QStringLiteral("total"), d.total);
        map.insert(QStringLiteral("count"), d.count);
        map.insert(QStringLiteral("overLimit"), d.overLimit);
        map.insert(QStringLiteral("percentOfLimit"), d.percentOfLimit);
        map.insert(QStringLiteral("expenses"), expensesToVariantList(d.expenses));
        m_monthDaysModel.append(map);
    }

    m_monthWeeksModel.clear();
    m_monthWeeksModel.reserve(monthWeeks.size());
    for (const auto &w : monthWeeks) {
        QVariantMap map;
        map.insert(QStringLiteral("weekIndex"), w.weekIndex);
        map.insert(QStringLiteral("label"), w.label);
        map.insert(QStringLiteral("rangeLabel"), w.rangeLabel);
        map.insert(QStringLiteral("total"), w.total);
        map.insert(QStringLiteral("count"), w.count);
        map.insert(QStringLiteral("overLimit"), w.overLimit);
        map.insert(QStringLiteral("percentOfLimit"), w.percentOfLimit);
        QVariantList nestedDays;
        for (const auto &d : w.days) {
            if (d.count == 0) continue;
            QVariantMap dm;
            dm.insert(QStringLiteral("date"), d.date);
            dm.insert(QStringLiteral("weekdayShort"), d.weekdayShort);
            dm.insert(QStringLiteral("shortDate"), BudgetLogic::formatShortDate(d.date));
            dm.insert(QStringLiteral("total"), d.total);
            dm.insert(QStringLiteral("count"), d.count);
            dm.insert(QStringLiteral("overLimit"), d.overLimit);
            nestedDays.append(dm);
        }
        map.insert(QStringLiteral("activeDays"), nestedDays);
        m_monthWeeksModel.append(map);
    }

    // 3. Analysis View: always uses all expenses so Total sits above Food, Travel, Others
    QStringList analysisDates;
    if (m_analysisPeriod == QLatin1String("week")) {
        analysisDates = BudgetLogic::getWeekDates(m_todayDateKey, m_analysisWeekOffset);
        m_analysisPeriodLabel = analysisDates.size() == 7
            ? (BudgetLogic::formatShortDate(analysisDates.first()) + QStringLiteral(" – ") +
               BudgetLogic::formatShortDate(analysisDates.last()))
            : QString();
    } else {
        analysisDates = BudgetLogic::getMonthDateKeys(m_analysisMonthYear, m_analysisMonthNumber);
        m_analysisPeriodLabel = BudgetLogic::formatMonthHeading(m_analysisMonthYear, m_analysisMonthNumber);
    }

    m_analysisSummary = BudgetLogic::buildAnalysisSeries(m_state.expenses, analysisDates);
    m_analysisShares = BudgetLogic::computeCategoryShares(
        m_analysisSummary.foodSum, m_analysisSummary.travelSum, m_analysisSummary.othersSum);

    m_analysisPointsModel.clear();
    m_analysisPointsModel.reserve(m_analysisSummary.points.size());
    for (const auto &pt : m_analysisSummary.points) {
        QVariantMap map;
        map.insert(QStringLiteral("date"), pt.date);
        map.insert(QStringLiteral("dayOfMonth"), pt.dayOfMonth);
        map.insert(QStringLiteral("shortLabel"), pt.shortLabel);
        map.insert(QStringLiteral("fullLabel"), pt.fullLabel);
        map.insert(QStringLiteral("total"), pt.total);
        map.insert(QStringLiteral("food"), pt.food);
        map.insert(QStringLiteral("travel"), pt.travel);
        map.insert(QStringLiteral("others"), pt.others);
        m_analysisPointsModel.append(map);
    }
}

} // namespace chilavu
