#include "BudgetLogic.h"

#include <QtTest/QtTest>

using namespace chilavu;

class TestBudgetLogic : public QObject {
    Q_OBJECT

private slots:
    void testKeypadStateMachine() {
        QString val;
        val = BudgetLogic::applyKeypadKey(val, QStringLiteral("1"));
        val = BudgetLogic::applyKeypadKey(val, QStringLiteral("2"));
        val = BudgetLogic::applyKeypadKey(val, QStringLiteral("."));
        val = BudgetLogic::applyKeypadKey(val, QStringLiteral("5"));
        val = BudgetLogic::applyKeypadKey(val, QStringLiteral("0"));
        // Third decimal ignored
        val = BudgetLogic::applyKeypadKey(val, QStringLiteral("9"));
        QCOMPARE(val, QStringLiteral("12.50"));
        QCOMPARE(BudgetLogic::parseKeypadAmount(val), 12.5);

        // Second dot ignored
        val = BudgetLogic::applyKeypadKey(val, QStringLiteral("."));
        QCOMPARE(val, QStringLiteral("12.50"));

        val = BudgetLogic::applyKeypadKey(val, QStringLiteral("BACKSPACE"));
        QCOMPARE(val, QStringLiteral("12.5"));

        val = BudgetLogic::applyKeypadKey(val, QStringLiteral("CLEAR"));
        QCOMPARE(val, QString());
        QCOMPARE(BudgetLogic::parseKeypadAmount(val), 0.0);
    }

    void testSuggestionsAndInference() {
        QVector<Expense> recent = {
            { QStringLiteral("1"), QStringLiteral("Shawarma Wrap"), QStringLiteral("food"), 18.0, QStringLiteral("2026-12-23"), 1000 }
        };

        const auto emptySug = BudgetLogic::getExpenseSuggestions(QString(), recent, QStringLiteral("food"));
        QVERIFY(emptySug.size() >= 3);
        QCOMPARE(emptySug[0].label, QStringLiteral("Food"));
        QCOMPARE(emptySug[1].label, QStringLiteral("Travel"));
        QCOMPARE(emptySug[2].label, QStringLiteral("Others"));

        const auto foodSug = BudgetLogic::getExpenseSuggestions(QStringLiteral("fo"), recent);
        QVERIFY(!foodSug.isEmpty());
        QCOMPARE(foodSug[0].label, QStringLiteral("Food"));

        QCOMPARE(BudgetLogic::inferCategoryFromName(QStringLiteral("Coffee"), QStringLiteral("others")), QStringLiteral("food"));
        QCOMPARE(BudgetLogic::inferCategoryFromName(QStringLiteral("Metro Card"), QStringLiteral("others")), QStringLiteral("travel"));
        QCOMPARE(BudgetLogic::inferCategoryFromName(QStringLiteral("Pharmacy"), QStringLiteral("food")), QStringLiteral("others"));
    }

    void testWeekAndMonthSummaries() {
        const QStringList weekDates = BudgetLogic::getWeekDates(QStringLiteral("2026-12-23"), 0);
        QCOMPARE(weekDates.size(), 7);
        QCOMPARE(weekDates.first(), QStringLiteral("2026-12-21"));
        QCOMPARE(weekDates.last(), QStringLiteral("2026-12-27"));

        QVector<Expense> items = {
            { QStringLiteral("a"), QStringLiteral("Lunch"), QStringLiteral("food"), 80.0, QStringLiteral("2026-12-22"), 10 },
            { QStringLiteral("b"), QStringLiteral("Taxi"), QStringLiteral("travel"), 92.0, QStringLiteral("2026-12-22"), 20 },
            { QStringLiteral("c"), QStringLiteral("Coffee"), QStringLiteral("food"), 22.0, QStringLiteral("2026-12-23"), 30 },
        };

        const auto weekSummaries = BudgetLogic::buildWeekDaySummaries(items, weekDates, 150.0);
        QCOMPARE(weekSummaries.size(), 7);
        QCOMPARE(weekSummaries[1].date, QStringLiteral("2026-12-22"));
        QCOMPARE(weekSummaries[1].total, 172.0);
        QVERIFY(weekSummaries[1].overLimit);
        QCOMPARE(weekSummaries[2].total, 22.0);
        QVERIFY(!weekSummaries[2].overLimit);

        const auto monthDays = BudgetLogic::buildMonthDaySummaries(items, 2026, 12, 150.0);
        QCOMPARE(monthDays.size(), 31);
        const auto monthWeeks = BudgetLogic::buildMonthWeekSummaries(monthDays, 900.0);
        QVERIFY(monthWeeks.size() >= 5);

        const auto stats = BudgetLogic::computeMonthStats(monthDays, monthWeeks, QStringLiteral("2026-12-23"));
        QCOMPARE(stats.totalSpent, 194.0);
        QCOMPARE(stats.daysOverLimit, 1);
        QVERIFY(stats.hasHighestDay);
        QCOMPARE(stats.highestDay.date, QStringLiteral("2026-12-22"));
    }

