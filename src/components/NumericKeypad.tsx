import { Delete } from 'lucide-react';

interface NumericKeypadProps {
  onKey: (key: string) => void;
}

const KEYS: Array<{ value: string; label: string; ariaLabel: string }> = [
  { value: '1', label: '1', ariaLabel: 'Digit 1' },
  { value: '2', label: '2', ariaLabel: 'Digit 2' },
  { value: '3', label: '3', ariaLabel: 'Digit 3' },
  { value: '4', label: '4', ariaLabel: 'Digit 4' },
  { value: '5', label: '5', ariaLabel: 'Digit 5' },
  { value: '6', label: '6', ariaLabel: 'Digit 6' },
  { value: '7', label: '7', ariaLabel: 'Digit 7' },
  { value: '8', label: '8', ariaLabel: 'Digit 8' },
  { value: '9', label: '9', ariaLabel: 'Digit 9' },
  { value: '.', label: '.', ariaLabel: 'Decimal point' },
  { value: '0', label: '0', ariaLabel: 'Digit 0' },
  { value: 'BACKSPACE', label: 'BACKSPACE', ariaLabel: 'Backspace' },
];

export function NumericKeypad({ onKey }: NumericKeypadProps) {
  return (
    <div
      className="grid grid-cols-3 gap-2"
      role="group"
      aria-label="Amount numeric keypad"
      data-testid="numeric-keypad"
    >
      {KEYS.map((key) => {
        const isBackspace = key.value === 'BACKSPACE';
        return (
          <button
            key={key.value}
            type="button"
            onClick={() => onKey(key.value)}
            aria-label={key.ariaLabel}
            className="font-mono-num flex h-12 min-h-[44px] items-center justify-center rounded-xl border text-lg font-semibold transition-colors active:scale-[0.97] hover:bg-[var(--fl-surface-muted)]"
            style={{
              backgroundColor: 'var(--fl-surface-subtle)',
              borderColor: 'var(--fl-border)',
              color: 'var(--fl-text-primary)',
            }}
          >
            {isBackspace ? <Delete className="h-5 w-5" /> : key.label}
          </button>
        );
      })}
    </div>
  );
}
