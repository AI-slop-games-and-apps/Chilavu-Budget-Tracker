import { useEffect, useMemo, useRef, useState } from 'react';
import { Calendar, X } from 'lucide-react';
import {
  applyKeypadKey,
  CATEGORY_META,
  CURRENCY_META,
  formatDisplayDate,
  getExpenseSuggestions,
  inferCategoryFromName,
  parseKeypadAmount,
  type CurrencyCode,
  type Expense,
  type ExpenseCategory,
} from '../utils/expenses';
import { CalendarPicker } from './CalendarPicker';
import { NumericKeypad } from './NumericKeypad';

interface AddExpenseModalProps {
  isOpen: boolean;
  todayDateKey: string;
  currency: CurrencyCode;
  recentExpenses: Expense[];
  onClose: () => void;
  onSave: (input: {
    name: string;
    category: ExpenseCategory;
    amount: number;
    date: string;
  }) => void;
}

const CATEGORIES: ExpenseCategory[] = ['food', 'travel', 'others'];

export function AddExpenseModal({
  isOpen,
  todayDateKey,
  currency,
  recentExpenses,
  onClose,
  onSave,
}: AddExpenseModalProps) {
  const [date, setDate] = useState(todayDateKey);
  const [calendarOpen, setCalendarOpen] = useState(false);
  const [name, setName] = useState('');
  const [category, setCategory] = useState<ExpenseCategory>('food');
  const [manualCategory, setManualCategory] = useState(false);
  const [suggestionsOpen, setSuggestionsOpen] = useState(false);
  const [amountRaw, setAmountRaw] = useState('');
  const [error, setError] = useState<string | null>(null);

  const nameInputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (!isOpen) return;
    setDate(todayDateKey);
    setCalendarOpen(false);
    setName('');
    setCategory('food');
    setManualCategory(false);
    setSuggestionsOpen(false);
    setAmountRaw('');
    setError(null);
  }, [isOpen, todayDateKey]);

  // Allow keyboard numeric input when text field is not focused, plus Escape to close
  useEffect(() => {
    if (!isOpen) return;
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        if (calendarOpen) {
          setCalendarOpen(false);
        } else {
          onClose();
        }
        return;
      }

      const active = document.activeElement;
      const isTypingName = active === nameInputRef.current;
      if (isTypingName) return;

      if (/^\d$/.test(event.key) || event.key === '.') {
        event.preventDefault();
        setAmountRaw((prev) => applyKeypadKey(prev, event.key));
        setError(null);
      } else if (event.key === 'Backspace') {
        event.preventDefault();
        setAmountRaw((prev) => applyKeypadKey(prev, 'BACKSPACE'));
      }
    };

    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [isOpen, calendarOpen, onClose]);

  const suggestions = useMemo(
    () => getExpenseSuggestions(name, recentExpenses, category),
    [name, recentExpenses, category],
  );

  if (!isOpen) return null;

  const currencySymbol = CURRENCY_META[currency]?.symbol ?? 'AED';
  const parsedAmount = parseKeypadAmount(amountRaw);
  const formattedDisplayAmount = amountRaw === '' ? '0.00' : amountRaw;

  const handleNameChange = (nextName: string) => {
    setName(nextName);
    setSuggestionsOpen(true);
    setError(null);
    if (!manualCategory) {
      setCategory(inferCategoryFromName(nextName, category));
    }
  };

  const handleSelectSuggestion = (label: string, suggestedCategory: ExpenseCategory) => {
    setName(label);
    setCategory(suggestedCategory);
    setManualCategory(true);
    setSuggestionsOpen(false);
    setError(null);
  };

  const handleKeypadKey = (key: string) => {
    setAmountRaw((prev) => applyKeypadKey(prev, key));
    setError(null);
  };

  const handleSubmit = (event: React.FormEvent) => {
    event.preventDefault();
    const cleanName = name.trim();
    if (!cleanName) {
      setError('Enter an expense name (e.g. Food, Coffee, Taxi Ride).');
      nameInputRef.current?.focus();
      return;
    }
    if (parsedAmount <= 0) {
      setError('Enter an amount greater than 0 using the keypad.');
      return;
    }

    onSave({
      name: cleanName,
      category,
      amount: parsedAmount,
      date,
    });
    onClose();
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-end justify-center bg-black/50 p-0 backdrop-blur-[2px] sm:items-center sm:p-4"
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose();
      }}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="add-expense-title"
        className="max-h-[94vh] w-full overflow-y-auto rounded-t-3xl border p-5 shadow-2xl sm:max-w-md sm:rounded-2xl sm:p-6"
        style={{
          backgroundColor: 'var(--fl-surface)',
          borderColor: 'var(--fl-border)',
        }}
      >
        <div className="flex items-center justify-between gap-4 pb-4">
          <h2
            id="add-expense-title"
            className="text-lg font-bold tracking-tight"
            style={{ color: 'var(--fl-text-primary)' }}
          >
            Add New Expense
          </h2>
          <button
            type="button"
            onClick={onClose}
            aria-label="Close add expense dialog"
            className="flex h-10 w-10 items-center justify-center rounded-xl transition-colors hover:bg-[var(--fl-surface-muted)]"
            style={{ color: 'var(--fl-text-secondary)' }}
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        <form onSubmit={handleSubmit} className="space-y-4">
          {/* 1. TOP: Date field (auto-filled with today, opens clean calendar picker on click) */}
          <div>
            <label
              htmlFor="expense-date-trigger"
              className="block text-xs font-semibold"
              style={{ color: 'var(--fl-text-secondary)' }}
            >
              Date
            </label>
            <button
              id="expense-date-trigger"
              type="button"
              onClick={() => {
                setCalendarOpen((prev) => !prev);
                setSuggestionsOpen(false);
              }}
              aria-expanded={calendarOpen}
              className="mt-1.5 flex h-11 w-full items-center justify-between rounded-xl border px-3.5 text-sm font-medium transition-colors hover:bg-[var(--fl-surface-subtle)]"
              style={{
                backgroundColor: 'var(--fl-surface-subtle)',
                borderColor: calendarOpen ? 'var(--fl-accent)' : 'var(--fl-border-strong)',
                color: 'var(--fl-text-primary)',
              }}
            >
              <span className="flex items-center gap-2.5">
                <Calendar className="h-4 w-4" style={{ color: 'var(--fl-accent)' }} />
                <span>{formatDisplayDate(date)}</span>
              </span>
              <span className="text-xs font-medium" style={{ color: 'var(--fl-text-muted)' }}>
                {date === todayDateKey ? 'Today' : 'Change'}
              </span>
            </button>

            {calendarOpen && (
              <CalendarPicker
                selectedDate={date}
                todayDateKey={todayDateKey}
                onSelectDate={(nextDate) => setDate(nextDate)}
                onClose={() => setCalendarOpen(false)}
              />
            )}
          </div>

          {/* 2. MIDDLE: Expense name text field with live suggestions + Food/Travel/Others section */}
          <div className="relative">
            <div className="flex items-center justify-between gap-2">
              <label
                htmlFor="expense-name-input"
                className="block text-xs font-semibold"
                style={{ color: 'var(--fl-text-secondary)' }}
              >
                Expense Name
              </label>

              {/* Category selector (Food / Travel / Others) */}
              <div role="group" aria-label="Expense category" className="flex items-center gap-1">
                {CATEGORIES.map((cat) => {
                  const isActive = category === cat;
                  return (
                    <button
                      key={cat}
                      type="button"
                      aria-pressed={isActive}
                      onClick={() => {
                        setCategory(cat);
                        setManualCategory(true);
                      }}
                      className="rounded-lg px-2.5 py-1 text-xs font-semibold transition-colors"
                      style={{
                        backgroundColor: isActive ? 'var(--fl-accent)' : 'var(--fl-surface-subtle)',
                        color: isActive ? 'var(--fl-on-accent)' : 'var(--fl-text-secondary)',
                      }}
                    >
                      {CATEGORY_META[cat].label}
                    </button>
                  );
                })}
              </div>
            </div>

            <input
              ref={nameInputRef}
              id="expense-name-input"
              type="text"
              value={name}
              autoComplete="off"
              placeholder="Type Food, Travel, Coffee, Taxi..."
              onFocus={() => {
                setSuggestionsOpen(true);
                setCalendarOpen(false);
              }}
              onBlur={() => {
                // Delay slightly so clicking a suggestion registers before closing
                window.setTimeout(() => setSuggestionsOpen(false), 150);
              }}
              onChange={(e) => handleNameChange(e.target.value)}
              className="mt-1.5 h-11 w-full rounded-xl border px-3.5 text-sm font-medium outline-none transition-colors focus:border-[var(--fl-accent)]"
              style={{
                backgroundColor: 'var(--fl-surface-subtle)',
                borderColor: 'var(--fl-border-strong)',
                color: 'var(--fl-text-primary)',
              }}
            />

            {/* Live autocomplete suggestions dropdown */}
            {suggestionsOpen && suggestions.length > 0 && (
              <ul
                role="listbox"
                aria-label="Expense name suggestions"
                className="absolute inset-x-0 z-20 mt-1 max-h-48 overflow-y-auto rounded-xl border py-1 shadow-lg"
                style={{
                  backgroundColor: 'var(--fl-surface)',
                  borderColor: 'var(--fl-border-strong)',
                }}
              >
                {suggestions.map((item) => (
                  <li key={`${item.label}-${item.category}`}>
                    <button
                      type="button"
                      onMouseDown={(e) => {
                        e.preventDefault();
                        handleSelectSuggestion(item.label, item.category);
                      }}
                      className="flex w-full items-center justify-between px-3.5 py-2.5 text-left text-sm transition-colors hover:bg-[var(--fl-surface-muted)]"
                    >
                      <span className="font-medium" style={{ color: 'var(--fl-text-primary)' }}>
                        {item.label}
                      </span>
                      <span className="text-xs" style={{ color: 'var(--fl-text-muted)' }}>
                        {CATEGORY_META[item.category].label}
                      </span>
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </div>

          {/* 3. BOTTOM: Money Amount display + built-in Numeric Keypad */}
          <div>
            <div className="flex items-center justify-between">
              <span
                className="text-xs font-semibold"
                style={{ color: 'var(--fl-text-secondary)' }}
              >
                Amount ({currency})
              </span>
              {amountRaw.length > 0 && (
                <button
                  type="button"
                  onClick={() => handleKeypadKey('CLEAR')}
                  className="text-xs font-semibold transition-opacity hover:opacity-80"
                  style={{ color: 'var(--fl-accent)' }}
                >
                  Clear
                </button>
              )}
            </div>

            <div
              className="mt-1.5 flex items-baseline justify-between rounded-xl border px-4 py-3"
              style={{
                backgroundColor: 'var(--fl-surface-subtle)',
                borderColor: 'var(--fl-border-strong)',
              }}
              aria-live="polite"
              data-testid="amount-display"
            >
              <span
                className="font-mono-num text-sm font-semibold"
                style={{ color: 'var(--fl-text-muted)' }}
              >
                {currencySymbol}
              </span>
              <span
                className="font-mono-num text-2xl font-bold tracking-tight"
                style={{
                  color: amountRaw ? 'var(--fl-text-primary)' : 'var(--fl-text-muted)',
                }}
              >
                {formattedDisplayAmount}
              </span>
            </div>

            <div className="mt-3">
              <NumericKeypad onKey={handleKeypadKey} />
            </div>
          </div>

          {error && (
            <p
              role="alert"
              className="rounded-xl px-3 py-2 text-xs font-medium"
              style={{
                backgroundColor: 'var(--fl-danger-soft)',
                color: 'var(--fl-danger)',
              }}
            >
              {error}
            </p>
          )}

          <div className="flex items-center gap-2.5 pt-1">
            <button
              type="button"
              onClick={onClose}
              className="h-11 flex-1 rounded-xl border text-sm font-semibold transition-colors hover:bg-[var(--fl-surface-muted)]"
              style={{
                borderColor: 'var(--fl-border-strong)',
                color: 'var(--fl-text-secondary)',
              }}
            >
              Cancel
            </button>
            <button
              type="submit"
              className="h-11 flex-[1.6] rounded-xl text-sm font-semibold transition-opacity hover:opacity-90 active:scale-[0.98]"
              style={{
                backgroundColor: 'var(--fl-accent)',
                color: 'var(--fl-on-accent)',
              }}
            >
              Save Expense
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
