// Formal harness for the block 5 LCU, cheap unbounded invariants (PROPERTIES.md, Block 5 LCU, L4 group).
//
// Sources: docs/lcu.md sections 2, 4.0, 4.1, 4.7 and 3 (dbg words), and the port meanings in
// hw/lcu.mli. The harness reads only the LCU's ports. Nothing here needs the LCU_CFG field
// layout, so these properties do not depend on DESIGN 10.1.
//
// Checked by k-induction (lcu_inv.sby prove):
//   L4a reset values, while rst_n is low;
//   L4b the staging count is never above 32, and the staged bits above the count are 0;
//   L4c the enable bits (cfg_rd[27:24]) become set_imm[3:0] after set_fire, and change in no other cycle;
//   L4d ERR (virtual pin 26) stays set until a CLR;
//   L4e CLR puts the state of lcu.md 4.0 back to its reset values;
//   L4f virtual pins 24 to 31 equal their lcu.md 4.7 definitions, exactly, read live from the
//        configuration fields (DESIGN 10.1 positions, via cfg_rd and rxcfg_rd).
//
// L4g (added): rx_prev_in (dbg bit 22) takes s(k) at the end of every cycle, RX_EN or not
//        (lcu.md 4.6), so it is not cleared by CLR (lcu.md 4.1);
//   L4h a CLR puts the CRC at its initial value (lcu.md 4.1, 5), and leaves the configuration
//        registers LCU_CFG[23:0], LCU_POLY and LCU_RXCFG unchanged (the enables are set_imm, L4c).
//        Both are checked in CLR cycles with no host write in the same cycle (lcu.md 4.1: a write
//        wins over CLR for the CRC).
//   (The IDLE count and the overrun rules are checked in lcu_rxlong_harness.v, a bounded run
//   that needs 130 cycles to reach a saturated count and a full staging register.)
//
// The reset is as in fifo_harness.v: low in the first step, and again whenever rst_req is high.
// Input assumptions (lcu.mli, "Assumptions about the inputs"): in_n is 1 to 32, an IN takes no
// more bits than are staged, and an OUT that completes is an OUT that is attempted.

