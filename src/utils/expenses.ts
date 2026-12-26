export type ExpenseCategory = 'food' | 'travel' | 'others';
export type CategoryFilter = 'all' | ExpenseCategory;
export type CurrencyCode = 'AED' | 'USD' | 'EUR' | 'GBP' | 'INR';

export interface Expense {
  id: string;
  name: string;
  category: ExpenseCategory;
  amount: number;
  date: string; // YYYY-MM-DD (local date)
  createdAt: number;
}

export interface SpendingLimits {
  daily: number;
  weekly: number;
  monthly: number;
}

export interface ExpenseSuggestion {
  label: string;
  category: ExpenseCategory;
  source: 'category' | 'preset' | 'recent';
}

export interface DaySummary {
  date: string; // YYYY-MM-DD
  dayOfMonth: number;
  weekdayShort: string;
  weekdayLong: string;
  total: number;
  count: number;
  expenses: Expense[];
  overLimit: boolean;
  percentOfLimit: number;
}

export interface WeekSummary {
  weekIndex: number;
  label: string;
  rangeLabel: string;
  startDate: string;
  endDate: string;
  total: number;
  count: number;
  days: DaySummary[];
  overLimit: boolean;
  percentOfLimit: number;
}

export interface MonthStats {
  totalSpent: number;
  averagePerActiveDay: number;
  averagePerElapsedDay: number;
  daysOverLimit: number;
  weeksOverLimit: number;
  highestDay: DaySummary | null;
  highestWeek: WeekSummary | null;
  categoryTotals: Record<ExpenseCategory, number>;
  expenseCount: number;
}

export const CATEGORY_META: Record<
  ExpenseCategory,
  { label: string; description: string; colorLight: string; colorDark: string }
> = {
  food: {
    label: 'Food',
    description: 'Meals, groceries, coffee, dining',
    colorLight: '#2563EB',
    colorDark: '#60A5FA',
  },
  travel: {
    label: 'Travel',
    description: 'Metro, taxi, fuel, flights, parking',
    colorLight: '#0F766E',
    colorDark: '#2DD4BF',
  },
  others: {
    label: 'Others',
    description: 'Bills, shopping, health, subscriptions',
    colorLight: '#6366F1',
    colorDark: '#A5B4FC',
  },
};

export const CURRENCY_META: Record<CurrencyCode, { code: CurrencyCode; label: string; symbol: string }> = {
  AED: { code: 'AED', label: 'UAE Dirham (AED)', symbol: 'AED' },
  USD: { code: 'USD', label: 'US Dollar ($)', symbol: '$' },
  EUR: { code: 'EUR', label: 'Euro (€)', symbol: '€' },
  GBP: { code: 'GBP', label: 'British Pound (£)', symbol: '£' },
  INR: { code: 'INR', label: 'Indian Rupee (₹)', symbol: '₹' },
};

export const PRESET_SUGGESTIONS: Array<{ label: string; category: ExpenseCategory }> = [
  { label: 'Food', category: 'food' },
  { label: 'Travel', category: 'travel' },
  { label: 'Others', category: 'others' },
  { label: 'Coffee', category: 'food' },
  { label: 'Lunch', category: 'food' },
  { label: 'Dinner', category: 'food' },
  { label: 'Groceries', category: 'food' },
  { label: 'Breakfast', category: 'food' },
  { label: 'Snacks', category: 'food' },
  { label: 'Metro Card', category: 'travel' },
  { label: 'Taxi Ride', category: 'travel' },
  { label: 'Fuel', category: 'travel' },
  { label: 'Parking', category: 'travel' },
  { label: 'Salik Toll', category: 'travel' },
  { label: 'Flight Booking', category: 'travel' },
  { label: 'Pharmacy', category: 'others' },
  { label: 'Mobile Recharge', category: 'others' },
  { label: 'Utilities', category: 'others' },
  { label: 'Shopping', category: 'others' },
  { label: 'Gym Membership', category: 'others' },
  { label: 'Subscriptions', category: 'others' },
];

