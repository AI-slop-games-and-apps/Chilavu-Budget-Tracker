import { useMemo, useState } from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import {
  buildAnalysisSeries,
  CATEGORY_META,
  computeCategoryShares,
  formatCurrency,
  formatMonthHeading,
  formatShortDate,
  getMonthDateKeys,
  getWeekDates,
  type AnalysisPeriod,
  type CurrencyCode,
  type Expense,
  type ExpenseCategory,
  type SpendingLimits,
} from '../utils/expenses';
import { AnalysisLineChart } from './AnalysisLineChart';

interface AnalysisViewProps {
  expenses: Expense[];
  limits: SpendingLimits;
  currency: CurrencyCode;
  todayDateKey: string;
  effectiveDark: boolean;
}

export function AnalysisView({
  expenses,
  limits,
  currency,
  todayDateKey,
  effectiveDark,
}: AnalysisViewProps) {
  const [period, setPeriod] = useState<AnalysisPeriod>('month');
  const [weekOffset, setWeekOffset] = useState(0);

  const initialMonth = useMemo(() => {
    const [y, m] = todayDateKey.split('-').map(Number);
    return { year: y, month: m - 1 };
  }, [todayDateKey]);

  const [monthCursor, setMonthCursor] = useState(initialMonth);

  const dates = useMemo(() => {
    if (period === 'week') {
      return getWeekDates(todayDateKey, weekOffset);
    }
    return getMonthDateKeys(monthCursor.year, monthCursor.month);
  }, [period, todayDateKey, weekOffset, monthCursor.year, monthCursor.month]);

  const series = useMemo(
    () => buildAnalysisSeries(expenses, dates),
    [expenses, dates],
  );

  const shares = useMemo(
    () =>
      computeCategoryShares({
        food: series.totals.food,
        travel: series.totals.travel,
        others: series.totals.others,
      }),
    [series.totals.food, series.totals.travel, series.totals.others],
  );

  const periodLabel = useMemo(() => {
    if (period === 'week' && dates.length === 7) {
      return `${formatShortDate(dates[0])} – ${formatShortDate(dates[6])}`;
    }
    return formatMonthHeading(monthCursor.year, monthCursor.month);
  }, [period, dates, monthCursor.year, monthCursor.month]);

  const stepPeriod = (delta: number) => {
    if (period === 'week') {
      setWeekOffset((prev) => prev + delta);
    } else {
      setMonthCursor((prev) => {
        const next = new Date(prev.year, prev.month + delta, 1);
        return { year: next.getFullYear(), month: next.getMonth() };
      });
    }
  };

  const resetCurrentPeriod = () => {
    if (period === 'week') {
      setWeekOffset(0);
    } else {
      setMonthCursor(initialMonth);
    }
  };

  const isCurrentPeriod =
    period === 'week'
      ? weekOffset === 0
      : monthCursor.year === initialMonth.year && monthCursor.month === initialMonth.month;

  const activeLimit = period === 'week' ? limits.weekly : limits.monthly;
  const overLimit = activeLimit > 0 && series.totals.total > activeLimit;
  const limitPct = activeLimit > 0 ? Math.round((series.totals.total / activeLimit) * 100) : 0;

  // Determine top spending category for the period
  const topCategory: ExpenseCategory | null = useMemo(() => {
    const entries: Array<[ExpenseCategory, number]> = [
      ['food', series.totals.food],
      ['travel', series.totals.travel],
      ['others', series.totals.others],
    ];
    entries.sort((a, b) => b[1] - a[1]);
    return entries[0][1] > 0 ? entries[0][0] : null;
  }, [series.totals.food, series.totals.travel, series.totals.others]);

  const categoryPeak = (cat: ExpenseCategory) => {
    let maxVal = 0;
    let peakLabel = '—';
    for (const pt of series.points) {
      if (pt[cat] > maxVal) {
        maxVal = pt[cat];
        peakLabel = formatShortDate(pt.date);
      }
    }
    return { maxVal, peakLabel };
  };

  const rows: Array<{
    key: 'total' | ExpenseCategory;
    label: string;
    color: string;
    total: number;
    share: string;
    dailyAvg: number;
    peakAmount: number;
    peakLabel: string;
  }> = [
    {
      key: 'total',
      label: 'Total Spending',
      color: 'var(--fl-text-primary)',
      total: series.totals.total,
      share: series.totals.total > 0 ? '100%' : '0%',
      dailyAvg: series.averages.total,
      peakAmount: series.peakDay?.total ?? 0,
      peakLabel: series.peakDay ? formatShortDate(series.peakDay.date) : '—',
    },
    ...(['food', 'travel', 'others'] as ExpenseCategory[]).map((cat) => {
      const peak = categoryPeak(cat);
      const color =
        cat === 'others'
          ? effectiveDark
            ? '#C084FC'
            : '#7C3AED'
          : effectiveDark
            ? CATEGORY_META[cat].colorDark
            : CATEGORY_META[cat].colorLight;
      return {
        key: cat,
        label: CATEGORY_META[cat].label,
        color,
        total: series.totals[cat],
        share: `${shares[cat]}%`,
        dailyAvg: series.averages[cat],
        peakAmount: peak.maxVal,
        peakLabel: peak.peakLabel,
      };
    }),
  ];

  return (
    <div className="space-y-6">
      {/* Top Bar of Analysis Page: Heading + Period Switch (Month / Week) + Period Stepper */}
      <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1
            className="text-2xl font-bold tracking-tight sm:text-3xl"
            style={{ color: 'var(--fl-text-primary)' }}
          >
            Spending Analysis
          </h1>
          <p className="mt-0.5 text-sm" style={{ color: 'var(--fl-text-secondary)' }}>
            {periodLabel}
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          {/* Month / Week Switcher */}
          <div
            role="group"
            aria-label="Analysis timeframe"
            className="inline-flex items-center gap-1 rounded-xl border p-1"
            style={{
              backgroundColor: 'var(--fl-surface-subtle)',
              borderColor: 'var(--fl-border)',
            }}
          >
            <button
              type="button"
              aria-pressed={period === 'week'}
              onClick={() => setPeriod('week')}
              className="min-h-[36px] rounded-lg px-3.5 py-1.5 text-xs font-semibold whitespace-nowrap shrink-0 transition-colors sm:text-sm"
              style={{
                backgroundColor: period === 'week' ? 'var(--fl-accent)' : 'transparent',
                color: period === 'week' ? 'var(--fl-on-accent)' : 'var(--fl-text-secondary)',
              }}
            >
              Week
            </button>
            <button
              type="button"
              aria-pressed={period === 'month'}
              onClick={() => setPeriod('month')}
              className="min-h-[36px] rounded-lg px-3.5 py-1.5 text-xs font-semibold whitespace-nowrap shrink-0 transition-colors sm:text-sm"
              style={{
                backgroundColor: period === 'month' ? 'var(--fl-accent)' : 'transparent',
                color: period === 'month' ? 'var(--fl-on-accent)' : 'var(--fl-text-secondary)',
              }}
            >
              Month
            </button>
          </div>

          {/* Period Navigation Stepper */}
          <div className="flex items-center gap-1">
            <button
              type="button"
              onClick={() => stepPeriod(-1)}
              aria-label={period === 'week' ? 'Previous week' : 'Previous month'}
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
              onClick={resetCurrentPeriod}
              disabled={isCurrentPeriod}
              className="h-10 rounded-xl border px-3 text-xs font-semibold whitespace-nowrap transition-colors disabled:opacity-45 hover:bg-[var(--fl-surface-muted)]"
              style={{
                backgroundColor: 'var(--fl-surface)',
                borderColor: 'var(--fl-border)',
                color: 'var(--fl-text-primary)',
              }}
            >
              {period === 'week' ? 'This Week' : 'This Month'}
            </button>
            <button
              type="button"
              onClick={() => stepPeriod(1)}
              aria-label={period === 'week' ? 'Next week' : 'Next month'}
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
        </div>
      </div>

      {/* Top 4-column Summary Strip */}
      <section
        aria-label="Analysis period summary"
        className="grid grid-cols-2 gap-px overflow-hidden rounded-2xl border lg:grid-cols-4"
        style={{
          backgroundColor: 'var(--fl-border)',
          borderColor: 'var(--fl-border)',
        }}
      >
        <div className="p-4 sm:p-5" style={{ backgroundColor: 'var(--fl-surface)' }}>
          <p className="text-xs font-medium" style={{ color: 'var(--fl-text-muted)' }}>
            {period === 'week' ? 'Week Total' : 'Month Total'}
          </p>
          <p
            className="font-mono-num mt-1.5 text-xl font-bold whitespace-nowrap sm:text-2xl"
            style={{ color: overLimit ? 'var(--fl-danger)' : 'var(--fl-text-primary)' }}
          >
            {formatCurrency(series.totals.total, currency)}
          </p>
          <p className="font-mono-num mt-1 text-xs" style={{ color: 'var(--fl-text-secondary)' }}>
            {limitPct}% of {formatCurrency(activeLimit, currency, true)} limit
          </p>
        </div>

        <div className="p-4 sm:p-5" style={{ backgroundColor: 'var(--fl-surface)' }}>
          <p className="text-xs font-medium" style={{ color: 'var(--fl-text-muted)' }}>
            Daily Average
          </p>
          <p
            className="font-mono-num mt-1.5 text-xl font-bold whitespace-nowrap sm:text-2xl"
            style={{ color: 'var(--fl-text-primary)' }}
          >
            {formatCurrency(series.averages.total, currency)}
          </p>
          <p className="mt-1 text-xs" style={{ color: 'var(--fl-text-secondary)' }}>
            Across {series.points.length} days
          </p>
        </div>

        <div className="p-4 sm:p-5" style={{ backgroundColor: 'var(--fl-surface)' }}>
          <p className="text-xs font-medium" style={{ color: 'var(--fl-text-muted)' }}>
            Peak Day
          </p>
          <p
            className="font-mono-num mt-1.5 text-xl font-bold whitespace-nowrap sm:text-2xl"
            style={{ color: 'var(--fl-text-primary)' }}
          >
            {formatCurrency(series.peakDay?.total ?? 0, currency)}
          </p>
          <p className="mt-1 text-xs" style={{ color: 'var(--fl-text-secondary)' }}>
            {series.peakDay ? series.peakDay.fullLabel : 'No spending yet'}
          </p>
        </div>

        <div className="p-4 sm:p-5" style={{ backgroundColor: 'var(--fl-surface)' }}>
          <p className="text-xs font-medium" style={{ color: 'var(--fl-text-muted)' }}>
            Top Category
          </p>
          <p
            className="font-display mt-1.5 text-xl font-bold sm:text-2xl"
            style={{ color: 'var(--fl-text-primary)' }}
          >
            {topCategory ? CATEGORY_META[topCategory].label : 'None'}
          </p>
          <p className="font-mono-num mt-1 text-xs" style={{ color: 'var(--fl-text-secondary)' }}>
            {topCategory
              ? `${formatCurrency(series.totals[topCategory], currency)} (${shares[topCategory]}%)`
              : 'No entries in range'}
          </p>
        </div>
      </section>

      {/* Unified Multi-Line Graph (Total at top + Category lines below) */}
      <AnalysisLineChart
        points={series.points}
        period={period}
        periodLabel={periodLabel}
        dailyLimit={limits.daily}
        currency={currency}
        effectiveDark={effectiveDark}
        todayDateKey={todayDateKey}
      />

      {/* Clean Series Breakdown Table */}
      <section
        aria-labelledby="analysis-breakdown-heading"
        className="rounded-2xl border p-5 sm:p-6"
        style={{
          backgroundColor: 'var(--fl-surface)',
          borderColor: 'var(--fl-border)',
        }}
      >
        <h2
          id="analysis-breakdown-heading"
          className="text-base font-bold tracking-tight sm:text-lg"
          style={{ color: 'var(--fl-text-primary)' }}
        >
          Category Comparison
        </h2>
        <p className="mt-0.5 text-xs sm:text-sm" style={{ color: 'var(--fl-text-muted)' }}>
          Period totals, daily averages, and highest single-day spend per line
        </p>

        <div className="mt-4 overflow-x-auto border-t" style={{ borderColor: 'var(--fl-border)' }}>
          <table className="w-full border-collapse text-left">
            <thead>
              <tr
                className="border-b text-xs font-medium"
                style={{ borderColor: 'var(--fl-border)', color: 'var(--fl-text-muted)' }}
              >
                <th className="py-3 pr-3 font-medium">Series</th>
                <th className="py-3 px-3 text-right font-medium">Share</th>
                <th className="hidden py-3 px-3 text-right font-medium sm:table-cell">Daily Avg</th>
                <th className="hidden py-3 px-3 text-right font-medium md:table-cell">Peak Day</th>
                <th className="py-3 pl-3 text-right font-medium">Total</th>
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr
                  key={row.key}
                  className="border-b last:border-b-0 transition-colors hover:bg-[var(--fl-surface-subtle)]"
                  style={{ borderColor: 'var(--fl-border)' }}
                >
                  <td className="py-3 pr-3">
                    <span className="inline-flex items-center gap-2.5 text-sm font-semibold" style={{ color: 'var(--fl-text-primary)' }}>
                      <span
                        className="inline-block h-[3px] w-4 rounded-full shrink-0"
                        style={{ backgroundColor: row.color }}
                        aria-hidden="true"
                      />
                      {row.label}
                    </span>
                  </td>
                  <td className="font-mono-num py-3 px-3 text-right text-xs sm:text-sm" style={{ color: 'var(--fl-text-secondary)' }}>
                    {row.share}
                  </td>
                  <td className="font-mono-num hidden py-3 px-3 text-right text-sm sm:table-cell" style={{ color: 'var(--fl-text-secondary)' }}>
                    {formatCurrency(row.dailyAvg, currency)}
                  </td>
                  <td className="font-mono-num hidden py-3 px-3 text-right text-xs md:table-cell" style={{ color: 'var(--fl-text-secondary)' }}>
                    {row.peakAmount > 0
                      ? `${formatCurrency(row.peakAmount, currency)} · ${row.peakLabel}`
                      : '—'}
                  </td>
                  <td
                    className="font-mono-num py-3 pl-3 text-right text-sm font-semibold"
                    style={{ color: 'var(--fl-text-primary)' }}
                  >
                    {formatCurrency(row.total, currency)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}
