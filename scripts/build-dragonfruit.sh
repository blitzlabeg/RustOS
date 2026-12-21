#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DF="$ROOT/desktop/dragonfruit"
echo "== our-os: build dragonfruit (best-effort) =="
echo "upstream commit: $(git -C "$ROOT/upstream/dragonfruit" rev-parse HEAD)"
cd "$DF"
if command -v cargo >/dev/null 2>&1; then
  echo "-- cargo check (workspace) --"
  cargo check --workspace || true
fi
if command -v cmake >/dev/null 2>&1; then
  mkdir -p /tmp/df-build
  cmake -S . -B /tmp/df-build -G Ninja || true
  cmake --build /tmp/df-build -j2 || true
fi
echo "== done =="
