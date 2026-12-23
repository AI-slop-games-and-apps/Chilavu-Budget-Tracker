import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  resolveAccentRamp,
  resolveEffectiveDark,
  type AccentId,
  type AccentRamp,
  type ThemeMode,
} from '../utils/theme';

function probeSystemAccentColor(): string | null {
  if (typeof document === 'undefined' || !document.body) return null;
  const probe = document.createElement('span');
  probe.style.color = 'AccentColor';
  probe.style.position = 'fixed';
  probe.style.visibility = 'hidden';
  probe.style.pointerEvents = 'none';
  document.body.appendChild(probe);
  const computed = window.getComputedStyle(probe).color;
  probe.remove();

  if (!computed || computed === 'rgb(0, 0, 0)' || computed === 'rgba(0, 0, 0, 0)') {
    return null;
  }
  return computed;
}

export interface UseThemeResult {
  themeMode: ThemeMode;
  accentId: AccentId;
  effectiveDark: boolean;
  ramp: AccentRamp;
  setThemeMode: (mode: ThemeMode) => void;
  setAccentId: (accent: AccentId) => void;
  toggleDarkMode: () => void;
}

export function useTheme(
  themeMode: ThemeMode,
  accentId: AccentId,
  onChangeThemeMode: (mode: ThemeMode) => void,
  onChangeAccentId: (accent: AccentId) => void,
): UseThemeResult {
  const [systemPrefersDark, setSystemPrefersDark] = useState<boolean>(() => {
    if (typeof window === 'undefined' || !window.matchMedia) return false;
    return window.matchMedia('(prefers-color-scheme: dark)').matches;
  });

  const [systemAccent, setSystemAccent] = useState<string | null>(null);

  useEffect(() => {
    if (typeof window === 'undefined' || !window.matchMedia) return;
    const mq = window.matchMedia('(prefers-color-scheme: dark)');
    const handleChange = (event: MediaQueryListEvent) => {
      setSystemPrefersDark(event.matches);
      if (accentId === 'system') {
        setSystemAccent(probeSystemAccentColor());
      }
    };
    setSystemPrefersDark(mq.matches);
    mq.addEventListener('change', handleChange);
    return () => mq.removeEventListener('change', handleChange);
  }, [accentId]);

  useEffect(() => {
    if (accentId === 'system') {
      setSystemAccent(probeSystemAccentColor());
    } else {
      setSystemAccent(null);
    }
  }, [accentId]);

  const effectiveDark = useMemo(
    () => resolveEffectiveDark(themeMode, systemPrefersDark),
    [themeMode, systemPrefersDark],
  );

  const ramp = useMemo(
    () => resolveAccentRamp(accentId, effectiveDark, systemAccent),
    [accentId, effectiveDark, systemAccent],
  );

  useEffect(() => {
    if (typeof document === 'undefined') return;
    const root = document.documentElement;
    root.setAttribute('data-theme', effectiveDark ? 'dark' : 'light');
    root.classList.toggle('dark', effectiveDark);

    root.style.setProperty('--fl-accent', ramp.accent);
    root.style.setProperty('--fl-accent-hover', ramp.hover);
    root.style.setProperty('--fl-accent-tonal', ramp.tonal);
    root.style.setProperty('--fl-accent-border', ramp.border);
    root.style.setProperty('--fl-on-accent', ramp.onAccent);
  }, [effectiveDark, ramp]);

  // Independence rule (THEMING.md §4): toggling dark mode only sets themeMode, never accentId
  const toggleDarkMode = useCallback(() => {
    onChangeThemeMode(effectiveDark ? 'light' : 'dark');
  }, [effectiveDark, onChangeThemeMode]);

  return {
    themeMode,
    accentId,
    effectiveDark,
    ramp,
    setThemeMode: onChangeThemeMode,
    setAccentId: onChangeAccentId,
    toggleDarkMode,
  };
}