export const DEFAULT_LIMITS: SpendingLimits = {
  daily: 150,
  weekly: 900,
  monthly: 3500,
};

export function toDateKey(date: Date): string {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
}

export function parseDateKey(dateKey: string): Date {
  const [y, m, d] = dateKey.split('-').map(Number);
  return new Date(y, (m || 1) - 1, d || 1);
}

export function addDays(dateKey: string, delta: number): string {
  const d = parseDateKey(dateKey);
  d.setDate(d.getDate() + delta);
  return toDateKey(d);
}

export function formatDisplayDate(dateKey: string): string {
  const d = parseDateKey(dateKey);
  return d.toLocaleDateString('en-US', {
    weekday: 'short',
    month: 'short',
    day: 'numeric',
    year: 'numeric',
  });
}

export function formatShortDate(dateKey: string): string {
  const d = parseDateKey(dateKey);
  return d.toLocaleDateString('en-US', {
    month: 'short',
    day: 'numeric',
  });
}

export function formatMonthHeading(year: number, monthIndex: number): string {
  return new Date(year, monthIndex, 1).toLocaleDateString('en-US', {
    month: 'long',
    year: 'numeric',
  });
}

export function formatCurrency(amount: number, currency: CurrencyCode, compact = false): string {
  const safe = Number.isFinite(amount) ? amount : 0;
  const meta = CURRENCY_META[currency] ?? CURRENCY_META.AED;
  const formatted = compact && Math.abs(safe) >= 1000
    ? `${(safe / 1000).toFixed(safe % 1000 === 0 ? 0 : 1)}k`
    : safe.toLocaleString('en-US', {
        minimumFractionDigits: safe % 1 === 0 && compact ? 0 : 2,
        maximumFractionDigits: 2,
      });

  if (currency === 'AED') {
    return `${meta.symbol} ${formatted}`;
  }
  return `${meta.symbol}${formatted}`;
}

export function filterExpensesByCategory(
  expenses: Expense[],
  category: CategoryFilter,
): Expense[] {
  if (category === 'all') return expenses;
  return expenses.filter((e) => e.category === category);
}

/**
 * Returns the Monday-to-Sunday 7-day range containing `anchorDateKey`, shifted by `weekOffset` weeks.
 */
export function getWeekDates(anchorDateKey: string, weekOffset = 0): string[] {
  const anchor = parseDateKey(anchorDateKey);
  const jsDay = anchor.getDay(); // 0=Sun, 1=Mon, ...
  const daysSinceMonday = (jsDay + 6) % 7;
  const monday = new Date(anchor.getFullYear(), anchor.getMonth(), anchor.getDate() - daysSinceMonday + weekOffset * 7);

  const dates: string[] = [];
  for (let i = 0; i < 7; i += 1) {
    const d = new Date(monday.getFullYear(), monday.getMonth(), monday.getDate() + i);
    dates.push(toDateKey(d));
  }
  return dates;
}

export function buildWeekDaySummaries(
  expenses: Expense[],
  weekDates: string[],
  dailyLimit: number,
): DaySummary[] {
  const byDate = new Map<string, Expense[]>();
  for (const exp of expenses) {
    const list = byDate.get(exp.date);
    if (list) list.push(exp);
    else byDate.set(exp.date, [exp]);
  }

  return weekDates.map((dateKey) => {
    const d = parseDateKey(dateKey);
    const items = (byDate.get(dateKey) ?? []).slice().sort((a, b) => b.createdAt - a.createdAt);
    const total = roundMoney(items.reduce((sum, item) => sum + item.amount, 0));
    return {
      date: dateKey,
      dayOfMonth: d.getDate(),
      weekdayShort: d.toLocaleDateString('en-US', { weekday: 'short' }),
      weekdayLong: d.toLocaleDateString('en-US', { weekday: 'long' }),
      total,
      count: items.length,
      expenses: items,
      overLimit: dailyLimit > 0 && total > dailyLimit,
      percentOfLimit: dailyLimit > 0 ? Math.round((total / dailyLimit) * 100) : 0,
    };
  });
}

