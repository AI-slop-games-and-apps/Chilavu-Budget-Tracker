import { BarChart3, CalendarDays, TrendingUp } from 'lucide-react';
import type { ActiveTab } from './TopBar';

interface MobileBottomNavProps {
  activeTab: ActiveTab;
  onChangeTab: (tab: ActiveTab) => void;
}

export function MobileBottomNav({ activeTab, onChangeTab }: MobileBottomNavProps) {
  const items: Array<{ id: ActiveTab; label: string; icon: typeof BarChart3 }> = [
    { id: 'overview', label: 'Overview', icon: BarChart3 },
    { id: 'month', label: 'Month', icon: CalendarDays },
    { id: 'analysis', label: 'Analysis', icon: TrendingUp },
  ];

  return (
    <nav
      aria-label="Mobile navigation"
      className="fixed inset-x-0 bottom-0 z-30 border-t backdrop-blur-md md:hidden"
      style={{
        backgroundColor: 'color-mix(in srgb, var(--fl-surface) 94%, transparent)',
        borderColor: 'var(--fl-border)',
      }}
    >
      <div className="grid h-14 grid-cols-3 items-center px-3">
        {items.map((item) => {
          const Icon = item.icon;
          const isActive = activeTab === item.id;
          return (
            <button
              key={item.id}
              type="button"
              onClick={() => onChangeTab(item.id)}
              aria-current={isActive ? 'page' : undefined}
              className="flex min-h-[44px] flex-col items-center justify-center gap-0.5 rounded-xl transition-colors"
              style={{
                color: isActive ? 'var(--fl-accent)' : 'var(--fl-text-muted)',
              }}
            >
              <span
                className="flex h-7 w-14 items-center justify-center rounded-full transition-colors"
                style={{
                  backgroundColor: isActive ? 'var(--fl-accent-tonal)' : 'transparent',
                }}
              >
                <Icon className="h-[18px] w-[18px]" />
              </span>
              <span className="text-[11px] font-semibold tracking-tight">{item.label}</span>
            </button>
          );
        })}
      </div>
    </nav>
  );
}
