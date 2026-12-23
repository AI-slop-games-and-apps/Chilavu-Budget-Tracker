import {
  addDays,
  DEFAULT_LIMITS,
  toDateKey,
  type CurrencyCode,
  type Expense,
  type SpendingLimits,
} from '../utils/expenses';
import type { AccentId, ThemeMode } from '../utils/theme';

export const STORAGE_KEY = 'chilavu.state.v1';
const LEGACY_STORAGE_KEY = 'clearspend.state.v1';

export interface PersistedAppState {
  version: 1;
  setupCompleted: boolean;
  currency: CurrencyCode;
  limits: SpendingLimits;
  expenses: Expense[];
  themeMode: ThemeMode;
  accentId: AccentId;
}

interface LegacyStateShape {
  useSystemPalette?: boolean;
  darkTheme?: boolean;
  accentPalette?: AccentId;
}

export function createSeedExpenses(todayDateKey: string): Expense[] {
  const baseTs = Date.now() - 86_400_000 * 14;
  const entries: Array<{
    offsetDays: number;
    name: string;
    category: Expense['category'];
    amount: number;
  }> = [
    // Today
    { offsetDays: 0, name: 'Coffee', category: 'food', amount: 22.0 },
    { offsetDays: 0, name: 'Metro Card', category: 'travel', amount: 35.0 },
    { offsetDays: 0, name: 'Lunch', category: 'food', amount: 58.5 },
    // Yesterday
    { offsetDays: -1, name: 'Groceries', category: 'food', amount: 124.0 },
    { offsetDays: -1, name: 'Taxi Ride', category: 'travel', amount: 48.0 },
    // 2 days ago
    { offsetDays: -2, name: 'Dinner', category: 'food', amount: 92.0 },
    { offsetDays: -2, name: 'Parking', category: 'travel', amount: 20.0 },
    // 3 days ago
    { offsetDays: -3, name: 'Fuel', category: 'travel', amount: 115.0 },
    { offsetDays: -3, name: 'Breakfast', category: 'food', amount: 34.0 },
    // 4 days ago
    { offsetDays: -4, name: 'Pharmacy', category: 'others', amount: 64.5 },
    { offsetDays: -4, name: 'Coffee', category: 'food', amount: 19.0 },
    // 5 days ago
    { offsetDays: -5, name: 'Shopping', category: 'others', amount: 145.0 },
    { offsetDays: -5, name: 'Lunch', category: 'food', amount: 52.0 },
    // Earlier this month
    { offsetDays: -7, name: 'Groceries', category: 'food', amount: 162.0 },
    { offsetDays: -8, name: 'Salik Toll', category: 'travel', amount: 50.0 },
    { offsetDays: -9, name: 'Mobile Recharge', category: 'others', amount: 85.0 },
    { offsetDays: -10, name: 'Dinner', category: 'food', amount: 118.0 },
    { offsetDays: -12, name: 'Utilities', category: 'others', amount: 210.0 },
    { offsetDays: -14, name: 'Taxi Ride', category: 'travel', amount: 62.0 },
    { offsetDays: -15, name: 'Groceries', category: 'food', amount: 138.0 },
  ];

  // Keep seed items within the same calendar month as today so Month View & Overview align cleanly
  const currentMonthPrefix = todayDateKey.slice(0, 7);

  return entries
    .map((entry, idx) => ({
      id: `seed-${idx + 1}`,
      name: entry.name,
      category: entry.category,
      amount: entry.amount,
      date: addDays(todayDateKey, entry.offsetDays),
      createdAt: baseTs + (entries.length - idx) * 60_000,
    }))
    .filter((item) => item.date.startsWith(currentMonthPrefix) || item.date >= addDays(todayDateKey, -6));
}

export function createDefaultState(todayDateKey = toDateKey(new Date())): PersistedAppState {
  return {
    version: 1,
    setupCompleted: false,
    currency: 'AED',
    limits: { ...DEFAULT_LIMITS },
    expenses: createSeedExpenses(todayDateKey),
    themeMode: 'system',
    accentId: 'cobalt',
  };
}

