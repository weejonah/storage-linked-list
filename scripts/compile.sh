#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONTRACT="$ROOT_DIR/StorageLinkedList.sol"
OUT_DIR="${1:-$ROOT_DIR/build}"
SOLC_BIN="${SOLC_BIN:-solc}"
OPTIMIZE_RUNS="${OPTIMIZE_RUNS:-200}"

if [ "$#" -gt 1 ]; then
  printf 'usage: %s [output-dir]\n' "$0" >&2
  exit 2
fi

if ! command -v "$SOLC_BIN" >/dev/null 2>&1; then
  printf 'solc binary not found: %s\n' "$SOLC_BIN" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
"$SOLC_BIN" --bin --abi --optimize --optimize-runs "$OPTIMIZE_RUNS" -o "$OUT_DIR" "$CONTRACT"
printf 'wrote artifacts to %s\n' "$OUT_DIR"
