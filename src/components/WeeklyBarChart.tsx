import { useEffect, useRef, useState } from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import {
  formatCurrency,
  formatShortDate,
  type CurrencyCode,
  type DaySummary,
} from '../utils/expenses';

interface WeeklyBarChartProps {
  days: DaySummary[];
  dailyLimit: number;
  weeklyLimit: number;
  currency: CurrencyCode;
  todayDateKey: string;
  weekOffset: number;
  onChangeWeekOffset: (next: number) => void;
  selectedDate: string | null;
  onSelectDate: (dateKey: string | null) => void;
}

export function WeeklyBarChart({
  days,
  dailyLimit,
  weeklyLimit,
  currency,
  todayDateKey,
  weekOffset,
  onChangeWeekOffset,
  selectedDate,
  onSelectDate,
}: WeeklyBarChartProps) {
  const [hoveredDate, setHoveredDate] = useState<string | null>(null);
  const containerRef = useRef<HTMLDivElement>(null);
  const [containerWidth, setContainerWidth] = useState(640);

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

  const weekTotal = days.reduce((sum, d) => sum + d.total, 0);
  const weekOverLimit = weeklyLimit > 0 && weekTotal > weeklyLimit;
  const maxSpent = Math.max(...days.map((d) => d.total), 0);
  const rawMax = Math.max(maxSpent, dailyLimit * 1.18, 50);
  const yAxisMax = Math.ceil(rawMax / 25) * 25;

  // Dynamically adapt chart geometry, bar thickness, and typography to container width
  // so all 7 days always fit cleanly inside the display without horizontal scrolling.
  const isCompact = containerWidth < 430;
  const isMedium = containerWidth >= 430 && containerWidth < 680;
  const viewWidth = containerWidth;
  const chartHeight = isCompact ? 208 : 236;
  const topPad = isCompact ? 24 : 26;
  const bottomPad = isCompact ? 34 : 38;
  const plotHeight = chartHeight - topPad - bottomPad;
  const leftPad = isCompact ? 34 : 50;
  const rightPad = isCompact ? 6 : 14;
  const plotWidth = Math.max(180, viewWidth - leftPad - rightPad);

  const yForValue = (val: number) => {
    const ratio = Math.max(0, Math.min(1, val / yAxisMax));
    return topPad + plotHeight * (1 - ratio);
  };

  const limitY = yForValue(dailyLimit);
  const ticks = [0, Math.round(yAxisMax * 0.5), yAxisMax];
  const slotWidth = plotWidth / Math.max(1, days.length);
  const barWidthRatio = isCompact ? 0.56 : isMedium ? 0.5 : 0.44;
  const barWidth = Math.max(18, Math.min(60, Math.floor(slotWidth * barWidthRatio)));
  const barRadius = isCompact ? 4 : 6;

  const axisFontSize = isCompact ? 9.5 : 11;
  const valueFontSize = isCompact ? 9.5 : 11;
  const dayFontSize = isCompact ? 10 : 11.5;
  const dateNumFontSize = isCompact ? 9.5 : 10.5;

  const limitBadgeText = isCompact
    ? `Limit ${formatCurrency(dailyLimit, currency, true)}`
    : `Limit · ${formatCurrency(dailyLimit, currency, true)}`;
  const limitBadgeWidth = Math.min(
    plotWidth * 0.55,
    Math.max(88, limitBadgeText.length * (isCompact ? 6.4 : 7.1) + 16),
  );

  const rangeLabel =
    days.length === 7
      ? `${formatShortDate(days[0].date)} – ${formatShortDate(days[6].date)}`
      : '';

  const activeDay =
    days.find((d) => d.date === hoveredDate) ??
    days.find((d) => d.date === selectedDate) ??
    null;

  return (
    <section
      aria-labelledby="weekly-chart-heading"
      className="rounded-2xl border p-4 sm:p-6"
      style={{
        backgroundColor: 'var(--fl-surface)',
        borderColor: 'var(--fl-border)',
      }}
    >
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h2
            id="weekly-chart-heading"
            className="text-base font-bold tracking-tight sm:text-lg"
            style={{ color: 'var(--fl-text-primary)' }}
          >
            Daily Spending This Week
          </h2>
          <p className="mt-0.5 text-xs sm:text-sm" style={{ color: 'var(--fl-text-secondary)' }}>
            <span>{rangeLabel}</span>
            <span aria-hidden="true" className="mx-1.5">·</span>
            <span className="font-mono-num font-medium" style={{ color: 'var(--fl-text-primary)' }}>
              {formatCurrency(weekTotal, currency)}
            </span>
            <span> of </span>
            <span className="font-mono-num">{formatCurrency(weeklyLimit, currency)}</span>
            <span> weekly limit</span>
            {weekOverLimit && (
              <>
                <span aria-hidden="true" className="mx-1.5">·</span>
                <span className="font-semibold" style={{ color: 'var(--fl-danger)' }}>
                  Over weekly limit
                </span>
              </>
            )}
          </p>
        </div>

        <div className="flex items-center gap-1.5 self-start sm:self-auto">
          <button
            type="button"
            onClick={() => onChangeWeekOffset(weekOffset - 1)}
            aria-label="Previous week"
            className="flex h-9 w-9 items-center justify-center rounded-lg border transition-colors hover:bg-[var(--fl-surface-muted)]"
            style={{ borderColor: 'var(--fl-border)', color: 'var(--fl-text-secondary)' }}
          >
            <ChevronLeft className="h-4 w-4" />
          </button>
          <button
            type="button"
            onClick={() => onChangeWeekOffset(0)}
            disabled={weekOffset === 0}
            className="h-9 rounded-lg border px-3 text-xs font-semibold whitespace-nowrap transition-colors disabled:opacity-45 hover:bg-[var(--fl-surface-muted)]"
            style={{ borderColor: 'var(--fl-border)', color: 'var(--fl-text-primary)' }}
          >
            This Week
          </button>
          <button
            type="button"
            onClick={() => onChangeWeekOffset(weekOffset + 1)}
            aria-label="Next week"
            className="flex h-9 w-9 items-center justify-center rounded-lg border transition-colors hover:bg-[var(--fl-surface-muted)]"
            style={{ borderColor: 'var(--fl-border)', color: 'var(--fl-text-secondary)' }}
          >
            <ChevronRight className="h-4 w-4" />
          </button>
        </div>
      </div>

      {/* Inline legend & inspection readout */}
      <div
        className="mt-4 flex min-h-[26px] flex-wrap items-center justify-between gap-2 text-xs"
        style={{ color: 'var(--fl-text-muted)' }}
      >
        <div className="flex flex-wrap items-center gap-x-4 gap-y-1.5">
          <span className="inline-flex items-center gap-1.5">
            <span
              className="inline-block h-2.5 w-2.5 rounded-sm"
              style={{ backgroundColor: 'var(--fl-accent)' }}
              aria-hidden="true"
            />
            Within limit
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span
              className="inline-block h-2.5 w-2.5 rounded-sm"
              style={{ backgroundColor: 'var(--fl-danger)' }}
              aria-hidden="true"
            />
            Over daily limit
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span
              className="inline-block w-4 border-t-2 border-dashed"
              style={{ borderColor: 'var(--fl-warning)' }}
              aria-hidden="true"
            />
            Daily limit ({formatCurrency(dailyLimit, currency)})
          </span>
        </div>

        <div className="font-mono-num text-xs" style={{ color: 'var(--fl-text-primary)' }}>
          {activeDay ? (
            <span>
              {activeDay.weekdayShort}, {formatShortDate(activeDay.date)}: {formatCurrency(activeDay.total, currency)}{' '}
              <span style={{ color: activeDay.overLimit ? 'var(--fl-danger)' : 'var(--fl-text-muted)' }}>
                ({activeDay.overLimit ? 'Over limit' : `${activeDay.percentOfLimit}% of limit`})
              </span>
            </span>
          ) : (
            <span style={{ color: 'var(--fl-text-muted)' }}>Tap or hover a bar for daily detail</span>
          )}
        </div>
      </div>

      {/* Dynamically sized SVG Bar Chart — all 7 days always fit the viewport width */}
      <div ref={containerRef} className="mt-3 w-full overflow-hidden" data-testid="weekly-bar-chart">
        <svg
          width={viewWidth}
          height={chartHeight}
          viewBox={`0 0 ${viewWidth} ${chartHeight}`}
          className="block w-full"
          role="img"
          aria-label={`Weekly bar chart showing daily spending compared to daily limit of ${formatCurrency(dailyLimit, currency)}`}
        >
          {/* Horizontal grid lines and Y-axis labels */}
          {ticks.map((tick) => {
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
                  x={leftPad - 7}
                  y={y + 3.5}
                  textAnchor="end"
                  fontSize={axisFontSize}
                  fontFamily="var(--font-mono)"
                  fill="var(--fl-text-muted)"
                >
                  {tick}
                </text>
              </g>
            );
          })}

          {/* Bars */}
          {days.map((day, idx) => {
            const centerX = leftPad + slotWidth * idx + slotWidth / 2;
            const barX = centerX - barWidth / 2;
            const barY = yForValue(day.total);
            const barHeight = Math.max(day.total > 0 ? 4 : 0, topPad + plotHeight - barY);
            const isToday = day.date === todayDateKey;
            const isSelected = day.date === selectedDate;
            const isHovered = day.date === hoveredDate;
            const fillColor = day.overLimit
              ? 'var(--fl-danger)'
              : isToday || isSelected
                ? 'var(--fl-accent)'
                : 'color-mix(in srgb, var(--fl-accent) 72%, var(--fl-surface))';

            const displayTotal =
              day.total % 1 === 0
                ? String(day.total)
                : isCompact && day.total >= 100
                  ? String(Math.round(day.total))
                  : day.total.toFixed(1);

            return (
              <g
                key={day.date}
                className="cursor-pointer"
                onMouseEnter={() => setHoveredDate(day.date)}
                onMouseLeave={() => setHoveredDate(null)}
                onClick={() => onSelectDate(isSelected ? null : day.date)}
              >
                {/* Interactive column hit area */}
                <rect
                  x={leftPad + slotWidth * idx}
                  y={topPad}
                  width={slotWidth}
                  height={plotHeight + bottomPad}
                  fill={isHovered || isSelected ? 'var(--fl-surface-subtle)' : 'transparent'}
                  rx="6"
                />

                {/* Bar track */}
                <rect
                  x={barX}
                  y={topPad}
                  width={barWidth}
                  height={plotHeight}
                  rx={barRadius}
                  fill="var(--fl-surface-subtle)"
                  opacity="0.55"
                />

                {/* Filled spending bar */}
                {day.total > 0 && (
                  <rect
                    x={barX}
                    y={barY}
                    width={barWidth}
                    height={barHeight}
                    rx={barRadius}
                    fill={fillColor}
                  />
                )}

                {/* Value above bar */}
                {day.total > 0 && (
                  <text
                    x={centerX}
                    y={Math.max(13, barY - 6)}
                    textAnchor="middle"
                    fontSize={valueFontSize}
                    fontWeight="600"
                    fontFamily="var(--font-mono)"
                    fill={day.overLimit ? 'var(--fl-danger)' : 'var(--fl-text-primary)'}
                  >
                    {displayTotal}
                  </text>
                )}

                {/* Day label + date number */}
                <text
                  x={centerX}
                  y={chartHeight - (isCompact ? 15 : 16)}
                  textAnchor="middle"
                  fontSize={dayFontSize}
                  fontWeight={isToday ? '700' : '500'}
                  fill={isToday ? 'var(--fl-accent)' : 'var(--fl-text-secondary)'}
                >
                  {day.weekdayShort}
                </text>
                <text
                  x={centerX}
                  y={chartHeight - 3}
                  textAnchor="middle"
                  fontSize={dateNumFontSize}
                  fontFamily="var(--font-mono)"
                  fill={isToday ? 'var(--fl-accent)' : 'var(--fl-text-muted)'}
                >
                  {day.dayOfMonth}
                </text>
              </g>
            );
          })}

          {/* Daily Spending Limit Dashed Reference Line */}
          {dailyLimit > 0 && (
            <g data-testid="daily-limit-line">
              <line
                x1={leftPad}
                x2={viewWidth - rightPad}
                y1={limitY}
                y2={limitY}
                stroke="var(--fl-warning)"
                strokeWidth="2"
                strokeDasharray="6 4"
              />
              <rect
                x={viewWidth - rightPad - limitBadgeWidth}
                y={Math.max(3, limitY - 20)}
                width={limitBadgeWidth}
                height="17"
                rx="4"
                fill="var(--fl-surface)"
                stroke="var(--fl-border)"
                strokeWidth="1"
              />
              <text
                x={viewWidth - rightPad - limitBadgeWidth / 2}
                y={Math.max(14.5, limitY - 8.5)}
                textAnchor="middle"
                fontSize={isCompact ? 9.5 : 10.5}
                fontWeight="600"
                fontFamily="var(--font-mono)"
                fill="var(--fl-warning)"
              >
                {limitBadgeText}
              </text>
            </g>
          )}
        </svg>
      </div>
    </section>
  );
}
