export type ThemeMode = 'system' | 'light' | 'dark';
export type BuiltInAccentId = 'cobalt' | 'teal' | 'sage' | 'indigo';
export type AccentId = 'system' | BuiltInAccentId;

export interface AccentRamp {
  accent: string;
  hover: string;
  tonal: string;
  border: string;
  onAccent: string;
}

export interface AccentPalette {
  id: BuiltInAccentId;
  label: string;
  swatch: string;
  light: AccentRamp;
  dark: AccentRamp;
}

export interface RgbColor {
  r: number;
  g: number;
  b: number;
}

export const ACCENT_PALETTES: Record<BuiltInAccentId, AccentPalette> = {
  cobalt: {
    id: 'cobalt',
    label: 'Cobalt Blue',
    swatch: '#2563EB',
    light: {
      accent: '#2563EB',
      hover: '#1D4ED8',
      tonal: '#EFF6FF',
      border: '#BFDBFE',
      onAccent: '#FFFFFF',
    },
    dark: {
      accent: '#60A5FA',
      hover: '#93C5FD',
      tonal: 'rgba(37, 99, 235, 0.22)',
      border: 'rgba(96, 165, 250, 0.45)',
      onAccent: '#0B0F17',
    },
  },
  teal: {
    id: 'teal',
    label: 'Deep Teal',
    swatch: '#0F766E',
    light: {
      accent: '#0F766E',
      hover: '#115E59',
      tonal: '#CCFBF1',
      border: '#99F6E4',
      onAccent: '#FFFFFF',
    },
    dark: {
      accent: '#2DD4BF',
      hover: '#5EEAD4',
      tonal: 'rgba(20, 184, 166, 0.22)',
      border: 'rgba(45, 212, 191, 0.45)',
      onAccent: '#0B0F17',
    },
  },
  sage: {
    id: 'sage',
    label: 'Pine Sage',
    swatch: '#147A39',
    light: {
      accent: '#147A39',
      hover: '#166534',
      tonal: '#DCFCE7',
      border: '#BBF7D0',
      onAccent: '#FFFFFF',
    },
    dark: {
      accent: '#4ADE80',
      hover: '#86EFAC',
      tonal: 'rgba(34, 197, 94, 0.22)',
      border: 'rgba(74, 222, 128, 0.45)',
      onAccent: '#0B0F17',
    },
  },
  indigo: {
    id: 'indigo',
    label: 'Slate Indigo',
    swatch: '#4F46E5',
    light: {
      accent: '#4F46E5',
      hover: '#4338CA',
      tonal: '#EEF2FF',
      border: '#C7D2FE',
      onAccent: '#FFFFFF',
    },
    dark: {
      accent: '#818CF8',
      hover: '#A5B4FC',
      tonal: 'rgba(99, 102, 241, 0.22)',
      border: 'rgba(129, 140, 248, 0.45)',
      onAccent: '#0B0F17',
    },
  },
};

export const BUILT_IN_ACCENT_ORDER: BuiltInAccentId[] = [
  'cobalt',
  'teal',
  'sage',
  'indigo',
];

const LIGHT_SURFACES: Array<{ base: RgbColor; tint: number }> = [
  { base: { r: 0xf6, g: 0xf7, b: 0xf9 }, tint: 0.04 },
  { base: { r: 0xff, g: 0xff, b: 0xff }, tint: 0.025 },
  { base: { r: 0xf8, g: 0xf9, b: 0xfa }, tint: 0.045 },
];

const DARK_SURFACES: Array<{ base: RgbColor; tint: number }> = [
  { base: { r: 0x0b, g: 0x0f, b: 0x17 }, tint: 0.04 },
  { base: { r: 0x12, g: 0x17, b: 0x22 }, tint: 0.045 },
  { base: { r: 0x18, g: 0x1f, b: 0x2c }, tint: 0.06 },
];

const WHITE_RGB: RgbColor = { r: 255, g: 255, b: 255 };
const BLACK_RGB: RgbColor = { r: 0, g: 0, b: 0 };
const ON_ACCENT_DARK_RGB: RgbColor = { r: 0x0b, g: 0x0f, b: 0x17 };

