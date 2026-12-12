# net: rx_bit
s/assign rx_bit = _252 ? _256 : s;/assign rx_bit = _252 ? _256 : (_250 == 2'b10 ? (s ^ cfg_q[3]) : s);/
