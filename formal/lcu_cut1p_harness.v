// Formal harness for cut 1, the 17-bit P (lcu.md 4.6 and 9, ruling 19). Runs only on the cut
// netlist (build/lcu_cut.v), bounded (depth 6, mode bmc).
//
// The DPLL phase P is 17 bits (modulo 2^17), and PERIOD is the full 16-bit RXCFG field [23:8]. A
// reset-based run cannot reach P >= 2^16 in a few cycles, so this check starts every trace from an
// arbitrary state (no reset: rst_n is high, the registers have no initial value except the cycle
// counter t) and checks the one-cycle transition of P from the value the DUT held in the cycle
// before. PERIOD is anyconst over all 16 bits, so every PERIOD is covered.
//
// Transition (lcu.md 4.6 steps 1 and 3, RX_RESYNC 1): P(t) is written at the end of cycle t-1, from
// the edge seen in cycle t-1, edge = line(t-1) != line(t-2): Pe = 0 on an edge, else P; Pn = (Pe +
// 16) mod 2^17; a wrap when Pn >= PERIOD, and then P = (Pn - PERIOD) mod 2^17, else P = Pn. P(t) is
// checked against this at each cycle t >= 3 (the config writes below take effect by cycle 2, so
// PERIOD and RX_RESYNC are those of the spec for the transitions that are checked).
//
// This is a bounded check from any state, not a k-induction proof: an induction step with an
// unconstrained cycle counter would not be a kill under the strict rule. It kills the mutant that
// drops bit 16 after a wrap, which only matters for P >= 2^16.

module lcu_cut1p_harness (input clk);

  // Cycle number since start, saturating at 255. Initial value 0 (the only initial state used).
  reg [7:0] t = 8'd0;
  always @(posedge clk) if (t != 8'hff) t <= t + 8'd1;

  // PERIOD (RXCFG [23:8], 1/16 cycle), any value in the 16-bit range; constant over a trace.
  (* anyconst *) wire [15:0] per_c;

  // Config without a reset: RXCFG PERIOD at cycle 0, LCU_CFG RX_CODE 0 (NRZ) and RX_RESYNC 1
  // at cycle 1, RX_EN only at cycle 0 (set_imm bit 3, no CLR, so the arbitrary state is kept).
  wire wr = (t == 8'd0) || (t == 8'd1);
  wire [1:0] wr_reg = (t == 8'd0) ? 2'd2 : 2'd0;
  wire [31:0] wdata = (t == 8'd0) ? {8'd0, per_c, 8'd0} : 32'h0010_0000;
  wire set_fire = (t == 8'd0);
  wire [4:0] set_imm = 5'b01000;

  (* anyseq *) wire line;

  wire [7:0] vpins;
  wire stuff_out, no_shift, coded, level, in_short;
  wire [31:0] dm, in_val, crc, cfg_rd, poly_rd, rxcfg_rd, dbg_flags, dbg_stage;
  wire [20:0] dbg_p;
  wire [16:0] dbg_t;
  wire [4:0] dbg_i;

  lcu dut (
    .clk(clk), .rst_n(1'b1),
    .wr(wr), .wr_reg(wr_reg), .wdata(wdata), .pins({31'd0, line}),
    .set_fire(set_fire), .set_imm(set_imm),
    .out_pins1(1'b0), .out_proc(1'b0), .out_base(5'd0), .out_data0(1'b0),
    .in_fire(1'b0), .in_n(6'd1), .in_right(1'b1),
    .vpins(vpins), .stuff_out(stuff_out), .no_shift(no_shift), .coded(coded), .level(level),
    .dm(dm), .in_val(in_val), .in_short(in_short), .crc(crc), .cfg_rd(cfg_rd),
    .poly_rd(poly_rd), .rxcfg_rd(rxcfg_rd), .dbg_flags(dbg_flags), .dbg_stage(dbg_stage),
    .dbg_p(dbg_p), .dbg_t(dbg_t), .dbg_i(dbg_i)
  );

  // The line of the previous cycle, P of the previous cycle, and the edge of the previous cycle
  // (no initial values). P(t) is written at the end of cycle t-1, from the edge seen in cycle t-1.
  reg        lp;
  reg        ed;
  reg [16:0] pprev;
  always @(posedge clk) begin
    lp <= line;
    ed <= (line != lp);
    pprev <= dbg_p[16:0];
  end

  // The transition, in 17 bits.
  wire [16:0] per17 = {1'b0, per_c};
  wire [16:0] pe = ed ? 17'd0 : pprev;
  wire [16:0] pn = pe + 17'd16;
  wire        wrap_k = (pn >= per17);
  wire [16:0] pexp = wrap_k ? (pn - per17) : pn;

  always @(*) begin
    if (t >= 8'd3) begin
      assert (dbg_p == {4'd0, pexp});
    end
  end

endmodule