export function buildMonthDaySummaries(
  expenses: Expense[],
  year: number,
  monthIndex: number,
  dailyLimit: number,
): DaySummary[] {
  const daysInMonth = new Date(year, monthIndex + 1, 0).getDate();
  const monthPrefix = `${year}-${String(monthIndex + 1).padStart(2, '0')}-`;
  const byDate = new Map<string, Expense[]>();

  for (const exp of expenses) {
    if (!exp.date.startsWith(monthPrefix)) continue;
    const list = byDate.get(exp.date);
    if (list) list.push(exp);
    else byDate.set(exp.date, [exp]);
  }

  const summaries: DaySummary[] = [];
  for (let day = 1; day <= daysInMonth; day += 1) {
    const dateKey = `${monthPrefix}${String(day).padStart(2, '0')}`;
    const d = new Date(year, monthIndex, day);
    const items = (byDate.get(dateKey) ?? []).slice().sort((a, b) => b.createdAt - a.createdAt);
    const total = roundMoney(items.reduce((sum, item) => sum + item.amount, 0));
    summaries.push({
      date: dateKey,
      dayOfMonth: day,
      weekdayShort: d.toLocaleDateString('en-US', { weekday: 'short' }),
      weekdayLong: d.toLocaleDateString('en-US', { weekday: 'long' }),
      total,
      count: items.length,
      expenses: items,
      overLimit: dailyLimit > 0 && total > dailyLimit,
      percentOfLimit: dailyLimit > 0 ? Math.round((total / dailyLimit) * 100) : 0,
    });
  }
  return summaries;
}

/**
 * Groups the days of a month into Monday-anchored calendar weeks (Week 1, Week 2, ...).
 */
export function buildMonthWeekSummaries(
  daySummaries: DaySummary[],
  weeklyLimit: number,
): WeekSummary[] {
  if (daySummaries.length === 0) return [];

  const weeks: DaySummary[][] = [];
  let currentWeek: DaySummary[] = [];

  for (const day of daySummaries) {
    const jsDay = parseDateKey(day.date).getDay();
    if (jsDay === 1 && currentWeek.length > 0) {
      weeks.push(currentWeek);
      currentWeek = [];
    }
    currentWeek.push(day);
  }
  if (currentWeek.length > 0) {
    weeks.push(currentWeek);
  }

  return weeks.map((days, index) => {
    const total = roundMoney(days.reduce((sum, d) => sum + d.total, 0));
    const count = days.reduce((sum, d) => sum + d.count, 0);
    const startDate = days[0].date;
    const endDate = days[days.length - 1].date;
    const rangeLabel =
      startDate === endDate
        ? formatShortDate(startDate)
        : `${formatShortDate(startDate)} – ${formatShortDate(endDate)}`;

    return {
      weekIndex: index + 1,
      label: `Week ${index + 1}`,
      rangeLabel,
      startDate,
      endDate,
      total,
      count,
      days,
      overLimit: weeklyLimit > 0 && total > weeklyLimit,
      percentOfLimit: weeklyLimit > 0 ? Math.round((total / weeklyLimit) * 100) : 0,
    };
  });
}

