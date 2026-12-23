import { useEffect, useState } from 'react';
import { ArrowLeft, Check, Download, Info, RotateCcw, Trash2, X } from 'lucide-react';
import { exportExpensesCsv } from '../services/storageService';
import { exportExpensesXlsx } from '../utils/xlsx';
import {
  CURRENCY_META,
  type CurrencyCode,
  type Expense,
  type SpendingLimits,
} from '../utils/expenses';
import {
  ACCENT_PALETTES,
  BUILT_IN_ACCENT_ORDER,
  type AccentId,
  type ThemeMode,
} from '../utils/theme';

type SettingsTab = 'limits' | 'appearance' | 'about';
type ExportFormat = 'xlsx' | 'csv';

interface SettingsDialogProps {
  isOpen: boolean;
  limits: SpendingLimits;
  currency: CurrencyCode;
  expenses: Expense[];
  themeMode: ThemeMode;
  accentId: AccentId;
  onClose: () => void;
  onUpdateLimits: (limits: SpendingLimits) => void;
  onChangeCurrency: (currency: CurrencyCode) => void;
  onChangeThemeMode: (mode: ThemeMode) => void;
  onChangeAccentId: (accent: AccentId) => void;
  onClearAllExpenses: () => void;
  onRestoreSampleData: () => void;
}

