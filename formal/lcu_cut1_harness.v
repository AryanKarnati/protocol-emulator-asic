// Formal harness for cut 1 (lcu.md 9, ruling 19): LCU_RXCFG write mask (bounded, from reset).
//
// Cut 1: LCU_RXCFG [23:8] is PERIOD in unsigned 12.4, bits [27:24] read 0 and ignore writes, so
// the write mask is 0x00FFFF1F. Claim, from cycle 2: after an LCU_RXCFG write of any 32-bit word w
// at cycle 1, the read-back equals w AND 0x00FFFF1F. The write is the only one; no enables are set.
// Runs only on the cut netlist (build/lcu_cut.v): the full LCU has the wider field.

module lcu_cut1_harness (input clk);

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  // Cycle number since reset, saturating at 255.
  reg [7:0] t = 8'd0;
  always @(posedge clk) if (t != 8'hff) t <= t + 8'd1;

  // The word written at cycle 1 is free (any 32-bit value).
  (* anyconst *) reg [31:0] w_c;

  wire wr = (t == 8'd1);
  wire [1:0] wr_reg = 2'd2;          // LCU_RXCFG
  wire [31:0] wdata = w_c;

  wire [7:0] vpins;
  wire stuff_out, no_shift, coded, level, in_short;
  wire [31:0] dm, in_val, crc, cfg_rd, poly_rd, rxcfg_rd, dbg_flags, dbg_stage;
  wire [20:0] dbg_p;
  wire [16:0] dbg_t;
  wire [4:0] dbg_i;

  lcu dut (
    .clk(clk), .rst_n(rst_n),
    .wr(wr), .wr_reg(wr_reg), .wdata(wdata), .pins(32'd0),
    .set_fire(1'b0), .set_imm(5'd0),
    .out_pins1(1'b0), .out_proc(1'b0), .out_base(5'd0), .out_data0(1'b0),
    .in_fire(1'b0), .in_n(6'd1), .in_right(1'b1),
    .vpins(vpins), .stuff_out(stuff_out), .no_shift(no_shift), .coded(coded), .level(level),
    .dm(dm), .in_val(in_val), .in_short(in_short), .crc(crc), .cfg_rd(cfg_rd),
    .poly_rd(poly_rd), .rxcfg_rd(rxcfg_rd), .dbg_flags(dbg_flags), .dbg_stage(dbg_stage),
    .dbg_p(dbg_p), .dbg_t(dbg_t), .dbg_i(dbg_i)
  );

  localparam [31:0] CUT1_MASK = 32'h00FF_FF1F;

  always @(*) begin
    if (rst_n && t >= 8'd2) begin
      assert (rxcfg_rd == (w_c & CUT1_MASK));
    end
  end

endmodule
