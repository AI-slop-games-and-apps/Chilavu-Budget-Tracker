import { useState } from 'react';
import {
  CURRENCY_META,
  type CurrencyCode,
  type SpendingLimits,
} from '../utils/expenses';

interface InitialSetupModalProps {
  isOpen: boolean;
  initialLimits: SpendingLimits;
  initialCurrency: CurrencyCode;
  onComplete: (limits: SpendingLimits, currency: CurrencyCode) => void;
}

export function InitialSetupModal({
  isOpen,
  initialLimits,
  initialCurrency,
  onComplete,
}: InitialSetupModalProps) {
  const [daily, setDaily] = useState(String(initialLimits.daily));
  const [weekly, setWeekly] = useState(String(initialLimits.weekly));
  const [monthly, setMonthly] = useState(String(initialLimits.monthly));
  const [currency, setCurrency] = useState<CurrencyCode>(initialCurrency);
  const [error, setError] = useState<string | null>(null);

  if (!isOpen) return null;

  const handleSubmit = (event: React.FormEvent) => {
    event.preventDefault();
    const d = Number.parseFloat(daily);
    const w = Number.parseFloat(weekly);
    const m = Number.parseFloat(monthly);

    if (!Number.isFinite(d) || d <= 0 || !Number.isFinite(w) || w <= 0 || !Number.isFinite(m) || m <= 0) {
      setError('Enter valid positive numbers for daily, weekly, and monthly limits.');
      return;
    }

    onComplete({ daily: d, weekly: w, monthly: m }, currency);
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/55 p-4 backdrop-blur-[2px]">
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="setup-dialog-title"
        className="w-full max-w-md rounded-2xl border p-6 shadow-2xl"
        style={{
          backgroundColor: 'var(--fl-surface)',
          borderColor: 'var(--fl-border)',
        }}
      >
        <div>
          <h2
            id="setup-dialog-title"
            className="text-xl font-bold tracking-tight"
            style={{ color: 'var(--fl-text-primary)' }}
          >
            Set Your Spending Limits
          </h2>
          <p className="mt-1 text-sm" style={{ color: 'var(--fl-text-secondary)' }}>
            Configure daily, weekly, and monthly targets to track spending on your charts. You can adjust these anytime in Settings.
          </p>
        </div>

        <form onSubmit={handleSubmit} className="mt-5 space-y-4">
          <div>
            <label
              htmlFor="setup-currency"
              className="block text-xs font-semibold"
              style={{ color: 'var(--fl-text-secondary)' }}
            >
              Currency
            </label>
            <select
              id="setup-currency"
              value={currency}
              onChange={(e) => setCurrency(e.target.value as CurrencyCode)}
              className="mt-1.5 h-11 w-full rounded-xl border px-3 text-sm font-medium outline-none focus:border-[var(--fl-accent)]"
              style={{
                backgroundColor: 'var(--fl-surface-subtle)',
                borderColor: 'var(--fl-border-strong)',
                color: 'var(--fl-text-primary)',
              }}
            >
              {Object.values(CURRENCY_META).map((c) => (
                <option key={c.code} value={c.code}>
                  {c.label}
                </option>
              ))}
            </select>
          </div>

          <div className="grid grid-cols-1 gap-3.5 sm:grid-cols-3">
            <div>
              <label
                htmlFor="setup-daily-limit"
                className="block text-xs font-semibold"
                style={{ color: 'var(--fl-text-secondary)' }}
              >
                Daily ({currency})
              </label>
              <input
                id="setup-daily-limit"
                type="number"
                min="1"
                step="any"
                value={daily}
                onChange={(e) => {
                  setDaily(e.target.value);
                  setError(null);
                }}
                className="font-mono-num mt-1.5 h-11 w-full rounded-xl border px-3 text-sm font-semibold outline-none focus:border-[var(--fl-accent)]"
                style={{
                  backgroundColor: 'var(--fl-surface-subtle)',
                  borderColor: 'var(--fl-border-strong)',
                  color: 'var(--fl-text-primary)',
                }}
              />
            </div>

            <div>
              <label
                htmlFor="setup-weekly-limit"
                className="block text-xs font-semibold"
                style={{ color: 'var(--fl-text-secondary)' }}
              >
                Weekly ({currency})
              </label>
              <input
                id="setup-weekly-limit"
                type="number"
                min="1"
                step="any"
                value={weekly}
                onChange={(e) => {
                  setWeekly(e.target.value);
                  setError(null);
                }}
                className="font-mono-num mt-1.5 h-11 w-full rounded-xl border px-3 text-sm font-semibold outline-none focus:border-[var(--fl-accent)]"
                style={{
                  backgroundColor: 'var(--fl-surface-subtle)',
                  borderColor: 'var(--fl-border-strong)',
                  color: 'var(--fl-text-primary)',
                }}
              />
            </div>

            <div>
              <label
                htmlFor="setup-monthly-limit"
                className="block text-xs font-semibold"
                style={{ color: 'var(--fl-text-secondary)' }}
              >
                Monthly ({currency})
              </label>
              <input
                id="setup-monthly-limit"
                type="number"
                min="1"
                step="any"
                value={monthly}
                onChange={(e) => {
                  setMonthly(e.target.value);
                  setError(null);
                }}
                className="font-mono-num mt-1.5 h-11 w-full rounded-xl border px-3 text-sm font-semibold outline-none focus:border-[var(--fl-accent)]"
                style={{
                  backgroundColor: 'var(--fl-surface-subtle)',
                  borderColor: 'var(--fl-border-strong)',
                  color: 'var(--fl-text-primary)',
                }}
              />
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

          <button
            type="submit"
            className="mt-2 h-11 w-full rounded-xl text-sm font-semibold transition-opacity hover:opacity-90 active:scale-[0.98]"
            style={{
              backgroundColor: 'var(--fl-accent)',
              color: 'var(--fl-on-accent)',
            }}
          >
            Save Limits & Start Tracking
          </button>
        </form>
      </div>
    </div>
  );
}
