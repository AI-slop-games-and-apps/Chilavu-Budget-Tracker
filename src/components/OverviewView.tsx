import { useMemo, useState } from 'react';
import { Plus, Trash2 } from 'lucide-react';
import {
  buildMonthDaySummaries,
  buildWeekDaySummaries,
  CATEGORY_META,
  computeCategoryShares,
  filterExpensesByCategory,
  formatCurrency,
  formatDisplayDate,
  formatMonthHeading,
  getWeekDates,
  roundMoney,
  type CategoryFilter,
  type CurrencyCode,
  type Expense,
  type ExpenseCategory,
  type SpendingLimits,
} from '../utils/expenses';
import { WeeklyBarChart } from './WeeklyBarChart';

interface OverviewViewProps {
  expenses: Expense[];
  limits: SpendingLimits;
  currency: CurrencyCode;
  todayDateKey: string;
  effectiveDark: boolean;
  categoryFilter: CategoryFilter;
  onChangeCategoryFilter: (filter: CategoryFilter) => void;
  onOpenAddExpense: () => void;
  onDeleteExpense: (id: string) => void;
}

export function OverviewView({
  expenses,
  limits,
  currency,
  todayDateKey,
  effectiveDark,
  categoryFilter,
  onChangeCategoryFilter,
  onOpenAddExpense,
  onDeleteExpense,
}: OverviewViewProps) {
  const [weekOffset, setWeekOffset] = useState(0);
  const [selectedChartDate, setSelectedChartDate] = useState<string | null>(null);

  const todayDateObj = useMemo(() => {
    const [y, m, d] = todayDateKey.split('-').map(Number);
    return new Date(y, m - 1, d);
  }, [todayDateKey]);

  const currentYear = todayDateObj.getFullYear();
  const currentMonth = todayDateObj.getMonth();

  const filteredExpenses = useMemo(
    () => filterExpensesByCategory(expenses, categoryFilter),
    [expenses, categoryFilter],
  );

  // Month totals (filtered + overall for breakdown)
  const monthDaysAll = useMemo(
    () => buildMonthDaySummaries(expenses, currentYear, currentMonth, limits.daily),
    [expenses, currentYear, currentMonth, limits.daily],
  );

  const monthDaysFiltered = useMemo(
    () => buildMonthDaySummaries(filteredExpenses, currentYear, currentMonth, limits.daily),
    [filteredExpenses, currentYear, currentMonth, limits.daily],
  );

  const monthlyTotal = useMemo(
    () => roundMoney(monthDaysFiltered.reduce((sum, d) => sum + d.total, 0)),
    [monthDaysFiltered],
  );

  const monthlyRemaining = roundMoney(limits.monthly - monthlyTotal);
  const monthlyPercent =
    limits.monthly > 0 ? Math.min(100, Math.round((monthlyTotal / limits.monthly) * 100)) : 0;
  const monthlyOver = limits.monthly > 0 && monthlyTotal > limits.monthly;

  // Current week totals (filtered)
  const currentWeekDates = useMemo(() => getWeekDates(todayDateKey, 0), [todayDateKey]);
  const currentWeekDays = useMemo(
    () => buildWeekDaySummaries(filteredExpenses, currentWeekDates, limits.daily),
    [filteredExpenses, currentWeekDates, limits.daily],
  );
  const thisWeekTotal = useMemo(
    () => roundMoney(currentWeekDays.reduce((sum, d) => sum + d.total, 0)),
    [currentWeekDays],
  );
  const thisWeekOver = limits.weekly > 0 && thisWeekTotal > limits.weekly;

  // Displayed week for the bar chart (supports stepping backward/forward)
  const displayedWeekDates = useMemo(
    () => getWeekDates(todayDateKey, weekOffset),
    [todayDateKey, weekOffset],
  );
  const displayedWeekDays = useMemo(
    () => buildWeekDaySummaries(filteredExpenses, displayedWeekDates, limits.daily),
    [filteredExpenses, displayedWeekDates, limits.daily],
  );

  // Category distribution for this month (from all expenses so filter context stays clear)
  const categoryBreakdown = useMemo(() => {
    const totals: Record<ExpenseCategory, number> = { food: 0, travel: 0, others: 0 };
    for (const day of monthDaysAll) {
      for (const exp of day.expenses) {
        totals[exp.category] = roundMoney(totals[exp.category] + exp.amount);
      }
    }
    const grand = roundMoney(totals.food + totals.travel + totals.others);
    const shares = computeCategoryShares(totals);
    return { totals, grand, shares };
  }, [monthDaysAll]);

  // Today's expenses (filtered by active category)
  const todayExpenses = useMemo(
    () =>
      filteredExpenses
        .filter((e) => e.date === todayDateKey)
        .slice()
        .sort((a, b) => b.createdAt - a.createdAt),
    [filteredExpenses, todayDateKey],
  );
  const todayTotal = useMemo(
    () => roundMoney(todayExpenses.reduce((sum, e) => sum + e.amount, 0)),
    [todayExpenses],
  );
  const todayOver = limits.daily > 0 && todayTotal > limits.daily;
  const todayRemaining = roundMoney(limits.daily - todayTotal);

  const elapsedDays = Math.max(1, todayDateObj.getDate());
  const dailyAvg = roundMoney(monthlyTotal / elapsedDays);

  return (
    <div className="space-y-6">
      {/* Page header (category filtering remains available via the interactive breakdown chips below) */}
      <div>
        <h1
          className="text-2xl font-bold tracking-tight sm:text-3xl"
          style={{ color: 'var(--fl-text-primary)' }}
        >
          Spending Overview
        </h1>
        <div className="mt-0.5 flex flex-wrap items-center gap-2 text-sm" style={{ color: 'var(--fl-text-secondary)' }}>
          <span>
            {formatMonthHeading(currentYear, currentMonth)}
            {categoryFilter !== 'all' && (
              <>
                <span aria-hidden="true" className="mx-1.5">·</span>
                <span>Filtered by {CATEGORY_META[categoryFilter].label}</span>
              </>
            )}
          </span>
          {categoryFilter !== 'all' && (
            <button
              type="button"
              onClick={() => onChangeCategoryFilter('all')}
              className="rounded-md px-1.5 py-0.5 text-xs font-semibold transition-colors hover:bg-[var(--fl-surface-muted)]"
              style={{ color: 'var(--fl-accent)' }}
            >
              Clear
            </button>
          )}
        </div>
      </div>

      {/* 1. Monthly Overview Card */}
      <section
        aria-labelledby="monthly-overview-heading"
        className="rounded-2xl border p-5 sm:p-6"
        style={{
          backgroundColor: 'var(--fl-surface)',
          borderColor: 'var(--fl-border)',
        }}
      >
        <div className="flex flex-col gap-5 lg:flex-row lg:items-end lg:justify-between">
          <div>
            <p
              id="monthly-overview-heading"
              className="text-sm font-medium"
              style={{ color: 'var(--fl-text-secondary)' }}
            >
              Monthly Spending Total
            </p>
            <div className="mt-1 flex flex-wrap items-baseline gap-x-2 gap-y-0.5">
              <span
                className="font-mono-num text-2xl font-bold tracking-tight whitespace-nowrap sm:text-4xl"
                style={{ color: 'var(--fl-text-primary)' }}
                data-testid="monthly-total-value"
              >
                {formatCurrency(monthlyTotal, currency)}
              </span>
              <span className="font-mono-num text-xs whitespace-nowrap sm:text-sm" style={{ color: 'var(--fl-text-muted)' }}>
                / {formatCurrency(limits.monthly, currency)} limit
              </span>
            </div>
            <p className="mt-1.5 text-sm" style={{ color: monthlyOver ? 'var(--fl-danger)' : 'var(--fl-text-secondary)' }}>
              {monthlyOver
                ? `Over monthly limit by ${formatCurrency(Math.abs(monthlyRemaining), currency)}`
                : `${formatCurrency(monthlyRemaining, currency)} remaining this month (${monthlyPercent}% used)`}
            </p>
          </div>

          {/* Secondary numeric summary (unboxed horizontal strip, zero nested cards) */}
          <div
            className="grid grid-cols-3 gap-3 border-t pt-4 sm:gap-8 lg:border-t-0 lg:border-l lg:pt-0 lg:pl-8"
            style={{ borderColor: 'var(--fl-border)' }}
          >
            <div className="min-w-0">
              <p className="text-xs font-medium whitespace-nowrap" style={{ color: 'var(--fl-text-muted)' }}>
                This Week
              </p>
              <p
                className="font-mono-num mt-1 text-sm font-semibold whitespace-nowrap sm:text-lg"
                style={{ color: thisWeekOver ? 'var(--fl-danger)' : 'var(--fl-text-primary)' }}
              >
                {formatCurrency(thisWeekTotal, currency)}
              </p>
              <p className="font-mono-num text-xs whitespace-nowrap" style={{ color: 'var(--fl-text-muted)' }}>
                of {formatCurrency(limits.weekly, currency, true)}
              </p>
            </div>

            <div className="min-w-0">
              <p className="text-xs font-medium whitespace-nowrap" style={{ color: 'var(--fl-text-muted)' }}>
                Daily Average
              </p>
              <p
                className="font-mono-num mt-1 text-sm font-semibold whitespace-nowrap sm:text-lg"
                style={{ color: 'var(--fl-text-primary)' }}
              >
                {formatCurrency(dailyAvg, currency)}
              </p>
              <p className="font-mono-num text-xs whitespace-nowrap" style={{ color: 'var(--fl-text-muted)' }}>
                limit {formatCurrency(limits.daily, currency, true)}
              </p>
            </div>

            <div className="min-w-0">
              <p className="text-xs font-medium whitespace-nowrap" style={{ color: 'var(--fl-text-muted)' }}>
                Entries
              </p>
              <p
                className="font-mono-num mt-1 text-sm font-semibold whitespace-nowrap sm:text-lg"
                style={{ color: 'var(--fl-text-primary)' }}
              >
                {monthDaysFiltered.reduce((sum, d) => sum + d.count, 0)}
              </p>
              <p className="text-xs whitespace-nowrap" style={{ color: 'var(--fl-text-muted)' }}>
                this month
              </p>
            </div>
          </div>
        </div>

        {/* Monthly limit progress track */}
        <div className="mt-5">
          <div
            className="h-2.5 w-full overflow-hidden rounded-full"
            style={{ backgroundColor: 'var(--fl-surface-muted)' }}
            role="progressbar"
            aria-label="Monthly spending limit usage"
            aria-valuenow={Math.round(monthlyTotal)}
            aria-valuemin={0}
            aria-valuemax={Math.round(limits.monthly)}
          >
            <div
              className="h-full rounded-full transition-transform duration-200"
              style={{
                width: `${Math.min(100, monthlyPercent)}%`,
                backgroundColor: monthlyOver ? 'var(--fl-danger)' : 'var(--fl-accent)',
              }}
            />
          </div>
        </div>

        {/* Category breakdown hairline row */}
        <div
          className="mt-5 flex flex-col gap-3 border-t pt-4 sm:flex-row sm:items-center sm:justify-between"
          style={{ borderColor: 'var(--fl-border)' }}
        >
          <div className="flex flex-wrap items-center gap-x-6 gap-y-2 text-xs sm:text-sm">
            {(['food', 'travel', 'others'] as ExpenseCategory[]).map((cat) => {
              const amount = categoryBreakdown.totals[cat];
              const share = categoryBreakdown.shares[cat];
              const color = effectiveDark
                ? CATEGORY_META[cat].colorDark
                : CATEGORY_META[cat].colorLight;
              return (
                <button
                  key={cat}
                  type="button"
                  onClick={() => onChangeCategoryFilter(categoryFilter === cat ? 'all' : cat)}
                  className="inline-flex items-center gap-2 text-left transition-opacity hover:opacity-80"
                >
                  <span
                    className="h-2.5 w-2.5 rounded-sm shrink-0"
                    style={{ backgroundColor: color }}
                    aria-hidden="true"
                  />
                  <span className="font-medium" style={{ color: 'var(--fl-text-secondary)' }}>
                    {CATEGORY_META[cat].label}
                  </span>
                  <span className="font-mono-num font-semibold" style={{ color: 'var(--fl-text-primary)' }}>
                    {formatCurrency(amount, currency)}
                  </span>
                  <span className="font-mono-num text-xs" style={{ color: 'var(--fl-text-muted)' }}>
                    ({share}%)
                  </span>
                </button>
              );
            })}
          </div>

          {/* Stacked mini category share bar */}
          {categoryBreakdown.grand > 0 && (
            <div
              className="flex h-2 w-full overflow-hidden rounded-full sm:w-44"
              style={{ backgroundColor: 'var(--fl-surface-muted)' }}
              aria-hidden="true"
            >
              {(['food', 'travel', 'others'] as ExpenseCategory[]).map((cat) => {
                const pct = (categoryBreakdown.totals[cat] / categoryBreakdown.grand) * 100;
                if (pct <= 0) return null;
                return (
                  <div
                    key={cat}
                    style={{
                      width: `${pct}%`,
                      backgroundColor: effectiveDark
                        ? CATEGORY_META[cat].colorDark
                        : CATEGORY_META[cat].colorLight,
                    }}
                  />
                );
              })}
            </div>
          )}
        </div>
      </section>

      {/* 2. Per-Day Weekly Bar Chart (directly below Monthly Overview) */}
      <WeeklyBarChart
        days={displayedWeekDays}
        dailyLimit={limits.daily}
        weeklyLimit={limits.weekly}
        currency={currency}
        todayDateKey={todayDateKey}
        weekOffset={weekOffset}
        onChangeWeekOffset={setWeekOffset}
        selectedDate={selectedChartDate}
        onSelectDate={setSelectedChartDate}
      />

      {/* 3. Today's Spending Card (Total on top + small table of expense name and amount) */}
      <section
        aria-labelledby="today-card-heading"
        className="rounded-2xl border p-5 sm:p-6"
        style={{
          backgroundColor: 'var(--fl-surface)',
          borderColor: 'var(--fl-border)',
        }}
      >
        <div className="flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-medium" style={{ color: 'var(--fl-text-muted)' }}>
              Today · {formatDisplayDate(todayDateKey)}
            </p>
            <div className="mt-1 flex flex-wrap items-baseline gap-3">
              <h2
                id="today-card-heading"
                className="font-mono-num text-2xl font-bold tracking-tight sm:text-3xl"
                style={{ color: 'var(--fl-text-primary)' }}
                data-testid="today-total-value"
              >
                {formatCurrency(todayTotal, currency)}
              </h2>
              <span
                className="text-xs font-medium sm:text-sm"
                style={{ color: todayOver ? 'var(--fl-danger)' : 'var(--fl-text-secondary)' }}
              >
                {todayOver
                  ? `Over daily limit by ${formatCurrency(Math.abs(todayRemaining), currency)}`
                  : `${formatCurrency(todayRemaining, currency)} left of ${formatCurrency(limits.daily, currency)} daily limit`}
              </span>
            </div>
          </div>

          <button
            type="button"
            onClick={onOpenAddExpense}
            className="inline-flex h-10 items-center gap-1.5 self-start rounded-xl border px-3.5 text-sm font-semibold whitespace-nowrap transition-colors hover:bg-[var(--fl-surface-muted)] sm:self-auto"
            style={{
              borderColor: 'var(--fl-border-strong)',
              color: 'var(--fl-accent)',
            }}
          >
            <Plus className="h-4 w-4" />
            Add Today
          </button>
        </div>

        {/* Compact Today's Table */}
        <div className="mt-5 border-t" style={{ borderColor: 'var(--fl-border)' }}>
          {todayExpenses.length === 0 ? (
            <div className="py-8 text-center">
              <p className="text-sm font-medium" style={{ color: 'var(--fl-text-secondary)' }}>
                No {categoryFilter === 'all' ? '' : `${CATEGORY_META[categoryFilter].label.toLowerCase()} `}
                expenses logged for today yet.
              </p>
              <button
                type="button"
                onClick={onOpenAddExpense}
                className="mt-3 inline-flex h-10 items-center gap-1.5 rounded-xl px-4 text-sm font-semibold transition-opacity hover:opacity-90"
                style={{
                  backgroundColor: 'var(--fl-accent)',
                  color: 'var(--fl-on-accent)',
                }}
              >
                <Plus className="h-4 w-4" />
                Log First Expense
              </button>
            </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full border-collapse text-left">
                <thead>
                  <tr
                    className="border-b text-xs font-medium"
                    style={{
                      borderColor: 'var(--fl-border)',
                      color: 'var(--fl-text-muted)',
                    }}
                  >
                    <th className="py-3 pr-4 font-medium">Expense</th>
                    <th className="py-3 px-3 font-medium">Category</th>
                    <th className="py-3 pl-4 text-right font-medium">Amount</th>
                    <th className="w-11 py-3 pl-2 text-right font-medium">
                      <span className="sr-only">Actions</span>
                    </th>
                  </tr>
                </thead>
                <tbody>
                  {todayExpenses.map((expense) => (
                    <tr
                      key={expense.id}
                      className="border-b last:border-b-0 transition-colors hover:bg-[var(--fl-surface-subtle)]"
                      style={{ borderColor: 'var(--fl-border)' }}
                    >
                      <td
                        className="py-3 pr-4 text-sm font-medium"
                        style={{ color: 'var(--fl-text-primary)' }}
                      >
                        {expense.name}
                      </td>
                      <td
                        className="py-3 px-3 text-xs sm:text-sm"
                        style={{ color: 'var(--fl-text-secondary)' }}
                      >
                        {CATEGORY_META[expense.category].label}
                      </td>
                      <td
                        className="font-mono-num py-3 pl-4 text-right text-sm font-semibold"
                        style={{ color: 'var(--fl-text-primary)' }}
                      >
                        {formatCurrency(expense.amount, currency)}
                      </td>
                      <td className="py-2 pl-2 text-right">
                        <button
                          type="button"
                          onClick={() => onDeleteExpense(expense.id)}
                          aria-label={`Delete '${expense.name}'`}
                          className="inline-flex h-9 w-9 items-center justify-center rounded-lg transition-colors hover:bg-[var(--fl-surface-muted)]"
                          style={{ color: 'var(--fl-text-muted)' }}
                        >
                          <Trash2 className="h-4 w-4" />
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </section>
    </div>
  );
}