export function parseColorString(input: string): RgbColor | null {
  const trimmed = input.trim();
  const hexMatch = /^#([0-9a-fA-F]{6})$/.exec(trimmed);
  if (hexMatch) {
    const hex = hexMatch[1];
    return {
      r: parseInt(hex.slice(0, 2), 16),
      g: parseInt(hex.slice(2, 4), 16),
      b: parseInt(hex.slice(4, 6), 16),
    };
  }
  const rgbMatch = /^rgba?\(\s*(\d+)\s*[,\s]\s*(\d+)\s*[,\s]\s*(\d+)/i.exec(trimmed);
  if (rgbMatch) {
    return {
      r: clampByte(Number(rgbMatch[1])),
      g: clampByte(Number(rgbMatch[2])),
      b: clampByte(Number(rgbMatch[3])),
    };
  }
  return null;
}

export function rgbToHex({ r, g, b }: RgbColor): string {
  const toHex = (v: number) => clampByte(Math.round(v)).toString(16).padStart(2, '0').toUpperCase();
  return `#${toHex(r)}${toHex(g)}${toHex(b)}`;
}

export function mixRgb(base: RgbColor, overlay: RgbColor, weight: number): RgbColor {
  const w = Math.max(0, Math.min(1, weight));
  return {
    r: Math.round(base.r * (1 - w) + overlay.r * w),
    g: Math.round(base.g * (1 - w) + overlay.g * w),
    b: Math.round(base.b * (1 - w) + overlay.b * w),
  };
}

export function rgbToHsl({ r, g, b }: RgbColor): { h: number; s: number; l: number } {
  const rn = r / 255;
  const gn = g / 255;
  const bn = b / 255;
  const max = Math.max(rn, gn, bn);
  const min = Math.min(rn, gn, bn);
  const l = (max + min) / 2;

  if (max === min) {
    return { h: 0, s: 0, l: l * 100 };
  }

  const d = max - min;
  const s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
  let h = 0;
  if (max === rn) {
    h = (gn - bn) / d + (gn < bn ? 6 : 0);
  } else if (max === gn) {
    h = (bn - rn) / d + 2;
  } else {
    h = (rn - gn) / d + 4;
  }
  return { h: h * 60, s: s * 100, l: l * 100 };
}

export function hslToRgb(h: number, s: number, l: number): RgbColor {
  const hn = ((h % 360) + 360) % 360;
  const sn = Math.max(0, Math.min(100, s)) / 100;
  const ln = Math.max(0, Math.min(100, l)) / 100;

  if (sn === 0) {
    const v = Math.round(ln * 255);
    return { r: v, g: v, b: v };
  }

  const q = ln < 0.5 ? ln * (1 + sn) : ln + sn - ln * sn;
  const p = 2 * ln - q;
  const hue2rgb = (t: number) => {
    let tn = t;
    if (tn < 0) tn += 1;
    if (tn > 1) tn -= 1;
    if (tn < 1 / 6) return p + (q - p) * 6 * tn;
    if (tn < 1 / 2) return q;
    if (tn < 2 / 3) return p + (q - p) * (2 / 3 - tn) * 6;
    return p;
  };

  const hk = hn / 360;
  return {
    r: Math.round(hue2rgb(hk + 1 / 3) * 255),
    g: Math.round(hue2rgb(hk) * 255),
    b: Math.round(hue2rgb(hk - 1 / 3) * 255),
  };
}

export function relativeLuminance({ r, g, b }: RgbColor): number {
  const linearize = (channel: number) => {
    const c = channel / 255;
    return c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
  };
  return 0.2126 * linearize(r) + 0.7152 * linearize(g) + 0.0722 * linearize(b);
}

export function contrastRatio(a: RgbColor, b: RgbColor): number {
  const lumA = relativeLuminance(a);
  const lumB = relativeLuminance(b);
  const lighter = Math.max(lumA, lumB);
  const darker = Math.min(lumA, lumB);
  return (lighter + 0.05) / (darker + 0.05);
}

function passesSurfaceContrast(candidate: RgbColor, isDark: boolean): boolean {
  const surfaces = isDark ? DARK_SURFACES : LIGHT_SURFACES;
  return surfaces.every(({ base, tint }) => {
    const tintedSurface = mixRgb(base, candidate, tint);
    return contrastRatio(candidate, tintedSurface) >= 4.5;
  });
}

export function isValidSystemAccent(color: RgbColor | null): color is RgbColor {
  if (!color) return false;
  if (color.r === 0 && color.g === 0 && color.b === 0) return false;
  const hsl = rgbToHsl(color);
  // Match Qt's 0-255 thresholds: saturation >= 20 (~7.8%), lightness in [35, 220] (~13.7% to 86.3%)
  const sat255 = (hsl.s / 100) * 255;
  const light255 = (hsl.l / 100) * 255;
  return sat255 >= 20 && light255 >= 35 && light255 <= 220;
}

/**
 * Derives a contrast-safe accent ramp from an arbitrary OS accent color,
 * matching THEMING.md Section 2 (System Accent Ramp) on both Web and Qt.
 */
export function deriveAccentRamp(baseInput: string | RgbColor, isDark: boolean): AccentRamp {
  const parsed = typeof baseInput === 'string' ? parseColorString(baseInput) : baseInput;
  if (!isValidSystemAccent(parsed)) {
    return isDark ? ACCENT_PALETTES.cobalt.dark : ACCENT_PALETTES.cobalt.light;
  }

  const { h, s, l: initialL } = rgbToHsl(parsed);
  let l = initialL;
  let candidate: RgbColor = parsed;
  let passed = passesSurfaceContrast(candidate, isDark);

  const step = isDark ? 2 : -2;
  while (!passed) {
    l += step;
    if (l < 10 || l > 90) {
      return isDark ? ACCENT_PALETTES.cobalt.dark : ACCENT_PALETTES.cobalt.light;
    }
    candidate = hslToRgb(h, s, l);
    passed = passesSurfaceContrast(candidate, isDark);
  }

  const accentHex = rgbToHex(candidate);
  const hoverRgb = isDark ? mixRgb(candidate, WHITE_RGB, 0.2) : mixRgb(candidate, BLACK_RGB, 0.15);
  const tonal = isDark
    ? `rgba(${candidate.r}, ${candidate.g}, ${candidate.b}, 0.22)`
    : rgbToHex(mixRgb(WHITE_RGB, candidate, 0.07));
  const border = isDark
    ? `rgba(${candidate.r}, ${candidate.g}, ${candidate.b}, 0.45)`
    : rgbToHex(mixRgb(WHITE_RGB, candidate, 0.25));

  const whiteContrast = contrastRatio(candidate, WHITE_RGB);
  const darkContrast = contrastRatio(candidate, ON_ACCENT_DARK_RGB);
  const onAccent = whiteContrast >= darkContrast ? '#FFFFFF' : '#0B0F17';

  return {
    accent: accentHex,
    hover: rgbToHex(hoverRgb),
    tonal,
    border,
    onAccent,
  };
}

export function resolveAccentRamp(
  accentId: AccentId,
  isDark: boolean,
  systemAccentColor: string | null,
): AccentRamp {
  if (accentId === 'system') {
    if (systemAccentColor) {
      return deriveAccentRamp(systemAccentColor, isDark);
    }
    return isDark ? ACCENT_PALETTES.cobalt.dark : ACCENT_PALETTES.cobalt.light;
  }
  const palette = ACCENT_PALETTES[accentId] ?? ACCENT_PALETTES.cobalt;
  return isDark ? palette.dark : palette.light;
}

export function resolveEffectiveDark(themeMode: ThemeMode, systemPrefersDark: boolean): boolean {
  if (themeMode === 'dark') return true;
  if (themeMode === 'light') return false;
  return systemPrefersDark;
}

function clampByte(n: number): number {
  return Math.max(0, Math.min(255, n));
}
