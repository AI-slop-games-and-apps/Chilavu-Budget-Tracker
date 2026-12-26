#pragma once

#include <QByteArray>
#include <QDate>
#include <QString>
#include <QStringList>
#include <QVector>

namespace chilavu {

struct Expense {
    QString id;
    QString name;
    QString category; // "food" | "travel" | "others"
    double amount = 0.0;
    QString date;     // YYYY-MM-DD
    qint64 createdAt = 0;
};

struct SpendingLimits {
    double daily = 150.0;
    double weekly = 900.0;
    double monthly = 3500.0;
};

struct ExpenseSuggestion {
    QString label;
    QString category;
    QString source; // "category" | "preset" | "recent"
};

struct DaySummary {
    QString date;
    int dayOfMonth = 1;
    QString weekdayShort;
    QString weekdayLong;
    double total = 0.0;
    int count = 0;
    QVector<Expense> expenses;
    bool overLimit = false;
    int percentOfLimit = 0;
};

struct WeekSummary {
    int weekIndex = 1;
    QString label;
    QString rangeLabel;
    QString startDate;
    QString endDate;
    double total = 0.0;
    int count = 0;
    QVector<DaySummary> days;
    bool overLimit = false;
    int percentOfLimit = 0;
};

struct MonthStats {
    double totalSpent = 0.0;
    double averagePerActiveDay = 0.0;
    double averagePerElapsedDay = 0.0;
    int daysOverLimit = 0;
    int weeksOverLimit = 0;
    bool hasHighestDay = false;
    DaySummary highestDay;
    bool hasHighestWeek = false;
    WeekSummary highestWeek;
    double foodTotal = 0.0;
    double travelTotal = 0.0;
    double othersTotal = 0.0;
    int expenseCount = 0;
};

struct CategoryShares {
    int food = 0;
    int travel = 0;
    int others = 0;
};

struct CalendarCell {
    QString date;
    int day = 1;
    bool inCurrentMonth = false;
};

struct AnalysisPoint {
    QString date;
    int dayOfMonth = 1;
    QString shortLabel;
    QString fullLabel;
    double total = 0.0;
    double food = 0.0;
    double travel = 0.0;
    double others = 0.0;
};

struct AnalysisSeriesSummary {
    QVector<AnalysisPoint> points;
    double totalSum = 0.0;
    double foodSum = 0.0;
    double travelSum = 0.0;
    double othersSum = 0.0;
    double totalAvg = 0.0;
    double foodAvg = 0.0;
    double travelAvg = 0.0;
    double othersAvg = 0.0;
    bool hasPeakDay = false;
    AnalysisPoint peakDay;
    double maxValue = 0.0;
};

namespace BudgetLogic {

double roundMoney(double value);
QString toDateKey(const QDate &date);
QDate parseDateKey(const QString &dateKey);
QString addDays(const QString &dateKey, int delta);

QString formatDisplayDate(const QString &dateKey);
QString formatShortDate(const QString &dateKey);
QString formatMonthHeading(int year, int month);
QString formatCurrency(double amount, const QString &currency, bool compact = false);
QString categoryLabel(const QString &category);

QVector<Expense> filterExpensesByCategory(const QVector<Expense> &expenses, const QString &category);
bool isDemoExpense(const Expense &expense);
bool hasDemoExpenses(const QVector<Expense> &expenses);
QVector<Expense> removeDemoExpenses(const QVector<Expense> &expenses);
QStringList getWeekDates(const QString &anchorDateKey, int weekOffset = 0);
QStringList getMonthDateKeys(int year, int month);

QVector<DaySummary> buildWeekDaySummaries(
    const QVector<Expense> &expenses,
    const QStringList &weekDates,
    double dailyLimit);

QVector<DaySummary> buildMonthDaySummaries(
    const QVector<Expense> &expenses,
    int year,
    int month,
    double dailyLimit);

QVector<WeekSummary> buildMonthWeekSummaries(
    const QVector<DaySummary> &daySummaries,
    double weeklyLimit);

MonthStats computeMonthStats(
    const QVector<DaySummary> &daySummaries,
    const QVector<WeekSummary> &weekSummaries,
    const QString &todayDateKey);

CategoryShares computeCategoryShares(double food, double travel, double others);

QString applyKeypadKey(const QString &current, const QString &key);
double parseKeypadAmount(const QString &raw);

QVector<ExpenseSuggestion> getExpenseSuggestions(
    const QString &query,
    const QVector<Expense> &recentExpenses,
    const QString &selectedCategory = QString());

QString inferCategoryFromName(const QString &name, const QString &fallback);

QVector<CalendarCell> buildCalendarGrid(int year, int month);

AnalysisSeriesSummary buildAnalysisSeries(
    const QVector<Expense> &expenses,
    const QStringList &dates);

QString exportExpensesCsv(const QVector<Expense> &expenses, const QString &currency);
QByteArray exportExpensesXlsx(
    const QVector<Expense> &expenses,
    const QString &currency,
    const SpendingLimits &limits);

} // namespace BudgetLogic

} // namespace chilavu
