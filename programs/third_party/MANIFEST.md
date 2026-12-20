# Third-party sources (block 7 ruling 5)

Files here are copies, byte for byte, of the pinned upstream files (tools/vendor.sh copies them; nothing is edited). `generated/` (pioasm 2.3.1 output), `shims/`, `tools/`, `dune` and `triage.json` are this project's.

## pico-extras

- repository: https://github.com/raspberrypi/pico-extras
- tag: sdk-2.3.1
- commit: 52fd7a786ce47c989afeaee67e0c6aebee56ed2d
- licence: BSD-3-Clause (pico-extras/LICENSE.TXT)

| path | sha256 |
|---|---|
| LICENSE.TXT | 483f865953435b66c443dee7558debe3cc3cf8fcbb6a112fd9fc6a795d53f1f6 |
| src/common/pico_scanvideo/include/pico/scanvideo/scanvideo_base.h | 6070de822680d954497cc134ca5092969dc2fe9e40e63945fd2d68479cfad8cd |
| src/common/pico_scanvideo/scanvideo.pio | ff074429b95377627cd852ab6dd5e52f9f6702b89576f80c0a29bb8a255ce5a6 |
| src/common/pico_scanvideo/vga_modes.c | ad1b4f968fc6dd80b2ea5dcdba9d5c6b4a44fc403a75f14d012d1d0ac3bc6c10 |
| src/rp2_common/CMakeLists.txt | 425f5d97db314d8062d7aabb9313b14e1759f515b937ea016319788135411993 |
| src/rp2_common/pico_audio_i2s/audio_i2s.c | 28324ee13f42dcf2fddebf3c424e99e5fc734257a822ecf7a65e1b35f7ef65cd |
| src/rp2_common/pico_audio_i2s/audio_i2s.pio | a0484a30baa3193cca17d986b4be39a60c96e4e00104856a2cf2632a639c2bcf |
| src/rp2_common/pico_audio_pwm/audio_pwm.c | 0354e6f1f38422fb39789f8869323c4f49ea60a94f5ffe3bbcb44490dbdb4f49 |
| src/rp2_common/pico_audio_pwm/audio_pwm.pio | cd505b1c1f0c3d38be0625bad46e46daf3f538679e3c83d4b67512bfd556b7c1 |
| src/rp2_common/pico_audio_pwm/include/pico/audio_pwm/sample_encoding.h | b484d87ef4bf81718f171df9956d3aeccbfa6fafa8ed3f579fbd7b6b081429f6 |
| src/rp2_common/pico_audio_pwm/include/pico/audio_pwm.h | 7066db73e3b3023bc1aca941a5d8490e25aa710f21526cddc9ed625259c93e66 |
| src/rp2_common/pico_audio_spdif/audio_spdif.c | ba91445a92d77c9c511908a377619921834371ab69f5414a2987b02d2e4c38de |
| src/rp2_common/pico_audio_spdif/audio_spdif.pio | 8c67db55a5457e651afead7659874c9dea1fabf9d7025659c5bcfe5a7f806b84 |
| src/rp2_common/pico_scanvideo_dbi/CMakeLists.txt | ec86beda27d4db58999b8decf8070db68ed45aa52a3562266182fb6d96704c41 |
| src/rp2_common/pico_scanvideo_dbi/control.pio | 923b7aadc68fc7157521728ad991c054c2fc16c2c33a869ffc20c6eaac1646d2 |
| src/rp2_common/pico_scanvideo_dpi/scanvideo.c | 560152f289731ba61a7396b2227a9bf7e7fca3a243115419ae7f1da59ed0c8b0 |
| src/rp2_common/pico_scanvideo_dpi/timing.pio | d7d4379f6d7f1ffc954feea4265d0468e5c93dadd49f0602f9d446ac4f61b62b |
| src/rp2_common/pico_sd_card/sd_card.c | 41fed6ea74a1824d53c390d2e0ee9033e0fd8aab46761b3c71d15b19d578567a |
| src/rp2_common/pico_sd_card/sd_card.pio | d5b8ecb1c547120169117a97999efcd48c5d161e1112cc9df1c4b35a876955c3 |

## Adafruit_CircuitPython_PIOASM

- repository: https://github.com/adafruit/Adafruit_CircuitPython_PIOASM
- tag: 1.3.8
- commit: 4c47f966aeea7983783e2f1e08641d5ef15abd74
- licence: MIT (Adafruit_CircuitPython_PIOASM/LICENSE)

