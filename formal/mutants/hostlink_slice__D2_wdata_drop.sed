# net: bus_wdata
s/assign bus_wdata = _32;/assign bus_wdata = {_32[31:1], 1'b0};/
