import { useMemo, useState } from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import {
  buildCalendarGrid,
  formatMonthHeading,
  parseDateKey,
} from '../utils/expenses';

interface CalendarPickerProps {
  selectedDate: string;
  todayDateKey: string;
  onSelectDate: (dateKey: string) => void;
  onClose: () => void;
}

const WEEKDAYS = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

export function CalendarPicker({
  selectedDate,
  todayDateKey,
  onSelectDate,
  onClose,
}: CalendarPickerProps) {
  const initial = useMemo(() => {
    const d = parseDateKey(selectedDate || todayDateKey);
    return { year: d.getFullYear(), month: d.getMonth() };
  }, [selectedDate, todayDateKey]);

  const [view, setView] = useState(initial);

  const cells = useMemo(
    () => buildCalendarGrid(view.year, view.month),
    [view.year, view.month],
  );

  const stepMonth = (delta: number) => {
    setView((prev) => {
      const next = new Date(prev.year, prev.month + delta, 1);
      return { year: next.getFullYear(), month: next.getMonth() };
    });
  };

  return (
    <div
      role="dialog"
      aria-label="Choose expense date"
      className="mt-2 rounded-2xl border p-3.5 shadow-lg"
      style={{
        backgroundColor: 'var(--fl-surface)',
        borderColor: 'var(--fl-border-strong)',
      }}
    >
      <div className="flex items-center justify-between gap-2 pb-3">
        <button
          type="button"
          onClick={() => stepMonth(-1)}
          aria-label="Previous calendar month"
          className="flex h-9 w-9 items-center justify-center rounded-lg transition-colors hover:bg-[var(--fl-surface-muted)]"
          style={{ color: 'var(--fl-text-secondary)' }}
        >
          <ChevronLeft className="h-4 w-4" />
        </button>

        <span
          className="font-display text-sm font-semibold"
          style={{ color: 'var(--fl-text-primary)' }}
        >
          {formatMonthHeading(view.year, view.month)}
        </span>

        <button
          type="button"
          onClick={() => stepMonth(1)}
          aria-label="Next calendar month"
          className="flex h-9 w-9 items-center justify-center rounded-lg transition-colors hover:bg-[var(--fl-surface-muted)]"
          style={{ color: 'var(--fl-text-secondary)' }}
        >
          <ChevronRight className="h-4 w-4" />
        </button>
      </div>

      <div className="grid grid-cols-7 gap-1 text-center">
        {WEEKDAYS.map((day) => (
          <div
            key={day}
            className="py-1 text-[11px] font-semibold"
            style={{ color: 'var(--fl-text-muted)' }}
          >
            {day}
          </div>
        ))}

        {cells.map((cell) => {
          const isSelected = cell.date === selectedDate;
          const isToday = cell.date === todayDateKey;
          return (
            <button
              key={cell.date}
              type="button"
              onClick={() => {
                onSelectDate(cell.date);
                onClose();
              }}
              aria-label={`Select ${cell.date}`}
              aria-pressed={isSelected}
              className="font-mono-num flex h-9 w-full items-center justify-center rounded-lg text-xs font-medium transition-colors"
              style={{
                backgroundColor: isSelected
                  ? 'var(--fl-accent)'
                  : isToday
                    ? 'var(--fl-accent-tonal)'
                    : 'transparent',
                color: isSelected
                  ? 'var(--fl-on-accent)'
                  : isToday
                    ? 'var(--fl-accent)'
                    : cell.inCurrentMonth
                      ? 'var(--fl-text-primary)'
                      : 'var(--fl-text-muted)',
                opacity: cell.inCurrentMonth || isSelected ? 1 : 0.48,
              }}
            >
              {cell.day}
            </button>
          );
        })}
      </div>

      <div
        className="mt-3 flex items-center justify-between border-t pt-2.5"
        style={{ borderColor: 'var(--fl-border)' }}
      >
        <button
          type="button"
          onClick={() => {
            onSelectDate(todayDateKey);
            onClose();
          }}
          className="rounded-lg px-2.5 py-1.5 text-xs font-semibold transition-colors hover:bg-[var(--fl-surface-muted)]"
          style={{ color: 'var(--fl-accent)' }}
        >
          Jump to Today
        </button>
        <button
          type="button"
          onClick={onClose}
          className="rounded-lg px-2.5 py-1.5 text-xs font-medium transition-colors hover:bg-[var(--fl-surface-muted)]"
          style={{ color: 'var(--fl-text-secondary)' }}
        >
          Done
        </button>
      </div>
    </div>
  );
}
