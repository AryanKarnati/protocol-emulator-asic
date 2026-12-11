// Formal harness for the block 5 LCU, property S4: which bits enter the CRC (lcu.md 4.4, 4.6).
//
// The serial CRC step is the ghost of lcu_crcstep_harness.v (lcu.md 5), with an arbitrary
// polynomial, width, reflection and initial value (anyconst). Only the set of bits that feed it is
// checked here. The DUT's stuff-bit indicator (stuff_out, TX) and the RX sample schedule are used as
// stated; S1 checks the stuffing itself, and the RX sample schedule is that of lcu_rxerr_harness.v.
//
// TX (default): CRC_EN = 1, CRC_DIR = 0, TXCODE_EN = 1, STUFF_EN = 1, coded OUT PINS, 1 with TX_CODE
//   0, 1 or 2, STUFF_N 1 to 7 and STUFF_SAME anyconst. out_pins1 is free, and a stalled OUT is
//   out_pins1 with out_proc low (free). The ghost feeds one bit per proceeding OUT that is not a
//   stuff-bit OUT: the bit is data_in for NRZ and NRZI, and for Manchester the first half's data_in
//   at the second half (lcu.md 4.4: "the line and the CRC use b"). A stalled OUT feeds nothing, and a
//   Manchester first half feeds nothing. The ghost half is tracked from the proceeding OUTs (not from
//   tx_half), and is compared with tx_half.
//   Claim (bounded, depth 40): the DUT's CRC equals the ghost CRC over exactly those bits.
//
// RX (RX_MODE): CRC_DIR = 1, CRC_EN = 1, RX_EN = 1, STUFF_EN = 1, NRZ receive (RX_CODE 0), RX_RESYNC 1,
//   PERIOD 64, RX_PIN 0, STUFF_N 1 to 7 and STUFF_SAME anyconst. The line is a free bit per slot, as in
//   lcu_rxerr_harness.v. The ghost unstuffs (a bit at a due stuff position is dropped, lcu.md 4.6
//   step 1, with the ghost run of lcu.md 4.5) and feeds the CRC with each bit that is not dropped
//   (step 2). Claim (bounded, depth 48): the DUT's CRC equals the ghost CRC over the delivered,
//   unstuffed bits only.
//
// Setup, TX: cycle 1 writes LCU_POLY, cycle 2 LCU_CFG, cycle 3 sets CLR, TXCODE_EN, STUFF_EN, CRC_EN;
//   OUTs from cycle 4. Setup, RX: t = 1 POLY, t = 2 LCU_CFG, t = 3 LCU_RXCFG, t = 4 sets CLR, RX_EN,
//   STUFF_EN, CRC_EN. The configuration is read back as written (asserted).

