// Formal harness for the block 5 LCU IDLE count with symbolic edges (bounded, depth 48, from reset).
//
// One LCU, NRZ receive (RX_CODE 0), RX_RESYNC 1, PERIOD 64 (H = 32, a wrap every 4 cycles unless an
// edge restarts the phase), RX_PIN 0, IDLE_BITS 1, STUFF_EN 0, CRC_EN 0. The line is a free input
// from cycle 5 on (it is held at 1 before, so the first edge is not at reset).
//
// Ghost (lcu.md 4.6, DPLL steps 1 to 3 and "Idle count"), per cycle k >= 4:
//   edge  = s(k) != s(k-1)                  (an edge; RX_RESYNC = 1)
//   Pe    = edge ? 0 : P                    (step 1)
//   Pn    = Pe + 16; wrap = Pn >= 64, and Pn = Pn - 64 when it wraps   (step 3)
//   P     <= Pn
//   I     <= edge ? 0 : wrap ? min(I + 1, 31) : I                (I counts wraps since the last edge)
// CLR (set_fire at cycle 3) sets P = 0 and I = 0 at the start of cycle 4.
//
// Claims, at the start of each cycle t >= 4 (RX_EN is set at cycle 3):
//   IDLE count: dbg_i equals the ghost I;
//   IDLE pin:   vpins[3] (pin 27) = RX_EN AND (viol OR I >= (IDLE_BITS + 1) * 2); NRZ has no
//               violation, so it is I >= 4.
// The edge reset is what the mutant idle_edge_noreset removes: without it, I keeps counting through
// an edge and the claim fails. Depth 48 is enough for four wraps and an edge after them.

module lcu_idle_harness (input clk);

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  // Cycle number since reset, saturating at 255.
  reg [7:0] t = 8'd0;
  always @(posedge clk) if (t != 8'hff) t <= t + 8'd1;

  // LCU_CFG: RX_CODE 0 (NRZ), RX_RESYNC [20] = 1, IDLE_BITS [23:21] = 1. RXCFG: PERIOD 64, RX_PIN 0.
  wire wr = (t == 8'd1) || (t == 8'd2);
  wire [1:0] wr_reg = (t == 8'd1) ? 2'd0 : 2'd2;
  wire [31:0] wdata = (t == 8'd1) ? 32'h0030_0000 : 32'h0000_4000;
  wire set_fire = (t == 8'd3);
  wire [4:0] set_imm = 5'b11000;     // CLR, RX_EN; STUFF_EN, TXCODE_EN, CRC_EN = 0

  // The free line: 1 before cycle 5, then a free input.
  (* anyseq *) wire line_free;
  wire line = (t <= 8'd4) ? 1'b1 : line_free;

  wire [7:0] vpins;
  wire stuff_out;
  wire no_shift;
  wire coded;
  wire level;
  wire [31:0] dm;
  wire [31:0] in_val;
  wire in_short;
  wire [31:0] crc;
  wire [31:0] cfg_rd;
  wire [31:0] poly_rd;
  wire [31:0] rxcfg_rd;
  wire [31:0] dbg_flags;
  wire [31:0] dbg_stage;
  wire [20:0] dbg_p;
  wire [16:0] dbg_t;
  wire [4:0] dbg_i;

  lcu dut (
    .clk(clk), .rst_n(rst_n),
    .wr(wr), .wr_reg(wr_reg), .wdata(wdata), .pins({31'd0, line}),
    .set_fire(set_fire), .set_imm(set_imm),
    .out_pins1(1'b0), .out_proc(1'b0), .out_base(5'd0), .out_data0(1'b0),
    .in_fire(1'b0), .in_n(6'd1), .in_right(1'b1),
    .vpins(vpins), .stuff_out(stuff_out), .no_shift(no_shift), .coded(coded), .level(level),
    .dm(dm), .in_val(in_val), .in_short(in_short), .crc(crc), .cfg_rd(cfg_rd),
    .poly_rd(poly_rd), .rxcfg_rd(rxcfg_rd), .dbg_flags(dbg_flags), .dbg_stage(dbg_stage),
    .dbg_p(dbg_p), .dbg_t(dbg_t), .dbg_i(dbg_i)
  );

  // Ghost.
  reg        lp = 1'b1;        // the line of the previous cycle
  reg [20:0] pg = 21'd0;       // ghost P
  reg [4:0]  ig = 5'd0;        // ghost I
  wire edge_k = (t >= 8'd5) && (line != lp);
  wire [20:0] pe = edge_k ? 21'd0 : pg;
  wire [20:0] pn = pe + 21'd16;
  wire        wrap_k = (pn >= 21'd64);
  wire [20:0] pn2 = wrap_k ? (pn - 21'd64) : pn;
  wire [4:0]  i_inc = (ig == 5'd31) ? 5'd31 : ig + 5'd1;

  always @(posedge clk) begin
    lp <= line;
    if (!rst_n || t == 8'd3) begin
      pg <= 21'd0;
      ig <= 5'd0;
    end else if (t >= 8'd4) begin
      pg <= pn2;
      if (edge_k)      ig <= 5'd0;
      else if (wrap_k) ig <= i_inc;
    end
  end

  always @(*) begin
    if (rst_n && t >= 8'd4) begin
      assert (dbg_i == ig);
      assert (vpins[3] == (ig >= 5'd4));
    end
  end

`ifdef COVER
  always @(*) begin
    if (rst_n) begin
      cover (vpins[3]);
      cover (edge_k && ig >= 5'd4 && t >= 8'd4);   // an edge drops a count of at least 4
    end
  end
`endif

endmodule
