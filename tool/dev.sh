#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SDK="$ROOT/.tooling/flutter-sdk"

if [[ ! -x "$SDK/bin/flutter" ]]; then
  echo "Flutter SDK missing. Run ./tool/bootstrap-flutter.sh first." >&2
  exit 1
fi

export HOME="$ROOT/.tooling/home"
export XDG_CONFIG_HOME="$ROOT/.tooling/home/.config"
export XDG_CACHE_HOME="$ROOT/.tooling/home/.cache"
export PUB_CACHE="$ROOT/.tooling/pub-cache"
export PUB_HOSTED_URL="${PUB_HOSTED_URL:-https://pub.flutter-io.cn}"
export FLUTTER_STORAGE_BASE_URL="${FLUTTER_STORAGE_BASE_URL:-https://storage.flutter-io.cn}"
export PATH="$SDK/bin:$PATH"

ANDROID_SDK="$ROOT/.tooling/android-sdk"
if [[ -d "$ANDROID_SDK" ]]; then
  export ANDROID_HOME="$ANDROID_SDK"
  export ANDROID_SDK_ROOT="$ANDROID_SDK"
  export PATH="$ANDROID_SDK/platform-tools:$ANDROID_SDK/cmdline-tools/latest/bin:$PATH"
fi

GRADLE_HOME="$ROOT/.tooling/gradle-home"
if [[ -d "$GRADLE_HOME" ]]; then
  export GRADLE_USER_HOME="$GRADLE_HOME"
fi

exec "$@"