module lcu_feed_harness (input clk);

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  // Cycle counter, saturating at 127.
  reg [6:0] cyc = 7'd0;
  always @(posedge clk) if (cyc != 7'd127) cyc <= cyc + 7'd1;

  (* anyconst *) reg [31:0] poly_c;
  (* anyconst *) reg [4:0] wm1_c;
  (* anyconst *) reg refl_c;
  (* anyconst *) reg init_c;
  (* anyconst *) reg same_c;
  (* anyconst *) reg [2:0] n_c;
  (* anyconst *) reg [1:0] tx_code_c;
  (* anyconst *) reg nrzi_ones_c;
  (* anyconst *) reg manch_inv_c;

  // Choice rules.
`ifdef RX_MODE
  always @(*) assume (n_c >= 3'd1);
`else
  always @(*) begin
    assume (n_c >= 3'd1);
    assume (tx_code_c != 2'd3);
  end
`endif

  wire [5:0] w = {1'b0, wm1_c} + 6'd1;
  wire [31:0] mask_w = (32'd1 << w) - 32'd1;
  wire [31:0] mask_n = ~((32'd1 << (32 - w)) - 32'd1);
  wire [31:0] mask = refl_c ? mask_w : mask_n;
  wire [31:0] init_w = init_c ? mask : 32'd0;

`ifdef RX_MODE
  // LCU_CFG: RX_CODE 0, STUFF_N [7:5], STUFF_SAME [8], CRC_DIR [12] = 1, CRC_WIDTH-1 [17:13],
  // CRC_REFLECT [18], CRC_INIT_ONES [19], RX_RESYNC [20] = 1.
  wire [23:0] cfg24 = (24'd1 << 20) | (24'd1 << 12) | ({23'd0, init_c} << 19) | ({23'd0, refl_c} << 18)
                    | ({19'd0, wm1_c} << 13) | ({21'd0, n_c} << 5) | ({23'd0, same_c} << 8);
  wire wr = (cyc == 7'd1) || (cyc == 7'd2) || (cyc == 7'd3);
  wire [1:0] wr_reg = (cyc == 7'd1) ? 2'd1 : (cyc == 7'd2) ? 2'd0 : 2'd2;
  wire [31:0] wdata = (cyc == 7'd1) ? poly_c : (cyc == 7'd2) ? {8'd0, cfg24} : 32'h0000_4000;
  wire set_fire = (cyc == 7'd4);
  wire [4:0] set_imm = 5'b11011;   // CLR, RX_EN, STUFF_EN, CRC_EN
`else
  wire [23:0] cfg24 = {13'd0, tx_code_c, same_c, n_c, 1'b0, manch_inv_c, nrzi_ones_c, tx_code_c}
                    | ({23'd0, init_c} << 19) | ({23'd0, refl_c} << 18) | ({19'd0, wm1_c} << 13);
  wire wr = (cyc == 7'd1) || (cyc == 7'd2);
  wire [1:0] wr_reg = (cyc == 7'd1) ? 2'd1 : 2'd0;
  wire [31:0] wdata = (cyc == 7'd1) ? poly_c : {8'd0, cfg24};
  wire set_fire = (cyc == 7'd3);
  wire [4:0] set_imm = 5'b10111;   // CLR, TXCODE_EN, STUFF_EN, CRC_EN
`endif

  (* anyseq *) wire data_in;
  (* anyseq *) wire proc_free;
  (* anyseq *) wire line_in;

`ifdef RX_MODE
  // The line: a free bit latched at t = 4j (cycles 0 mod 4), sampled at cycle 4j + 3, from cycle 7.
  reg line_r = 1'b1;
  always @(posedge clk) if (cyc[1:0] == 2'd0) line_r <= line_in;
  wire sample = (cyc >= 7'd7) && (cyc[1:0] == 2'd3);
  wire out_pins1 = 1'b0;
  wire out_proc = 1'b0;
  wire [31:0] pins = {31'd0, line_r};
  wire [4:0] out_base = 5'd0;
  wire out_d0 = 1'b0;
  wire [5:0] rx_cnt;
  wire rx_in_fire = (rx_cnt != 6'd0);
`else
  wire out_pins1 = (cyc >= 7'd4);
  wire out_proc = out_pins1 && proc_free;
  wire [31:0] pins = 32'd0;
  wire [4:0] out_base = 5'd0;
  wire out_d0 = data_in;
  wire rx_in_fire = 1'b0;
`endif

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
    .out_pins1(out_pins1), .out_proc(out_proc), .out_base(out_base), .out_data0(out_d0),
    .in_fire(rx_in_fire), .in_n(6'd1), .in_right(1'b1),
    .vpins(vpins), .stuff_out(stuff_out), .no_shift(no_shift), .coded(coded), .level(level),
    .dm(dm), .in_val(in_val), .in_short(in_short), .crc(crc), .cfg_rd(cfg_rd),
    .poly_rd(poly_rd), .rxcfg_rd(rxcfg_rd), .dbg_flags(dbg_flags), .dbg_stage(dbg_stage),
    .dbg_p(dbg_p), .dbg_t(dbg_t), .dbg_i(dbg_i)
  );

`ifdef RX_MODE
  // Configuration as read back (asserted from the cycle after each write).
  always @(*) begin
    if (cyc >= 7'd2 && rst_n) assert (poly_rd == poly_c);
    if (cyc >= 7'd3 && rst_n) assert (cfg_rd[23:0] == cfg24);
    if (cyc >= 7'd4 && rst_n) assert (rxcfg_rd == 32'h0000_4000);
    if (cyc >= 7'd5 && rst_n) assert (cfg_rd[27:24] == 4'b1011);
  end
`else
  always @(*) begin
    if (cyc >= 7'd2 && rst_n) assert (poly_rd == poly_c);
    if (cyc >= 7'd3 && rst_n) assert (cfg_rd[23:0] == cfg24);
    if (cyc >= 7'd4 && rst_n) assert (cfg_rd[27:24] == 4'b0111);
  end
`endif

  // The ghost serial step (lcu.md 5), and the ghost CRC.
  reg [31:0] g = 32'd0;
  wire clr_now = set_fire && set_imm[4];

`ifdef RX_MODE
  // Ghost run and unstuffing, as in lcu_rxerr_harness.v.
  reg g_v = 1'b0;
  reg [2:0] g_len = 3'd0;
  wire [2:0] len_sat = (g_len == 3'd7) ? 3'd7 : g_len + 3'd1;
  wire due = (g_len >= n_c);
  wire ev = sample && !due;           // a bit enters the CRC: delivered and not a stuff bit
  wire bit_in = line_r;
  always @(posedge clk) begin
    if (!rst_n || clr_now) begin
      g_v <= 1'b0;
      g_len <= 3'd0;
    end else if (sample) begin
      if (due) begin
        if (!same_c) begin
          g_v <= 1'b0;
          g_len <= 3'd0;
        end else begin
          g_v <= line_r;
          g_len <= 3'd1;
        end
      end else begin
        if (!same_c) begin
          if (line_r) begin
            g_v <= 1'b1;
            g_len <= len_sat;
          end else begin
            g_v <= 1'b0;
            g_len <= 3'd0;
          end
        end else begin
          if (g_len != 3'd0 && line_r == g_v) begin
            g_len <= len_sat;
          end else begin
            g_v <= line_r;
            g_len <= 3'd1;
          end
        end
      end
    end
  end
  // The receive chain of the DUT consumes each staged bit at once (no overrun).
  assign rx_cnt = dbg_flags[5:0];
`else
  // Ghost half (lcu.md 4.4): toggled by each proceeding Manchester OUT, first or second half.
  reg gh = 1'b0;
  reg held = 1'b0;
  wire proceed = out_pins1 && out_proc;
  wire man = (tx_code_c == 2'd2);
  wire ev = proceed && !stuff_out && (!man || gh);
  wire bit_in = man ? held : data_in;
  always @(posedge clk) begin
    if (!rst_n || clr_now) begin
      gh <= 1'b0;
      held <= 1'b0;
    end else if (proceed && man) begin
      gh <= ~gh;
      if (!gh && !stuff_out) held <= data_in;
    end
  end
`endif

  wire fb_r = bit_in ^ g[0];
  wire fb_n = bit_in ^ g[31];
  wire [31:0] step_r = ((g >> 1) ^ (fb_r ? poly_c : 32'd0)) & mask;
  wire [31:0] step_n = ((g << 1) ^ (fb_n ? poly_c : 32'd0)) & mask;
  wire [31:0] step = refl_c ? step_r : step_n;

  always @(posedge clk) begin
    if (!rst_n || clr_now) g <= init_w;
    else if (ev) g <= step;
  end

  // Claims.
`ifdef RX_MODE
  always @(*) begin
    if (rst_n && cyc >= 7'd8) begin
      assert ((crc & mask) == g);
      assert ((crc & ~mask) == 32'd0);
    end
  end
`else
  always @(*) begin
    if (rst_n && cyc >= 7'd5) begin
      assert ((crc & mask) == g);
      assert ((crc & ~mask) == 32'd0);
      assert (gh == dbg_flags[15]);
    end
  end
`endif

`ifdef COVER
  always @(*) begin
`ifdef RX_MODE
    if (rst_n && cyc >= 7'd8) begin
      cover (ev);
      cover (sample && due);
      cover (sample && due && same_c);
    end
`else
    if (rst_n && cyc >= 7'd5) begin
      cover (ev && man && gh);
      cover (out_pins1 && !out_proc);
      cover (proceed && stuff_out);
      cover (ev && !man);
    end
`endif
  end
`endif

endmodule
