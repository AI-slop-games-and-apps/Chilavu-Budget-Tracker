import { Fragment, useMemo, useState } from 'react';
import { ChevronDown, ChevronLeft, ChevronRight, ChevronUp, Trash2 } from 'lucide-react';
import {
  buildMonthDaySummaries,
  buildMonthWeekSummaries,
  CATEGORY_META,
  computeMonthStats,
  filterExpensesByCategory,
  formatCurrency,
  formatMonthHeading,
  formatShortDate,
  type CategoryFilter,
  type CurrencyCode,
  type Expense,
  type SpendingLimits,
} from '../utils/expenses';
import { CategoryFilterBar } from './CategoryFilterBar';

type MonthGroupingMode = 'daily' | 'weeks';

interface MonthViewProps {
  expenses: Expense[];
  limits: SpendingLimits;
  currency: CurrencyCode;
  todayDateKey: string;
  categoryFilter: CategoryFilter;
  onChangeCategoryFilter: (filter: CategoryFilter) => void;
  onDeleteExpense: (id: string) => void;
}

export function MonthView({
  expenses,
  limits,
  currency,
  todayDateKey,
  categoryFilter,
  onChangeCategoryFilter,
  onDeleteExpense,
}: MonthViewProps) {
  const initialDate = useMemo(() => {
    const [y, m] = todayDateKey.split('-').map(Number);
    return { year: y, month: m - 1 };
  }, [todayDateKey]);

  const [cursor, setCursor] = useState(initialDate);
  const [grouping, setGrouping] = useState<MonthGroupingMode>('daily');
  const [expandedKey, setExpandedKey] = useState<string | null>(null);
  const [hideEmptyDays, setHideEmptyDays] = useState(false);

  const filteredExpenses = useMemo(
    () => filterExpensesByCategory(expenses, categoryFilter),
    [expenses, categoryFilter],
  );

  const daySummaries = useMemo(
    () => buildMonthDaySummaries(filteredExpenses, cursor.year, cursor.month, limits.daily),
    [filteredExpenses, cursor.year, cursor.month, limits.daily],
  );

  const weekSummaries = useMemo(
    () => buildMonthWeekSummaries(daySummaries, limits.weekly),
    [daySummaries, limits.weekly],
  );

  const stats = useMemo(
    () => computeMonthStats(daySummaries, weekSummaries, todayDateKey),
    [daySummaries, weekSummaries, todayDateKey],
  );

  const displayedDays = useMemo(
    () => (hideEmptyDays ? daySummaries.filter((d) => d.count > 0) : daySummaries),
    [daySummaries, hideEmptyDays],
  );

  const stepMonth = (delta: number) => {
    setExpandedKey(null);
    setCursor((prev) => {
      const next = new Date(prev.year, prev.month + delta, 1);
      return { year: next.getFullYear(), month: next.getMonth() };
    });
  };

  const monthlyOver = limits.monthly > 0 && stats.totalSpent > limits.monthly;
  const monthlyPct =
    limits.monthly > 0 ? Math.round((stats.totalSpent / limits.monthly) * 100) : 0;

  return (
    <div className="space-y-6">
      {/* Header row with Month stepper + Category filter + Daily/Weeks toggle */}
      <div className="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
        <div className="flex items-center gap-3">
          <div className="flex items-center gap-1">
            <button
              type="button"
              onClick={() => stepMonth(-1)}
              aria-label="Previous month"
              className="flex h-10 w-10 items-center justify-center rounded-xl border transition-colors hover:bg-[var(--fl-surface-muted)]"
              style={{
                backgroundColor: 'var(--fl-surface)',
                borderColor: 'var(--fl-border)',
                color: 'var(--fl-text-secondary)',
              }}
            >
              <ChevronLeft className="h-4 w-4" />
            </button>
            <button
              type="button"
              onClick={() => stepMonth(1)}
              aria-label="Next month"
              className="flex h-10 w-10 items-center justify-center rounded-xl border transition-colors hover:bg-[var(--fl-surface-muted)]"
              style={{
                backgroundColor: 'var(--fl-surface)',
                borderColor: 'var(--fl-border)',
                color: 'var(--fl-text-secondary)',
              }}
            >
              <ChevronRight className="h-4 w-4" />
            </button>
          </div>

          <div>
            <h1
              className="text-2xl font-bold tracking-tight sm:text-3xl"
              style={{ color: 'var(--fl-text-primary)' }}
            >
              {formatMonthHeading(cursor.year, cursor.month)}
            </h1>
            <p className="text-xs sm:text-sm" style={{ color: 'var(--fl-text-secondary)' }}>
              {stats.expenseCount} {stats.expenseCount === 1 ? 'expense' : 'expenses'}
              {categoryFilter !== 'all' && ` · ${CATEGORY_META[categoryFilter].label} only`}
            </p>
          </div>
        </div>

        <div className="flex items-center justify-between gap-2 sm:justify-start sm:gap-2.5">
          <CategoryFilterBar value={categoryFilter} onChange={onChangeCategoryFilter} />

          {/* Daily vs Weeks Segmented Control */}
          <div
            role="group"
            aria-label="Month table grouping"
            className="inline-flex shrink-0 items-center gap-0.5 rounded-xl border p-0.5 sm:gap-1 sm:p-1"
            style={{
              backgroundColor: 'var(--fl-surface-subtle)',
              borderColor: 'var(--fl-border)',
            }}
          >
            <button
              type="button"
              aria-pressed={grouping === 'daily'}
              onClick={() => {
                setGrouping('daily');
                setExpandedKey(null);
              }}
              className="min-h-[34px] rounded-lg px-2.5 py-1 text-xs font-semibold whitespace-nowrap shrink-0 transition-colors sm:min-h-[36px] sm:px-3 sm:py-1.5 sm:text-sm"
              style={{
                backgroundColor: grouping === 'daily' ? 'var(--fl-accent)' : 'transparent',
                color: grouping === 'daily' ? 'var(--fl-on-accent)' : 'var(--fl-text-secondary)',
              }}
            >
              Daily
            </button>
            <button
              type="button"
              aria-pressed={grouping === 'weeks'}
              onClick={() => {
                setGrouping('weeks');
                setExpandedKey(null);
              }}
              className="min-h-[34px] rounded-lg px-2.5 py-1 text-xs font-semibold whitespace-nowrap shrink-0 transition-colors sm:min-h-[36px] sm:px-3 sm:py-1.5 sm:text-sm"
              style={{
                backgroundColor: grouping === 'weeks' ? 'var(--fl-accent)' : 'transparent',
                color: grouping === 'weeks' ? 'var(--fl-on-accent)' : 'var(--fl-text-secondary)',
              }}
            >
              Weeks
            </button>
          </div>
        </div>
      </div>

      {/* Top Stats Strip */}
      <section
        aria-label="Monthly statistics"
        className="grid grid-cols-2 gap-px overflow-hidden rounded-2xl border lg:grid-cols-4"
        style={{
          backgroundColor: 'var(--fl-border)',
          borderColor: 'var(--fl-border)',
        }}
      >
        <div className="p-4 sm:p-5" style={{ backgroundColor: 'var(--fl-surface)' }}>
          <p className="text-xs font-medium" style={{ color: 'var(--fl-text-muted)' }}>
            Month Total
          </p>
          <p
            className="font-mono-num mt-1.5 text-lg font-bold whitespace-nowrap sm:text-2xl"
            style={{ color: monthlyOver ? 'var(--fl-danger)' : 'var(--fl-text-primary)' }}
          >
            {formatCurrency(stats.totalSpent, currency)}
          </p>
          <p className="font-mono-num mt-1 text-xs" style={{ color: 'var(--fl-text-secondary)' }}>
            {monthlyPct}% of {formatCurrency(limits.monthly, currency, true)} limit
          </p>
        </div>

        <div className="p-4 sm:p-5" style={{ backgroundColor: 'var(--fl-surface)' }}>
          <p className="text-xs font-medium" style={{ color: 'var(--fl-text-muted)' }}>
            {grouping === 'weeks' ? 'Average / Week' : 'Daily Average'}
          </p>
          <p
            className="font-mono-num mt-1.5 text-lg font-bold whitespace-nowrap sm:text-2xl"
            style={{ color: 'var(--fl-text-primary)' }}
          >
            {grouping === 'weeks'
              ? formatCurrency(
                  weekSummaries.length > 0 ? stats.totalSpent / weekSummaries.length : 0,
                  currency,
                )
              : formatCurrency(stats.averagePerActiveDay, currency)}
          </p>
          <p className="mt-1 text-xs" style={{ color: 'var(--fl-text-secondary)' }}>
            {grouping === 'weeks'
              ? `Across ${weekSummaries.length} weeks`
              : 'On active spending days'}
          </p>
        </div>

        <div className="p-4 sm:p-5" style={{ backgroundColor: 'var(--fl-surface)' }}>
          <p className="text-xs font-medium" style={{ color: 'var(--fl-text-muted)' }}>
            {grouping === 'weeks' ? 'Weeks Over Limit' : 'Days Over Limit'}
          </p>
          <p
            className="font-mono-num mt-1.5 text-lg font-bold whitespace-nowrap sm:text-2xl"
            style={{
              color:
                (grouping === 'weeks' ? stats.weeksOverLimit : stats.daysOverLimit) > 0
                  ? 'var(--fl-danger)'
                  : 'var(--fl-success)',
            }}
          >
            {grouping === 'weeks' ? stats.weeksOverLimit : stats.daysOverLimit}
          </p>
          <p className="font-mono-num mt-1 text-xs" style={{ color: 'var(--fl-text-secondary)' }}>
            Limit {formatCurrency(grouping === 'weeks' ? limits.weekly : limits.daily, currency)}
          </p>
        </div>

        <div className="p-4 sm:p-5" style={{ backgroundColor: 'var(--fl-surface)' }}>
          <p className="text-xs font-medium" style={{ color: 'var(--fl-text-muted)' }}>
            {grouping === 'weeks' ? 'Highest Week' : 'Highest Day'}
          </p>
          <p
            className="font-mono-num mt-1.5 text-lg font-bold whitespace-nowrap sm:text-2xl"
            style={{ color: 'var(--fl-text-primary)' }}
          >
            {grouping === 'weeks'
              ? stats.highestWeek
                ? formatCurrency(stats.highestWeek.total, currency)
                : formatCurrency(0, currency)
              : stats.highestDay
                ? formatCurrency(stats.highestDay.total, currency)
                : formatCurrency(0, currency)}
          </p>
          <p className="mt-1 text-xs" style={{ color: 'var(--fl-text-secondary)' }}>
            {grouping === 'weeks'
              ? stats.highestWeek
                ? `${stats.highestWeek.label} · ${stats.highestWeek.rangeLabel}`
                : 'No entries'
              : stats.highestDay
                ? `${stats.highestDay.weekdayShort}, ${formatShortDate(stats.highestDay.date)}`
                : 'No entries'}
          </p>
        </div>
      </section>

      {/* Main Breakdown Table (Daily or Weeks-Only) */}
      <section
        aria-label={grouping === 'weeks' ? 'Weekly spending breakdown' : 'Daily spending breakdown'}
        className="rounded-2xl border p-5 sm:p-6"
        style={{
          backgroundColor: 'var(--fl-surface)',
          borderColor: 'var(--fl-border)',
        }}
      >
        <div className="flex flex-wrap items-center justify-between gap-3 pb-4">
          <div>
            <h2
              className="text-base font-bold tracking-tight sm:text-lg"
              style={{ color: 'var(--fl-text-primary)' }}
            >
              {grouping === 'weeks' ? 'Weekly Breakdown' : 'Daily Breakdown'}
            </h2>
            <p className="text-xs sm:text-sm" style={{ color: 'var(--fl-text-muted)' }}>
              {grouping === 'weeks'
                ? 'Select a week row to inspect individual expenses'
                : 'Select any day with expenses to inspect line items'}
            </p>
          </div>

          {grouping === 'daily' && (
            <label
              className="inline-flex cursor-pointer items-center gap-2 text-xs font-medium sm:text-sm"
              style={{ color: 'var(--fl-text-secondary)' }}
            >
              <input
                type="checkbox"
                checked={hideEmptyDays}
                onChange={(e) => setHideEmptyDays(e.target.checked)}
                className="h-4 w-4 rounded accent-[var(--fl-accent)]"
              />
              Hide zero-spend days
            </label>
          )}
        </div>

        <div className="overflow-x-auto border-t" style={{ borderColor: 'var(--fl-border)' }}>
          {grouping === 'daily' ? (
            <table className="w-full border-collapse text-left" data-testid="month-daily-table">
              <thead>
                <tr
                  className="border-b text-xs font-medium"
                  style={{ borderColor: 'var(--fl-border)', color: 'var(--fl-text-muted)' }}
                >
                  <th className="py-3 pr-3 font-medium">Day</th>
                  <th className="py-3 px-3 font-medium">Entries</th>
                  <th className="hidden py-3 px-3 font-medium sm:table-cell">Daily Limit Progress</th>
                  <th className="py-3 pl-3 text-right font-medium">Total</th>
                </tr>
              </thead>
              <tbody>
                {displayedDays.length === 0 ? (
                  <tr>
                    <td
                      colSpan={4}
                      className="py-8 text-center text-sm"
                      style={{ color: 'var(--fl-text-muted)' }}
                    >
                      No spending recorded in this month for the active filter.
                    </td>
                  </tr>
                ) : (
                  displayedDays.map((day) => {
                    const isExpanded = expandedKey === day.date;
                    const isToday = day.date === todayDateKey;
                    const pctWidth = Math.min(100, day.percentOfLimit);
                    return (
                      <Fragment key={day.date}>
                        <tr
                          className="border-b transition-colors hover:bg-[var(--fl-surface-subtle)]"
                          style={{ borderColor: 'var(--fl-border)' }}
                        >
                          <td className="py-2.5 pr-3">
                            <button
                              type="button"
                              disabled={day.count === 0}
                              onClick={() => setExpandedKey(isExpanded ? null : day.date)}
                              aria-expanded={day.count > 0 ? isExpanded : undefined}
                              className="flex items-center gap-2 text-left disabled:cursor-default"
                            >
                              <span className="w-4 shrink-0" style={{ color: 'var(--fl-text-muted)' }}>
                                {day.count > 0 ? (
                                  isExpanded ? (
                                    <ChevronUp className="h-4 w-4" />
                                  ) : (
                                    <ChevronDown className="h-4 w-4" />
                                  )
                                ) : null}
                              </span>
                              <span
                                className="font-mono-num text-sm font-semibold"
                                style={{
                                  color: isToday ? 'var(--fl-accent)' : 'var(--fl-text-primary)',
                                }}
                              >
                                {formatShortDate(day.date)}
                              </span>
                              <span className="text-xs" style={{ color: 'var(--fl-text-muted)' }}>
                                {day.weekdayShort}
                                {isToday ? ' · Today' : ''}
                              </span>
                            </button>
                          </td>

                          <td className="py-2.5 px-3 text-xs sm:text-sm" style={{ color: 'var(--fl-text-secondary)' }}>
                            {day.count === 0 ? (
                              <span style={{ color: 'var(--fl-text-muted)' }}>—</span>
                            ) : (
                              <span>
                                {day.count} {day.count === 1 ? 'item' : 'items'}
                              </span>
                            )}
                          </td>

                          <td className="hidden py-2.5 px-3 sm:table-cell">
                            <div className="flex items-center gap-3">
                              <div
                                className="h-1.5 w-28 overflow-hidden rounded-full"
                                style={{ backgroundColor: 'var(--fl-surface-muted)' }}
                              >
                                {day.total > 0 && (
                                  <div
                                    className="h-full rounded-full"
                                    style={{
                                      width: `${pctWidth}%`,
                                      backgroundColor: day.overLimit
                                        ? 'var(--fl-danger)'
                                        : 'var(--fl-accent)',
                                    }}
                                  />
                                )}
                              </div>
                              <span
                                className="font-mono-num text-xs"
                                style={{
                                  color: day.overLimit ? 'var(--fl-danger)' : 'var(--fl-text-muted)',
                                }}
                              >
                                {day.total > 0
                                  ? day.overLimit
                                    ? 'Over limit'
                                    : `${day.percentOfLimit}%`
                                  : ''}
                              </span>
                            </div>
                          </td>

                          <td
                            className="font-mono-num py-2.5 pl-3 text-right text-sm font-semibold"
                            style={{
                              color: day.overLimit
                                ? 'var(--fl-danger)'
                                : day.total > 0
                                  ? 'var(--fl-text-primary)'
                                  : 'var(--fl-text-muted)',
                            }}
                          >
                            {formatCurrency(day.total, currency)}
                          </td>
                        </tr>

                        {isExpanded && day.expenses.length > 0 && (
                          <tr
                            className="border-b"
                            style={{
                              backgroundColor: 'var(--fl-surface-subtle)',
                              borderColor: 'var(--fl-border)',
                            }}
                          >
                            <td colSpan={4} className="px-4 py-3 sm:px-9">
                              <ul className="divide-y" style={{ borderColor: 'var(--fl-border)' }}>
                                {day.expenses.map((exp) => (
                                  <li
                                    key={exp.id}
                                    className="flex items-center justify-between gap-3 py-2 first:pt-0 last:pb-0"
                                    style={{ borderColor: 'var(--fl-border)' }}
                                  >
                                    <div className="min-w-0">
                                      <span
                                        className="text-sm font-medium"
                                        style={{ color: 'var(--fl-text-primary)' }}
                                      >
                                        {exp.name}
                                      </span>
                                      <span
                                        className="ml-2 text-xs"
                                        style={{ color: 'var(--fl-text-muted)' }}
                                      >
                                        · {CATEGORY_META[exp.category].label}
                                      </span>
                                    </div>
                                    <div className="flex items-center gap-2 shrink-0">
                                      <span
                                        className="font-mono-num text-sm font-semibold"
                                        style={{ color: 'var(--fl-text-primary)' }}
                                      >
                                        {formatCurrency(exp.amount, currency)}
                                      </span>
                                      <button
                                        type="button"
                                        onClick={() => onDeleteExpense(exp.id)}
                                        aria-label={`Delete '${exp.name}'`}
                                        className="inline-flex h-8 w-8 items-center justify-center rounded-lg transition-colors hover:bg-[var(--fl-surface-muted)]"
                                        style={{ color: 'var(--fl-text-muted)' }}
                                      >
                                        <Trash2 className="h-3.5 w-3.5" />
                                      </button>
                                    </div>
                                  </li>
                                ))}
                              </ul>
                            </td>
                          </tr>
                        )}
                      </Fragment>
                    );
                  })
                )}
              </tbody>
            </table>
          ) : (
            <table className="w-full border-collapse text-left" data-testid="month-weeks-table">
              <thead>
                <tr
                  className="border-b text-xs font-medium"
                  style={{ borderColor: 'var(--fl-border)', color: 'var(--fl-text-muted)' }}
                >
                  <th className="py-3 pr-3 font-medium">Week</th>
                  <th className="py-3 px-3 font-medium">Entries</th>
                  <th className="hidden py-3 px-3 font-medium sm:table-cell">Weekly Limit Progress</th>
                  <th className="py-3 pl-3 text-right font-medium">Total</th>
                </tr>
              </thead>
              <tbody>
                {weekSummaries.map((week) => {
                  const key = `week-${week.weekIndex}`;
                  const isExpanded = expandedKey === key;
                  const pctWidth = Math.min(100, week.percentOfLimit);
                  const weekExpenses = week.days.flatMap((d) => d.expenses);

                  return (
                    <Fragment key={key}>
                      <tr
                        className="border-b transition-colors hover:bg-[var(--fl-surface-subtle)]"
                        style={{ borderColor: 'var(--fl-border)' }}
                      >
                        <td className="py-3 pr-3">
                          <button
                            type="button"
                            disabled={week.count === 0}
                            onClick={() => setExpandedKey(isExpanded ? null : key)}
                            aria-expanded={week.count > 0 ? isExpanded : undefined}
                            className="flex items-center gap-2 text-left disabled:cursor-default"
                          >
                            <span className="w-4 shrink-0" style={{ color: 'var(--fl-text-muted)' }}>
                              {week.count > 0 ? (
                                isExpanded ? (
                                  <ChevronUp className="h-4 w-4" />
                                ) : (
                                  <ChevronDown className="h-4 w-4" />
                                )
                              ) : null}
                            </span>
                            <span
                              className="text-sm font-semibold"
                              style={{ color: 'var(--fl-text-primary)' }}
                            >
                              {week.label}
                            </span>
                            <span
                              className="font-mono-num text-xs"
                              style={{ color: 'var(--fl-text-muted)' }}
                            >
                              {week.rangeLabel}
                            </span>
                          </button>
                        </td>

                        <td className="py-3 px-3 text-xs sm:text-sm" style={{ color: 'var(--fl-text-secondary)' }}>
                          {week.count === 0 ? (
                            <span style={{ color: 'var(--fl-text-muted)' }}>—</span>
                          ) : (
                            <span>
                              {week.count} {week.count === 1 ? 'item' : 'items'}
                            </span>
                          )}
                        </td>

                        <td className="hidden py-3 px-3 sm:table-cell">
                          <div className="flex items-center gap-3">
                            <div
                              className="h-1.5 w-28 overflow-hidden rounded-full"
                              style={{ backgroundColor: 'var(--fl-surface-muted)' }}
                            >
                              {week.total > 0 && (
                                <div
                                  className="h-full rounded-full"
                                  style={{
                                    width: `${pctWidth}%`,
                                    backgroundColor: week.overLimit
                                      ? 'var(--fl-danger)'
                                      : 'var(--fl-accent)',
                                  }}
                                />
                              )}
                            </div>
                            <span
                              className="font-mono-num text-xs"
                              style={{
                                color: week.overLimit ? 'var(--fl-danger)' : 'var(--fl-text-muted)',
                              }}
                            >
                              {week.total > 0
                                ? week.overLimit
                                  ? 'Over limit'
                                  : `${week.percentOfLimit}%`
                                : ''}
                            </span>
                          </div>
                        </td>

                        <td
                          className="font-mono-num py-3 pl-3 text-right text-sm font-semibold"
                          style={{
                            color: week.overLimit
                              ? 'var(--fl-danger)'
                              : week.total > 0
                                ? 'var(--fl-text-primary)'
                                : 'var(--fl-text-muted)',
                          }}
                        >
                          {formatCurrency(week.total, currency)}
                        </td>
                      </tr>

                      {isExpanded && weekExpenses.length > 0 && (
                        <tr
                          className="border-b"
                          style={{
                            backgroundColor: 'var(--fl-surface-subtle)',
                            borderColor: 'var(--fl-border)',
                          }}
                        >
                          <td colSpan={4} className="px-4 py-3 sm:px-9">
                            <ul className="divide-y" style={{ borderColor: 'var(--fl-border)' }}>
                              {weekExpenses.map((exp) => (
                                <li
                                  key={exp.id}
                                  className="flex items-center justify-between gap-3 py-2 first:pt-0 last:pb-0"
                                  style={{ borderColor: 'var(--fl-border)' }}
                                >
                                  <div className="min-w-0">
                                    <span
                                      className="text-sm font-medium"
                                      style={{ color: 'var(--fl-text-primary)' }}
                                    >
                                      {exp.name}
                                    </span>
                                    <span
                                      className="ml-2 text-xs"
                                      style={{ color: 'var(--fl-text-muted)' }}
                                    >
                                      · {formatShortDate(exp.date)} · {CATEGORY_META[exp.category].label}
                                    </span>
                                  </div>
                                  <div className="flex items-center gap-2 shrink-0">
                                    <span
                                      className="font-mono-num text-sm font-semibold"
                                      style={{ color: 'var(--fl-text-primary)' }}
                                    >
                                      {formatCurrency(exp.amount, currency)}
                                    </span>
                                    <button
                                      type="button"
                                      onClick={() => onDeleteExpense(exp.id)}
                                      aria-label={`Delete '${exp.name}'`}
                                      className="inline-flex h-8 w-8 items-center justify-center rounded-lg transition-colors hover:bg-[var(--fl-surface-muted)]"
                                      style={{ color: 'var(--fl-text-muted)' }}
                                    >
                                      <Trash2 className="h-3.5 w-3.5" />
                                    </button>
                                  </div>
                                </li>
                              ))}
                            </ul>
                          </td>
                        </tr>
                      )}
                    </Fragment>
                  );
                })}
              </tbody>
            </table>
          )}
        </div>
      </section>
    </div>
  );
}
