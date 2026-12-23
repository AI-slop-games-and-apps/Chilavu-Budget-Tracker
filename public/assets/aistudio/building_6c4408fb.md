# Cross-Platform Software Architecture & Build Guide (Web, Debian Linux & Android)

This guide defines a repeatable, production-tested engineering workflow for building a single-repository application that ships simultaneously to:

1. **Web (GitHub Pages)** — React + TypeScript + Vite + Tailwind CSS (Material 3)
2. **Debian Linux (`.deb` for `amd64` and `arm64`)** — Qt 6 QML + C++20 + CMake + Ninja (Material 3)
3. **Android (`.apk` for `arm64-v8a` and `armeabi-v7a`)** — Same Qt 6 QML + C++20 codebase compiled with the Android NDK & SDK

It captures the packaging, UI parity, icon, runtime, and CI pitfalls found in practice so new projects avoid repeating them.

---

## 0. Development Workflow: Skeleton → Web → Port → Fix

### Step 1 — Qt Skeleton
- Create a minimal `qt-qml-app/` with icons, packaging and CI. Get Web, `.deb` and `.apk` builds passing.
- Include a tiny test of the riskiest native feature (e.g., microphone, local ML) and try it on a real device.

### Step 2 — Web UI Iteration
- Build and refine the UI and user flows in the Web app only. Leave the skeleton alone.
- Use standard Material 3 components and avoid browser-only CSS that does not map to Qt Quick Controls.
- Keep `FEATURES.md` updated with each screen and behavior.

### Step 3 — Port to Qt
- Port one screen or feature at a time, building after each. Check it against `FEATURES.md`.

### Step 4 — Native Fixes
- Fix platform issues and record recurring ones in the troubleshooting table (Section 10).
- For later features, iterate in Web first, then port only what changed.

---

## 1. Repository Layout & Separation of Concerns

Keep the web application at the repository root and the native Qt 6 QML application in a dedicated subdirectory (`qt-qml-app/`). Both targets share the same design language, feature behavior, and version number, while keeping their build toolchains isolated.

```text
<repo-root>/
├── .github/
│   └── workflows/
│       └── build.yml               # Unified CI: Web Pages + Debian (.deb) + Android (.apk) + Releases
├── README.md                       # Folder map and data flow
├── FEATURES.md                     # Screens and behaviors (porting checklist)
├── LICENSE
├── .gitignore
├── public/
│   └── <app-slug>-icon.svg         # Canonical vector icon shared across Web, Debian, and Android
├── src/
│   ├── components/                 # Material 3 React UI components
│   ├── hooks/                      # React hooks connecting UI to logic and services
│   ├── services/                   # Platform code: audio, files, network
│   ├── utils/                      # App logic: pure, framework-free + unit tests (*.test.ts)
│   └── workers/                    # ES-module Web Workers (e.g., local WASM/ONNX inference)
├── index.html
├── package.json
├── vite.config.ts
└── qt-qml-app/                     # Self-contained native Qt 6 QML + C++20 project
    ├── CMakeLists.txt
    ├── LICENSE
    ├── src/                        # C++20: main.cpp
    │   ├── logic/                  # App logic & QObject models used by QML
    │   └── services/               # Platform code: audio, files, network
    ├── tests/                      # Qt Test unit tests
    ├── qml/                        # Material 3 QML views & custom components
    ├── packaging/
    │   ├── org.example.<app>.desktop
    │   └── <app-slug>.svg
    ├── debian/
    │   ├── changelog
    │   ├── control
    │   ├── copyright
    │   └── rules
    ├── android/
    │   ├── AndroidManifest.xml
    │   └── res/
    │       ├── drawable/           # Adaptive icon foreground, background, & monochrome vectors
    │       ├── mipmap-anydpi-v26/  # Adaptive icon XML wrappers (ic_launcher & ic_launcher_round)
    │       └── mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/  # Anti-aliased PNG fallbacks
    └── scripts/
        ├── build-debian.sh
        └── build-android.sh
```

### Navigation Hygiene
Keep primary navigation to core workflows. Put documentation, licenses, and source/build links in **Settings → About** with a **Back** action, never in the header or bottom bar.

---

## Code Design Rules

