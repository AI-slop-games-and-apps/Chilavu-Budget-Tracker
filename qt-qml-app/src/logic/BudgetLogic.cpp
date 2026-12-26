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

bool isDemoExpense(const Expense &expense) {
    return expense.id.startsWith(QLatin1String("seed-"));
}

bool hasDemoExpenses(const QVector<Expense> &expenses) {
    for (const Expense &exp : expenses) {
        if (isDemoExpense(exp)) {
            return true;
        }
    }
    return false;
}

QVector<Expense> removeDemoExpenses(const QVector<Expense> &expenses) {
    QVector<Expense> result;
    result.reserve(expenses.size());
    for (const Expense &exp : expenses) {
        if (!isDemoExpense(exp)) {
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

namespace {

QString xmlEscape(const QString &input) {
    QString out;
    out.reserve(input.size() + 8);
    for (const QChar ch : input) {
        const ushort code = ch.unicode();
        if (code == '&') out += QStringLiteral("&amp;");
        else if (code == '<') out += QStringLiteral("&lt;");
        else if (code == '>') out += QStringLiteral("&gt;");
        else if (code == '"') out += QStringLiteral("&quot;");
        else if (code == '\'') out += QStringLiteral("&apos;");
        else if (code == 0x09 || code == 0x0A || code == 0x0D || code >= 0x20) out += ch;
    }
    return out;
}

quint32 crc32Bytes(const QByteArray &data) {
    quint32 crc = 0xFFFFFFFFu;
    for (const char raw : data) {
        crc ^= static_cast<quint8>(raw);
        for (int bit = 0; bit < 8; ++bit) {
            crc = (crc & 1u) ? ((crc >> 1) ^ 0xEDB88320u) : (crc >> 1);
        }
    }
    return crc ^ 0xFFFFFFFFu;
}

void appendLe16(QByteArray &buf, quint16 v) {
    buf.append(static_cast<char>(v & 0xFFu));
    buf.append(static_cast<char>((v >> 8) & 0xFFu));
}

void appendLe32(QByteArray &buf, quint32 v) {
    buf.append(static_cast<char>(v & 0xFFu));
    buf.append(static_cast<char>((v >> 8) & 0xFFu));
    buf.append(static_cast<char>((v >> 16) & 0xFFu));
    buf.append(static_cast<char>((v >> 24) & 0xFFu));
}

struct ZipEntry {
    QByteArray path;
    QByteArray content;
};

QByteArray buildStoredZip(const QVector<ZipEntry> &entries) {
    QByteArray out;
    QByteArray centralDir;
    QVector<quint32> offsets;
    offsets.reserve(entries.size());

    for (const ZipEntry &entry : entries) {
        const quint32 offset = static_cast<quint32>(out.size());
        offsets.append(offset);
        const quint32 crc = crc32Bytes(entry.content);
        const quint32 size = static_cast<quint32>(entry.content.size());
        const quint16 nameLen = static_cast<quint16>(entry.path.size());

        // Local file header
        appendLe32(out, 0x04034B50u);
        appendLe16(out, 20u); // version needed
        appendLe16(out, 0u);  // general purpose bit flag
        appendLe16(out, 0u);  // compression method: STORE
        appendLe16(out, 0u);  // mod time
        appendLe16(out, 0x5421u); // mod date
        appendLe32(out, crc);
        appendLe32(out, size);
        appendLe32(out, size);
        appendLe16(out, nameLen);
        appendLe16(out, 0u);  // extra field length
        out.append(entry.path);
        out.append(entry.content);

        // Central directory file header
        appendLe32(centralDir, 0x02014B50u);
        appendLe16(centralDir, 20u); // version made by
        appendLe16(centralDir, 20u); // version needed
        appendLe16(centralDir, 0u);
        appendLe16(centralDir, 0u);  // STORE
        appendLe16(centralDir, 0u);
        appendLe16(centralDir, 0x5421u);
        appendLe32(centralDir, crc);
        appendLe32(centralDir, size);
        appendLe32(centralDir, size);
        appendLe16(centralDir, nameLen);
        appendLe16(centralDir, 0u);  // extra len
        appendLe16(centralDir, 0u);  // comment len
        appendLe16(centralDir, 0u);  // disk number
        appendLe16(centralDir, 0u);  // internal attrs
        appendLe32(centralDir, 0u);  // external attrs
        appendLe32(centralDir, offset);
        centralDir.append(entry.path);
    }

    const quint32 cdOffset = static_cast<quint32>(out.size());
    const quint32 cdSize = static_cast<quint32>(centralDir.size());
    out.append(centralDir);

    // End of central directory record
    appendLe32(out, 0x06054B50u);
    appendLe16(out, 0u);
    appendLe16(out, 0u);
    appendLe16(out, static_cast<quint16>(entries.size()));
    appendLe16(out, static_cast<quint16>(entries.size()));
    appendLe32(out, cdSize);
    appendLe32(out, cdOffset);
    appendLe16(out, 0u);

    return out;
}

QString inlineStringCell(const QString &ref, const QString &value, int styleIndex = 0) {
    return QStringLiteral("<c r=\"%1\" t=\"inlineStr\" s=\"%2\"><is><t>%3</t></is></c>")
        .arg(ref)
        .arg(styleIndex)
        .arg(xmlEscape(value));
}

QString numberCell(const QString &ref, double value, int styleIndex = 2) {
    return QStringLiteral("<c r=\"%1\" s=\"%2\"><v>%3</v></c>")
        .arg(ref)
        .arg(styleIndex)
        .arg(QString::number(roundMoney(value), 'f', 2));
}

} // namespace

QByteArray exportExpensesXlsx(
    const QVector<Expense> &expenses,
    const QString &currency,
    const SpendingLimits &limits)
{
    QVector<Expense> sorted = expenses;
    std::sort(sorted.begin(), sorted.end(), [](const Expense &a, const Expense &b) {
        if (a.date != b.date) return a.date > b.date;
        return a.createdAt > b.createdAt;
    });

    double totalSpent = 0.0;
    double foodTotal = 0.0;
    double travelTotal = 0.0;
    double othersTotal = 0.0;

    // Sheet 1: Expenses
    QString sheet1;
    sheet1 += QStringLiteral("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>");
    sheet1 += QStringLiteral("<worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">");
    sheet1 += QStringLiteral("<cols>"
                             "<col min=\"1\" max=\"1\" width=\"14\" customWidth=\"1\"/>"
                             "<col min=\"2\" max=\"2\" width=\"30\" customWidth=\"1\"/>"
                             "<col min=\"3\" max=\"3\" width=\"14\" customWidth=\"1\"/>"
                             "<col min=\"4\" max=\"4\" width=\"16\" customWidth=\"1\"/>"
                             "<col min=\"5\" max=\"5\" width=\"12\" customWidth=\"1\"/>"
                             "</cols>");
    sheet1 += QStringLiteral("<sheetData>");
    sheet1 += QStringLiteral("<row r=\"1\">")
        + inlineStringCell(QStringLiteral("A1"), QStringLiteral("Date"), 1)
        + inlineStringCell(QStringLiteral("B1"), QStringLiteral("Expense Name"), 1)
        + inlineStringCell(QStringLiteral("C1"), QStringLiteral("Category"), 1)
        + inlineStringCell(QStringLiteral("D1"), QStringLiteral("Amount"), 1)
        + inlineStringCell(QStringLiteral("E1"), QStringLiteral("Currency"), 1)
        + QStringLiteral("</row>");

    int rowNum = 2;
    for (const Expense &e : sorted) {
        totalSpent = roundMoney(totalSpent + e.amount);
        if (e.category == QLatin1String("food")) foodTotal = roundMoney(foodTotal + e.amount);
        else if (e.category == QLatin1String("travel")) travelTotal = roundMoney(travelTotal + e.amount);
        else othersTotal = roundMoney(othersTotal + e.amount);

        const QString r = QString::number(rowNum);
        sheet1 += QStringLiteral("<row r=\"%1\">").arg(r)
            + inlineStringCell(QStringLiteral("A") + r, e.date, 0)
            + inlineStringCell(QStringLiteral("B") + r, e.name, 0)
            + inlineStringCell(QStringLiteral("C") + r, categoryLabel(e.category), 0)
            + numberCell(QStringLiteral("D") + r, e.amount, 2)
            + inlineStringCell(QStringLiteral("E") + r, currency, 0)
            + QStringLiteral("</row>");
        ++rowNum;
    }

    sheet1 += QStringLiteral("</sheetData>");
    sheet1 += QStringLiteral("<autoFilter ref=\"A1:E%1\"/>").arg(std::max(1, rowNum - 1));
    sheet1 += QStringLiteral("</worksheet>");

    // Sheet 2: Summary
    QString sheet2;
    sheet2 += QStringLiteral("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>");
    sheet2 += QStringLiteral("<worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">");
    sheet2 += QStringLiteral("<cols>"
                             "<col min=\"1\" max=\"1\" width=\"24\" customWidth=\"1\"/>"
                             "<col min=\"2\" max=\"2\" width=\"18\" customWidth=\"1\"/>"
                             "</cols>");
    sheet2 += QStringLiteral("<sheetData>");
    sheet2 += QStringLiteral("<row r=\"1\">")
        + inlineStringCell(QStringLiteral("A1"), QStringLiteral("Summary Metric"), 1)
        + inlineStringCell(QStringLiteral("B1"), QStringLiteral("Value"), 1)
        + QStringLiteral("</row>");
    sheet2 += QStringLiteral("<row r=\"2\">")
        + inlineStringCell(QStringLiteral("A2"), QStringLiteral("Currency"), 0)
        + inlineStringCell(QStringLiteral("B2"), currency, 0)
        + QStringLiteral("</row>");
    sheet2 += QStringLiteral("<row r=\"3\">")
        + inlineStringCell(QStringLiteral("A3"), QStringLiteral("Total Entries"), 0)
        + QStringLiteral("<c r=\"B3\" s=\"0\"><v>%1</v></c>").arg(sorted.size())
        + QStringLiteral("</row>");
    sheet2 += QStringLiteral("<row r=\"4\">")
        + inlineStringCell(QStringLiteral("A4"), QStringLiteral("Total Spent"), 0)
        + numberCell(QStringLiteral("B4"), totalSpent, 2)
        + QStringLiteral("</row>");
    sheet2 += QStringLiteral("<row r=\"5\">")
        + inlineStringCell(QStringLiteral("A5"), QStringLiteral("Food Total"), 0)
        + numberCell(QStringLiteral("B5"), foodTotal, 2)
        + QStringLiteral("</row>");
    sheet2 += QStringLiteral("<row r=\"6\">")
        + inlineStringCell(QStringLiteral("A6"), QStringLiteral("Travel Total"), 0)
        + numberCell(QStringLiteral("B6"), travelTotal, 2)
        + QStringLiteral("</row>");
    sheet2 += QStringLiteral("<row r=\"7\">")
        + inlineStringCell(QStringLiteral("A7"), QStringLiteral("Others Total"), 0)
        + numberCell(QStringLiteral("B7"), othersTotal, 2)
        + QStringLiteral("</row>");
    sheet2 += QStringLiteral("<row r=\"8\">")
        + inlineStringCell(QStringLiteral("A8"), QStringLiteral("Daily Limit"), 0)
        + numberCell(QStringLiteral("B8"), limits.daily, 2)
        + QStringLiteral("</row>");
    sheet2 += QStringLiteral("<row r=\"9\">")
        + inlineStringCell(QStringLiteral("A9"), QStringLiteral("Weekly Limit"), 0)
        + numberCell(QStringLiteral("B9"), limits.weekly, 2)
        + QStringLiteral("</row>");
    sheet2 += QStringLiteral("<row r=\"10\">")
        + inlineStringCell(QStringLiteral("A10"), QStringLiteral("Monthly Limit"), 0)
        + numberCell(QStringLiteral("B10"), limits.monthly, 2)
        + QStringLiteral("</row>");
    sheet2 += QStringLiteral("</sheetData></worksheet>");

    const QByteArray contentTypes =
        "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
        "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">"
        "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>"
        "<Default Extension=\"xml\" ContentType=\"application/xml\"/>"
        "<Override PartName=\"/xl/workbook.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/>"
        "<Override PartName=\"/xl/styles.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml\"/>"
        "<Override PartName=\"/xl/worksheets/sheet1.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/>"
        "<Override PartName=\"/xl/worksheets/sheet2.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/>"
        "</Types>";

    const QByteArray rootRels =
        "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
        "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
        "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" Target=\"xl/workbook.xml\"/>"
        "</Relationships>";

    const QByteArray workbookXml =
        "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
        "<workbook xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\" "
        "xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\">"
        "<sheets>"
        "<sheet name=\"Expenses\" sheetId=\"1\" r:id=\"rId1\"/>"
        "<sheet name=\"Summary\" sheetId=\"2\" r:id=\"rId2\"/>"
        "</sheets>"
        "</workbook>";

    const QByteArray workbookRels =
        "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
        "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
        "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet1.xml\"/>"
        "<Relationship Id=\"rId2\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet2.xml\"/>"
        "<Relationship Id=\"rId3\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles\" Target=\"styles.xml\"/>"
        "</Relationships>";

    const QByteArray stylesXml =
        "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
        "<styleSheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">"
        "<fonts count=\"2\">"
        "<font><sz val=\"11\"/><name val=\"Calibri\"/></font>"
        "<font><b/><sz val=\"11\"/><color rgb=\"FF0F172A\"/><name val=\"Calibri\"/></font>"
        "</fonts>"
        "<fills count=\"3\">"
        "<fill><patternFill patternType=\"none\"/></fill>"
        "<fill><patternFill patternType=\"gray125\"/></fill>"
        "<fill><patternFill patternType=\"solid\"><fgColor rgb=\"FFEFF6FF\"/><bgColor indexed=\"64\"/></patternFill></fill>"
        "</fills>"
        "<borders count=\"2\">"
        "<border><left/><right/><top/><bottom/><diagonal/></border>"
        "<border><left/><right/><top/><bottom style=\"thin\"><color rgb=\"FFCBD5E1\"/></bottom><diagonal/></border>"
        "</borders>"
        "<cellStyleXfs count=\"1\"><xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\"/></cellStyleXfs>"
        "<cellXfs count=\"3\">"
        "<xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\" xfId=\"0\"/>"
        "<xf numFmtId=\"0\" fontId=\"1\" fillId=\"2\" borderId=\"1\" xfId=\"0\" applyFont=\"1\" applyFill=\"1\" applyBorder=\"1\"/>"
        "<xf numFmtId=\"4\" fontId=\"0\" fillId=\"0\" borderId=\"0\" xfId=\"0\" applyNumberFormat=\"1\"/>"
        "</cellXfs>"
        "</styleSheet>";

    const QVector<ZipEntry> entries = {
        { QByteArrayLiteral("[Content_Types].xml"), contentTypes },
        { QByteArrayLiteral("_rels/.rels"), rootRels },
        { QByteArrayLiteral("xl/workbook.xml"), workbookXml },
        { QByteArrayLiteral("xl/_rels/workbook.xml.rels"), workbookRels },
        { QByteArrayLiteral("xl/styles.xml"), stylesXml },
        { QByteArrayLiteral("xl/worksheets/sheet1.xml"), sheet1.toUtf8() },
        { QByteArrayLiteral("xl/worksheets/sheet2.xml"), sheet2.toUtf8() },
    };

    return buildStoredZip(entries);
}

} // namespace chilavu::BudgetLogic
