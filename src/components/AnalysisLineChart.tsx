import { useEffect, useId, useRef, useState } from 'react';
import {
  CATEGORY_META,
  formatCurrency,
  type AnalysisPeriod,
  type AnalysisPoint,
  type CurrencyCode,
} from '../utils/expenses';

type SeriesKey = 'total' | 'food' | 'travel' | 'others';

interface AnalysisLineChartProps {
  points: AnalysisPoint[];
  period: AnalysisPeriod;
  periodLabel: string;
  dailyLimit: number;
  currency: CurrencyCode;
  effectiveDark: boolean;
  todayDateKey: string;
}

export function AnalysisLineChart({
  points,
  period,
  periodLabel,
  dailyLimit,
  currency,
  effectiveDark,
  todayDateKey,
}: AnalysisLineChartProps) {
  const gradientId = useId();
  const containerRef = useRef<HTMLDivElement>(null);
  const [containerWidth, setContainerWidth] = useState(720);
  const [activeDate, setActiveDate] = useState<string | null>(null);
  const [visibleSeries, setVisibleSeries] = useState<Record<SeriesKey, boolean>>({
    total: true,
    food: true,
    travel: true,
    others: true,
  });

  useEffect(() => {
    const el = containerRef.current;
    if (!el) return;

    const updateWidth = () => {
      const next = Math.max(260, Math.floor(el.clientWidth));
      setContainerWidth((prev) => (Math.abs(prev - next) >= 2 ? next : prev));
    };

    updateWidth();

    if (typeof ResizeObserver !== 'undefined') {
      const observer = new ResizeObserver(() => updateWidth());
      observer.observe(el);
      return () => observer.disconnect();
    }

    window.addEventListener('resize', updateWidth);
    return () => window.removeEventListener('resize', updateWidth);
  }, []);

  const toggleSeries = (key: SeriesKey) => {
    setVisibleSeries((prev) => {
      const next = { ...prev, [key]: !prev[key] };
      // Ensure at least one series stays visible
      if (!next.total && !next.food && !next.travel && !next.others) {
        return prev;
      }
      return next;
    });
  };

  const seriesMeta: Array<{
    key: SeriesKey;
    label: string;
    color: string;
    strokeWidth: number;
    dashArray?: string;
  }> = [
    {
      key: 'total',
      label: 'Total',
      color: 'var(--fl-text-primary)',
      strokeWidth: 2.75,
    },
    {
      key: 'food',
      label: CATEGORY_META.food.label,
      color: effectiveDark ? CATEGORY_META.food.colorDark : CATEGORY_META.food.colorLight,
      strokeWidth: 2,
    },
    {
      key: 'travel',
      label: CATEGORY_META.travel.label,
      color: effectiveDark ? CATEGORY_META.travel.colorDark : CATEGORY_META.travel.colorLight,
      strokeWidth: 2,
    },
    {
      key: 'others',
      label: CATEGORY_META.others.label,
      color: effectiveDark ? '#C084FC' : '#7C3AED',
      strokeWidth: 2,
    },
  ];

  // Calculate Y-axis ceiling cleanly across visible series and daily limit
  let maxObserved = 0;
  for (const pt of points) {
    if (visibleSeries.total && pt.total > maxObserved) maxObserved = pt.total;
    if (visibleSeries.food && pt.food > maxObserved) maxObserved = pt.food;
    if (visibleSeries.travel && pt.travel > maxObserved) maxObserved = pt.travel;
    if (visibleSeries.others && pt.others > maxObserved) maxObserved = pt.others;
  }
  const rawMax = Math.max(maxObserved * 1.12, dailyLimit > 0 ? dailyLimit * 1.1 : 0, 50);
  const yAxisMax = Math.ceil(rawMax / 25) * 25;

  const isCompact = containerWidth < 460;
  const viewWidth = containerWidth;
  const chartHeight = isCompact ? 250 : 300;
  const topPad = 24;
  const bottomPad = isCompact ? 34 : 38;
  const leftPad = isCompact ? 36 : 52;
  const rightPad = isCompact ? 10 : 18;
  const plotWidth = Math.max(180, viewWidth - leftPad - rightPad);
  const plotHeight = chartHeight - topPad - bottomPad;

  const xForIndex = (idx: number) => {
    if (points.length <= 1) return leftPad + plotWidth / 2;
    return leftPad + (idx / (points.length - 1)) * plotWidth;
  };

  const yForValue = (val: number) => {
    const ratio = Math.max(0, Math.min(1, val / yAxisMax));
    return topPad + plotHeight * (1 - ratio);
  };

  const buildPath = (key: SeriesKey) => {
    if (points.length === 0) return '';
    return points
      .map((pt, idx) => {
        const cmd = idx === 0 ? 'M' : 'L';
        return `${cmd} ${xForIndex(idx).toFixed(1)} ${yForValue(pt[key]).toFixed(1)}`;
      })
      .join(' ');
  };

  const totalAreaPath =
    points.length > 1
      ? `${buildPath('total')} L ${xForIndex(points.length - 1).toFixed(1)} ${(topPad + plotHeight).toFixed(1)} L ${xForIndex(0).toFixed(1)} ${(topPad + plotHeight).toFixed(1)} Z`
      : '';

  const ticks = [0, Math.round(yAxisMax * 0.25), Math.round(yAxisMax * 0.5), Math.round(yAxisMax * 0.75), yAxisMax];
  const displayedTicks = isCompact ? [0, Math.round(yAxisMax * 0.5), yAxisMax] : ticks;

  const limitY = dailyLimit > 0 && dailyLimit <= yAxisMax ? yForValue(dailyLimit) : null;

  // X-axis label stride so Month labels (28-31 days) never crowd or overlap
  const shouldRenderXLabel = (idx: number, total: number) => {
    if (period === 'week') return true;
    if (idx === 0 || idx === total - 1) return true;
    const step = isCompact ? 6 : containerWidth < 760 ? 4 : 3;
    return idx % step === 0 && total - 1 - idx >= Math.ceil(step * 0.6);
  };

  const activePoint =
    points.find((p) => p.date === activeDate) ??
    points.find((p) => p.date === todayDateKey) ??
    points[points.length - 1] ??
    null;

  const activeIndex = activePoint ? points.findIndex((p) => p.date === activePoint.date) : -1;

  const handlePointerMove = (event: React.MouseEvent<SVGSVGElement>) => {
    if (points.length === 0) return;
    const rect = event.currentTarget.getBoundingClientRect();
    const relX = event.clientX - rect.left;
    const clamped = Math.max(leftPad, Math.min(viewWidth - rightPad, relX));
    const ratio = (clamped - leftPad) / Math.max(1, plotWidth);
    const nearestIdx = Math.round(ratio * (points.length - 1));
    const target = points[Math.max(0, Math.min(points.length - 1, nearestIdx))];
    if (target) setActiveDate(target.date);
  };

  return (
    <section
      aria-labelledby="analysis-line-chart-heading"
      className="rounded-2xl border p-4 sm:p-6"
      style={{
        backgroundColor: 'var(--fl-surface)',
        borderColor: 'var(--fl-border)',
      }}
    >
      <div className="flex flex-col gap-3 sm:flex-row sm:items-start sm:justify-between">
        <div>
          <h2
            id="analysis-line-chart-heading"
            className="text-base font-bold tracking-tight sm:text-lg"
            style={{ color: 'var(--fl-text-primary)' }}
          >
            Total &amp; Category Spending Trends
          </h2>
          <p className="mt-0.5 text-xs sm:text-sm" style={{ color: 'var(--fl-text-secondary)' }}>
            {periodLabel} · Total spending curve on top with Food, Travel, and Others below
          </p>
        </div>

        {/* Interactive Series Legend Toggles */}
        <div
          role="group"
          aria-label="Toggle chart lines"
          className="flex flex-wrap items-center gap-1.5"
        >
          {seriesMeta.map((series) => {
            const enabled = visibleSeries[series.key];
            return (
              <button
                key={series.key}
                type="button"
                aria-pressed={enabled}
                onClick={() => toggleSeries(series.key)}
                className="inline-flex min-h-[34px] items-center gap-2 rounded-lg border px-2.5 py-1 text-xs font-semibold whitespace-nowrap transition-opacity"
                style={{
                  backgroundColor: enabled ? 'var(--fl-surface-subtle)' : 'transparent',
                  borderColor: enabled ? 'var(--fl-border-strong)' : 'var(--fl-border)',
                  color: enabled ? 'var(--fl-text-primary)' : 'var(--fl-text-muted)',
                  opacity: enabled ? 1 : 0.55,
                }}
              >
                <span
                  className="inline-block h-[3px] w-3.5 rounded-full"
                  style={{ backgroundColor: series.color }}
                  aria-hidden="true"
                />
                {series.label}
              </button>
            );
          })}
        </div>
      </div>

      {/* Inline inspected day readout */}
      {activePoint && (
        <div
          className="mt-4 flex flex-wrap items-center justify-between gap-x-5 gap-y-1.5 border-y py-2.5 text-xs"
          style={{ borderColor: 'var(--fl-border)' }}
          data-testid="analysis-day-readout"
        >
          <span className="font-semibold" style={{ color: 'var(--fl-text-primary)' }}>
            {activePoint.fullLabel}
            {activePoint.date === todayDateKey ? ' · Today' : ''}
          </span>

          <div className="flex flex-wrap items-center gap-x-4 gap-y-1 font-mono-num">
            {seriesMeta.map((series) => (
              <span
                key={series.key}
                className="inline-flex items-center gap-1.5"
                style={{
                  color: visibleSeries[series.key] ? 'var(--fl-text-primary)' : 'var(--fl-text-muted)',
                  opacity: visibleSeries[series.key] ? 1 : 0.45,
                }}
              >
                <span
                  className="h-2 w-2 rounded-full"
                  style={{ backgroundColor: series.color }}
                  aria-hidden="true"
                />
                <span style={{ color: 'var(--fl-text-secondary)' }}>{series.label}</span>
                <span className="font-semibold">
                  {formatCurrency(activePoint[series.key], currency)}
                </span>
              </span>
            ))}
          </div>
        </div>
      )}

      {/* Responsive Unified Multi-Line SVG Graph */}
      <div ref={containerRef} className="mt-3 w-full overflow-hidden" data-testid="analysis-line-chart">
        <svg
          width={viewWidth}
          height={chartHeight}
          viewBox={`0 0 ${viewWidth} ${chartHeight}`}
          className="block w-full select-none"
          role="img"
          aria-label={`Line chart of total and category spending for ${periodLabel}`}
          onMouseMove={handlePointerMove}
          onMouseLeave={() => setActiveDate(null)}
        >
          <defs>
            <linearGradient id={gradientId} x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stopColor="var(--fl-accent)" stopOpacity={effectiveDark ? 0.18 : 0.12} />
              <stop offset="100%" stopColor="var(--fl-accent)" stopOpacity="0" />
            </linearGradient>
          </defs>

          {/* Horizontal Y grid lines & labels */}
          {displayedTicks.map((tick) => {
            const y = yForValue(tick);
            return (
              <g key={tick}>
                <line
                  x1={leftPad}
                  x2={viewWidth - rightPad}
                  y1={y}
                  y2={y}
                  stroke="var(--fl-border)"
                  strokeWidth="1"
                />
                <text
                  x={leftPad - 8}
                  y={y + 3.5}
                  textAnchor="end"
                  fontSize={isCompact ? 9.5 : 11}
                  fontFamily="var(--font-mono)"
                  fill="var(--fl-text-muted)"
                >
                  {tick}
                </text>
              </g>
            );
          })}

          {/* Subtle Daily Limit Dashed Guide */}
          {limitY !== null && (
            <g>
              <line
                x1={leftPad}
                x2={viewWidth - rightPad}
                y1={limitY}
                y2={limitY}
                stroke="var(--fl-warning)"
                strokeWidth="1.5"
                strokeDasharray="5 4"
                opacity="0.8"
              />
              <text
                x={viewWidth - rightPad}
                y={Math.max(12, limitY - 5)}
                textAnchor="end"
                fontSize={isCompact ? 9 : 10}
                fontWeight="600"
                fontFamily="var(--font-mono)"
                fill="var(--fl-warning)"
              >
                Daily limit · {formatCurrency(dailyLimit, currency, true)}
              </text>
            </g>
          )}

          {/* Soft area wash under Total line so Total clearly caps the categories below */}
          {visibleSeries.total && totalAreaPath && (
            <path d={totalAreaPath} fill={`url(#${gradientId})`} />
          )}

          {/* Active vertical hover/selection guide */}
          {activeIndex >= 0 && (
            <line
              x1={xForIndex(activeIndex)}
              x2={xForIndex(activeIndex)}
              y1={topPad}
              y2={topPad + plotHeight}
              stroke="var(--fl-border-strong)"
              strokeWidth="1"
              strokeDasharray="3 3"
            />
          )}

          {/* Category lines drawn first (underneath), then Total line drawn last on top */}
          {(['others', 'travel', 'food', 'total'] as SeriesKey[]).map((key) => {
            if (!visibleSeries[key]) return null;
            const meta = seriesMeta.find((s) => s.key === key)!;
            const pathD = buildPath(key);
            return (
              <g key={key} data-series={key}>
                <path
                  d={pathD}
                  fill="none"
                  stroke={meta.color}
                  strokeWidth={meta.strokeWidth}
                  strokeLinecap="round"
                  strokeLinejoin="round"
                />

                {/* Point markers (always on Week view, or on non-zero/active points in Month view) */}
                {points.map((pt, idx) => {
                  const isActivePt = idx === activeIndex;
                  const showDot = period === 'week' || isActivePt || (pt[key] > 0 && !isCompact);
                  if (!showDot) return null;
                  const cx = xForIndex(idx);
                  const cy = yForValue(pt[key]);
                  const radius = isActivePt ? (key === 'total' ? 5 : 4.2) : key === 'total' ? 3.2 : 2.5;
                  return (
                    <circle
                      key={`${key}-${pt.date}`}
                      cx={cx}
                      cy={cy}
                      r={radius}
                      fill="var(--fl-surface)"
                      stroke={meta.color}
                      strokeWidth={isActivePt ? 2.5 : 1.8}
                    />
                  );
                })}
              </g>
            );
          })}

          {/* Invisible tap columns for touch/click selection of each day */}
          {points.map((pt, idx) => {
            const x = xForIndex(idx);
            const step = points.length > 1 ? plotWidth / (points.length - 1) : plotWidth;
            return (
              <rect
                key={`hit-${pt.date}`}
                x={Math.max(leftPad, x - step / 2)}
                y={topPad}
                width={step}
                height={plotHeight + bottomPad}
                fill="transparent"
                className="cursor-pointer"
                onClick={() => setActiveDate(pt.date)}
              />
            );
          })}

          {/* X-axis Day Labels */}
          {points.map((pt, idx) => {
            if (!shouldRenderXLabel(idx, points.length)) return null;
            const cx = xForIndex(idx);
            const isToday = pt.date === todayDateKey;
            const isActivePt = idx === activeIndex;
            const textAnchor =
              idx === 0 ? 'start' : idx === points.length - 1 ? 'end' : 'middle';

            return period === 'week' ? (
              <g key={`x-${pt.date}`}>
                <text
                  x={cx}
                  y={chartHeight - 16}
                  textAnchor={textAnchor}
                  fontSize={isCompact ? 9.5 : 11}
                  fontWeight={isToday || isActivePt ? '700' : '500'}
                  fill={isToday ? 'var(--fl-accent)' : 'var(--fl-text-secondary)'}
                >
                  {pt.shortLabel}
                </text>
                <text
                  x={cx}
                  y={chartHeight - 3}
                  textAnchor={textAnchor}
                  fontSize={isCompact ? 9 : 10}
                  fontFamily="var(--font-mono)"
                  fill={isToday ? 'var(--fl-accent)' : 'var(--fl-text-muted)'}
                >
                  {pt.dayOfMonth}
                </text>
              </g>
            ) : (
              <text
                key={`x-${pt.date}`}
                x={cx}
                y={chartHeight - 10}
                textAnchor={textAnchor}
                fontSize={isCompact ? 9.5 : 10.5}
                fontWeight={isToday || isActivePt ? '700' : '500'}
                fontFamily="var(--font-mono)"
                fill={isToday ? 'var(--fl-accent)' : 'var(--fl-text-muted)'}
              >
                {pt.dayOfMonth}
              </text>
            );
          })}
        </svg>
      </div>
    </section>
  );
}
