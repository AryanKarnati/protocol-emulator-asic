// Formal harness for the block 5 LCU, property S1: the TX stuffing run bound.
//
// Sources: docs/lcu.md 4.4 (coded OUT, stuff-bit OUT, Manchester halves) and 4.5 (the runs),
// DESIGN 10.1 (LCU_CFG positions), and hw/lcu.mli (port meanings). Ports only.
//
// Setup (cycles 1 and 2): LCU_CFG is written once, with TX_CODE, NRZI_ONES, MANCH_INV, STUFF_N
// (1 to 7), STUFF_SAME, and set lcu with TXCODE_EN, STUFF_EN and CLR runs at cycle 2. From cycle 3
// the harness drives OUT PINS, 1 when it chooses (out_pins1, free), and the OUT may stall (out_proc
// free, low when stalled). Data is free (out_data0). A CLR may come at any later cycle (set_fire
// free, with the same enables). The line code and the config are fixed.
//
// Ghost run (independent of the DUT's tx_run): the emitted bit b, from the outputs, and whether
// it is a stuff bit, from stuff_out. A coded NRZ bit is b = level. A coded NRZI bit toggles the
// level when b = NRZI_ONES, so b = (level ^ tx_level) ? NRZI_ONES : ~NRZI_ONES, with tx_level
// the register (dbg_flags bit 14) before the OUT. A Manchester bit is counted at its second half:
// b = level ^ MANCH_INV (the first half is not counted; lcu.md 4.4).
//
// Claims (proven by k-induction, sby depth 3, with the invariants below):
//   S1a  the ghost run equals the DUT's tx_run (dbg_flags 13 and 12:10) after every cycle;
//   S1b  a stuff-bit OUT is sent exactly when the run length is at least N (stuff_out);
//   S1c  the stuffed bit is 0 for STUFF_SAME = 0 and NOT the run value for STUFF_SAME = 1;
//   S1d  the run length never exceeds N: the TX stream never holds more than N consecutive
//        counted bits (1s for STUFF_SAME = 0, equal bits for STUFF_SAME = 1).
// Excluded: TX_CODE 3 (raw OUT, see S3a and S4), STUFF_N 0, TX_DIFF = 0, CRC_EN = 0 (the CRC is S3a
// and S4), and any config write after cycle 1 (the config is fixed for the run).
// Reset is as in fifo_harness.v. The induction hypothesis about the config is the harness's own
// setup (cfg_rd equals CFG from cycle 2, and the enables from cycle 3), which the harness
// guarantees because nothing writes LCU_CFG after cycle 1.

