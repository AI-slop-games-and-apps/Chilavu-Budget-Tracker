import { Moon, Plus, Settings, Sun, X } from 'lucide-react';

export type ActiveTab = 'overview' | 'month' | 'analysis';

interface TopBarProps {
  activeTab: ActiveTab;
  onChangeTab: (tab: ActiveTab) => void;
  effectiveDark: boolean;
  onToggleDarkMode: () => void;
  onOpenSettings: () => void;
  onOpenAddExpense: () => void;
  hasDemoData: boolean;
  onClearDemoData: () => void;
}

export function TopBar({
  activeTab,
  onChangeTab,
  effectiveDark,
  onToggleDarkMode,
  onOpenSettings,
  onOpenAddExpense,
  hasDemoData,
  onClearDemoData,
}: TopBarProps) {
  return (
    <header
      className="sticky top-0 z-30 border-b backdrop-blur-md"
      style={{
        backgroundColor: 'color-mix(in srgb, var(--fl-surface) 92%, transparent)',
        borderColor: 'var(--fl-border)',
      }}
    >
      <div className="mx-auto flex h-14 max-w-6xl items-center justify-between gap-4 px-4 sm:h-16 sm:gap-8 sm:px-6">
        {/* Zone 1: Single-line Brand Wordmark */}
        <button
          type="button"
          onClick={() => onChangeTab('overview')}
          className="font-display flex min-w-0 items-center gap-2 text-[15px] font-bold tracking-tight whitespace-nowrap sm:gap-2.5 sm:text-lg"
          style={{ color: 'var(--fl-text-primary)' }}
        >
          <span
            className="flex h-7 w-7 items-center justify-center rounded-lg shrink-0"
            style={{ backgroundColor: 'var(--fl-accent)', color: 'var(--fl-on-accent)' }}
            aria-hidden="true"
          >
            <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none">
              <rect x="3" y="13" width="4" height="8" rx="1.2" fill="currentColor" fillOpacity="0.65" />
              <rect x="10" y="9" width="4" height="12" rx="1.2" fill="currentColor" />
              <rect x="17" y="5" width="4" height="16" rx="1.2" fill="currentColor" fillOpacity="0.85" />
            </svg>
          </span>
          <span className="truncate">Chilavu Budget Tracker</span>
        </button>

        {/* Zone 2: Primary navigation links (desktop) */}
        <nav aria-label="Primary" className="hidden md:flex items-center gap-7">
          {(
            [
              { id: 'overview', label: 'Overview' },
              { id: 'month', label: 'Month View' },
              { id: 'analysis', label: 'Analysis' },
            ] as const
          ).map((item) => {
            const isActive = activeTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => onChangeTab(item.id)}
                aria-current={isActive ? 'page' : undefined}
                className="relative py-2 text-sm font-semibold whitespace-nowrap shrink-0 transition-colors"
                style={{
                  color: isActive ? 'var(--fl-accent)' : 'var(--fl-text-secondary)',
                }}
              >
                {item.label}
                {isActive && (
                  <span
                    className="absolute inset-x-0 -bottom-[17px] h-[2px] rounded-full"
                    style={{ backgroundColor: 'var(--fl-accent)' }}
                    aria-hidden="true"
                  />
                )}
              </button>
            );
          })}
        </nav>

        {/* Zone 3: Demo clear button + Controls + Primary Add Expense (+) button */}
        <div className="flex items-center gap-1 sm:gap-2 shrink-0">
          {hasDemoData && (
            <button
              type="button"
              onClick={onClearDemoData}
              aria-label="Remove demo data"
              title="Click to remove demo data"
              className="inline-flex h-9 items-center gap-1 rounded-xl border px-2.5 text-xs font-semibold whitespace-nowrap shrink-0 transition-opacity hover:opacity-85 active:scale-[0.98] sm:h-10 sm:px-3"
              style={{
                backgroundColor: 'var(--fl-accent-tonal)',
                borderColor: 'var(--fl-accent-border)',
                color: 'var(--fl-accent)',
              }}
            >
              <span>Demo</span>
              <X className="h-3.5 w-3.5 stroke-[2.25]" />
            </button>
          )}

          <button
            type="button"
            onClick={onToggleDarkMode}
            aria-label={effectiveDark ? 'Switch to light mode' : 'Switch to dark mode'}
            title={effectiveDark ? 'Switch to light mode' : 'Switch to dark mode'}
            className="flex h-9 w-9 items-center justify-center rounded-xl transition-colors hover:bg-[var(--fl-surface-muted)] sm:h-10 sm:w-10"
            style={{ color: 'var(--fl-text-secondary)' }}
          >
            {effectiveDark ? <Sun className="h-[18px] w-[18px]" /> : <Moon className="h-[18px] w-[18px]" />}
          </button>

          <button
            type="button"
            onClick={onOpenSettings}
            aria-label="Open settings"
            title="Settings"
            className="flex h-10 w-10 items-center justify-center rounded-xl transition-colors hover:bg-[var(--fl-surface-muted)]"
            style={{ color: 'var(--fl-text-secondary)' }}
          >
            <Settings className="h-[18px] w-[18px]" />
          </button>

          <button
            type="button"
            onClick={onOpenAddExpense}
            aria-label="Add new expense"
            title="Add new expense"
            className="flex h-10 items-center gap-1.5 rounded-xl px-3.5 text-sm font-semibold whitespace-nowrap shrink-0 transition-opacity hover:opacity-90 active:scale-[0.98]"
            style={{
              backgroundColor: 'var(--fl-accent)',
              color: 'var(--fl-on-accent)',
            }}
          >
            <Plus className="h-4 w-4 stroke-[2.5]" />
            <span className="hidden sm:inline">Add Expense</span>
          </button>
        </div>
      </div>
    </header>
  );
}
