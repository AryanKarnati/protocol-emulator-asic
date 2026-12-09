# net: rx_underflow_0
s/assign rx_underflow_0 = _13 \& rx_empty_0;/assign rx_underflow_0 = _13 \& rx_empty_0 \& ~sm_rx_push;/
