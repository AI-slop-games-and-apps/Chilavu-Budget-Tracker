import test from 'node:test';
import assert from 'node:assert/strict';
import {
  applyKeypadKey,
  buildAnalysisSeries,
  buildCalendarGrid,
  buildMonthDaySummaries,
  buildMonthWeekSummaries,
  buildWeekDaySummaries,
  computeCategoryShares,
  computeMonthStats,
  filterExpensesByCategory,
  formatCurrency,
  getExpenseSuggestions,
  getMonthDateKeys,
  getWeekDates,
  hasDemoExpenses,
  inferCategoryFromName,
  parseKeypadAmount,
  removeDemoExpenses,
  type Expense,
} from './expenses';

const SAMPLE_EXPENSES: Expense[] = [
  { id: '1', name: 'Coffee', category: 'food', amount: 24.5, date: '2026-12-22', createdAt: 100 },
  { id: '2', name: 'Metro Card', category: 'travel', amount: 45, date: '2026-12-22', createdAt: 200 },
  { id: '3', name: 'Lunch', category: 'food', amount: 95, date: '2026-12-21', createdAt: 300 },
  { id: '4', name: 'Groceries', category: 'food', amount: 185, date: '2026-12-18', createdAt: 400 },
  { id: '5', name: 'Pharmacy', category: 'others', amount: 68, date: '2026-12-10', createdAt: 500 },
  { id: '6', name: 'Taxi Ride', category: 'travel', amount: 120, date: '2026-12-03', createdAt: 600 },
];

test('applyKeypadKey handles digits, decimals, backspace, clear, and precision bounds', () => {
  let raw = '';
  raw = applyKeypadKey(raw, '2');
  raw = applyKeypadKey(raw, '8');
  raw = applyKeypadKey(raw, '.');
  raw = applyKeypadKey(raw, '5');
  raw = applyKeypadKey(raw, '9');
  raw = applyKeypadKey(raw, '7'); // ignored: max 2 decimal places
  assert.equal(raw, '28.59');
  assert.equal(parseKeypadAmount(raw), 28.59);

  raw = applyKeypadKey(raw, '.'); // ignored: duplicate dot
  assert.equal(raw, '28.59');

  raw = applyKeypadKey(raw, 'BACKSPACE');
  assert.equal(raw, '28.5');
  raw = applyKeypadKey(raw, 'CLEAR');
  assert.equal(raw, '');
  assert.equal(parseKeypadAmount(raw), 0);

  assert.equal(applyKeypadKey('', '.'), '0.');
  assert.equal(applyKeypadKey('0', '5'), '5');
});

test('getExpenseSuggestions surfaces Food, Travel, Others and matching entries when typing', () => {
  const emptySuggestions = getExpenseSuggestions('', SAMPLE_EXPENSES, 'food');
  const labels = emptySuggestions.map((s) => s.label);
  assert.ok(labels.includes('Food'));
  assert.ok(labels.includes('Travel'));
  assert.ok(labels.includes('Others'));

  const travelSuggestions = getExpenseSuggestions('tr', SAMPLE_EXPENSES);
  assert.equal(travelSuggestions[0].label, 'Travel');
  assert.equal(travelSuggestions[0].category, 'travel');

  const coffeeSuggestions = getExpenseSuggestions('cof', SAMPLE_EXPENSES);
  assert.equal(coffeeSuggestions[0].label, 'Coffee');
  assert.equal(coffeeSuggestions[0].category, 'food');
});

test('inferCategoryFromName maps common food, travel, and others terms', () => {
  assert.equal(inferCategoryFromName('Morning Coffee', 'others'), 'food');
  assert.equal(inferCategoryFromName('Dubai Metro', 'food'), 'travel');
  assert.equal(inferCategoryFromName('Pharmacy Visit', 'food'), 'others');
});

test('filterExpensesByCategory filters accurately', () => {
  assert.equal(filterExpensesByCategory(SAMPLE_EXPENSES, 'all').length, 6);
  assert.equal(filterExpensesByCategory(SAMPLE_EXPENSES, 'food').length, 3);
  assert.equal(filterExpensesByCategory(SAMPLE_EXPENSES, 'travel').length, 2);
  assert.equal(filterExpensesByCategory(SAMPLE_EXPENSES, 'others').length, 1);
});

test('getWeekDates returns 7 Monday-to-Sunday dates containing the anchor', () => {
  const week = getWeekDates('2026-12-22', 0); // Tuesday Dec 22, 2026
  assert.equal(week.length, 7);
  assert.equal(week[0], '2026-12-21'); // Monday
  assert.equal(week[1], '2026-12-22'); // Tuesday
  assert.equal(week[6], '2026-12-27'); // Sunday

  const prevWeek = getWeekDates('2026-12-22', -1);
  assert.equal(prevWeek[0], '2026-12-14');
});