- Keep it simple. Write for a human reader, and add a class or abstraction only when it solves a real problem.
- Write as little code as possible: no boilerplate, no speculative features or wrappers, and no copy-pasted blocks. Reuse built-in Qt, React, browser and standard-library features and existing project code before writing new code.
- One responsibility per file, class and component. Consider splitting files over about 300 lines.
- Layers: UI (React/QML) → app logic → platform services (audio, files, network). UI never calls platform APIs directly.
- Encapsulation: C++ data members are private. Expose only what QML needs, through properties, signals and `Q_INVOKABLE` methods.
- Prefer composition over inheritance.
- Use the same feature and service names in Web and Qt (e.g., `RecorderService` in both), so porting is file-by-file.
- In React, use function components and small modules; do not force classes.
- Use clear names. Comments explain why, not what.
- Test app logic without the UI.
- Keep a short map of the folders and data flow in `README.md`.

---

## 2. Material 3 Visual & UX Parity (Web, Debian, and Android)

A common failure mode in multi-platform projects is building a polished web app while leaving the native Debian/Android Qt QML version looking barebones or "stock." Enforce strict parity from day one:

### Theming
Colors, accent palettes, dark mode, Qt Quick Controls style selection, and the shared design tokens are defined in **`THEMING.md`**. Refer to that file for all theming work and do not duplicate it here.

### Qt 6 QML UI Rules
1. **Custom Components & Vector Icons**:
   - Do not rely on raw unstyled Qt controls or emoji characters for icons (emoji rendering differs wildly between Debian and Android).
   - Draw crisp custom vector icons (SVG or QML `Canvas` paths) and always include repaint triggers (`onIconNameChanged`, `onColorChanged`, `onWidthChanged`, `onHeightChanged`) calling `requestPaint()` so dynamic theme/state changes update immediately.
2. **Responsive Layout Parity**:
   - Desktop (wide viewport): Top navigation bar or navigation rail, spacious centered cards, side-by-side detail panes.
   - Mobile / narrow viewport: Bottom Material 3 navigation bar with active pill indicator, compact list rows that open a full detail view on tap.
   - **Prevent compact-card overflow**: On narrow mobile screens, keep metadata rows strictly inside card bounds—place secondary state indicators (like favorites/stars) inline next to the title as icon-only badges (without redundant text labels), and keep primary action buttons within the card container.

---

## 3. Real Hardware APIs & On-Device Local Processing

### Hardware Integration Rules (No Silent Fallbacks)
- **Never silently substitute synthetic/mock data** when a user invokes real hardware (microphone, camera, sensors, files).
- Classify and surface actionable errors clearly (permission denied, device not found, device busy/in use, unsupported browser/OS format).
- For Web Audio / Media capture:
  - Detect container/codec support dynamically (`MediaRecorder.isTypeSupported(...)`) instead of hardcoding one MIME type.
  - Explicitly call `audioContext.resume()` inside a user gesture handler.
  - When attaching live analyzers (`AnalyserNode`), route through a muted `GainNode` (`gain.value = 0`) connected to `audioContext.destination` so Chromium/WebKit continuously pumps audio frames without audible feedback.
  - If strict capture constraints fail (`OverconstrainedError`), retry once with simplified default constraints before reporting an error.

### Local On-Device ML / Heavy Compute (Zero Cloud Upload)
When shipping offline/local models (e.g., speech-to-text, embeddings, vision):
- **User Consent & Transparency**: Before downloading any model weights, show a modal detailing model sizes, trade-offs, and confirming that processing runs 100% locally with no user data uploaded to the cloud. If a model is already cached/installed, initiate processing immediately.
- **Web (WASM / ONNX in a Web Worker)**:
  - Run inference inside a dedicated ES-module Web Worker so the UI thread stays responsive.
  - Persist downloaded model files via the browser Cache API and emit real byte-level download progress events to the UI.
  - Set the worker format with `as const` in `vite.config.ts` (Section 8).
- **Native C++ (Debian & Android)**:
  - Pull C/C++ ML libraries via CMake `FetchContent` with static linking and portable flags:
    ```cmake
    set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
    set(GGML_NATIVE OFF CACHE BOOL "" FORCE)
    set(GGML_OPENMP OFF CACHE BOOL "" FORCE)
    ```
  - **32-bit Android ABI guard**: Some native C++ ML/SIMD backends fail to compile cleanly on 32-bit `armeabi-v7a`. Conditionally disable or fall back cleanly for `ANDROID AND CMAKE_ANDROID_ARCH_ABI STREQUAL "armeabi-v7a"` so the 32-bit APK target stays green.
