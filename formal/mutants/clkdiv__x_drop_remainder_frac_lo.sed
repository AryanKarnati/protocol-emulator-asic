# net: _24
s/assign _24 = phase_sum - divisor;/assign _24 = (phase_sum - divisor) \& 25'h1fffff00;/
