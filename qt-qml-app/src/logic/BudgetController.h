#pragma once

#include "BudgetLogic.h"
#include "StorageService.h"

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

class QJSEngine;
class QQmlEngine;

namespace chilavu {

class BudgetController : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    // Core persisted preferences & state
    Q_PROPERTY(bool setupCompleted READ setupCompleted NOTIFY stateChanged)
    Q_PROPERTY(QString currency READ currency WRITE setCurrency NOTIFY stateChanged)
    Q_PROPERTY(double dailyLimit READ dailyLimit NOTIFY stateChanged)
    Q_PROPERTY(double weeklyLimit READ weeklyLimit NOTIFY stateChanged)
    Q_PROPERTY(double monthlyLimit READ monthlyLimit NOTIFY stateChanged)
    Q_PROPERTY(int totalExpenseCount READ totalExpenseCount NOTIFY stateChanged)
    Q_PROPERTY(bool hasDemoData READ hasDemoData NOTIFY stateChanged)

    // Active navigation & filters
    Q_PROPERTY(QString categoryFilter READ categoryFilter WRITE setCategoryFilter NOTIFY stateChanged)
    Q_PROPERTY(QString todayDateKey READ todayDateKey CONSTANT)
    Q_PROPERTY(QString todayDisplayDate READ todayDisplayDate CONSTANT)
    Q_PROPERTY(QString currentMonthHeading READ currentMonthHeading CONSTANT)
    Q_PROPERTY(int weekOffset READ weekOffset WRITE setWeekOffset NOTIFY stateChanged)
    Q_PROPERTY(int monthYear READ monthYear NOTIFY stateChanged)
    Q_PROPERTY(int monthNumber READ monthNumber NOTIFY stateChanged)
    Q_PROPERTY(QString monthHeading READ monthHeading NOTIFY stateChanged)
    Q_PROPERTY(bool monthShowWeeksOnly READ monthShowWeeksOnly WRITE setMonthShowWeeksOnly NOTIFY stateChanged)

    // Analysis view state
    Q_PROPERTY(QString analysisPeriod READ analysisPeriod WRITE setAnalysisPeriod NOTIFY stateChanged)
    Q_PROPERTY(int analysisWeekOffset READ analysisWeekOffset NOTIFY stateChanged)
    Q_PROPERTY(QString analysisPeriodLabel READ analysisPeriodLabel NOTIFY stateChanged)
    Q_PROPERTY(bool isCurrentAnalysisPeriod READ isCurrentAnalysisPeriod NOTIFY stateChanged)

    // Overview computed metrics
    Q_PROPERTY(double currentMonthTotal READ currentMonthTotal NOTIFY stateChanged)
    Q_PROPERTY(double monthlyRemaining READ monthlyRemaining NOTIFY stateChanged)
    Q_PROPERTY(int monthlyPercentUsed READ monthlyPercentUsed NOTIFY stateChanged)
    Q_PROPERTY(double currentWeekTotal READ currentWeekTotal NOTIFY stateChanged)
    Q_PROPERTY(double currentMonthDailyAverage READ currentMonthDailyAverage NOTIFY stateChanged)
    Q_PROPERTY(int currentMonthCount READ currentMonthCount NOTIFY stateChanged)
    Q_PROPERTY(double foodTotal READ foodTotal NOTIFY stateChanged)
    Q_PROPERTY(double travelTotal READ travelTotal NOTIFY stateChanged)
    Q_PROPERTY(double othersTotal READ othersTotal NOTIFY stateChanged)
    Q_PROPERTY(int foodShare READ foodShare NOTIFY stateChanged)
    Q_PROPERTY(int travelShare READ travelShare NOTIFY stateChanged)
    Q_PROPERTY(int othersShare READ othersShare NOTIFY stateChanged)
    Q_PROPERTY(QVariantList weeklyDaysModel READ weeklyDaysModel NOTIFY stateChanged)
    Q_PROPERTY(QString weeklyRangeLabel READ weeklyRangeLabel NOTIFY stateChanged)
    Q_PROPERTY(double weeklyChartTotal READ weeklyChartTotal NOTIFY stateChanged)
    Q_PROPERTY(double todayTotal READ todayTotal NOTIFY stateChanged)
    Q_PROPERTY(QVariantList todayExpensesModel READ todayExpensesModel NOTIFY stateChanged)