- **Testable Pure Logic**: Isolate codec selection, file extension mapping, error classification, and state transitions into pure TypeScript modules under `src/utils/` and test them in CI (Section 8).

---

## 4. App Icons & Platform Metadata (Zero Missing Icons)

Missing launcher icons on Android and missing desktop icons on Debian are among the most common packaging bugs. Generate all platform icon assets from a single canonical SVG source.

### Web (`index.html` + `public/`)
- Place `<app-slug>-icon.svg` in `public/`.
- Link it in `index.html`:
  ```html
  <link rel="icon" type="image/svg+xml" href="./<app-slug>-icon.svg" />
  ```

### Debian Linux (`packaging/` + `CMakeLists.txt`)
- Place `<app-slug>.svg` and `org.example.<app>.desktop` in `qt-qml-app/packaging/`.
- Ensure the `.desktop` entry references the exact icon name (without `.svg` extension) and binary name:
  ```ini
  [Desktop Entry]
  Type=Application
  Name=<App Display Name>
  Comment=<Short Description>
  Exec=<app-slug>
  Icon=<app-slug>
  Terminal=false
  Categories=Utility;
  ```
- Install the binary, `.desktop` file, and icon (`hicolor/scalable/apps`) in `CMakeLists.txt`, as shown in Section 5.

### Android (`android/AndroidManifest.xml` + `android/res/`)
Android launchers require **both** manifest attributes, **both** adaptive XML icons (API 26+ & Material You monochrome for API 33+), **and** rasterized PNG fallbacks across all 5 screen densities:

1. **`AndroidManifest.xml`** — Must include:
   - `android:icon="@mipmap/ic_launcher"`
   - `android:roundIcon="@mipmap/ic_launcher_round"`
   - `android:extractNativeLibs="true"` (when native shared libraries require extraction)
   - Qt's required template placeholders untouched:
     - `android:versionName="-- %%INSERT_VERSION_NAME%% --"`
     - `android:versionCode="-- %%INSERT_VERSION_CODE%% --"`
     - `<!-- %%INSERT_PERMISSIONS -->` and `<!-- %%INSERT_FEATURES -->`
     - `<meta-data android:name="android.app.lib_name" android:value="-- %%INSERT_APP_LIB_NAME%% --" />`
2. **Adaptive Icon XMLs**:
   - `android/res/mipmap-anydpi-v26/ic_launcher.xml`
   - `android/res/mipmap-anydpi-v26/ic_launcher_round.xml`
   - Each referencing:
     - `@drawable/ic_launcher_background`
     - `@drawable/ic_launcher_foreground`
     - `@drawable/ic_launcher_monochrome` (Android 13+ themed icons)
3. **Raster PNG Fallbacks** (anti-aliased `ic_launcher.png` & `ic_launcher_round.png` in every density):
   - Sizes: `mdpi` 48, `hdpi` 72, `xhdpi` 96, `xxhdpi` 144, `xxxhdpi` 192 (px, square), in `mipmap-<density>/`.

---

## 5. Unified Qt 6 CMake Configuration

Use **one** `CMakeLists.txt`, at `qt-qml-app/`, for the app and tests on Debian and Android. List every QML file in `qt_add_qml_module`; it embeds them as resources, so no hand-written `.qrc` is needed for QML.

Because QML files live in `qml/` (not beside `CMakeLists.txt`), add `import <AppQmlModule>` to each QML file that uses other app types, and load the UI with `engine.loadFromModule("<AppQmlModule>", "Main")`.

```cmake
cmake_minimum_required(VERSION 3.21)
project(<app-slug> VERSION 1.0.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS
    Core Gui Quick QuickControls2 Network
    # Add domain modules as needed (e.g., Multimedia, Sql, Svg)
)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(<app-slug>
    src/main.cpp
    # List files from src/logic/ and src/services/ here
)

target_include_directories(<app-slug> PRIVATE src/logic src/services)

qt_add_qml_module(<app-slug>
    URI <AppQmlModule>
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        # ... QML views and components
)

target_link_libraries(<app-slug> PRIVATE
    Qt6::Core Qt6::Gui Qt6::Quick Qt6::QuickControls2 Qt6::Network
)

if(ANDROID)
    set_target_properties(<app-slug> PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/android"
        QT_ANDROID_PACKAGE_NAME "org.example.<app>"
        QT_ANDROID_VERSION_NAME "${PROJECT_VERSION}"
        QT_ANDROID_VERSION_CODE 1
        QT_ANDROID_MIN_SDK_VERSION 26
        QT_ANDROID_TARGET_SDK_VERSION 35
    )
elseif(UNIX AND NOT APPLE)
    include(GNUInstallDirs)
    install(TARGETS <app-slug> RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
    install(FILES packaging/org.example.<app>.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
    install(FILES packaging/<app-slug>.svg DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps)
endif()

if(NOT ANDROID)
    find_package(Qt6 REQUIRED COMPONENTS Test)
    enable_testing()
    qt_add_executable(tst_<name> tests/tst_<name>.cpp src/logic/<name>.cpp)
    target_include_directories(tst_<name> PRIVATE src/logic)
    target_link_libraries(tst_<name> PRIVATE Qt6::Core Qt6::Test)
    add_test(NAME tst_<name> COMMAND tst_<name>)
endif()
```

