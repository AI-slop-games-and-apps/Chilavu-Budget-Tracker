import test from 'node:test';
import assert from 'node:assert/strict';
import {
  ACCENT_PALETTES,
  contrastRatio,
  deriveAccentRamp,
  mixRgb,
  parseColorString,
  resolveEffectiveDark,
} from './theme';

test('deriveAccentRamp meets >= 4.5:1 contrast on Canvas, Surface, and Surface Subtle for all reference vectors', () => {
  const vectors = ['#2563EB', '#FBC02D', '#E91E63', '#4CAF50'];
  const lightSurfaces = [
    { base: { r: 0xf6, g: 0xf7, b: 0xf9 }, tint: 0.04 },
    { base: { r: 0xff, g: 0xff, b: 0xff }, tint: 0.025 },
    { base: { r: 0xf8, g: 0xf9, b: 0xfa }, tint: 0.045 },
  ];
  const darkSurfaces = [
    { base: { r: 0x0b, g: 0x0f, b: 0x17 }, tint: 0.04 },
    { base: { r: 0x12, g: 0x17, b: 0x22 }, tint: 0.045 },
    { base: { r: 0x18, g: 0x1f, b: 0x2c }, tint: 0.06 },
  ];

  for (const hex of vectors) {
    const lightRamp = deriveAccentRamp(hex, false);
    const lightRgb = parseColorString(lightRamp.accent)!;
    for (const s of lightSurfaces) {
      assert.ok(
        contrastRatio(lightRgb, mixRgb(s.base, lightRgb, s.tint)) >= 4.5,
        `Light ramp for ${hex} (${lightRamp.accent}) failed 4.5:1 contrast`,
      );
    }

    const darkRamp = deriveAccentRamp(hex, true);
    const darkRgb = parseColorString(darkRamp.accent)!;
    for (const s of darkSurfaces) {
      assert.ok(
        contrastRatio(darkRgb, mixRgb(s.base, darkRgb, s.tint)) >= 4.5,
        `Dark ramp for ${hex} (${darkRamp.accent}) failed 4.5:1 contrast`,
      );
    }
  }
});

test('deriveAccentRamp matches THEMING.md reference behavior for cobalt and yellow', () => {
  const cobaltLight = deriveAccentRamp('#2563EB', false);
  assert.equal(cobaltLight.accent, '#2563EB');

  const yellowLight = deriveAccentRamp('#FBC02D', false);
  assert.notEqual(yellowLight.accent, '#FBC02D');
  assert.equal(yellowLight.onAccent, '#FFFFFF');

  const yellowDark = deriveAccentRamp('#FBC02D', true);
  assert.equal(yellowDark.accent, '#FBC02D');
  assert.equal(yellowDark.onAccent, '#0B0F17');
});

test('deriveAccentRamp falls back to Cobalt Blue on invalid or black system color', () => {
  assert.deepEqual(deriveAccentRamp('#000000', false), ACCENT_PALETTES.cobalt.light);
  assert.deepEqual(deriveAccentRamp('rgb(0, 0, 0)', true), ACCENT_PALETTES.cobalt.dark);
  assert.deepEqual(deriveAccentRamp('#808080', false), ACCENT_PALETTES.cobalt.light);
});

test('resolveEffectiveDark handles system, light, and dark modes independently', () => {
  assert.equal(resolveEffectiveDark('light', true), false);
  assert.equal(resolveEffectiveDark('dark', false), true);
  assert.equal(resolveEffectiveDark('system', true), true);
  assert.equal(resolveEffectiveDark('system', false), false);
});
