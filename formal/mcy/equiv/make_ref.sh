#!/bin/bash
# make_ref.sh REF_NETLIST WORKDIR
# The reference BLIFs for dsec_one.sh: ref_full.blif (all outputs, debug ports included) and
# ref_pins.blif (the shipped pins only, through wrapw.v). Run once per netlist.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$2"
"$here/blif.sh" "$1" chip "$2/ref_full.blif"
"$here/blif.sh" "$1" chipw "$2/ref_pins.blif" w
echo "reference BLIFs in $2"
