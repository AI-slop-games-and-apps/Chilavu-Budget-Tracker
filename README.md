# Chilavu Budget Tracker

Cross-platform personal expense tracker shipping simultaneously to **Web (GitHub Pages)**, **Debian Linux (`.deb` for `amd64` and `arm64`)**, and **Android (`.apk` for `arm64-v8a` and `armeabi-v7a`)** with unified Material 3 design and theming.

## Folder Map & Data Flow

```text
.github/workflows/
  build.yml                  # Unified CI/CD: GitHub Pages + Debian (.deb) + Android (.apk) + Releases
public/
  chilavu-icon.svg           # Canonical vector app icon
src/                         # Web App (React + TypeScript + Vite + Tailwind CSS)
  utils/
    expenses.ts              # Pure expense aggregation, filtering, keypad, calendar & suggestion logic
    expenses.test.ts         # Node test runner unit tests
    theme.ts                 # Semantic theme palettes & contrast-safe deriveAccentRamp()
    theme.test.ts            # Theme contrast & vector unit tests
  services/
    storageService.ts        # Local on-device localStorage persistence & CSV export
  hooks/
    useExpenses.ts           # Connects UI components to expense state and storageService
    useTheme.ts              # Manages independent themeMode + accentId and CSS custom properties
  components/                # Responsive Material 3 UI views and dialogs
qt-qml-app/                  # Native App (Qt 6 QML + C++20 for Debian Linux & Android)
  CMakeLists.txt             # Unified CMake build for Debian, Android, and Qt Test suites
  src/
    main.cpp                 # Startup lifecycle (ThemeManager -> QQuickStyle -> QQmlApplicationEngine)
    logic/
      ThemeManager.{h,cpp}   # QML singleton: contrast-safe system accent ramp, DE detection, QSettings
      BudgetLogic.{h,cpp}    # Pure C++20 expense, chart, keypad, suggestion, and calendar calculations
      BudgetController.{h,cpp} # QML singleton exposing reactive properties and actions
    services/
      StorageService.{h,cpp} # Local JSON storage (AppDataLocation) and CSV export
  tests/                     # Qt Test unit tests (tst_budget_logic, tst_theme_manager)
  qml/
    Main.qml                 # Responsive ApplicationWindow (TopBar on desktop, bottom bar on mobile)
    components/              # Custom Canvas vector icons, charts, calendar, keypad, and dialogs
    views/                   # OverviewView, MonthView, AnalysisView
  packaging/                 # FreeDesktop .desktop entry and scalable hicolor SVG icon
  debian/                    # Debian packaging metadata (changelog, control, copyright, rules)
  android/                   # AndroidManifest.xml, adaptive icon XMLs, and density PNG fallbacks
  scripts/                   # build-debian.sh and build-android.sh
```

**Data Flow**:
- **Web**: `UI Components -> React Hooks (useExpenses, useTheme) -> Pure Logic (src/utils) & Platform Service (src/services/storageService)`
- **Qt 6 (Debian & Android)**: `QML Views/Components -> QML Singletons (BudgetController, ThemeManager) -> Pure Logic (BudgetLogic) & Platform Service (StorageService)`

## Development

### Web
- `npm run dev` — Start local development server on port 3000
- `npx --yes tsx --test src/utils/*.test.ts` — Run pure logic unit tests
- `npm run lint` — TypeScript type check (`tsc --noEmit`)
- `npm run build` — Production build

### Native Debian & Android (Qt 6)
- `cd qt-qml-app && ./scripts/build-debian.sh amd64` — Build & test native Qt 6 app and produce `.deb`
- `cd qt-qml-app && ./scripts/build-android.sh arm64-v8a` — Cross-compile Android `.apk` (requires `QT_HOST_PATH`, `QT_ANDROID_PATH`, `ANDROID_SDK_ROOT`, `ANDROID_NDK_ROOT`)