---

## 6. Debian Packaging (`.deb` for `amd64` & `arm64`)

### Key Pitfalls & Solutions
1. **Native Runners Over QEMU**: Build `amd64` on `ubuntu-latest` and `arm64` on `ubuntu-24.04-arm`, both inside `container: debian:trixie`. Native ARM runners compile in minutes instead of timing out under QEMU.
2. **Debian `t64` Library Transition Compatibility**: Debian 13 (Trixie) and Ubuntu 24.04+ renamed 64-bit time_t shared libraries with a `t64` suffix (`libqt6core6t64`, `libqt6gui6t64`, `libqt6network6t64`). Use pipe-OR alternatives in `DEBIAN/control` so the `.deb` installs smoothly on both older and newer Debian/Ubuntu releases:
   ```text
   Depends: libc6, libstdc++6, libqt6core6t64 | libqt6core6, libqt6gui6t64 | libqt6gui6, libqt6qml6, libqt6quick6, libqt6quickcontrols2-6, libqt6network6t64 | libqt6network6, qml6-module-qtquick, qml6-module-qtquick-controls, qml6-module-qtquick-layouts, qml6-module-qtquick-templates, qml6-module-qtquick-window
   ```
3. **Explicit QML Runtime Modules**: `shlibs` only detects C++ shared libraries—it **misses QML runtime plugins**. Always explicitly list every `qml6-module-*` package your QML files import, or the app will install without errors and crash on launch with `module "QtQuick.Controls" is not installed`.
4. **Strip Static Subproject Headers/Libs Before Packing**: When statically linking `FetchContent` libraries, `cmake --install` may also install those libraries' headers/archives into `STAGE_DIR`. Clean them out before calling `dpkg-deb`:
   ```bash
   DESTDIR="${STAGE_DIR}" cmake --install "${BUILD_DIR}"
   rm -rf "${STAGE_DIR}/usr/include" "${STAGE_DIR}/usr/lib"
   fakeroot dpkg-deb --build "${STAGE_DIR}" "${BUILD_DIR}/<app-slug>_${VERSION}_${ARCH}.deb"
   ```
5. **Keep `debian/control` and `debian/rules` in sync** for users building locally with `dpkg-buildpackage`, alongside `scripts/build-debian.sh` for fast, deterministic CI builds.

---

## 7. Android Packaging (`.apk` for `arm64-v8a` & `armeabi-v7a`)

### Key Pitfalls & Solutions
1. **Exact Matching Qt Host + Android Installs**: Qt 6 Android cross-compilation runs host code generators (`moc`, `qmlcachegen`, `androiddeployqt`) from a desktop Qt installation. You **must** install:
   - Host Qt (`host: linux`, `target: desktop`, `arch: linux_gcc_64`) into `${{ runner.temp }}/qt-host`
   - Android Qt (`host: all_os`, `target: android`, `arch: android_arm64_v8a` or `android_armv7`) into `${{ runner.temp }}/qt-android`
   - Both at the **exact same Qt version** (e.g., `6.9.3`) and with the **exact same extra modules** (e.g., `qtshadertools`, plus any domain modules like `qtmultimedia`).
2. **Pin Java, SDK, Build-Tools, and NDK Explicitly**:
   - JDK 17 (`temurin`)
   - `platforms;android-34` and `platforms;android-35`
   - `build-tools;35.0.1`
   - `ndk;27.2.12479018`
   - `ninja-build` installed via `apt-get`, and passed explicitly via `-DCMAKE_MAKE_PROGRAM="$(command -v ninja)"`.
