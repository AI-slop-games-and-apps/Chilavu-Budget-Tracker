import { CATEGORY_META, type CategoryFilter } from '../utils/expenses';

interface CategoryFilterBarProps {
  value: CategoryFilter;
  onChange: (value: CategoryFilter) => void;
  ariaLabel?: string;
}

const OPTIONS: Array<{ id: CategoryFilter; label: string }> = [
  { id: 'all', label: 'All' },
  { id: 'food', label: CATEGORY_META.food.label },
  { id: 'travel', label: CATEGORY_META.travel.label },
  { id: 'others', label: CATEGORY_META.others.label },
];

export function CategoryFilterBar({
  value,
  onChange,
  ariaLabel = 'Filter expenses by category',
}: CategoryFilterBarProps) {
  return (
    <div
      role="group"
      aria-label={ariaLabel}
      className="inline-flex items-center gap-1 rounded-xl border p-1"
      style={{
        backgroundColor: 'var(--fl-surface-subtle)',
        borderColor: 'var(--fl-border)',
      }}
    >
      {OPTIONS.map((opt) => {
        const isActive = value === opt.id;
        return (
          <button
            key={opt.id}
            type="button"
            aria-pressed={isActive}
            onClick={() => onChange(opt.id)}
            className="min-h-[36px] rounded-lg px-3 py-1.5 text-xs font-semibold whitespace-nowrap shrink-0 transition-colors sm:text-sm"
            style={{
              backgroundColor: isActive ? 'var(--fl-accent)' : 'transparent',
              color: isActive ? 'var(--fl-on-accent)' : 'var(--fl-text-secondary)',
            }}
          >
            {opt.label}
          </button>
        );
      })}
    </div>
  );
}
