#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEV="$ROOT/tool/dev.sh"

echo "== core: analyze =="
(cd "$ROOT/packages/scoreflow_core" && "$DEV" dart analyze)
echo "== core: test =="
(cd "$ROOT/packages/scoreflow_core" && "$DEV" dart test)

echo "== app: analyze =="
(cd "$ROOT/app" && "$DEV" flutter analyze)
echo "== app: test =="
(cd "$ROOT/app" && "$DEV" flutter test)

echo "All checks passed."