    void testCategorySharesSumTo100() {
        const auto shares = BudgetLogic::computeCategoryShares(1.0, 1.0, 1.0);
        QCOMPARE(shares.food + shares.travel + shares.others, 100);
        const auto shares2 = BudgetLogic::computeCategoryShares(819.5, 330.0, 504.5);
        QCOMPARE(shares2.food + shares2.travel + shares2.others, 100);
    }

    void testCalendarGridAndAnalysisSeries() {
        const auto grid = BudgetLogic::buildCalendarGrid(2026, 12);
        QCOMPARE(grid.size(), 42);
        QCOMPARE(BudgetLogic::parseDateKey(grid.first().date).dayOfWeek(), 1); // Monday

        QVector<Expense> items = {
            { QStringLiteral("1"), QStringLiteral("Lunch"), QStringLiteral("food"), 45.0, QStringLiteral("2026-12-21"), 1 },
            { QStringLiteral("2"), QStringLiteral("Metro"), QStringLiteral("travel"), 25.0, QStringLiteral("2026-12-21"), 2 },
            { QStringLiteral("3"), QStringLiteral("Shop"), QStringLiteral("others"), 30.0, QStringLiteral("2026-12-21"), 3 },
        };
        const auto weekDates = BudgetLogic::getWeekDates(QStringLiteral("2026-12-23"), 0);
        const auto series = BudgetLogic::buildAnalysisSeries(items, weekDates);
        QCOMPARE(series.points.size(), 7);
        QCOMPARE(series.points[0].total, 100.0);
        QVERIFY(series.points[0].total >= series.points[0].food);
        QVERIFY(series.points[0].total >= series.points[0].travel);
        QVERIFY(series.points[0].total >= series.points[0].others);
        QCOMPARE(series.totalSum, 100.0);
    }

    void testCurrencyFormatAndCsv() {
        QCOMPARE(BudgetLogic::formatCurrency(1250.5, QStringLiteral("AED")), QStringLiteral("AED 1,250.50"));
        QCOMPARE(BudgetLogic::formatCurrency(150.0, QStringLiteral("AED"), true), QStringLiteral("AED 150"));

        QVector<Expense> items = {
            { QStringLiteral("1"), QStringLiteral("Cafe \"Roast\""), QStringLiteral("food"), 25.0, QStringLiteral("2026-12-23"), 1 }
        };
        const QString csv = BudgetLogic::exportExpensesCsv(items, QStringLiteral("AED"));
        QVERIFY(csv.contains(QStringLiteral("\"Cafe \"\"Roast\"\"\"")));

        const QByteArray xlsx = BudgetLogic::exportExpensesXlsx(items, QStringLiteral("AED"), { 150.0, 900.0, 3500.0 });
        QVERIFY(xlsx.size() > 256);
        // Valid PKZIP local header and EOCD signatures
        QVERIFY(xlsx.startsWith(QByteArrayLiteral("PK\x03\x04")));
        QVERIFY(xlsx.contains(QByteArrayLiteral("PK\x05\x06")));
        QVERIFY(xlsx.contains(QByteArrayLiteral("[Content_Types].xml")));
        QVERIFY(xlsx.contains(QByteArrayLiteral("xl/workbook.xml")));
        QVERIFY(xlsx.contains(QByteArrayLiteral("xl/worksheets/sheet1.xml")));
        QVERIFY(xlsx.contains(QByteArrayLiteral("xl/worksheets/sheet2.xml")));
        QVERIFY(xlsx.contains(QByteArrayLiteral("Cafe &quot;Roast&quot;")));
        QVERIFY(xlsx.contains(QByteArrayLiteral("Daily Limit")));
    }

    void testDemoDataHelpers() {
        const QVector<Expense> mixed = {
            { QStringLiteral("seed-1"), QStringLiteral("Coffee"), QStringLiteral("food"), 22.0, QStringLiteral("2026-12-26"), 10 },
            { QStringLiteral("exp-1"), QStringLiteral("Lunch"), QStringLiteral("food"), 55.0, QStringLiteral("2026-12-26"), 20 },
            { QStringLiteral("seed-2"), QStringLiteral("Taxi"), QStringLiteral("travel"), 40.0, QStringLiteral("2026-12-25"), 30 },
        };
        QVERIFY(BudgetLogic::hasDemoExpenses(mixed));
        const QVector<Expense> cleaned = BudgetLogic::removeDemoExpenses(mixed);
        QCOMPARE(cleaned.size(), 1);
        QCOMPARE(cleaned.first().id, QStringLiteral("exp-1"));
        QVERIFY(!BudgetLogic::hasDemoExpenses(cleaned));
    }
};

QTEST_GUILESS_MAIN(TestBudgetLogic)
#include "tst_budget_logic.moc"