test('buildWeekDaySummaries calculates per-day totals and over-limit status', () => {
  const weekDates = getWeekDates('2026-12-22', 0);
  const summary = buildWeekDaySummaries(SAMPLE_EXPENSES, weekDates, 60);
  const monday = summary.find((d) => d.date === '2026-12-21')!;
  const tuesday = summary.find((d) => d.date === '2026-12-22')!;

  assert.equal(monday.total, 95);
  assert.equal(monday.overLimit, true);
  assert.equal(tuesday.total, 69.5);
  assert.equal(tuesday.overLimit, true);
});

test('buildMonthDaySummaries, buildMonthWeekSummaries, and computeMonthStats aggregate December 2026 cleanly', () => {
  const days = buildMonthDaySummaries(SAMPLE_EXPENSES, 2026, 11, 150);
  assert.equal(days.length, 31);

  const dec18 = days.find((d) => d.date === '2026-12-18')!;
  assert.equal(dec18.total, 185);
  assert.equal(dec18.overLimit, true);

  const weeks = buildMonthWeekSummaries(days, 150);
  assert.equal(weeks.length, 5);
  const sumOfWeeks = weeks.reduce((s, w) => s + w.total, 0);
  assert.equal(sumOfWeeks, 537.5);

  const stats = computeMonthStats(days, weeks, '2026-12-22');
  assert.equal(stats.totalSpent, 537.5);
  assert.equal(stats.daysOverLimit, 1);
  assert.equal(stats.highestDay?.date, '2026-12-18');
  assert.equal(stats.categoryTotals.food, 304.5);
  assert.equal(stats.categoryTotals.travel, 165);
  assert.equal(stats.categoryTotals.others, 68);
});

test('buildCalendarGrid produces 42 cells starting on Monday', () => {
  const grid = buildCalendarGrid(2026, 11); // December 2026
  assert.equal(grid.length, 42);
  assert.equal(grid.filter((c) => c.inCurrentMonth).length, 31);
  assert.equal(grid[0].date, '2026-11-30'); // Monday before Dec 1 (Tue)
});

test('formatCurrency formats AED cleanly', () => {
  assert.equal(formatCurrency(125.5, 'AED'), 'AED 125.50');
  assert.equal(formatCurrency(1250, 'AED', true), 'AED 1.3k');
  assert.equal(formatCurrency(42, 'USD'), '$42.00');
});

test('computeCategoryShares sums to 100% using largest-remainder rounding', () => {
  const shares = computeCategoryShares({ food: 819.5, travel: 330, others: 504.5 });
  assert.equal(shares.food + shares.travel + shares.others, 100);
  assert.deepEqual(computeCategoryShares({ food: 0, travel: 0, others: 0 }), {
    food: 0,
    travel: 0,
    others: 0,
  });
});

test('buildAnalysisSeries computes total >= every category for both week and month ranges', () => {
  const weekDates = getWeekDates('2026-12-22', 0);
  const weekSeries = buildAnalysisSeries(SAMPLE_EXPENSES, weekDates);
  assert.equal(weekSeries.points.length, 7);

  const tue = weekSeries.points.find((p) => p.date === '2026-12-22')!;
  assert.equal(tue.food, 24.5);
  assert.equal(tue.travel, 45);
  assert.equal(tue.others, 0);
  assert.equal(tue.total, 69.5);
  assert.equal(weekSeries.peakDay?.date, '2026-12-21');

  const monthDates = getMonthDateKeys(2026, 11);
  assert.equal(monthDates.length, 31);
  const monthSeries = buildAnalysisSeries(SAMPLE_EXPENSES, monthDates);
  assert.equal(monthSeries.points.length, 31);
  assert.equal(monthSeries.totals.total, 537.5);
  assert.equal(monthSeries.totals.food, 304.5);
  assert.equal(monthSeries.totals.travel, 165);
  assert.equal(monthSeries.totals.others, 68);
  for (const pt of monthSeries.points) {
    assert.ok(pt.total >= pt.food && pt.total >= pt.travel && pt.total >= pt.others);
  }
});

test('hasDemoExpenses and removeDemoExpenses clear only seeded demo entries', () => {
  const mixed: Expense[] = [
    { id: 'seed-1', name: 'Coffee', category: 'food', amount: 22, date: '2026-12-26', createdAt: 10 },
    { id: 'exp-123', name: 'Dinner', category: 'food', amount: 65, date: '2026-12-26', createdAt: 20 },
    { id: 'seed-2', name: 'Taxi', category: 'travel', amount: 40, date: '2026-12-25', createdAt: 30 },
  ];
  assert.equal(hasDemoExpenses(mixed), true);
  const cleaned = removeDemoExpenses(mixed);
  assert.equal(cleaned.length, 1);
  assert.equal(cleaned[0].id, 'exp-123');
  assert.equal(hasDemoExpenses(cleaned), false);
});