    // Month View computed metrics
    Q_PROPERTY(QVariantList monthDaysModel READ monthDaysModel NOTIFY stateChanged)
    Q_PROPERTY(QVariantList monthWeeksModel READ monthWeeksModel NOTIFY stateChanged)
    Q_PROPERTY(double monthTotalSpent READ monthTotalSpent NOTIFY stateChanged)
    Q_PROPERTY(double monthAveragePerActiveDay READ monthAveragePerActiveDay NOTIFY stateChanged)
    Q_PROPERTY(int monthDaysOverLimit READ monthDaysOverLimit NOTIFY stateChanged)
    Q_PROPERTY(int monthWeeksOverLimit READ monthWeeksOverLimit NOTIFY stateChanged)
    Q_PROPERTY(QString monthHighestDayLabel READ monthHighestDayLabel NOTIFY stateChanged)
    Q_PROPERTY(double monthHighestDayTotal READ monthHighestDayTotal NOTIFY stateChanged)
    Q_PROPERTY(QString monthHighestWeekLabel READ monthHighestWeekLabel NOTIFY stateChanged)
    Q_PROPERTY(double monthHighestWeekTotal READ monthHighestWeekTotal NOTIFY stateChanged)
    Q_PROPERTY(int monthExpenseCount READ monthExpenseCount NOTIFY stateChanged)

    // Analysis computed metrics
    Q_PROPERTY(QVariantList analysisPointsModel READ analysisPointsModel NOTIFY stateChanged)
    Q_PROPERTY(double analysisTotal READ analysisTotal NOTIFY stateChanged)
    Q_PROPERTY(double analysisFoodTotal READ analysisFoodTotal NOTIFY stateChanged)
    Q_PROPERTY(double analysisTravelTotal READ analysisTravelTotal NOTIFY stateChanged)
    Q_PROPERTY(double analysisOthersTotal READ analysisOthersTotal NOTIFY stateChanged)
    Q_PROPERTY(double analysisDailyAvg READ analysisDailyAvg NOTIFY stateChanged)
    Q_PROPERTY(double analysisFoodAvg READ analysisFoodAvg NOTIFY stateChanged)
    Q_PROPERTY(double analysisTravelAvg READ analysisTravelAvg NOTIFY stateChanged)
    Q_PROPERTY(double analysisOthersAvg READ analysisOthersAvg NOTIFY stateChanged)
    Q_PROPERTY(QString analysisPeakLabel READ analysisPeakLabel NOTIFY stateChanged)
    Q_PROPERTY(double analysisPeakAmount READ analysisPeakAmount NOTIFY stateChanged)
    Q_PROPERTY(int analysisFoodShare READ analysisFoodShare NOTIFY stateChanged)
    Q_PROPERTY(int analysisTravelShare READ analysisTravelShare NOTIFY stateChanged)
    Q_PROPERTY(int analysisOthersShare READ analysisOthersShare NOTIFY stateChanged)
    Q_PROPERTY(double analysisMaxValue READ analysisMaxValue NOTIFY stateChanged)

public:
    explicit BudgetController(QObject *parent);

    static void setInstance(BudgetController *instance);
    static BudgetController *create(QQmlEngine *qmlEngine, QJSEngine *jsEngine);

    bool setupCompleted() const { return m_state.setupCompleted; }
    QString currency() const { return m_state.currency; }
    double dailyLimit() const { return m_state.limits.daily; }
    double weeklyLimit() const { return m_state.limits.weekly; }
    double monthlyLimit() const { return m_state.limits.monthly; }
    int totalExpenseCount() const { return static_cast<int>(m_state.expenses.size()); }
    bool hasDemoData() const { return BudgetLogic::hasDemoExpenses(m_state.expenses); }

