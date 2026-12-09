#!/bin/bash
# dsec_one.sh ID MUTANT_NETLIST WORKDIR
#
# Equivalence of one mutant to the unmutated 3 SMs / 64 words chip, by ABC's sequential
# equivalence check (dsec) on the BLIFs from blif.sh. First all outputs, debug ports included
# (ref_full.blif); if that is not equivalent or times out, the shipped pins only (ref_pins.blif,
# the chipw wrapper). Prints one line:
#   ID FULL=<verdict> PINS=<verdict|skipped>
# verdict: EQUIV | NOT_EQUIV | TIMEOUT | UNKNOWN. A pins-only EQUIV is not an equivalence of the
# debug ports (the mutant is only equivalent at the pins).
# The reference BLIFs are made once by make_ref.sh in WORKDIR. The limit per dsec run is
# DSEC_LIMIT seconds (default 1500).
set -u
id=$1
net=$2
work=$3
here=$(cd "$(dirname "$0")" && pwd)
export PATH=$HOME/.local/oss-cad-suite/bin:$PATH
limit=${DSEC_LIMIT:-1500}
d=$work/$id
mkdir -p "$d"

verdict_of() {
  # $1: the dsec log; $2: the rc of the dsec run
  if [ "$2" = 124 ]; then echo TIMEOUT; return; fi
  if grep -qi "not equivalent" "$1"; then echo NOT_EQUIV; return; fi
  if grep -qi "are equivalent" "$1"; then echo EQUIV; return; fi
  echo UNKNOWN
}

"$here/blif.sh" "$net" chip "$d/full.blif"
timeout "$limit" yosys-abc -c "dsec $work/ref_full.blif $d/full.blif" > "$d/full.log" 2>&1
rc=$?
full=$(verdict_of "$d/full.log" "$rc")

pins=skipped
if [ "$full" != EQUIV ]; then
  "$here/blif.sh" "$net" chipw "$d/pins.blif" w
  timeout "$limit" yosys-abc -c "dsec $work/ref_pins.blif $d/pins.blif" > "$d/pins.log" 2>&1
  rc=$?
  pins=$(verdict_of "$d/pins.log" "$rc")
fi
echo "$id FULL=$full PINS=$pins"
