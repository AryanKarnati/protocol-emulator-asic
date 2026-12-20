#!/bin/bash
# Copies the pinned third-party files (block 7 ruling 5) byte for byte into programs/third_party/.
# usage: vendor.sh SRC_DIR   (the directory with pico-extras/, Adafruit_CircuitPython_PIOASM/, micropython/)
set -e
SRC=${1:?usage: vendor.sh SRC_DIR}
DST=$(cd "$(dirname "$0")/.." && pwd)
cp_to() { mkdir -p "$DST/$(dirname "$2")"; cp "$SRC/$1" "$DST/$2"; }
P=pico-extras
for f in src/common/pico_scanvideo/scanvideo.pio src/rp2_common/pico_audio_i2s/audio_i2s.pio \
         src/rp2_common/pico_audio_pwm/audio_pwm.pio src/rp2_common/pico_audio_spdif/audio_spdif.pio \
         src/rp2_common/pico_scanvideo_dbi/control.pio src/rp2_common/pico_scanvideo_dpi/timing.pio \
         src/rp2_common/pico_sd_card/sd_card.pio; do cp_to $P/$f $P/$f; done
# host code read for expected values (not run)
for f in src/rp2_common/pico_audio_i2s/audio_i2s.c src/rp2_common/pico_audio_pwm/audio_pwm.c \
         src/rp2_common/pico_audio_spdif/audio_spdif.c src/rp2_common/pico_sd_card/sd_card.c \
         src/rp2_common/pico_scanvideo_dpi/scanvideo.c src/rp2_common/pico_scanvideo_dbi/CMakeLists.txt \
         src/rp2_common/CMakeLists.txt \
         src/rp2_common/pico_audio_pwm/include/pico/audio_pwm/sample_encoding.h \
         src/rp2_common/pico_audio_pwm/include/pico/audio_pwm.h \
         src/common/pico_scanvideo/vga_modes.c \
         src/common/pico_scanvideo/include/pico/scanvideo/scanvideo_base.h; do cp_to $P/$f $P/$f; done
cp_to $P/LICENSE.TXT $P/LICENSE.TXT
A=Adafruit_CircuitPython_PIOASM
cp_to $A/adafruit_pioasm.py $A/adafruit_pioasm.py
cp_to $A/LICENSE $A/LICENSE
for f in "$SRC"/$A/examples/*.py; do cp_to $A/examples/$(basename "$f") $A/examples/$(basename "$f"); done
M=micropython
cp_to $M/ports/rp2/modules/rp2.py $M/ports/rp2/modules/rp2.py
cp_to $M/LICENSE $M/LICENSE
for f in "$SRC"/$M/examples/rp2/*.py; do cp_to $M/examples/rp2/$(basename "$f") $M/examples/rp2/$(basename "$f"); done
