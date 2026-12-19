#!/usr/bin/env bash
# Block 6 coverage report. The primary figures are the chip-context classification (ruling 15,
# chip_context.py on the polyglot netlist from chip_context.yss). The module-context table
# (exclusions.txt through cov_report.py) is printed after it as a secondary column.
# Usage: coverage_report.sh MERGED.dat FLAT.json [OUTDIR] [CHIP_LEVEL.dat]
# CHIP_LEVEL.dat (optional) is the merge of chip-level (polyglot top) runs only; it gives the
# chip-level sources count (must be 0) separately from pio_block-top-only hits (informational).
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
DAT=$1; FLAT=$2; OUT=${3:-.}; CHIP=${4:-}
mkdir -p "$OUT"
CHIP_ARGS=()
if [ -n "$CHIP" ]; then CHIP_ARGS=(--chip-dat "$CHIP"); fi
python3 "$HERE/chip_context.py" "$FLAT" "$DAT" "${CHIP_ARGS[@]}" --json-out "$OUT/chip_context.json" > "$OUT/chip_context.txt"
python3 "$HERE/cov_report.py" "$DAT" --exclusions "$HERE/exclusions.txt" > "$OUT/module_context.txt"
echo "primary (chip context): $OUT/chip_context.txt"
echo "secondary (module context): $OUT/module_context.txt"