3. **Single-ABI Matrix Builds**: Pass `-DANDROID_ABI="${ABI}"` and `-DQT_ANDROID_BUILD_ALL_ABIS=OFF`, then invoke:
   ```bash
   cmake --build "${BUILD_DIR}" --target apk --parallel
   ```
4. **16 KB Page Alignment & Multi-Scheme Signing (Mandatory)**:
   - Modern Android (Android 15+) requires 16 KB page-aligned native libraries inside APKs. Always run `zipalign` **before** signing:
     ```bash
     "${BUILD_TOOLS_DIR}/zipalign" -P 16 -f 4 "${RAW_APK}" "${ALIGNED_APK}"
     ```
   - Sign with `apksigner` enabling v1, v2, and v3 signatures:
     ```bash
     "${BUILD_TOOLS_DIR}/apksigner" sign \
       --ks "${KEYSTORE_PATH}" \
       --ks-pass "pass:${KS_PASS}" \
       --ks-key-alias "${KEY_ALIAS}" \
       --key-pass "pass:${KEY_PASS}" \
       --v1-signing-enabled true \
       --v2-signing-enabled true \
       --v3-signing-enabled true \
       --out "${SIGNED_APK}" \
       "${ALIGNED_APK}"
     ```
   - **Keystore Strategy**: Read `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD` from GitHub Secrets for stable in-place release updates. If secrets are absent (e.g., on forks or initial setup), generate an ephemeral RSA-2048 keystore via `keytool` so CI still emits a valid, installable signed APK.
   - **CI Sanity Verification**: Always run `apksigner verify --verbose` and `aapt2 dump badging` immediately after signing to catch bad manifests, missing icons, or signature errors before upload.

---

## 8. Web Build & GitHub Pages Configuration

### Key Pitfalls & Solutions
1. **Dynamic Base Path (`VITE_BASE_PATH`)**:
   - Project sites on GitHub Pages live under `/<repo-name>/`, whereas local dev runs at `/`.
   - In `vite.config.ts`:
     ```ts
     export default defineConfig(() => ({
       base: process.env.VITE_BASE_PATH || '/',
       worker: { format: 'es' as const },
       // ...
     }));
     ```
   - In GitHub Actions, derive `VITE_BASE_PATH` from `actions/configure-pages@v5` (`steps.pages.outputs.base_path`), defaulting to `./` on pull requests.
2. **SPA Routing & Jekyll Bypass**:
   - After `npm run build`, always run:
     ```bash
     touch dist/.nojekyll
     cp dist/index.html dist/404.html
     ```
3. **Quality Gates Before Build**:
   - Run unit tests (`npx --yes tsx --test src/utils/*.test.ts`) and strict TypeScript typechecking (`npm run lint` -> `tsc --noEmit`) before `npm run build`.
4. **Lockfile-Resilient Dependency Install**:
   - Use `npm ci --legacy-peer-deps` when `package-lock.json` exists, falling back to `npm install --legacy-peer-deps --no-audit --no-fund` when absent.

---

## 9. Unified GitHub Actions CI/CD Workflow Blueprint

Structure `.github/workflows/build.yml` with five coordinated jobs:

| Job | Runner / Container | Purpose |
| :--- | :--- | :--- |
| `pages-build` | `ubuntu-latest` | Installs Node 22, runs unit tests + `tsc --noEmit`, builds Vite bundle with dynamic `VITE_BASE_PATH`, creates `.nojekyll` & `404.html`, uploads Pages artifact. |
| `pages-deploy` | `ubuntu-latest` | Deploys Pages artifact (`needs: [pages-build]`, skipped on PRs, `permissions: { pages: write, id-token: write }`). |
| `debian` | Matrix: `amd64` (`ubuntu-latest`), `arm64` (`ubuntu-24.04-arm`), `container: debian:trixie` | Runs `./scripts/build-debian.sh <arch>` (Section 6), uploads `<app-slug>-debian-<arch>.deb`. |
| `android` | Matrix: `arm64-v8a`, `armeabi-v7a` (`ubuntu-latest`) | Builds, aligns, signs and verifies the APK (Section 7), uploads `<app-slug>-android-<abi>.apk`. |
| `release` | `ubuntu-latest` (`needs: [debian, android]`, skipped on PRs) | Collects all `.deb` and `.apk` artifacts and publishes them to GitHub Releases. |

