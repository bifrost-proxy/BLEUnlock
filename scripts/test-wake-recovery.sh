#!/usr/bin/env bash
# Builds and runs WakeRecoveryHarness with Command Line Tools only.
# Usage: scripts/test-wake-recovery.sh [path-to-AppDelegate.swift]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DELEGATE="${1:-${ROOT}/BLEUnlock/AppDelegate.swift}"
OUT="${ROOT}/build/wake-harness"
rm -rf "${OUT}"; mkdir -p "${OUT}/home"
SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"; ARCH="$(uname -m)"
xcrun clang -arch "${ARCH}" -mmacosx-version-min=11.0 -include CoreFoundation/CoreFoundation.h \
  -I "${ROOT}/BLEUnlock" -c "${ROOT}/BLEUnlock/lowlevel.c" -o "${OUT}/lowlevel.o"
xcrun swiftc -swift-version 5 -target "${ARCH}-apple-macosx11.0" -sdk "${SDKROOT}" -Onone -suppress-warnings \
  -D BLEUNLOCK_LOCAL_MAIN -module-name BLEUnlock \
  -import-objc-header "${ROOT}/BLEUnlock/BLEUnlock-Bridging-Header.h" \
  "${APP_DELEGATE}" "${ROOT}"/BLEUnlock/{BLE,LEDeviceInfo,appleDeviceNames,checkUpdate,AboutBox}.swift \
  "${ROOT}/scripts/WakeRecoveryHarness.swift" "${OUT}/lowlevel.o" \
  -F "${SDKROOT}/System/Library/PrivateFrameworks" \
  -framework Cocoa -framework CoreBluetooth -framework IOBluetooth -framework ServiceManagement \
  -framework UserNotifications -framework IOKit -framework MediaRemote -framework login -lsqlite3 \
  -o "${OUT}/wake-harness"
status=0
for scenario in undisturbed unlock-after-0.5s display-sleep-after-0.5s system-sleep-after-0.5s; do
  CFFIXED_USER_HOME="${OUT}/home" "${OUT}/wake-harness" "${scenario}" 2>/dev/null || status=1
done
exit "${status}"
