# Chilavu Budget Tracker

Personal expense tracker built with React, TypeScript, Vite, and Tailwind CSS, structured for cross-platform parity with a future Qt 6 QML native target and unified GitHub Actions CI/CD.

## Folder Map & Data Flow

```text
.github/workflows/
  build.yml                  # Unified CI/CD: GitHub Pages + Debian (.deb) + Android (.apk) + Releases
public/
  chilavu-icon.svg           # Canonical vector app icon
src/
  utils/
    expenses.ts              # Pure expense aggregation, filtering, keypad, calendar & suggestion logic
    expenses.test.ts         # Node test runner unit tests
    theme.ts                 # FitLink semantic theme palettes & contrast-safe deriveAccentRamp()
    theme.test.ts            # Theme contrast & vector unit tests
  services/
    storageService.ts        # Local on-device localStorage persistence & CSV export
  hooks/
    useExpenses.ts           # Connects UI components to expense state and storageService
    useTheme.ts              # Manages independent themeMode + accentId and CSS custom properties
  components/                # Material 3 inspired responsive UI views and dialogs
```

**Data Flow**: `UI Components -> React Hooks (useExpenses, useTheme) -> Pure Logic (src/utils) & Platform Service (src/services/storageService)`

## Development

- `npm run dev` — Start local development server on port 3000
- `npx --yes tsx --test src/utils/*.test.ts` — Run pure logic unit tests
- `npm run lint` — TypeScript type check (`tsc --noEmit`)
- `npm run build` — Production build