| path | sha256 |
|---|---|
| LICENSE | 56822b55ae6db43d26896a7fe861194f60aa2cad613c831f6d41c85e2db9eaa0 |
| __pycache__/adafruit_pioasm.cpython-312.pyc | 299e96e9dddbcdfd8f7b0c7c9a56ea1868c23ce09bff93b5c26a5d3397c26896 |
| adafruit_pioasm.py | 7973801e44b25f1d16b6af0bb8b35f3caed018f5bfd516fa9c8cda4a1a5f0d19 |
| examples/pioasm_7seg.py | b24afde71e8cad68d17127ca25272a5c9408f1dcb7677fc030d54d69b60d04a8 |
| examples/pioasm_7seg_fader.py | e0b3ab3b24ecc058aef0b94f4993e7089c3473f2697df19ef10024490cc25213 |
| examples/pioasm_background_morse.py | 06db9926184a3f10ef9ad128d9df6192845e140d572779d6bc59034ee61b23b9 |
| examples/pioasm_blink.py | 70e58c12f293f1fb8d2c3ddcd8c57d8dd29e8213a89ce5043e67625aea215268 |
| examples/pioasm_hello.py | f4ad5c224377b2cc706c5e1312e9e420fff8b43a078ccb5a5b781ad79146c9db |
| examples/pioasm_i2s_codec.py | e060c0f36de2b7c25093a0f8d327d5d7c7e4c020866a9ffafc3411f60d8375a9 |
| examples/pioasm_i2sout.py | 137a9f6e8f1a723ea5b298f367f60f439c3d103f5a796ac53881485abdc39a5f |
| examples/pioasm_led_brightness.py | 4eeba3419b1fcd6077cacc300e3b55b31abca4947bd9299861b3faf75d3c95aa |
| examples/pioasm_neopixel.py | dae30f244c563e28b82779213545f4cc56f80e2e7b78890a0dfde562fe887e0f |
| examples/pioasm_neopixel_bg.py | c2f84cb3e870063441e38836bd85eeee635935aadf012942593fea6c4094a7d0 |
| examples/pioasm_pdm.py | b55efc8592a8a227cc265e9bf1fe36027ace56800e4614e41c49b8d6e0d26532 |
| examples/pioasm_print_c_program.py | c0f82a7a8eec8eb2611f6c7e3dcc6fbc1ebaea16bf5201934131eda67e143290 |
| examples/pioasm_pulsegroup.py | 7530a6a97c2acb864efc5c032ac256050aa24af8791b98757451801548a3346f |
| examples/pioasm_rotaryencoder.py | ffe13633ea0775406dad2a8dd5588bd9f08e68d0b40d416fb3d5e6a3c1e5898e |
| examples/pioasm_rp2350_fifo.py | 4ccd719becc3f1bc831ab097912c165e9519f8cf53c78eed7422888837f8bb61 |
| examples/pioasm_rxuart.py | 526b9940a28bcd16138ba785c7067e6dbfb969cd0e3be841c5fc9a0e6332f202 |
| examples/pioasm_simpletest.py | 47525caa21d22516bb5fc76d1b6d1edc1970b90bcac415ae613c4c8c998273ed |
| examples/pioasm_txuart.py | 66e36fba9e3c16434e484a524df29aa5a51902b278653cb454799dc9c52fcbec |
| examples/pioasm_wrap.py | 6c2639bb484e2785e85e8d4809b9cbb86f82fcc290a787731a351433b9048975 |

## micropython

- repository: https://github.com/micropython/micropython
- tag: v1.29.0
- commit: 0fd6c573ea815774668bbb16b8e197c8822368b2
- licence: MIT (micropython/LICENSE)

| path | sha256 |
|---|---|
| LICENSE | 80d3459978572b5bbb1dd274a98b01a625aeff467588ad69cefdf7eb607c1306 |
| examples/rp2/pio_1hz.py | e6100dccc67c78bbcef227be7d6c17c9efe4c54c9c0242ac18fbf335fafd90d9 |
| examples/rp2/pio_exec.py | 15cbbf93164eb3e4a340a3d3b2a7e7744c466927bd8a23ba17bc86b65230c750 |
| examples/rp2/pio_pinchange.py | 79d53a7e27c14ed354bc9cb420cac79c9a143ef8c0eee060d2e3439f4cca6745 |
| examples/rp2/pio_pwm.py | 423269c54425b909458649d0b304d356dea9823db2485fd58a608a68c0052c10 |
| examples/rp2/pio_quadrature_encoder.py | 119903c22f59c5ead5cc2457f12b9802617173169c2bbac791065523232842ae |
| examples/rp2/pio_uart_rx.py | 51396f77a222f9aca3ca47977ee693102f911e0030ba9d429f4379e59a58f8cd |
| examples/rp2/pio_uart_tx.py | ae4ec43b4fd76b9eb981de22e5ee8bb911e9fec67c3445f630afa57a7debdc0e |
| examples/rp2/pio_ws2812.py | 423860110f82b85ae62a5063d5c1c2cb7ad02df442bb1e841ab77f32fc953e2f |
| examples/rp2/pwm_fade.py | 6b266735cec0b1549cdc6530e44365cc96960d4097f2c25cd2938b6839022cd3 |
| ports/rp2/modules/__pycache__/rp2.cpython-312.pyc | 2555d1c7c54701cc54057ec5482cc0ebc61e6f7d6fa64f042bd8a8bd394ffea8 |
| ports/rp2/modules/rp2.py | 5a9dc4e48ce272395768ac7273cf5e5ee48b36af5323f457c0d0c99e1ebcaf68 |