export function SettingsDialog({
  isOpen,
  limits,
  currency,
  expenses,
  themeMode,
  accentId,
  onClose,
  onUpdateLimits,
  onChangeCurrency,
  onChangeThemeMode,
  onChangeAccentId,
  onClearAllExpenses,
  onRestoreSampleData,
}: SettingsDialogProps) {
  const [activeTab, setActiveTab] = useState<SettingsTab>('limits');
  const [daily, setDaily] = useState(String(limits.daily));
  const [weekly, setWeekly] = useState(String(limits.weekly));
  const [monthly, setMonthly] = useState(String(limits.monthly));
  const [limitError, setLimitError] = useState<string | null>(null);
  const [savedNotice, setSavedNotice] = useState(false);
  const [confirmClear, setConfirmClear] = useState(false);
  const [exportFormat, setExportFormat] = useState<ExportFormat>('xlsx');

  useEffect(() => {
    if (!isOpen) return;
    setDaily(String(limits.daily));
    setWeekly(String(limits.weekly));
    setMonthly(String(limits.monthly));
    setLimitError(null);
    setSavedNotice(false);
    setConfirmClear(false);
    setActiveTab('limits');
  }, [isOpen, limits.daily, limits.weekly, limits.monthly]);

  useEffect(() => {
    if (!isOpen) return;
    const handleKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', handleKey);
    return () => window.removeEventListener('keydown', handleKey);
  }, [isOpen, onClose]);

  if (!isOpen) return null;

  const handleSaveLimits = (event: React.FormEvent) => {
    event.preventDefault();
    const d = Number.parseFloat(daily);
    const w = Number.parseFloat(weekly);
    const m = Number.parseFloat(monthly);

    if (!Number.isFinite(d) || d <= 0 || !Number.isFinite(w) || w <= 0 || !Number.isFinite(m) || m <= 0) {
      setLimitError('All spending limits must be positive numbers.');
      return;
    }

    onUpdateLimits({ daily: d, weekly: w, monthly: m });
    setLimitError(null);
    setSavedNotice(true);
    window.setTimeout(() => setSavedNotice(false), 2200);
  };

  const handleExportData = () => {
    const dateStamp = new Date().toISOString().slice(0, 10);
    if (exportFormat === 'xlsx') {
      const bytes = exportExpensesXlsx(expenses, currency, limits);
      const blob = new Blob([bytes], {
        type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `chilavu-budget-tracker-expenses-${dateStamp}.xlsx`;
      a.click();
      URL.revokeObjectURL(url);
      return;
    }

    const csv = exportExpensesCsv(expenses, currency);
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `chilavu-budget-tracker-expenses-${dateStamp}.csv`;
    a.click();
    URL.revokeObjectURL(url);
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
        aria-labelledby="settings-dialog-title"
        className="max-h-[92vh] w-full overflow-y-auto rounded-t-3xl border p-5 shadow-2xl sm:max-w-lg sm:rounded-2xl sm:p-6"
        style={{
          backgroundColor: 'var(--fl-surface)',
          borderColor: 'var(--fl-border)',
        }}
      >
        {/* Header */}
        <div className="flex items-center justify-between gap-4 pb-4">
          <div className="flex items-center gap-2">
            {activeTab === 'about' && (
              <button
                type="button"
                onClick={() => setActiveTab('limits')}
                className="inline-flex h-9 items-center gap-1.5 rounded-xl px-2.5 text-sm font-semibold transition-colors hover:bg-[var(--fl-surface-muted)]"
                style={{ color: 'var(--fl-accent)' }}
              >
                <ArrowLeft className="h-4 w-4" />
                Back
              </button>
            )}
            <h2
              id="settings-dialog-title"
              className="text-lg font-bold tracking-tight"
              style={{ color: 'var(--fl-text-primary)' }}
            >
              {activeTab === 'about' ? 'About Chilavu Budget Tracker' : 'Settings'}
            </h2>
          </div>

          <button
            type="button"
            onClick={onClose}
            aria-label="Close settings dialog"
            className="flex h-10 w-10 items-center justify-center rounded-xl transition-colors hover:bg-[var(--fl-surface-muted)]"
            style={{ color: 'var(--fl-text-secondary)' }}
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        {/* Settings Tab Switcher (Limits / Appearance) */}
        {activeTab !== 'about' && (
          <div
            role="tablist"
            aria-label="Settings sections"
            className="mb-5 grid grid-cols-2 gap-1 rounded-xl border p-1"
            style={{
              backgroundColor: 'var(--fl-surface-subtle)',
              borderColor: 'var(--fl-border)',
            }}
          >
            <button
              type="button"
              role="tab"
              aria-selected={activeTab === 'limits'}
              onClick={() => setActiveTab('limits')}
              className="h-10 rounded-lg text-sm font-semibold transition-colors"
              style={{
                backgroundColor: activeTab === 'limits' ? 'var(--fl-accent)' : 'transparent',
                color: activeTab === 'limits' ? 'var(--fl-on-accent)' : 'var(--fl-text-secondary)',
              }}
            >
              Spending Limits
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={activeTab === 'appearance'}
              onClick={() => setActiveTab('appearance')}
              className="h-10 rounded-lg text-sm font-semibold transition-colors"
              style={{
                backgroundColor: activeTab === 'appearance' ? 'var(--fl-accent)' : 'transparent',
                color: activeTab === 'appearance' ? 'var(--fl-on-accent)' : 'var(--fl-text-secondary)',
              }}
            >
              Appearance
            </button>
          </div>
        )}

        {/* TAB 1: SPENDING LIMITS & LOCAL DATA */}
        {activeTab === 'limits' && (
          <div className="space-y-6">
            <form onSubmit={handleSaveLimits} className="space-y-4">
              <div>
                <label
                  htmlFor="settings-currency"
                  className="block text-xs font-semibold"
                  style={{ color: 'var(--fl-text-secondary)' }}
                >
                  Display Currency
                </label>
                <select
                  id="settings-currency"
                  value={currency}
                  onChange={(e) => onChangeCurrency(e.target.value as CurrencyCode)}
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
                    htmlFor="settings-daily-limit"
                    className="block text-xs font-semibold"
                    style={{ color: 'var(--fl-text-secondary)' }}
                  >
                    Daily Limit ({currency})
                  </label>
                  <input
                    id="settings-daily-limit"
                    type="number"
                    min="1"
                    step="any"
                    value={daily}
                    onChange={(e) => {
                      setDaily(e.target.value);
                      setLimitError(null);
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
                    htmlFor="settings-weekly-limit"
                    className="block text-xs font-semibold"
                    style={{ color: 'var(--fl-text-secondary)' }}
                  >
                    Weekly Limit ({currency})
                  </label>
                  <input
                    id="settings-weekly-limit"
                    type="number"
                    min="1"
                    step="any"
                    value={weekly}
                    onChange={(e) => {
                      setWeekly(e.target.value);
                      setLimitError(null);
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
                    htmlFor="settings-monthly-limit"
                    className="block text-xs font-semibold"
                    style={{ color: 'var(--fl-text-secondary)' }}
                  >
                    Monthly Limit ({currency})
                  </label>
                  <input
                    id="settings-monthly-limit"
                    type="number"
                    min="1"
                    step="any"
                    value={monthly}
                    onChange={(e) => {
                      setMonthly(e.target.value);
                      setLimitError(null);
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

              {limitError && (
                <p
                  role="alert"
                  className="rounded-xl px-3 py-2 text-xs font-medium"
                  style={{
                    backgroundColor: 'var(--fl-danger-soft)',
                    color: 'var(--fl-danger)',
                  }}
                >
                  {limitError}
                </p>
              )}

              <div className="flex items-center justify-between gap-3">
                <button
                  type="submit"
                  className="h-10 rounded-xl px-5 text-sm font-semibold transition-opacity hover:opacity-90"
                  style={{
                    backgroundColor: 'var(--fl-accent)',
                    color: 'var(--fl-on-accent)',
                  }}
                >
                  Save Limits
                </button>
                {savedNotice && (
                  <span
                    className="inline-flex items-center gap-1.5 text-xs font-semibold"
                    style={{ color: 'var(--fl-success)' }}
                  >
                    <Check className="h-4 w-4" />
                    Limits updated
                  </span>
                )}
              </div>
            </form>

            {/* Local Data Management */}
            <div className="border-t pt-5" style={{ borderColor: 'var(--fl-border)' }}>
              <h3 className="text-sm font-semibold" style={{ color: 'var(--fl-text-primary)' }}>
                Local Data
              </h3>
              <p className="mt-0.5 text-xs" style={{ color: 'var(--fl-text-muted)' }}>
                All expenses and limits stay stored locally on this device.
              </p>

              {/* Export Format Choice: Excel (.xlsx) vs CSV (.csv) */}
              <div className="mt-3 flex flex-wrap items-center gap-2.5">
                <span
                  className="text-xs font-semibold"
                  style={{ color: 'var(--fl-text-secondary)' }}
                >
                  Format
                </span>
                <div
                  role="group"
                  aria-label="Export file format"
                  className="inline-grid grid-cols-2 overflow-hidden rounded-full border"
                  style={{
                    borderColor: 'var(--fl-border-strong)',
                    backgroundColor: 'var(--fl-surface)',
                  }}
                >
                  {(
                    [
                      { id: 'xlsx', label: 'Excel (.xlsx)' },
                      { id: 'csv', label: 'CSV (.csv)' },
                    ] as const
                  ).map((option, idx) => {
                    const isSelected = exportFormat === option.id;
                    return (
                      <button
                        key={option.id}
                        type="button"
                        aria-pressed={isSelected}
                        onClick={() => setExportFormat(option.id)}
                        className="inline-flex h-9 items-center justify-center gap-1.5 px-3.5 text-xs font-semibold transition-colors"
                        style={{
                          backgroundColor: isSelected
                            ? 'var(--fl-accent-tonal)'
                            : 'transparent',
                          color: isSelected
                            ? 'var(--fl-accent)'
                            : 'var(--fl-text-secondary)',
                          borderLeft:
                            idx > 0 ? '1px solid var(--fl-border-strong)' : undefined,
                        }}
                      >
                        {isSelected && <Check className="h-3.5 w-3.5" />}
                        {option.label}
                      </button>
                    );
                  })}
                </div>
              </div>

              <div className="mt-3 flex flex-wrap items-center gap-2">
                <button
                  type="button"
                  onClick={handleExportData}
                  className="inline-flex h-10 items-center gap-2 rounded-full border px-4 text-xs font-semibold transition-colors hover:opacity-90"
                  style={{
                    backgroundColor: 'var(--fl-accent-tonal)',
                    borderColor: 'var(--fl-accent-border)',
                    color: 'var(--fl-accent)',
                  }}
                >
                  <Download className="h-4 w-4" />
                  {exportFormat === 'xlsx' ? 'Export Excel (.xlsx)' : 'Export CSV (.csv)'}
                </button>

                <button
                  type="button"
                  onClick={onRestoreSampleData}
                  className="inline-flex h-10 items-center gap-2 rounded-xl border px-3.5 text-xs font-semibold transition-colors hover:bg-[var(--fl-surface-muted)]"
                  style={{
                    borderColor: 'var(--fl-border-strong)',
                    color: 'var(--fl-text-secondary)',
                  }}
                >
                  <RotateCcw className="h-4 w-4" />
                  Restore Samples
                </button>

                {!confirmClear ? (
                  <button
                    type="button"
                    onClick={() => setConfirmClear(true)}
                    className="inline-flex h-10 items-center gap-2 rounded-xl border px-3.5 text-xs font-semibold transition-colors hover:bg-[var(--fl-surface-muted)]"
                    style={{
                      borderColor: 'var(--fl-border-strong)',
                      color: 'var(--fl-danger)',
                    }}
                  >
                    <Trash2 className="h-4 w-4" />
                    Clear Expenses
                  </button>
                ) : (
                  <button
                    type="button"
                    onClick={() => {
                      onClearAllExpenses();
                      setConfirmClear(false);
                    }}
                    className="inline-flex h-10 items-center gap-2 rounded-xl px-3.5 text-xs font-semibold"
                    style={{
                      backgroundColor: 'var(--fl-danger)',
                      color: '#FFFFFF',
                    }}
                  >
                    Confirm Clear All
                  </button>
                )}
              </div>
            </div>
          </div>
        )}

        {/* TAB 2: APPEARANCE (THEMING.md §4 — independent Theme Mode & Accent Color) */}
        {activeTab === 'appearance' && (
          <div className="space-y-6">
            <div>
              <h3 className="text-sm font-semibold" style={{ color: 'var(--fl-text-primary)' }}>
                Theme
              </h3>
              <p className="mt-0.5 text-xs" style={{ color: 'var(--fl-text-muted)' }}>
                Controls light and dark surfaces independently of your chosen accent.
              </p>

              <div
                role="group"
                aria-label="Theme mode"
                className="mt-3 grid grid-cols-3 gap-1.5 rounded-xl border p-1"
                style={{
                  backgroundColor: 'var(--fl-surface-subtle)',
                  borderColor: 'var(--fl-border)',
                }}
              >
                {(
                  [
                    { id: 'system', label: 'System' },
                    { id: 'light', label: 'Light' },
                    { id: 'dark', label: 'Dark' },
                  ] as const
                ).map((mode) => {
                  const isActive = themeMode === mode.id;
                  return (
                    <button
                      key={mode.id}
                      type="button"
                      aria-pressed={isActive}
                      onClick={() => onChangeThemeMode(mode.id)}
                      className="h-10 rounded-lg text-sm font-semibold transition-colors"
                      style={{
                        backgroundColor: isActive ? 'var(--fl-accent)' : 'transparent',
                        color: isActive ? 'var(--fl-on-accent)' : 'var(--fl-text-secondary)',
                      }}
                    >
                      {mode.label}
                    </button>
                  );
                })}
              </div>
            </div>

            <div>
              <h3 className="text-sm font-semibold" style={{ color: 'var(--fl-text-primary)' }}>
                Accent Color
              </h3>
              <p className="mt-0.5 text-xs" style={{ color: 'var(--fl-text-muted)' }}>
                Tints surfaces, hairline borders, and active controls while maintaining contrast.
              </p>

              {/* System accent option */}
              <button
                type="button"
                aria-pressed={accentId === 'system'}
                onClick={() => onChangeAccentId('system')}
                className="mt-3 flex h-11 w-full items-center justify-between rounded-xl border px-3.5 text-sm font-semibold transition-colors hover:bg-[var(--fl-surface-subtle)]"
                style={{
                  backgroundColor:
                    accentId === 'system' ? 'var(--fl-accent-tonal)' : 'var(--fl-surface-subtle)',
                  borderColor:
                    accentId === 'system' ? 'var(--fl-accent)' : 'var(--fl-border)',
                  color: 'var(--fl-text-primary)',
                }}
              >
                <span className="flex items-center gap-2.5">
                  <span
                    className="h-4 w-4 rounded-full border"
                    style={{
                      background:
                        'conic-gradient(from 90deg, #2563EB, #0F766E, #147A39, #4F46E5, #2563EB)',
                      borderColor: 'var(--fl-border-strong)',
                    }}
                    aria-hidden="true"
                  />
                  System accent
                </span>
                {accentId === 'system' && (
                  <Check className="h-4 w-4" style={{ color: 'var(--fl-accent)' }} />
                )}
              </button>

              {/* 2×2 Built-in Palette Grid */}
              <div className="mt-2.5 grid grid-cols-2 gap-2.5">
                {BUILT_IN_ACCENT_ORDER.map((id) => {
                  const palette = ACCENT_PALETTES[id];
                  const isActive = accentId === id;
                  return (
                    <button
                      key={id}
                      type="button"
                      aria-pressed={isActive}
                      onClick={() => onChangeAccentId(id)}
                      className="flex h-12 items-center justify-between rounded-xl border px-3.5 text-sm font-semibold transition-colors hover:bg-[var(--fl-surface-subtle)]"
                      style={{
                        backgroundColor: isActive
                          ? 'var(--fl-accent-tonal)'
                          : 'var(--fl-surface-subtle)',
                        borderColor: isActive ? 'var(--fl-accent)' : 'var(--fl-border)',
                        color: 'var(--fl-text-primary)',
                      }}
                    >
                      <span className="flex items-center gap-2.5">
                        <span
                          className="h-4 w-4 rounded-full shrink-0"
                          style={{ backgroundColor: palette.swatch }}
                          aria-hidden="true"
                        />
                        <span>{palette.label}</span>
                      </span>
                      {isActive && (
                        <Check className="h-4 w-4 shrink-0" style={{ color: 'var(--fl-accent)' }} />
                      )}
                    </button>
                  );
                })}
              </div>
            </div>
          </div>
        )}

        {/* TAB 3: ABOUT (Settings -> About with Back action per building.md Navigation Hygiene) */}
        {activeTab === 'about' && (
          <div className="space-y-4">
            <div
              className="rounded-xl border p-4"
              style={{
                backgroundColor: 'var(--fl-surface-subtle)',
                borderColor: 'var(--fl-border)',
              }}
            >
              <p className="font-display text-base font-bold" style={{ color: 'var(--fl-text-primary)' }}>
                Chilavu Budget Tracker
              </p>
              <p className="mt-1 text-sm" style={{ color: 'var(--fl-text-secondary)' }}>
                Offline-first personal expense tracker designed with a unified semantic Material 3 theming architecture ready for Web, Debian Linux, and Android parity.
              </p>
              <p className="mt-3 text-xs" style={{ color: 'var(--fl-text-muted)' }}>
                Privacy: All expense entries, limits, and appearance preferences are stored exclusively on your device with zero cloud upload.
              </p>
            </div>

            <button
              type="button"
              onClick={() => setActiveTab('limits')}
              className="inline-flex h-10 items-center gap-2 rounded-xl border px-4 text-sm font-semibold transition-colors hover:bg-[var(--fl-surface-muted)]"
              style={{
                borderColor: 'var(--fl-border-strong)',
                color: 'var(--fl-text-primary)',
              }}
            >
              <ArrowLeft className="h-4 w-4" />
              Back to Settings
            </button>
          </div>
        )}

        {/* Settings Footer Link to About */}
        {activeTab !== 'about' && (
          <div
            className="mt-6 flex items-center justify-between border-t pt-4"
            style={{ borderColor: 'var(--fl-border)' }}
          >
            <button
              type="button"
              onClick={() => setActiveTab('about')}
              className="inline-flex items-center gap-1.5 text-xs font-semibold transition-opacity hover:opacity-80"
              style={{ color: 'var(--fl-text-secondary)' }}
            >
              <Info className="h-4 w-4" />
              About Chilavu Budget Tracker
            </button>

            <button
              type="button"
              onClick={onClose}
              className="rounded-xl px-4 py-2 text-xs font-semibold transition-colors hover:bg-[var(--fl-surface-muted)]"
              style={{ color: 'var(--fl-text-primary)' }}
            >
              Done
            </button>
          </div>
        )}
      </div>
    </div>
  );
}