    QString categoryFilter() const { return m_categoryFilter; }
    QString todayDateKey() const { return m_todayDateKey; }
    QString todayDisplayDate() const { return BudgetLogic::formatDisplayDate(m_todayDateKey); }
    QString currentMonthHeading() const { return BudgetLogic::formatMonthHeading(m_todayYear, m_todayMonth); }
    int weekOffset() const { return m_weekOffset; }
    int monthYear() const { return m_monthYear; }
    int monthNumber() const { return m_monthNumber; }
    QString monthHeading() const { return BudgetLogic::formatMonthHeading(m_monthYear, m_monthNumber); }
    bool monthShowWeeksOnly() const { return m_monthShowWeeksOnly; }

    QString analysisPeriod() const { return m_analysisPeriod; }
    int analysisWeekOffset() const { return m_analysisWeekOffset; }
    QString analysisPeriodLabel() const { return m_analysisPeriodLabel; }
    bool isCurrentAnalysisPeriod() const;

    double currentMonthTotal() const { return m_currentMonthStats.totalSpent; }
    double monthlyRemaining() const { return BudgetLogic::roundMoney(m_state.limits.monthly - m_currentMonthStats.totalSpent); }
    int monthlyPercentUsed() const;
    double currentWeekTotal() const { return m_currentWeekTotal; }
    double currentMonthDailyAverage() const { return m_currentMonthStats.averagePerElapsedDay; }
    int currentMonthCount() const { return m_currentMonthStats.expenseCount; }
    double foodTotal() const { return m_unfilteredCurrentMonthStats.foodTotal; }
    double travelTotal() const { return m_unfilteredCurrentMonthStats.travelTotal; }
    double othersTotal() const { return m_unfilteredCurrentMonthStats.othersTotal; }
    int foodShare() const { return m_overviewShares.food; }
    int travelShare() const { return m_overviewShares.travel; }
    int othersShare() const { return m_overviewShares.others; }
    QVariantList weeklyDaysModel() const { return m_weeklyDaysModel; }
    QString weeklyRangeLabel() const { return m_weeklyRangeLabel; }
    double weeklyChartTotal() const { return m_weeklyChartTotal; }
    double todayTotal() const { return m_todayTotal; }
    QVariantList todayExpensesModel() const { return m_todayExpensesModel; }

    QVariantList monthDaysModel() const { return m_monthDaysModel; }
    QVariantList monthWeeksModel() const { return m_monthWeeksModel; }
    double monthTotalSpent() const { return m_selectedMonthStats.totalSpent; }
    double monthAveragePerActiveDay() const { return m_selectedMonthStats.averagePerActiveDay; }
    int monthDaysOverLimit() const { return m_selectedMonthStats.daysOverLimit; }
    int monthWeeksOverLimit() const { return m_selectedMonthStats.weeksOverLimit; }
    QString monthHighestDayLabel() const;
    double monthHighestDayTotal() const { return m_selectedMonthStats.hasHighestDay ? m_selectedMonthStats.highestDay.total : 0.0; }
    QString monthHighestWeekLabel() const;
    double monthHighestWeekTotal() const { return m_selectedMonthStats.hasHighestWeek ? m_selectedMonthStats.highestWeek.total : 0.0; }
    int monthExpenseCount() const { return m_selectedMonthStats.expenseCount; }

    QVariantList analysisPointsModel() const { return m_analysisPointsModel; }
    double analysisTotal() const { return m_analysisSummary.totalSum; }
    double analysisFoodTotal() const { return m_analysisSummary.foodSum; }
    double analysisTravelTotal() const { return m_analysisSummary.travelSum; }
    double analysisOthersTotal() const { return m_analysisSummary.othersSum; }
    double analysisDailyAvg() const { return m_analysisSummary.totalAvg; }
    double analysisFoodAvg() const { return m_analysisSummary.foodAvg; }
    double analysisTravelAvg() const { return m_analysisSummary.travelAvg; }
    double analysisOthersAvg() const { return m_analysisSummary.othersAvg; }
    QString analysisPeakLabel() const { return m_analysisSummary.hasPeakDay ? m_analysisSummary.peakDay.fullLabel : QStringLiteral("No spending yet"); }
    double analysisPeakAmount() const { return m_analysisSummary.hasPeakDay ? m_analysisSummary.peakDay.total : 0.0; }
    int analysisFoodShare() const { return m_analysisShares.food; }
    int analysisTravelShare() const { return m_analysisShares.travel; }
    int analysisOthersShare() const { return m_analysisShares.others; }
    double analysisMaxValue() const { return m_analysisSummary.maxValue; }

