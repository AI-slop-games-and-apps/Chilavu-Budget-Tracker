#!/usr/bin/env bash
set -euo pipefail

ABI="${1:-arm64-v8a}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${PROJECT_DIR}/build-android-${ABI}"

: "${QT_HOST_PATH:?Set QT_HOST_PATH to your host Qt 6 gcc_64 directory}"
: "${QT_ANDROID_PATH:?Set QT_ANDROID_PATH to your Android Qt 6 ABI directory}"
: "${ANDROID_SDK_ROOT:?Set ANDROID_SDK_ROOT to your Android SDK directory}"
: "${ANDROID_NDK_ROOT:?Set ANDROID_NDK_ROOT to your Android NDK directory}"

# Restore execute permissions on Qt host/android binaries (host: all_os archives may omit +x)
find "${QT_ANDROID_PATH}/bin" "${QT_HOST_PATH}/bin" "${QT_HOST_PATH}/libexec" \
  -maxdepth 1 -type f ! -name "*.bat" ! -name "*.conf" -exec chmod +x {} + 2>/dev/null || true

NINJA_BIN="$(command -v ninja)"
QT_ANDROID_CMAKE="${QT_ANDROID_PATH}/bin/qt-cmake"

echo "Configuring Chilavu Budget Tracker for Android (${ABI})..."
"${QT_ANDROID_CMAKE}" \
  -S "${PROJECT_DIR}" \
  -B "${BUILD_DIR}" \
  -G Ninja \
  -DCMAKE_MAKE_PROGRAM="${NINJA_BIN}" \
  -DCMAKE_BUILD_TYPE=Release \
  -DQT_HOST_PATH="${QT_HOST_PATH}" \
  -DANDROID_SDK_ROOT="${ANDROID_SDK_ROOT}" \
  -DANDROID_NDK_ROOT="${ANDROID_NDK_ROOT}" \
  -DANDROID_ABI="${ABI}" \
  -DQT_ANDROID_BUILD_ALL_ABIS=OFF

cmake --build "${BUILD_DIR}" --target apk --parallel

RAW_APK="$(find "${BUILD_DIR}" -path "*/build/outputs/apk/*" -name "*.apk" | head -n 1)"
if [ -z "${RAW_APK}" ]; then
  echo "No .apk package generated!"
  exit 1
fi

echo "Built raw APK: ${RAW_APK}"
