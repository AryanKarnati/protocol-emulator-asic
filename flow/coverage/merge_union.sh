#!/usr/bin/env bash
# Union coverage for block 6: rename the lockstep pio_block top to the chip-level
# prefix (same module, src/polyglot.v), then merge with the chip-level runs.
# Usage: merge_union.sh OUTDIR LOCKSTEP_PIO_DAT LOCKSTEP_CHIP_DAT [COCOTB_CHIP_DAT]
set -eu
OUT=$1; PIO=$2; CHIP=$3; COC=${4:-}
VC=${VERILATOR_COVERAGE:-verilator_coverage}
mkdir -p "$OUT"
sed 's/TOP\.pio_block/TOP.polyglot.pio_block/g' "$PIO" > "$OUT/renamed_pio.dat"
if [ -n "$COC" ]; then
  "$VC" --write "$OUT/union.dat" "$OUT/renamed_pio.dat" "$CHIP" "$COC"
else
  "$VC" --write "$OUT/union.dat" "$OUT/renamed_pio.dat" "$CHIP"
fi
echo "wrote $OUT/union.dat"
