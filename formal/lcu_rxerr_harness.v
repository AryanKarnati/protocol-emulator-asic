// Formal harness for the block 5 LCU, property S1-RX: the stuffing error (bounded).
//
// Sources: docs/lcu.md 4.6 (unstuff: a bit at a due stuff position is dropped, and if it is not
// the expected stuff bit, ERR = 1; the run then becomes empty for STUFF_SAME = 0, or (d, 1) for
// STUFF_SAME = 1) and 4.5 (the run rules), DESIGN 10.1 for the LCU_CFG positions. Ports only.
//
// One LCU, NRZ receive (RX_CODE = 0), RX_RESYNC = 1, PERIOD = 64 (4 cycles per bit), RX_PIN 0.
// The line is a free bit per bit slot: it changes at the end of cycle t = 4j + 3 and is sampled
// at cycle 4j + 6 (the DPLL samples 2 cycles after each edge, and every 4 cycles without one).
// STUFF_N (1 to 7) and STUFF_SAME are anyconst. Bits are consumed as they are staged, so the
// overrun error does not come up: ERR is the stuffing error only.
//
// Ghost (independent of the DUT): the delivered bit d is the line at each sample cycle. The ghost
// run and the ghost error follow lcu.md 4.6 and 4.5. Claim (bounded BMC, depth 96):
// the DUT's ERR equals the ghost error in every cycle after CLR, so ERR is raised exactly at a
// stuff position whose bit is wrong, and stays set until CLR. Depth 96 samples about 22 bits (one
// per 4 cycles from cycle 6), so the claim covers runs and stuff positions past the first 10 bits.

module lcu_rxerr_harness (input clk);

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  // Cycle counter, saturating at 255. A wrap would repeat the setup writes and the CLR, so it does
  // not wrap within the depth used (96).
  reg [7:0] t = 8'd0;
  always @(posedge clk) if (t != 8'hff) t <= t + 8'd1;

  (* anyconst *) reg [2:0] n_c;      // STUFF_N, 1 to 7
  (* anyconst *) reg same_c;         // STUFF_SAME

  always @(*) assume (n_c >= 3'd1);

  // LCU_CFG (DESIGN 10.1): RX_CODE [10:9] = 0 (NRZ), STUFF_SAME [8], STUFF_N [7:5], RX_RESYNC [20].
  wire [23:0] cfg24 = (24'd1 << 20) | ({23'd0, same_c} << 8) | ({21'd0, n_c} << 5);
  // LCU_RXCFG: PERIOD 64 at bits 27:8, RX_PIN 0 at bits 4:0.
  wire wr = (t == 8'd1) || (t == 8'd2);
  wire [1:0] wr_reg = (t == 8'd1) ? 2'd0 : 2'd2;
  wire [31:0] wdata = (t == 8'd1) ? {8'd0, cfg24} : 32'h0000_4000;
  wire set_fire = (t == 8'd3);
  wire [4:0] set_imm = 5'b11010;   // CLR, RX_EN, STUFF_EN; TXCODE_EN = 0; CRC_EN = 0

  // The line: a free bit per slot, latched at the end of cycle t = 4j + 3.
  (* anyseq *) wire line_in;
  reg line_r = 1'b1;
  always @(posedge clk) if (t[1:0] == 2'd3) line_r <= line_in;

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
  wire rx_in_fire = (dbg_flags[5:0] != 6'd0);

  lcu dut (
    .clk(clk), .rst_n(rst_n),
    .wr(wr), .wr_reg(wr_reg), .wdata(wdata), .pins({31'd0, line_r}),
    .set_fire(set_fire), .set_imm(set_imm),
    .out_pins1(1'b0), .out_proc(1'b0), .out_base(5'd0), .out_data0(1'b0),
    .in_fire(rx_in_fire), .in_n(6'd1), .in_right(1'b1),
    .vpins(vpins), .stuff_out(stuff_out), .no_shift(no_shift), .coded(coded), .level(level),
    .dm(dm), .in_val(in_val), .in_short(in_short), .crc(crc), .cfg_rd(cfg_rd),
    .poly_rd(poly_rd), .rxcfg_rd(rxcfg_rd), .dbg_flags(dbg_flags), .dbg_stage(dbg_stage),
    .dbg_p(dbg_p), .dbg_t(dbg_t), .dbg_i(dbg_i)
  );

  // Ghost run and ghost error. Updated at each sample cycle (t = 4j + 2, from t = 6 on).
  reg g_v = 1'b0;
  reg [2:0] g_len = 3'd0;
  reg g_err = 1'b0;
  reg live = 1'b0;                 // high from cycle 6 on (RX enabled at cycle 4, first sample at 6)
  always @(posedge clk) if (t == 8'd5) live <= 1'b1;
  wire sample = live && (t[1:0] == 2'd2);
  wire [2:0] len_sat = (g_len == 3'd7) ? 3'd7 : g_len + 3'd1;
  wire due = (g_len >= n_c);
  wire exp_stuff = same_c ? ~g_v : 1'b0;   // expected stuff bit: 0 (STUFF_SAME 0) or NOT the run value
  always @(posedge clk) begin
    if (!rst_n || (set_fire && set_imm[4])) begin
      g_v <= 1'b0;
      g_len <= 3'd0;
      g_err <= 1'b0;
    end else if (sample) begin
      if (due) begin
        if (line_r != exp_stuff) g_err <= 1'b1;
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

  // Claims. The DUT's run and the ghost run agree, and the DUT's ERR is the ghost error at all times
  // after reset (ERR is registered; both change at the same sample edge).
  always @(*) begin
    if (rst_n) begin
      assert (vpins[2] == g_err);
      assert (dbg_flags[8:6] == g_len);
      assert (dbg_flags[9] == g_v);
    end
  end

`ifdef COVER
  always @(*) begin
    if (rst_n) begin
      cover (vpins[2]);
      cover (sample && due);
      cover (sample && due && (line_r != exp_stuff));
    end
  end
`endif

endmodule