module lcu_inv_harness (input clk);

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  (* anyseq *) wire rst_req;
  wire rst_n = started && !rst_req;

  // Free inputs (lcu.mli, I).
  (* anyseq *) wire wr;
  (* anyseq *) wire [1:0] wr_reg;
  (* anyseq *) wire [31:0] wdata;
  (* anyseq *) wire [31:0] pins;
  (* anyseq *) wire set_fire;
  (* anyseq *) wire [4:0] set_imm;
  (* anyseq *) wire out_pins1;
  (* anyseq *) wire out_proc;
  (* anyseq *) wire [4:0] out_base;
  (* anyseq *) wire out_data0;
  (* anyseq *) wire in_fire;
  (* anyseq *) wire [5:0] in_n;
  (* anyseq *) wire in_right;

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
    .clk(clk),
    .rst_n(rst_n),
    .wr(wr),
    .wr_reg(wr_reg),
    .wdata(wdata),
    .pins(pins),
    .set_fire(set_fire),
    .set_imm(set_imm),
    .out_pins1(out_pins1),
    .out_proc(out_proc),
    .out_base(out_base),
    .out_data0(out_data0),
    .in_fire(in_fire),
    .in_n(in_n),
    .in_right(in_right),
    .vpins(vpins),
    .stuff_out(stuff_out),
    .no_shift(no_shift),
    .coded(coded),
    .level(level),
    .dm(dm),
    .in_val(in_val),
    .in_short(in_short),
    .crc(crc),
    .cfg_rd(cfg_rd),
    .poly_rd(poly_rd),
    .rxcfg_rd(rxcfg_rd),
    .dbg_flags(dbg_flags),
    .dbg_stage(dbg_stage),
    .dbg_p(dbg_p),
    .dbg_t(dbg_t),
    .dbg_i(dbg_i)
  );

  // Input constraints (lcu.mli). An IN takes n in 1 to 32 bits, and only bits that are staged.
  wire [5:0] cnt = dbg_flags[5:0];
  always @(*) begin
    assume (in_n >= 6'd1 && in_n <= 6'd32);
    assume (!in_fire || in_n <= cnt);
    assume (!out_proc || out_pins1);
  end

  // s(k) for the RX pin (lcu.md 4.7): the input level the DPLL samples, see L4f.
  wire s_rx;
  wire s_rx1;

  // The previous cycle, for the edge properties. p_rst_n is 0 in the first step.
  reg p_rst_n = 1'b0;
  reg p_set = 1'b0;
  reg [4:0] p_imm = 5'd0;
  reg [3:0] p_en = 4'd0;
  reg p_err = 1'b0;
  reg p_wr = 1'b0;
  reg [23:0] p_cfg = 24'd0;
  reg [31:0] p_poly = 32'd0;
  reg [31:0] p_rxcfg = 32'd0;
  reg p_s = 1'b0;
  reg p_rxen = 1'b0;
  reg p_rxcode2 = 1'b0;
  reg [5:0] p_cnt = 6'd0;
  reg p_in_fire = 1'b0;
  always @(posedge clk) begin
    p_rst_n <= rst_n;
    p_set <= set_fire;
    p_imm <= set_imm;
    p_en <= cfg_rd[27:24];
    p_err <= vpins[2];
    p_wr <= wr;
    p_cfg <= cfg_rd[23:0];
    p_poly <= poly_rd;
    p_rxcfg <= rxcfg_rd;
    p_s <= s_rx;
    p_rxen <= cfg_rd[27];
    p_rxcode2 <= (cfg_rd[10:9] == 2'd2);
    p_cnt <= cnt;
    p_in_fire <= in_fire;
  end

  // L4a. Reset values (lcu.mli, Clocking and lcu.md 4.0). The tx_level, rx_level and armed
  // bits are 1 (dbg_flags 14, 18, 20); everything else is 0.
  always @(*) begin
    if (!rst_n) begin
      assert (cfg_rd == 32'd0);
      assert (poly_rd == 32'd0);
      assert (rxcfg_rd == 32'd0);
      assert (crc == 32'd0);
      assert (vpins == 8'd0);
      assert (dbg_flags == 32'h00144000);
      assert (dbg_stage == 32'd0);
      assert (dbg_p == 21'd0);
      assert (dbg_t == 17'd0);
      assert (dbg_i == 5'd0);
    end
  end

  // L4b. The staging count is at most 32, and bits at and above the count are 0 (lcu.md 3).
  wire [31:0] stage_keep = (32'd1 << cnt) - 32'd1;
  always @(*) begin
    assert (cnt <= 6'd32);
    assert ((dbg_stage & ~stage_keep) == 32'd0);
  end

  // L4f. Virtual pins (lcu.md 4.7), exact, read live from the configuration ports.
  // The configuration fields are at their LCU_CFG positions (DESIGN 10.1):
  //   TX_CODE [1:0], RX_SE0_EN [11], STUFF_N [7:5], TX_CODE and tx_half (dbg bit 15),
  //   IDLE_BITS [23:21]; enables CRC_EN [24], STUFF_EN [25], TXCODE_EN [26], RX_EN [27];
  //   RX_PIN is LCU_RXCFG[4:0] (rxcfg_rd).
  // SE0 (24): RX_SE0_EN and s(RX_PIN) = 0 and s'(RX_PIN+1 mod 32) = 0, where s(p) is 0 for p >= 24.
  // IDLE (27): RX_EN and (viol or I >= (IDLE_BITS + 1) * 2).
  // STUFF_DUE (28): TXCODE_EN and stuff_due and (TX_CODE != 2 or tx_half is first),
  //   stuff_due = STUFF_EN and N > 0 and the TX run length >= N.
  wire [4:0] rxp = rxcfg_rd[4:0];
  wire [4:0] rxp1 = rxp + 5'd1;
  assign s_rx = (rxp >= 5'd24) ? 1'b0 : pins[rxp];
  assign s_rx1 = (rxp1 >= 5'd24) ? 1'b0 : pins[rxp1];
  wire [2:0] stuff_n = cfg_rd[7:5];
  wire [2:0] tx_len = dbg_flags[12:10];
  wire stuff_due_cfg = cfg_rd[25] && (stuff_n != 3'd0) && (tx_len >= stuff_n);
  wire [5:0] idle_thr = ({3'd0, cfg_rd[23:21]} + 6'd1) << 1;
  wire se0_exp = cfg_rd[11] && !s_rx && !s_rx1;
  wire idle_exp = cfg_rd[27] && (dbg_flags[21] || ({1'b0, dbg_i} >= idle_thr));
  wire stuff_exp = cfg_rd[26] && stuff_due_cfg && (cfg_rd[1:0] != 2'd2 || !dbg_flags[15]);
  always @(*) begin
    assert (cfg_rd[31:28] == vpins[3:0]);
    assert (vpins[7:5] == 3'd0);
    assert (vpins[1] == (cnt != 6'd0));
    assert (vpins[2] == dbg_flags[23]);
    assert (vpins[0] == se0_exp);
    assert (vpins[3] == idle_exp);
    assert (vpins[4] == stuff_exp);
  end

  // L4c. Enable bits (lcu.md 2, 4.1). After a set_fire cycle they hold set_imm[3:0]; in every
  // other cycle outside reset they do not change.
  always @(*) begin
    if (rst_n && p_rst_n) begin
      if (p_set) assert (cfg_rd[27:24] == p_imm[3:0]);
      else assert (cfg_rd[27:24] == p_en);
    end
  end

  // L4d. ERR is sticky: it stays set until a CLR (lcu.md 4.0, 4.7).
  always @(*) begin
    if (rst_n && p_rst_n && p_err && !(p_set && p_imm[4])) assert (vpins[2]);
  end

  // L4e. CLR (set_imm[4] with set_fire, lcu.md 4.1) sets the state of lcu.md 4.0 at the end
  // of its cycle, except rx_prev_in (dbg bit 22), which L4g covers for every cycle, CLR or not.
  always @(*) begin
    if (rst_n && p_rst_n && p_set && p_imm[4]) begin
      assert ((dbg_flags & 32'hFFBFFFFF) == 32'h00144000);
      assert (vpins[2] == 1'b0);
      assert (dbg_p == 21'd0);
      assert (dbg_t == 17'd0);
      assert (dbg_i == 5'd0);
    end
  end

  // L4g. rx_prev_in takes s(k) in every cycle (CLR or not), RX_EN or not.
  always @(*) begin
    if (rst_n && p_rst_n) assert (dbg_flags[22] == p_s);
  end

  // L4h. CLR: the CRC is the initial value, and the configuration registers are unchanged.
  // init_win is CRC_INIT from lcu.md 5 for the configuration as read in this cycle: the window
  // is the low CRC_WIDTH bits (reflected) or the high ones (normal), all ones if CRC_INIT_ONES.
  wire [5:0] cw = {1'b0, cfg_rd[17:13]} + 6'd1;
  wire [31:0] m_lo = 32'hFFFFFFFF >> (6'd32 - cw);
  wire [31:0] m_hi = 32'hFFFFFFFF << (6'd32 - cw);
  wire [31:0] init_win = cfg_rd[19] ? (cfg_rd[18] ? m_lo : m_hi) : 32'd0;
  always @(*) begin
    if (rst_n && p_rst_n && p_set && p_imm[4] && !p_wr) begin
      assert (crc == init_win);
      assert (cfg_rd[23:0] == p_cfg);
      assert (poly_rd == p_poly);
      assert (rxcfg_rd == p_rxcfg);
    end
  end

`ifdef COVER
  // Covers: the triggers are reached, so the properties above are not vacuous.
  always @(*) begin
    if (started) begin
      cover (rst_n && vpins[2]);
      cover (rst_n && cnt == 6'd32);
      cover (rst_n && vpins[4]);
      cover (rst_n && vpins[3]);
      cover (rst_n && vpins[0]);
      cover (rst_n && p_rst_n && p_set && p_imm[4] && p_err);
      cover (rst_n && p_rst_n && p_set && !p_imm[4] && p_imm[3:0] != p_en);
    end
  end
`endif

endmodule
