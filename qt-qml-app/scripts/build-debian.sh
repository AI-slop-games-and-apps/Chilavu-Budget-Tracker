#!/usr/bin/env bash
set -euo pipefail

ARCH="${1:-$(dpkg --print-architecture)}"
VERSION="1.0.0"
PKG_NAME="chilavu-budget-tracker"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${PROJECT_DIR}/build-debian-${ARCH}"
STAGE_DIR="${BUILD_DIR}/pkg-root"

echo "Building ${PKG_NAME} ${VERSION} for Debian (${ARCH})..."

rm -rf "${BUILD_DIR}"
cmake -S "${PROJECT_DIR}" -B "${BUILD_DIR}" \
  -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX=/usr

cmake --build "${BUILD_DIR}" --parallel

# Run Qt unit tests headlessly before packing
if [ -f "${BUILD_DIR}/CTestTestfile.cmake" ]; then
  echo "Running C++ / Qt unit tests and QML smoke test..."
  QT_QPA_PLATFORM=offscreen ctest --test-dir "${BUILD_DIR}" --output-on-failure
else
  echo "Running headless QML startup smoke test..."
  QT_QPA_PLATFORM=offscreen "${BUILD_DIR}/${PKG_NAME}" --smoke-test
fi

rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}/DEBIAN"
DESTDIR="${STAGE_DIR}" cmake --install "${BUILD_DIR}"

# Strip any accidental headers or static libs before packing
rm -rf "${STAGE_DIR}/usr/include" "${STAGE_DIR}/usr/lib"

INSTALLED_SIZE="$(du -sk "${STAGE_DIR}/usr" | awk '{print $1}')"

cat <<EOF > "${STAGE_DIR}/DEBIAN/control"
Package: ${PKG_NAME}
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: ${ARCH}
Installed-Size: ${INSTALLED_SIZE}
Maintainer: Chilavu Contributors <maintainers@chilavu.org>
Depends: libc6, libstdc++6, libqt6core6t64 | libqt6core6, libqt6gui6t64 | libqt6gui6, libqt6qml6, libqt6quick6, libqt6quickcontrols2-6, qml6-module-qtqml, qml6-module-qtqml-models, qml6-module-qtqml-workerscript, qml6-module-qtquick, qml6-module-qtquick-controls, qml6-module-qtquick-effects, qml6-module-qtquick-layouts, qml6-module-qtquick-shapes, qml6-module-qtquick-templates, qml6-module-qtquick-window
Description: Personal expense tracker with charts and spending limits
 Chilavu Budget Tracker is an offline-first personal expense tracker with
 daily, weekly, and monthly spending limits, category filtering, interactive
 weekly bar charts, month summaries, and multi-line spending trend analysis.
EOF

OUT_DEB="${BUILD_DIR}/${PKG_NAME}_${VERSION}_${ARCH}.deb"
fakeroot dpkg-deb --build "${STAGE_DIR}" "${OUT_DEB}"
echo "Built Debian package: ${OUT_DEB}"
ls -lh "${OUT_DEB}"