export function computeMonthStats(
  daySummaries: DaySummary[],
  weekSummaries: WeekSummary[],
  todayDateKey: string,
): MonthStats {
  const totalSpent = roundMoney(daySummaries.reduce((sum, d) => sum + d.total, 0));
  const activeDays = daySummaries.filter((d) => d.total > 0);
  const elapsedDays = daySummaries.filter((d) => d.date <= todayDateKey);
  const elapsedCount = Math.max(1, elapsedDays.length);

  const daysOverLimit = daySummaries.filter((d) => d.overLimit).length;
  const weeksOverLimit = weekSummaries.filter((w) => w.overLimit).length;

  let highestDay: DaySummary | null = null;
  for (const day of daySummaries) {
    if (day.total > 0 && (!highestDay || day.total > highestDay.total)) {
      highestDay = day;
    }
  }

  let highestWeek: WeekSummary | null = null;
  for (const week of weekSummaries) {
    if (week.total > 0 && (!highestWeek || week.total > highestWeek.total)) {
      highestWeek = week;
    }
  }

  const categoryTotals: Record<ExpenseCategory, number> = {
    food: 0,
    travel: 0,
    others: 0,
  };
  let expenseCount = 0;

  for (const day of daySummaries) {
    for (const exp of day.expenses) {
      categoryTotals[exp.category] = roundMoney(categoryTotals[exp.category] + exp.amount);
      expenseCount += 1;
    }
  }

  return {
    totalSpent,
    averagePerActiveDay: activeDays.length > 0 ? roundMoney(totalSpent / activeDays.length) : 0,
    averagePerElapsedDay: roundMoney(totalSpent / elapsedCount),
    daysOverLimit,
    weeksOverLimit,
    highestDay,
    highestWeek,
    categoryTotals,
    expenseCount,
  };
}

/**
 * Pure state machine for the Add Expense numeric keypad.
 * Keeps up to 7 integer digits and 2 fractional digits.
 */
export function applyKeypadKey(current: string, key: string): string {
  if (key === 'CLEAR') return '';
  if (key === 'BACKSPACE') {
    return current.slice(0, -1);
  }
  if (key === '.') {
    if (current.includes('.')) return current;
    return current === '' ? '0.' : `${current}.`;
  }
  if (!/^\d$/.test(key)) return current;

  if (current === '0') {
    return key === '0' ? '0' : key;
  }

  const dotIndex = current.indexOf('.');
  if (dotIndex !== -1) {
    const decimals = current.slice(dotIndex + 1);
    if (decimals.length >= 2) return current;
    return `${current}${key}`;
  }

  if (current.length >= 7) return current;
  return `${current}${key}`;
}

export function parseKeypadAmount(raw: string): number {
  if (!raw || raw === '.') return 0;
  const parsed = Number.parseFloat(raw);
  return Number.isFinite(parsed) && parsed > 0 ? roundMoney(parsed) : 0;
}

/**
 * Generates contextual expense name suggestions as the user types,
 * prioritizing core categories (Food, Travel, Others), recent user entries, and presets.
 */
export function getExpenseSuggestions(
  query: string,
  recentExpenses: Expense[],
  selectedCategory?: ExpenseCategory,
): ExpenseSuggestion[] {
  const normalized = query.trim().toLowerCase();
  const seen = new Set<string>();
  const results: ExpenseSuggestion[] = [];

  const pushUnique = (item: ExpenseSuggestion) => {
    const key = `${item.label.toLowerCase()}::${item.category}`;
    if (seen.has(key)) return;
    seen.add(key);
    results.push(item);
  };

  // Always check core categories first so typing "fo", "tr", "ot" immediately surfaces Food / Travel / Others
  const coreCategories: ExpenseSuggestion[] = [
    { label: 'Food', category: 'food', source: 'category' },
    { label: 'Travel', category: 'travel', source: 'category' },
    { label: 'Others', category: 'others', source: 'category' },
  ];

  // Build recent unique names ordered newest first
  const recentSorted = recentExpenses
    .slice()
    .sort((a, b) => b.createdAt - a.createdAt)
    .map<ExpenseSuggestion>((e) => ({
      label: e.name,
      category: e.category,
      source: 'recent',
    }));

  const presets: ExpenseSuggestion[] = PRESET_SUGGESTIONS.slice(3).map((p) => ({
    label: p.label,
    category: p.category,
    source: 'preset',
  }));

  const allPool = [...coreCategories, ...recentSorted, ...presets];

  if (!normalized) {
    // When empty, show the 3 core categories + top items matching selectedCategory
    for (const core of coreCategories) pushUnique(core);
    const preferred = selectedCategory
      ? allPool.filter((item) => item.category === selectedCategory)
      : allPool;
    for (const item of preferred) {
      pushUnique(item);
      if (results.length >= 8) break;
    }
    return results;
  }

  // Starts-with matches first, then substring matches, then category label matches
  const startsWith = allPool.filter((item) => item.label.toLowerCase().startsWith(normalized));
  const contains = allPool.filter(
    (item) =>
      !item.label.toLowerCase().startsWith(normalized) &&
      (item.label.toLowerCase().includes(normalized) ||
        CATEGORY_META[item.category].label.toLowerCase().startsWith(normalized)),
  );

  for (const item of [...startsWith, ...contains]) {
    pushUnique(item);
    if (results.length >= 7) break;
  }

  return results;
}

