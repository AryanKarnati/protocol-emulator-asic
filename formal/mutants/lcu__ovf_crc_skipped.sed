# net: _243
s/assign _243 = _177 ? rx_data : tx_crc_fire;/assign _243 = _177 ? (rx_data \& ~_885) : tx_crc_fire;/
