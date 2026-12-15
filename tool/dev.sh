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

exec "$@"