    void setCurrency(const QString &currency);
    void setCategoryFilter(const QString &filter);
    void setWeekOffset(int offset);
    void setMonthShowWeeksOnly(bool weeksOnly);
    void setAnalysisPeriod(const QString &period);

    Q_INVOKABLE bool completeInitialSetup(double daily, double weekly, double monthly);
    Q_INVOKABLE bool updateLimits(double daily, double weekly, double monthly);
    Q_INVOKABLE bool addExpense(const QString &name, const QString &category, double amount, const QString &dateKey);
    Q_INVOKABLE void deleteExpense(const QString &id);
    Q_INVOKABLE void clearDemoData();
    Q_INVOKABLE void resetAllExpenses();
    Q_INVOKABLE void restoreSampleData();
    Q_INVOKABLE QString exportCsv();
    Q_INVOKABLE QString exportXlsx();

    Q_INVOKABLE void stepWeek(int delta);
    Q_INVOKABLE void resetWeek();
    Q_INVOKABLE void stepMonth(int delta);
    Q_INVOKABLE void resetMonth();
    Q_INVOKABLE void stepAnalysisPeriod(int delta);
    Q_INVOKABLE void resetAnalysisPeriod();

    Q_INVOKABLE QString formatMoney(double amount, bool compact = false) const;
    Q_INVOKABLE QString formatDateLabel(const QString &dateKey) const;
    Q_INVOKABLE QString formatShortDateLabel(const QString &dateKey) const;
    Q_INVOKABLE QString formatMonthTitle(int year, int month) const;
    Q_INVOKABLE QString applyKeypadKey(const QString &current, const QString &key) const;
    Q_INVOKABLE double parseKeypadAmount(const QString &raw) const;
    Q_INVOKABLE QVariantList suggestionsFor(const QString &query, const QString &selectedCategory) const;
    Q_INVOKABLE QString inferCategory(const QString &name, const QString &fallback) const;
    Q_INVOKABLE QVariantList calendarGrid(int year, int month) const;
    Q_INVOKABLE int yearOfDate(const QString &dateKey) const;
    Q_INVOKABLE int monthOfDate(const QString &dateKey) const;

signals:
    void stateChanged();

private:
    void persistAndRecompute();
    void recompute();
    QVariantList expensesToVariantList(const QVector<Expense> &items) const;

    StorageService m_storage;
    PersistedAppState m_state;

    QString m_todayDateKey;
    int m_todayYear = 2026;
    int m_todayMonth = 12;

    QString m_categoryFilter = QStringLiteral("all");
    int m_weekOffset = 0;
    int m_monthYear = 2026;
    int m_monthNumber = 12;
    bool m_monthShowWeeksOnly = false;

    QString m_analysisPeriod = QStringLiteral("month");
    int m_analysisWeekOffset = 0;
    int m_analysisMonthYear = 2026;
    int m_analysisMonthNumber = 12;
    QString m_analysisPeriodLabel;

    MonthStats m_currentMonthStats;
    MonthStats m_unfilteredCurrentMonthStats;
    CategoryShares m_overviewShares;
    double m_currentWeekTotal = 0.0;
    double m_weeklyChartTotal = 0.0;
    QString m_weeklyRangeLabel;
    QVariantList m_weeklyDaysModel;
    double m_todayTotal = 0.0;
    QVariantList m_todayExpensesModel;

    MonthStats m_selectedMonthStats;
    QVariantList m_monthDaysModel;
    QVariantList m_monthWeeksModel;

    AnalysisSeriesSummary m_analysisSummary;
    CategoryShares m_analysisShares;
    QVariantList m_analysisPointsModel;

    static BudgetController *s_instance;
};

} // namespace chilavu
