#include "BudgetLogic.h"

#include <QHash>
#include <QLocale>
#include <QRegularExpression>
#include <QSet>

#include <algorithm>
#include <array>
#include <cmath>

namespace chilavu::BudgetLogic {

namespace {

const QLocale kEnUs(QLocale::English, QLocale::UnitedStates);

QString currencySymbol(const QString &currency) {
    if (currency == QLatin1String("USD")) return QStringLiteral("$");
    if (currency == QLatin1String("EUR")) return QStringLiteral("€");
    if (currency == QLatin1String("GBP")) return QStringLiteral("£");
    if (currency == QLatin1String("INR")) return QStringLiteral("₹");
    return QStringLiteral("AED");
}

struct PresetEntry {
    const char *label;
    const char *category;
};

constexpr std::array<PresetEntry, 18> kPresets = {{
    { "Coffee", "food" },
    { "Lunch", "food" },
    { "Dinner", "food" },
    { "Groceries", "food" },
    { "Breakfast", "food" },
    { "Snacks", "food" },
    { "Metro Card", "travel" },
    { "Taxi Ride", "travel" },
    { "Fuel", "travel" },
    { "Parking", "travel" },
    { "Salik Toll", "travel" },
    { "Flight Booking", "travel" },
    { "Pharmacy", "others" },
    { "Mobile Recharge", "others" },
    { "Utilities", "others" },
    { "Shopping", "others" },
    { "Gym Membership", "others" },
    { "Subscriptions", "others" },
}};

} // namespace

double roundMoney(double value) {
    if (!std::isfinite(value)) {
        return 0.0;
    }
    return std::round(value * 100.0) / 100.0;
}

QString toDateKey(const QDate &date) {
    if (!date.isValid()) {
        return QDate::currentDate().toString(QStringLiteral("yyyy-MM-dd"));
    }
    return date.toString(QStringLiteral("yyyy-MM-dd"));
}

QDate parseDateKey(const QString &dateKey) {
    const QDate parsed = QDate::fromString(dateKey, QStringLiteral("yyyy-MM-dd"));
    return parsed.isValid() ? parsed : QDate::currentDate();
}

QString addDays(const QString &dateKey, int delta) {
    return toDateKey(parseDateKey(dateKey).addDays(delta));
}

QString formatDisplayDate(const QString &dateKey) {
    return kEnUs.toString(parseDateKey(dateKey), QStringLiteral("ddd, MMM d, yyyy"));
}

QString formatShortDate(const QString &dateKey) {
    return kEnUs.toString(parseDateKey(dateKey), QStringLiteral("MMM d"));
}

QString formatMonthHeading(int year, int month) {
    return kEnUs.toString(QDate(year, month, 1), QStringLiteral("MMMM yyyy"));
}

QString formatCurrency(double amount, const QString &currency, bool compact) {
    const double safe = std::isfinite(amount) ? amount : 0.0;
    const QString sym = currencySymbol(currency);
    QString formatted;

    if (compact && std::abs(safe) >= 1000.0) {
        const bool wholeThousand = std::abs(std::fmod(safe, 1000.0)) < 0.005;
        formatted = QString::number(safe / 1000.0, 'f', wholeThousand ? 0 : 1) + QLatin1Char('k');
    } else {
        const bool isWhole = std::abs(safe - std::round(safe)) < 0.005;
        const int decimals = (compact && isWhole) ? 0 : 2;
        formatted = kEnUs.toString(safe, 'f', decimals);
    }

    if (currency == QLatin1String("AED") || sym == QLatin1String("AED")) {
        return sym + QLatin1Char(' ') + formatted;
    }
    return sym + formatted;
}

QString categoryLabel(const QString &category) {
    if (category == QLatin1String("food")) return QStringLiteral("Food");
    if (category == QLatin1String("travel")) return QStringLiteral("Travel");
    return QStringLiteral("Others");
}

QVector<Expense> filterExpensesByCategory(const QVector<Expense> &expenses, const QString &category) {
    if (category.isEmpty() || category == QLatin1String("all")) {
        return expenses;
    }
    QVector<Expense> result;
    result.reserve(expenses.size());
    for (const Expense &exp : expenses) {
        if (exp.category == category) {
            result.append(exp);
        }
    }
    return result;
}

QStringList getWeekDates(const QString &anchorDateKey, int weekOffset) {
    const QDate anchor = parseDateKey(anchorDateKey);
    // QDate::dayOfWeek(): 1=Monday .. 7=Sunday
    const int daysSinceMonday = anchor.dayOfWeek() - 1;
    const QDate monday = anchor.addDays(-daysSinceMonday + weekOffset * 7);

    QStringList dates;
    dates.reserve(7);
    for (int i = 0; i < 7; ++i) {
        dates.append(toDateKey(monday.addDays(i)));
    }
    return dates;
}

QStringList getMonthDateKeys(int year, int month) {
    const QDate first(year, month, 1);
    const int daysInMonth = first.daysInMonth();
    QStringList dates;
    dates.reserve(daysInMonth);
    for (int day = 1; day <= daysInMonth; ++day) {
        dates.append(toDateKey(QDate(year, month, day)));
    }
    return dates;
}

QVector<DaySummary> buildWeekDaySummaries(
    const QVector<Expense> &expenses,
    const QStringList &weekDates,
    double dailyLimit)
{
    QHash<QString, QVector<Expense>> byDate;
    for (const Expense &exp : expenses) {
        byDate[exp.date].append(exp);
    }

    QVector<DaySummary> summaries;
    summaries.reserve(weekDates.size());

    for (const QString &dateKey : weekDates) {
        const QDate d = parseDateKey(dateKey);
        QVector<Expense> items = byDate.value(dateKey);
        std::sort(items.begin(), items.end(), [](const Expense &a, const Expense &b) {
            return a.createdAt > b.createdAt;
        });

        double sum = 0.0;
        for (const Expense &item : items) {
            sum += item.amount;
        }
        const double total = roundMoney(sum);

        DaySummary s;
        s.date = dateKey;
        s.dayOfMonth = d.day();
        s.weekdayShort = kEnUs.toString(d, QStringLiteral("ddd"));
        s.weekdayLong = kEnUs.toString(d, QStringLiteral("dddd"));
        s.total = total;
        s.count = items.size();
        s.expenses = std::move(items);
        s.overLimit = dailyLimit > 0.0 && total > dailyLimit;
        s.percentOfLimit = dailyLimit > 0.0 ? static_cast<int>(std::lround((total / dailyLimit) * 100.0)) : 0;
        summaries.append(std::move(s));
    }

    return summaries;
}

QVector<DaySummary> buildMonthDaySummaries(
    const QVector<Expense> &expenses,
    int year,
    int month,
    double dailyLimit)
{
    const QString prefix = QStringLiteral("%1-%2-")
        .arg(year, 4, 10, QLatin1Char('0'))
        .arg(month, 2, 10, QLatin1Char('0'));

    QHash<QString, QVector<Expense>> byDate;
    for (const Expense &exp : expenses) {
        if (exp.date.startsWith(prefix)) {
            byDate[exp.date].append(exp);
        }
    }

    const int daysInMonth = QDate(year, month, 1).daysInMonth();
    QVector<DaySummary> summaries;
    summaries.reserve(daysInMonth);

    for (int day = 1; day <= daysInMonth; ++day) {
        const QDate d(year, month, day);
        const QString dateKey = toDateKey(d);
        QVector<Expense> items = byDate.value(dateKey);
        std::sort(items.begin(), items.end(), [](const Expense &a, const Expense &b) {
            return a.createdAt > b.createdAt;
        });

        double sum = 0.0;
        for (const Expense &item : items) {
            sum += item.amount;
        }
        const double total = roundMoney(sum);

        DaySummary s;
        s.date = dateKey;
        s.dayOfMonth = day;
        s.weekdayShort = kEnUs.toString(d, QStringLiteral("ddd"));
        s.weekdayLong = kEnUs.toString(d, QStringLiteral("dddd"));
        s.total = total;
        s.count = items.size();
        s.expenses = std::move(items);
        s.overLimit = dailyLimit > 0.0 && total > dailyLimit;
        s.percentOfLimit = dailyLimit > 0.0 ? static_cast<int>(std::lround((total / dailyLimit) * 100.0)) : 0;
        summaries.append(std::move(s));
    }

    return summaries;
}

QVector<WeekSummary> buildMonthWeekSummaries(
    const QVector<DaySummary> &daySummaries,
    double weeklyLimit)
{
    if (daySummaries.isEmpty()) {
        return {};
    }

    QVector<QVector<DaySummary>> buckets;
    QVector<DaySummary> current;
    for (const DaySummary &day : daySummaries) {
        if (parseDateKey(day.date).dayOfWeek() == 1 && !current.isEmpty()) {
            buckets.append(std::move(current));
            current.clear();
        }
        current.append(day);
    }
    if (!current.isEmpty()) {
        buckets.append(std::move(current));
    }

    QVector<WeekSummary> weeks;
    weeks.reserve(buckets.size());

    for (int i = 0; i < buckets.size(); ++i) {
        const auto &days = buckets[i];
        double total = 0.0;
        int count = 0;
        for (const DaySummary &d : days) {
            total += d.total;
            count += d.count;
        }
        total = roundMoney(total);

        const QString startDate = days.first().date;
        const QString endDate = days.last().date;
        const QString rangeLabel = (startDate == endDate)
            ? formatShortDate(startDate)
            : (formatShortDate(startDate) + QStringLiteral(" – ") + formatShortDate(endDate));

        WeekSummary w;
        w.weekIndex = i + 1;
        w.label = QStringLiteral("Week %1").arg(i + 1);
        w.rangeLabel = rangeLabel;
        w.startDate = startDate;
        w.endDate = endDate;
        w.total = total;
        w.count = count;
        w.days = days;
        w.overLimit = weeklyLimit > 0.0 && total > weeklyLimit;
        w.percentOfLimit = weeklyLimit > 0.0 ? static_cast<int>(std::lround((total / weeklyLimit) * 100.0)) : 0;
        weeks.append(std::move(w));
    }

    return weeks;
}

MonthStats computeMonthStats(
    const QVector<DaySummary> &daySummaries,
    const QVector<WeekSummary> &weekSummaries,
    const QString &todayDateKey)
{
    MonthStats stats;
    int activeDays = 0;
    int elapsedDays = 0;

    for (const DaySummary &day : daySummaries) {
        stats.totalSpent = roundMoney(stats.totalSpent + day.total);
        if (day.total > 0.0) {
            ++activeDays;
            if (!stats.hasHighestDay || day.total > stats.highestDay.total) {
                stats.hasHighestDay = true;
                stats.highestDay = day;
            }
        }
        if (day.date <= todayDateKey) {
            ++elapsedDays;
        }
        if (day.overLimit) {
            ++stats.daysOverLimit;
        }
        for (const Expense &exp : day.expenses) {
            if (exp.category == QLatin1String("food")) {
                stats.foodTotal = roundMoney(stats.foodTotal + exp.amount);
            } else if (exp.category == QLatin1String("travel")) {
                stats.travelTotal = roundMoney(stats.travelTotal + exp.amount);
            } else {
                stats.othersTotal = roundMoney(stats.othersTotal + exp.amount);
            }
            ++stats.expenseCount;
        }
    }

    for (const WeekSummary &week : weekSummaries) {
        if (week.overLimit) {
            ++stats.weeksOverLimit;
        }
        if (week.total > 0.0 && (!stats.hasHighestWeek || week.total > stats.highestWeek.total)) {
            stats.hasHighestWeek = true;
            stats.highestWeek = week;
        }
    }

    stats.averagePerActiveDay = activeDays > 0 ? roundMoney(stats.totalSpent / activeDays) : 0.0;
    stats.averagePerElapsedDay = roundMoney(stats.totalSpent / std::max(1, elapsedDays));
    return stats;
}

CategoryShares computeCategoryShares(double food, double travel, double others) {
    const double grand = food + travel + others;
    if (grand <= 0.0) {
        return { 0, 0, 0 };
    }

    struct ShareItem {
        int index;
        int floorVal;
        double remainder;
    };

    const std::array<double, 3> vals = { food, travel, others };
    std::array<ShareItem, 3> items;
    int floorSum = 0;

    for (int i = 0; i < 3; ++i) {
        const double raw = (vals[i] / grand) * 100.0;
        const int fl = static_cast<int>(std::floor(raw));
        items[i] = { i, fl, raw - fl };
        floorSum += fl;
    }

    int remaining = 100 - floorSum;
    std::array<ShareItem, 3> sorted = items;
    std::stable_sort(sorted.begin(), sorted.end(), [](const ShareItem &a, const ShareItem &b) {
        return a.remainder > b.remainder;
    });

    std::array<int, 3> result = { items[0].floorVal, items[1].floorVal, items[2].floorVal };
    for (int i = 0; i < remaining; ++i) {
        result[sorted[i % 3].index] += 1;
    }

    return { result[0], result[1], result[2] };
}

QString applyKeypadKey(const QString &current, const QString &key) {
    if (key == QLatin1String("CLEAR")) {
        return {};
    }
    if (key == QLatin1String("BACKSPACE")) {
        return current.isEmpty() ? current : current.left(current.size() - 1);
    }
    if (key == QLatin1String(".")) {
        if (current.contains(QLatin1Char('.'))) {
            return current;
        }
        return current.isEmpty() ? QStringLiteral("0.") : (current + QLatin1Char('.'));
    }
    if (key.size() != 1 || !key.at(0).isDigit()) {
        return current;
    }

    if (current == QLatin1String("0")) {
        return key == QLatin1String("0") ? QStringLiteral("0") : key;
    }

    const int dotIndex = current.indexOf(QLatin1Char('.'));
    if (dotIndex != -1) {
        const int decimals = current.size() - dotIndex - 1;
        if (decimals >= 2) {
            return current;
        }
        return current + key;
    }

    if (current.size() >= 7) {
        return current;
    }
    return current + key;
}

double parseKeypadAmount(const QString &raw) {
    if (raw.isEmpty() || raw == QLatin1String(".")) {
        return 0.0;
    }
    bool ok = false;
    const double parsed = raw.toDouble(&ok);
    return (ok && std::isfinite(parsed) && parsed > 0.0) ? roundMoney(parsed) : 0.0;
}

QVector<ExpenseSuggestion> getExpenseSuggestions(
    const QString &query,
    const QVector<Expense> &recentExpenses,
    const QString &selectedCategory)
{
    const QString normalized = query.trimmed().toLower();
    QSet<QString> seen;
    QVector<ExpenseSuggestion> results;

    auto pushUnique = [&](const ExpenseSuggestion &item) {
        const QString key = item.label.toLower() + QStringLiteral("::") + item.category;
        if (seen.contains(key)) {
            return;
        }
        seen.insert(key);
        results.append(item);
    };

    const QVector<ExpenseSuggestion> coreCategories = {
        { QStringLiteral("Food"), QStringLiteral("food"), QStringLiteral("category") },
        { QStringLiteral("Travel"), QStringLiteral("travel"), QStringLiteral("category") },
        { QStringLiteral("Others"), QStringLiteral("others"), QStringLiteral("category") },
    };

    QVector<Expense> sortedRecent = recentExpenses;
    std::sort(sortedRecent.begin(), sortedRecent.end(), [](const Expense &a, const Expense &b) {
        return a.createdAt > b.createdAt;
    });

    QVector<ExpenseSuggestion> allPool = coreCategories;
    for (const Expense &exp : sortedRecent) {
        allPool.append({ exp.name, exp.category, QStringLiteral("recent") });
    }
    for (const PresetEntry &p : kPresets) {
        allPool.append({ QString::fromLatin1(p.label), QString::fromLatin1(p.category), QStringLiteral("preset") });
    }

    if (normalized.isEmpty()) {
        for (const auto &core : coreCategories) {
            pushUnique(core);
        }
        for (const auto &item : allPool) {
            if (!selectedCategory.isEmpty() && item.category != selectedCategory) {
                continue;
            }
            pushUnique(item);
            if (results.size() >= 8) {
                break;
            }
        }
        return results;
    }

    for (const auto &item : allPool) {
        if (item.label.toLower().startsWith(normalized)) {
            pushUnique(item);
            if (results.size() >= 7) {
                return results;
            }
        }
    }

    for (const auto &item : allPool) {
        const QString lowerLabel = item.label.toLower();
        if (!lowerLabel.startsWith(normalized) &&
            (lowerLabel.contains(normalized) ||
             categoryLabel(item.category).toLower().startsWith(normalized))) {
            pushUnique(item);
            if (results.size() >= 7) {
                break;
            }
        }
    }

    return results;
}

QString inferCategoryFromName(const QString &name, const QString &fallback) {
    const QString lower = name.trimmed().toLower();
    if (lower.isEmpty()) {
        return fallback;
    }
    static const QRegularExpression foodRe(
        QStringLiteral("coffee|lunch|dinner|breakfast|grocer|snack|meal|cafe|restaurant|pizza|burger|tea"));
    static const QRegularExpression travelRe(
        QStringLiteral("metro|taxi|uber|careem|fuel|petrol|bus|train|flight|park|toll|salik|airport"));
    static const QRegularExpression othersRe(
        QStringLiteral("other|bill|util|rent|gym|pharm|shop|sub|mobile|internet"));

    if (lower == QLatin1String("food") || foodRe.match(lower).hasMatch()) {
        return QStringLiteral("food");
    }
    if (lower == QLatin1String("travel") || travelRe.match(lower).hasMatch()) {
        return QStringLiteral("travel");
    }
    if (lower == QLatin1String("others") || othersRe.match(lower).hasMatch()) {
        return QStringLiteral("others");
    }
    return fallback;
}

QVector<CalendarCell> buildCalendarGrid(int year, int month) {
    const QDate firstOfMonth(year, month, 1);
    const int startOffset = firstOfMonth.dayOfWeek() - 1; // Monday = 0
    const QDate startDate = firstOfMonth.addDays(-startOffset);

    QVector<CalendarCell> cells;
    cells.reserve(42);
    for (int i = 0; i < 42; ++i) {
        const QDate d = startDate.addDays(i);
        cells.append({ toDateKey(d), d.day(), d.month() == month });
    }
    return cells;
}

AnalysisSeriesSummary buildAnalysisSeries(
    const QVector<Expense> &expenses,
    const QStringList &dates)
{
    struct Bucket {
        double food = 0.0;
        double travel = 0.0;
        double others = 0.0;
    };

    QHash<QString, Bucket> byDate;
    for (const Expense &exp : expenses) {
        auto &b = byDate[exp.date];
        if (exp.category == QLatin1String("food")) {
            b.food = roundMoney(b.food + exp.amount);
        } else if (exp.category == QLatin1String("travel")) {
            b.travel = roundMoney(b.travel + exp.amount);
        } else {
            b.others = roundMoney(b.others + exp.amount);
        }
    }

    AnalysisSeriesSummary summary;
    summary.points.reserve(dates.size());

    for (const QString &dateKey : dates) {
        const QDate d = parseDateKey(dateKey);
        const Bucket b = byDate.value(dateKey);
        const double food = roundMoney(b.food);
        const double travel = roundMoney(b.travel);
        const double others = roundMoney(b.others);
        const double total = roundMoney(food + travel + others);

        summary.totalSum = roundMoney(summary.totalSum + total);
        summary.foodSum = roundMoney(summary.foodSum + food);
        summary.travelSum = roundMoney(summary.travelSum + travel);
        summary.othersSum = roundMoney(summary.othersSum + others);

        AnalysisPoint pt;
        pt.date = dateKey;
        pt.dayOfMonth = d.day();
        pt.shortLabel = kEnUs.toString(d, QStringLiteral("ddd"));
        pt.fullLabel = kEnUs.toString(d, QStringLiteral("ddd, MMM d"));
        pt.total = total;
        pt.food = food;
        pt.travel = travel;
        pt.others = others;

        if (total > summary.maxValue) {
            summary.maxValue = total;
        }
        if (total > 0.0 && (!summary.hasPeakDay || total > summary.peakDay.total)) {
            summary.hasPeakDay = true;
            summary.peakDay = pt;
        }

        summary.points.append(std::move(pt));
    }

    const double divisor = static_cast<double>(std::max<qsizetype>(1, summary.points.size()));
    summary.totalAvg = roundMoney(summary.totalSum / divisor);
    summary.foodAvg = roundMoney(summary.foodSum / divisor);
    summary.travelAvg = roundMoney(summary.travelSum / divisor);
    summary.othersAvg = roundMoney(summary.othersSum / divisor);
    return summary;
}

QString exportExpensesCsv(const QVector<Expense> &expenses, const QString &currency) {
    QVector<Expense> sorted = expenses;
    std::sort(sorted.begin(), sorted.end(), [](const Expense &a, const Expense &b) {
        if (a.date != b.date) return a.date > b.date;
        return a.createdAt > b.createdAt;
    });

    QStringList lines;
    lines.reserve(sorted.size() + 1);
    lines.append(QStringLiteral("Date,Name,Category,Amount,Currency"));

    for (const Expense &e : sorted) {
        QString escaped = e.name;
        escaped.replace(QLatin1Char('"'), QStringLiteral("\"\""));
        lines.append(QStringLiteral("%1,\"%2\",%3,%4,%5")
                         .arg(e.date, escaped, e.category, QString::number(e.amount, 'f', 2), currency));
    }
    return lines.join(QLatin1Char('\n'));
}

} // namespace chilavu::BudgetLogic
