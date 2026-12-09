module chipw(input [7:0] uio_in, input rst_n, input clock, input [7:0] ui_in, output [7:0] uo_out, output [7:0] uio_out, output [7:0] uio_oe);
  chip u(.uio_in(uio_in), .rst_n(rst_n), .clock(clock), .ui_in(ui_in), .uo_out(uo_out), .uio_out(uio_out), .uio_oe(uio_oe));
endmodule
