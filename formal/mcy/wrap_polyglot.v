// The shipped top's pins (src/polyglot.v, module polyglot) over the chip netlist: the chip
// with 3 SMs and 32 words, its debug outputs left open. src/project.v instantiates this module,
// so the cocotb suite runs unchanged on the mutated chip. Same ports as src/polyglot.v.
module polyglot (
    uio_in,
    rst_n,
    clk,
    ui_in,
    uo_out,
    uio_out,
    uio_oe
);
  input [7:0] uio_in;
  input rst_n;
  input clk;
  input [7:0] ui_in;
  output [7:0] uo_out;
  output [7:0] uio_out;
  output [7:0] uio_oe;

  chip u_chip (
      .uio_in(uio_in),
      .rst_n (rst_n),
      .clock (clk),
      .ui_in (ui_in),
      .uo_out(uo_out),
      .uio_out(uio_out),
      .uio_oe(uio_oe)
  );
endmodule
