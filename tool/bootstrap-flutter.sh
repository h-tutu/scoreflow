#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${FLUTTER_VERSION:-3.50.3}"
MIRROR="${FLUTTER_STORAGE_MIRROR:-https://storage.flutter-io.cn}"
ARCHIVE="flutter_linux_${VERSION}-stable.tar.xz"
EXPECTED_SHA256="${FLUTTER_SHA256:-2e33e549e2dc61593bad95296ca55da2bae072c2d84e9c010d80a982037364ce}"
TOOLING="$ROOT/.tooling"
SDK="$TOOLING/flutter-sdk"

if [[ -x "$SDK/bin/flutter" ]]; then
  echo "Flutter SDK already present: $SDK"
  "$SDK/bin/flutter" --version
  exit 0
fi

mkdir -p "$TOOLING"
if [[ ! -f "$TOOLING/$ARCHIVE" ]]; then
  echo "Downloading Flutter $VERSION from $MIRROR"
  curl -L --fail --retry 3 --retry-delay 5 \
    -o "$TOOLING/$ARCHIVE" \
    "$MIRROR/flutter_infra_release/releases/stable/linux/$ARCHIVE"
fi

echo "Verifying SHA-256"
echo "$EXPECTED_SHA256  $TOOLING/$ARCHIVE" | sha256sum -c -

rm -rf "$SDK"
mkdir -p "$SDK"
tar -xJf "$TOOLING/$ARCHIVE" -C "$SDK" --strip-components=1

mkdir -p "$TOOLING/home/.config" "$TOOLING/home/.cache" "$TOOLING/pub-cache"
export HOME="$TOOLING/home"
export XDG_CONFIG_HOME="$TOOLING/home/.config"
export XDG_CACHE_HOME="$TOOLING/home/.cache"
export PUB_CACHE="$TOOLING/pub-cache"
export PUB_HOSTED_URL="${PUB_HOSTED_URL:-https://pub.flutter-io.cn}"
export FLUTTER_STORAGE_BASE_URL="$MIRROR"
"$SDK/bin/flutter" config --no-analytics >/dev/null
"$SDK/bin/flutter" --version
echo "Done. Use ./tool/dev.sh <command>."
