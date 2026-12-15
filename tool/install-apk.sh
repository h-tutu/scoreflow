#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APK="${1:-$ROOT/dist/scoreflow-m0-profile-arm64.apk}"

if [[ ! -f "$APK" ]]; then
  echo "APK not found: $APK" >&2
  exit 1
fi

"$ROOT/tool/dev.sh" adb install -r "$APK"
"$ROOT/tool/dev.sh" adb shell am start -n com.scoreflow.app/.MainActivity
