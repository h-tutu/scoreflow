#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT/app"
exec "$ROOT/tool/dev.sh" flutter test tool/app_screens_test.dart