export function inferCategoryFromName(name: string, fallback: ExpenseCategory): ExpenseCategory {
  const lower = name.trim().toLowerCase();
  if (!lower) return fallback;
  if (lower === 'food' || /coffee|lunch|dinner|breakfast|grocer|snack|meal|cafe|restaurant|pizza|burger|tea/.test(lower)) {
    return 'food';
  }
  if (lower === 'travel' || /metro|taxi|uber|careem|fuel|petrol|bus|train|flight|park|toll|salik|airport/.test(lower)) {
    return 'travel';
  }
  if (lower === 'others' || /other|bill|util|rent|gym|pharm|shop|sub|mobile|internet/.test(lower)) {
    return 'others';
  }
  return fallback;
}

/**
 * Generates a 6-row × 7-col Monday-first calendar grid for a given year and monthIndex (0–11).
 */
export function buildCalendarGrid(
  year: number,
  monthIndex: number,
): Array<{ date: string; day: number; inCurrentMonth: boolean }> {
  const firstOfMonth = new Date(year, monthIndex, 1);
  const startOffset = (firstOfMonth.getDay() + 6) % 7; // Monday = 0
  const startDate = new Date(year, monthIndex, 1 - startOffset);

  const cells: Array<{ date: string; day: number; inCurrentMonth: boolean }> = [];
  for (let i = 0; i < 42; i += 1) {
    const d = new Date(startDate.getFullYear(), startDate.getMonth(), startDate.getDate() + i);
    cells.push({
      date: toDateKey(d),
      day: d.getDate(),
      inCurrentMonth: d.getMonth() === monthIndex,
    });
  }
  return cells;
}

export function computeCategoryShares(
  totals: Record<ExpenseCategory, number>,
): Record<ExpenseCategory, number> {
  const categories: ExpenseCategory[] = ['food', 'travel', 'others'];
  const grand = totals.food + totals.travel + totals.others;
  if (grand <= 0) {
    return { food: 0, travel: 0, others: 0 };
  }

  const exact = categories.map((cat) => {
    const raw = (totals[cat] / grand) * 100;
    const floor = Math.floor(raw);
    return { cat, floor, remainder: raw - floor };
  });

  let remaining = 100 - exact.reduce((sum, item) => sum + item.floor, 0);
  const byRemainder = exact.slice().sort((a, b) => b.remainder - a.remainder);
  for (let i = 0; i < remaining; i += 1) {
    byRemainder[i % byRemainder.length].floor += 1;
  }

  return {
    food: exact.find((e) => e.cat === 'food')!.floor,
    travel: exact.find((e) => e.cat === 'travel')!.floor,
    others: exact.find((e) => e.cat === 'others')!.floor,
  };
}

export type AnalysisPeriod = 'week' | 'month';