### GitHub Release Reliability Rules
- **Rolling vs Versioned Tags**:
  - Pushes to `main`/`master` force-update a rolling `latest` tag (`git tag -f latest "$GITHUB_SHA" && git push -f origin refs/tags/latest`) and wait ~3 seconds for GitHub ref indexing before editing/uploading to the `latest` release.
  - Pushes to `v*` tags create or update the corresponding versioned release with `--generate-notes`.
- **Retry Wrapper for Transient API Errors**: Wrap every `gh release view/create/edit/upload` command in a bash retry loop (4 attempts with linear backoff 5s, 10s, 15s) to absorb transient GitHub API 502/503 or asset-upload race failures.
- **Permissions**: Set top-level `permissions: { contents: read }`, and elevate narrowly per job (`pages: write` / `id-token: write` for Pages, `contents: write` for Release).
- **Concurrency**: Cancel superseded in-flight builds per ref (`group: ${{ github.workflow }}-${{ github.ref }}`, `cancel-in-progress: true`).

---

## CI Setup Rules (Known Failures — Do Not Repeat)

1. **Do not use `android-actions/setup-android@v3`**: its default `tools` package no longer exists. Use the SDK preinstalled on `ubuntu-latest`: find `sdkmanager` under `${ANDROID_HOME:-/usr/local/lib/android/sdk}/cmdline-tools`, export `ANDROID_HOME` and `ANDROID_SDK_ROOT` to `GITHUB_ENV`, add its folder to `GITHUB_PATH`, accept licenses, and install the packages pinned in Section 7 with `--sdk_root`.
2. **Set a UTF-8 locale** on the `debian:trixie` job: `LANG: C.UTF-8` and `LC_ALL: C.UTF-8`.
3. **Include `/Qt/` in Qt paths**: `install-qt-action@v4` installs to `<dir>/Qt/<version>/<arch>`, e.g. `QT_HOST_PATH: ${{ runner.temp }}/qt-host/Qt/6.9.3/gcc_64` and `QT_ANDROID_PATH: ${{ runner.temp }}/qt-android/Qt/6.9.3/${{ matrix.qt_arch }}`.
4. **Restore execute permissions** in `build-android.sh` before calling `qt-cmake` (`host: all_os` archives can lack `+x`):

```bash
find "${QT_ANDROID_PATH}/bin" "${QT_HOST_PATH}/bin" "${QT_HOST_PATH}/libexec" \
  -maxdepth 1 -type f ! -name "*.bat" ! -name "*.conf" -exec chmod +x {} + 2>/dev/null || true
```

---

## 10. Troubleshooting Quick-Reference

Add new failures here as `Symptom | Fix`, and put the details in the relevant section.

| Symptom | Fix |
| :--- | :--- |
| Native UI looks basic or unlike the web version | Follow `THEMING.md`, and use custom components and Canvas icons (Section 2) |
| Android launcher icon missing or default robot | Manifest `icon`/`roundIcon`, adaptive XMLs, and PNGs for all densities (Section 4) |
| APK fails to install on Android 14/15+ | `zipalign -P 16`, then sign with v1+v2+v3 (Section 7) |
| Android CMake cannot find host tools | Matching host Qt version and modules, plus `-DQT_HOST_PATH` (Section 7) |
| `armeabi-v7a` fails compiling native ML code | ABI guard (Section 3) |
| `.deb` fails to install, or crashes with a missing QML module | `t64` alternatives and explicit `qml6-module-*` dependencies (Section 6) |
| `.deb` contains headers or static libs | Strip `usr/include` and `usr/lib` before packing (Section 6) |
| `tsc --noEmit` fails on the worker config | `format: 'es' as const` (Section 8) |
| GitHub Pages blank page or 404 | `VITE_BASE_PATH`, `.nojekyll`, `404.html` (Section 8) |
| Hardware feature outputs fake data on Web | Remove silent fallbacks and show classified errors (Section 3) |
| Compact mobile card buttons clip | Icon-only inline badges, buttons inside card padding (Section 2) |
| GitHub Release step fails intermittently | `sleep 3` after the `latest` tag, retry loop for `gh release` (Section 9) |

---

## 11. Starting a New Project With This Guide

When kicking off a new cross-platform project using this document:

1. Provide the **app idea, core user workflows, and target platforms** (Web + Debian + Android).
2. Specify the **preferred accent palette** (see `THEMING.md`), **package slug** (`<app-slug>`), and **reverse-DNS ID** (`org.example.<app>`).
3. Follow the **Skeleton → Web → Port → Fix workflow (Section 0)**, and ship all packaging and CI assets from Sections 1–9.