function isValidThemeMode(value: unknown): value is ThemeMode {
  return value === 'system' || value === 'light' || value === 'dark';
}

function isValidAccentId(value: unknown): value is AccentId {
  return (
    value === 'system' ||
    value === 'cobalt' ||
    value === 'teal' ||
    value === 'sage' ||
    value === 'indigo'
  );
}

function isValidCurrency(value: unknown): value is CurrencyCode {
  return value === 'AED' || value === 'USD' || value === 'EUR' || value === 'GBP' || value === 'INR';
}

export function loadAppState(): PersistedAppState {
  const fallback = createDefaultState();
  if (typeof window === 'undefined') return fallback;

  try {
    const raw =
      window.localStorage.getItem(STORAGE_KEY) ??
      window.localStorage.getItem(LEGACY_STORAGE_KEY);
    if (!raw) return fallback;
    const parsed = JSON.parse(raw) as Partial<PersistedAppState> & LegacyStateShape;

    // Migrate legacy FitLink theme keys if present (per THEMING.md Section 3)
    let themeMode: ThemeMode = isValidThemeMode(parsed.themeMode) ? parsed.themeMode : 'system';
    let accentId: AccentId = isValidAccentId(parsed.accentId) ? parsed.accentId : 'cobalt';

    if (!parsed.themeMode && typeof parsed.useSystemPalette === 'boolean') {
      if (parsed.useSystemPalette) {
        themeMode = 'system';
        accentId = 'system';
      } else {
        themeMode = parsed.darkTheme ? 'dark' : 'light';
        accentId = isValidAccentId(parsed.accentPalette) ? parsed.accentPalette : 'cobalt';
      }
    }

    const limits: SpendingLimits = {
      daily:
        typeof parsed.limits?.daily === 'number' && parsed.limits.daily > 0
          ? parsed.limits.daily
          : DEFAULT_LIMITS.daily,
      weekly:
        typeof parsed.limits?.weekly === 'number' && parsed.limits.weekly > 0
          ? parsed.limits.weekly
          : DEFAULT_LIMITS.weekly,
      monthly:
        typeof parsed.limits?.monthly === 'number' && parsed.limits.monthly > 0
          ? parsed.limits.monthly
          : DEFAULT_LIMITS.monthly,
    };

    const expenses: Expense[] = Array.isArray(parsed.expenses)
      ? parsed.expenses.filter(
          (item): item is Expense =>
            Boolean(item) &&
            typeof item.id === 'string' &&
            typeof item.name === 'string' &&
            (item.category === 'food' || item.category === 'travel' || item.category === 'others') &&
            typeof item.amount === 'number' &&
            Number.isFinite(item.amount) &&
            item.amount > 0 &&
            typeof item.date === 'string',
        )
      : fallback.expenses;

    return {
      version: 1,
      setupCompleted: Boolean(parsed.setupCompleted),
      currency: isValidCurrency(parsed.currency) ? parsed.currency : 'AED',
      limits,
      expenses,
      themeMode,
      accentId,
    };
  } catch {
    return fallback;
  }
}

export function saveAppState(state: PersistedAppState): void {
  if (typeof window === 'undefined') return;
  try {
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    // Storage quota or private browsing restriction — fail gracefully without crashing UI
  }
}

export function exportExpensesCsv(expenses: Expense[], currency: CurrencyCode): string {
  const header = 'Date,Name,Category,Amount,Currency';
  const rows = expenses
    .slice()
    .sort((a, b) => b.date.localeCompare(a.date) || b.createdAt - a.createdAt)
    .map((e) => {
      const escapedName = `"${e.name.replaceAll('"', '""')}"`;
      return `${e.date},${escapedName},${e.category},${e.amount.toFixed(2)},${currency}`;
    });
  return [header, ...rows].join('\n');
}