export interface AnalysisPoint {
  date: string;
  dayOfMonth: number;
  shortLabel: string;
  fullLabel: string;
  total: number;
  food: number;
  travel: number;
  others: number;
}

export interface AnalysisSeriesSummary {
  points: AnalysisPoint[];
  totals: {
    total: number;
    food: number;
    travel: number;
    others: number;
  };
  averages: {
    total: number;
    food: number;
    travel: number;
    others: number;
  };
  peakDay: AnalysisPoint | null;
  maxValue: number;
}

/**
 * Builds an ordered daily series for the Analysis multi-line chart,
 * guaranteeing `point.total === roundMoney(point.food + point.travel + point.others)`
 * so the Total line always sits at or above every category line.
 */
export function buildAnalysisSeries(
  expenses: Expense[],
  dates: string[],
): AnalysisSeriesSummary {
  const byDate = new Map<string, { food: number; travel: number; others: number }>();

  for (const exp of expenses) {
    const bucket = byDate.get(exp.date) ?? { food: 0, travel: 0, others: 0 };
    bucket[exp.category] = roundMoney(bucket[exp.category] + exp.amount);
    byDate.set(exp.date, bucket);
  }

  let totalSum = 0;
  let foodSum = 0;
  let travelSum = 0;
  let othersSum = 0;
  let peakDay: AnalysisPoint | null = null;
  let maxValue = 0;

  const points: AnalysisPoint[] = dates.map((dateKey) => {
    const d = parseDateKey(dateKey);
    const bucket = byDate.get(dateKey) ?? { food: 0, travel: 0, others: 0 };
    const food = roundMoney(bucket.food);
    const travel = roundMoney(bucket.travel);
    const others = roundMoney(bucket.others);
    const total = roundMoney(food + travel + others);

    totalSum = roundMoney(totalSum + total);
    foodSum = roundMoney(foodSum + food);
    travelSum = roundMoney(travelSum + travel);
    othersSum = roundMoney(othersSum + others);

    const point: AnalysisPoint = {
      date: dateKey,
      dayOfMonth: d.getDate(),
      shortLabel: d.toLocaleDateString('en-US', { weekday: 'short' }),
      fullLabel: d.toLocaleDateString('en-US', { weekday: 'short', month: 'short', day: 'numeric' }),
      total,
      food,
      travel,
      others,
    };

    if (total > maxValue) {
      maxValue = total;
    }
    if (total > 0 && (!peakDay || total > peakDay.total)) {
      peakDay = point;
    }

    return point;
  });

  const divisor = Math.max(1, points.length);

  return {
    points,
    totals: {
      total: totalSum,
      food: foodSum,
      travel: travelSum,
      others: othersSum,
    },
    averages: {
      total: roundMoney(totalSum / divisor),
      food: roundMoney(foodSum / divisor),
      travel: roundMoney(travelSum / divisor),
      others: roundMoney(othersSum / divisor),
    },
    peakDay,
    maxValue,
  };
}

export function getMonthDateKeys(year: number, monthIndex: number): string[] {
  const daysInMonth = new Date(year, monthIndex + 1, 0).getDate();
  const prefix = `${year}-${String(monthIndex + 1).padStart(2, '0')}-`;
  const dates: string[] = [];
  for (let day = 1; day <= daysInMonth; day += 1) {
    dates.push(`${prefix}${String(day).padStart(2, '0')}`);
  }
  return dates;
}

export function roundMoney(value: number): number {
  return Math.round(value * 100) / 100;
}

export function isDemoExpense(expense: Expense): boolean {
  return expense.id.startsWith('seed-');
}

export function hasDemoExpenses(expenses: Expense[]): boolean {
  return expenses.some(isDemoExpense);
}

export function removeDemoExpenses(expenses: Expense[]): Expense[] {
  return expenses.filter((expense) => !isDemoExpense(expense));
}