module lcu_stuff_harness (input clk);

  // Reset: low in the first step only. No mid-run reset in this proof (see the header).
  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  // Setup counter, saturating at 31.
  reg [4:0] cyc = 5'd0;
  always @(posedge clk) if (cyc != 5'd31) cyc <= cyc + 5'd1;

  // The configuration (fixed for the run, anyconst).
  (* anyconst *) reg [1:0] tx_code_c;
  (* anyconst *) reg nrzi_ones_c;
  (* anyconst *) reg manch_inv_c;
  (* anyconst *) reg same_c;
  (* anyconst *) reg [2:0] n_c;

  // LCU_CFG bits (DESIGN 10.1): TX_CODE [1:0], NRZI_ONES [2], MANCH_INV [3], TX_DIFF [4] = 0,
  // STUFF_N [7:5], STUFF_SAME [8], RX_CODE [10:9] (= TX_CODE), the rest 0.
  // MSB to LSB: 13 zeros (23:11), RX_CODE (10:9), STUFF_SAME (8), STUFF_N (7:5), TX_DIFF (4),
  // MANCH_INV (3), NRZI_ONES (2), TX_CODE (1:0).
  wire [23:0] cfg24 = {13'd0, tx_code_c, same_c, n_c, 1'b0, manch_inv_c, nrzi_ones_c, tx_code_c};

  // Configuration choice rules (kept as assumptions).
  always @(*) begin
    assume (tx_code_c != 2'd3);
    assume (n_c >= 3'd1);
  end

  // Driven inputs.
  wire wr = (cyc == 5'd1);
  wire [1:0] wr_reg = 2'd0;
  wire [31:0] wdata = {8'd0, cfg24};
  // CLR at cycle 2 and at any later cycle the harness chooses. Each CLR rewrites the same enables
  // (set_imm), so the configuration is unchanged.
  (* anyseq *) wire clr_free;
  wire set_fire = (cyc == 5'd2) || (cyc >= 5'd3 && clr_free);
  wire [4:0] set_imm = 5'b10110;   // CLR, TXCODE_EN, STUFF_EN; CRC_EN = 0; RX_EN = 0
  (* anyseq *) wire pin_free;
  (* anyseq *) wire proc_free;
  // An OUT PINS, 1 from cycle 3, and it may stall (out_proc low), which feeds nothing.
  wire out_pins1 = (cyc >= 5'd3) && pin_free;
  wire out_proc = out_pins1 && proc_free;
  (* anyseq *) wire out_data0;
  (* anyseq *) wire [31:0] pins;
  (* anyseq *) wire [4:0] out_base;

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
    .wr(wr), .wr_reg(wr_reg), .wdata(wdata), .pins(pins),
    .set_fire(set_fire), .set_imm(set_imm),
    .out_pins1(out_pins1), .out_proc(out_proc), .out_base(out_base), .out_data0(out_data0),
    .in_fire(1'b0), .in_n(6'd1), .in_right(1'b0),
    .vpins(vpins), .stuff_out(stuff_out), .no_shift(no_shift), .coded(coded), .level(level),
    .dm(dm), .in_val(in_val), .in_short(in_short), .crc(crc), .cfg_rd(cfg_rd),
    .poly_rd(poly_rd), .rxcfg_rd(rxcfg_rd), .dbg_flags(dbg_flags), .dbg_stage(dbg_stage),
    .dbg_p(dbg_p), .dbg_t(dbg_t), .dbg_i(dbg_i)
  );

  // Config as the DUT reads it (assumed from cycle 2; see the header).
  always @(*) begin
    if (cyc >= 5'd2 && rst_n) assert (cfg_rd[23:0] == cfg24);
    if (cyc >= 5'd3 && rst_n) assert (cfg_rd[27:24] == 4'b0110);
  end

  // DUT run, from the debug word.
  wire d_v = dbg_flags[13];
  wire [2:0] d_len = dbg_flags[12:10];
  wire [2:0] n = n_c;
  wire tx_en = cfg_rd[26];
  wire man = (tx_code_c == 2'd2);
  wire second = dbg_flags[15];           // tx_half: 1 = second half
  wire ev = tx_en && out_pins1 && out_proc;

  // The emitted bit b, from the outputs (see the header).
  wire tx_old = dbg_flags[14];
  wire b_nrz = level;
  wire b_nrzi = ((level ^ tx_old) == 1'b1) ? nrzi_ones_c : ~nrzi_ones_c;
  wire b_man = level ^ manch_inv_c;      // second half only
  wire b = (tx_code_c == 2'd0) ? b_nrz : (tx_code_c == 2'd1) ? b_nrzi : b_man;
  wire counted_ev = ev && (!man || second);
  wire stuff = stuff_out;

  // The ghost run, updated from the emitted stream.
  reg g_v = 1'b0;
  reg [2:0] g_len = 3'd0;
  wire clr_now = set_fire && set_imm[4];
  wire [2:0] len_sat = (g_len == 3'd7) ? 3'd7 : g_len + 3'd1;
  always @(posedge clk) begin
    if (!rst_n || clr_now) begin
      g_v <= 1'b0;
      g_len <= 3'd0;
    end else if (counted_ev) begin
      if (stuff) begin
        if (!same_c) begin
          g_v <= 1'b0;
          g_len <= 3'd0;
        end else begin
          g_v <= b;
          g_len <= 3'd1;
        end
      end else begin
        if (!same_c) begin
          if (b) begin
            g_v <= 1'b1;
            g_len <= len_sat;
          end else begin
            g_v <= 1'b0;
            g_len <= 3'd0;
          end
        end else begin
          if (g_len != 3'd0 && b == g_v) begin
            g_len <= len_sat;
          end else begin
            g_v <= b;
            g_len <= 3'd1;
          end
        end
      end
    end
  end

  // The invariant P and the bound. Asserted in every cycle with the setup done (cyc >= 3).
  always @(*) begin
    if (cyc >= 5'd3 && rst_n) begin
      // S1a. The ghost run is the DUT's run.
      assert (g_len == d_len);
      assert (g_v == d_v);
      // S1b. A stuff-bit OUT is sent exactly when the run is due (len >= N).
      if (out_pins1 && tx_en && (!man || !second))
        assert (stuff == (d_len >= n));
      if (out_pins1 && tx_en && man && second)
        assert (stuff == dbg_flags[17]);
      // Manchester invariants of the second half: the stored stuff flag is the due flag of the
      // run (the run is unchanged since the first half), and the level is the stored bit.
      if (tx_en && man && second) assert (dbg_flags[17] == (d_len >= n));
      if (out_pins1 && tx_en && man && second) assert (level == (dbg_flags[16] ^ manch_inv_c));
      // A stored stuff bit (second half, tx_bit_stuff = 1) is the stuffed value: 0, or NOT the run.
      if (tx_en && man && second && dbg_flags[17])
        assert (dbg_flags[16] == (same_c ? ~d_v : 1'b0));
      // S1c. The stuffed bit (counted) is 0 for STUFF_SAME = 0, and NOT the run value for 1.
      if (counted_ev && stuff && !same_c) assert (b == 1'b0);
      if (counted_ev && stuff && same_c) assert (b != g_v);
      // S1d. The bound: never more than N consecutive counted bits.
      assert (g_len <= n);
    end
  end

  // Covers: stuff bits are emitted, and the run reaches N, so the claims are not vacuous.
`ifdef COVER
  always @(*) begin
    if (cyc >= 5'd3) begin
      cover (counted_ev && stuff);
      cover (g_len == n && counted_ev);
      // Each TX code sends a stuff bit, and N = 7 is reached with a stuff bit.
      cover (counted_ev && stuff && tx_code_c == 2'd0);
      cover (counted_ev && stuff && tx_code_c == 2'd1);
      cover (counted_ev && stuff && tx_code_c == 2'd2);
      cover (counted_ev && stuff && n_c == 3'd7);
    end
  end
`endif

endmodule
