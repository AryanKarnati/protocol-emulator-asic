// Formal harness for cut 2 (lcu.md 9, ruling 19 and ruling 16): no Manchester receiver (bounded,
// depth 48, from reset). Runs only on the cut netlist (build/lcu_cut.v).
//
// Cut 2: RX_CODE 2 decodes exactly as RX_CODE 0 (NRZ): d = r (the sampled line bit), rx_level
// follows every sample, T stays 0, armed stays 1 and viol stays 0. IDLE then comes only from the
// idle count (the viol term is 0).
//
// Setup: NRZ receive with RX_CODE 2 (LCU_CFG [10:9] = 2), RX_RESYNC 1, PERIOD 64 (RXCFG 0x4000),
// CRC_EN with CRC_DIR 1 (5-bit, non-reflected, init 0). The two settings that must not matter are
// symbolic, constant over each trace: MANCH_INV (LCU_CFG bit 3, free) and STUFF_EN (set_imm bit 1,
// free) with STUFF_N 3 and STUFF_SAME 0 (USB rule, so the stuff bit is due after three 1s). The line
// is free from cycle 5.
//
// Ghost (lcu.md 4.6 DPLL steps 1 to 3, with RX_RESYNC 1): edge = line(k) != line(k-1); Pe = 0 on an
// edge, else P; sample when the sampled flag is 0 and Pe >= H (H = 32); Pn = Pe + 16, and a wrap
// when Pn >= 64. The sampled flag is set by a sample and cleared by an edge or a wrap.
// Delivery (lcu.md 4.5 and 4.6 step 1): a sample is a stuff bit, dropped, when STUFF_EN is 1 and the
// run of 1s has length >= 3; a dropped sample leaves the run empty and is not in the CRC. Otherwise
// the sample is a data bit: the CRC takes it and the run becomes (1, len+1) or empty for a 0.
//
// Claims, at the start of each cycle t >= 4: rx_level (dbg bit 18) equals the last sample, whatever
// MANCH_INV and the stuff rule are; the sampled flag (bit 19) equals the ghost; armed (bit 20) = 1;
// viol (bit 21) = 0; T (dbg_t) = 0; the rx run length (bits 8:6) and value (bit 9) equal the ghost;
// and the CRC equals the ghost over the delivered data bits.

module lcu_cut2_harness (input clk);

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  // Cycle number since reset, saturating at 255.
  reg [7:0] t = 8'd0;
  always @(posedge clk) if (t != 8'hff) t <= t + 8'd1;

  // LCU_CFG: RX_CODE 2 [10:9], CRC_DIR [12] = 1, CRC_WIDTH-1 [17:13] = 4, RX_RESYNC [20] = 1.
  wire wr = (t == 8'd1) || (t == 8'd2) || (t == 8'd3);
  wire [1:0] wr_reg = (t == 8'd1) ? 2'd0 : (t == 8'd2) ? 2'd2 : 2'd1;
  (* anyconst *) wire manch_c;     // MANCH_INV (LCU_CFG bit 3): must not change RX_CODE 2
  (* anyconst *) wire stuff_c;     // STUFF_EN (set_imm bit 1): RX unstuffing on or off
  wire [31:0] cfg_word = 32'h0010_9400 | {28'd0, manch_c, 3'd0} | 32'h0000_0060;  // STUFF_N 3 [7:5]
  wire [31:0] wdata = (t == 8'd1) ? cfg_word : (t == 8'd2) ? 32'h0000_4000 : 32'h1400_0000;
  wire set_fire = (t == 8'd3);
  wire [4:0] set_imm = {2'b11, 1'b0, stuff_c, 1'b1};   // CLR, RX_EN, TXCODE_EN 0, STUFF_EN, CRC_EN

  (* anyseq *) wire line_free;
  wire line = (t <= 8'd4) ? 1'b1 : line_free;

  wire [7:0] vpins;
  wire stuff_out, no_shift, coded, level, in_short;
  wire [31:0] dm, in_val, crc, cfg_rd, poly_rd, rxcfg_rd, dbg_flags, dbg_stage;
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

  // Ghost DPLL, sample and CRC.
  reg        lp = 1'b1;          // the line of the previous cycle
  reg [20:0] pg = 21'd0;         // ghost P
  reg        sg = 1'b0;          // ghost sampled flag
  reg        rl = 1'b1;          // ghost rx_level (the last sample; 1 after CLR)
  reg [31:0] cg = 32'd0;         // ghost CRC
  reg [2:0]  rr = 3'd0;          // ghost rx run length (STUFF_SAME 0: the run of 1s, saturating at 7)
  localparam [31:0] MASK5 = 32'hF800_0000;
  localparam [31:0] POLY5 = 32'h1400_0000;

  // Unstuffing (lcu.md 4.5 and 4.6 step 1), with STUFF_N 3: a sample is a stuff bit when STUFF_EN
  // is 1 and the run has length >= 3. It is dropped (no CRC), and the run becomes empty.
  wire rr_due = stuff_c && (rr >= 3'd3);
  wire due_k  = sample_k && rr_due;
  wire dat_k  = sample_k && !rr_due;

  wire edge_k = (t >= 8'd5) && (line != lp);
  wire [20:0] pe = edge_k ? 21'd0 : pg;
  wire        se_in = edge_k ? 1'b0 : sg;
  wire        sample_k = (t >= 8'd4) && (se_in == 1'b0) && (pe >= 21'd32);
  wire        se_mid = sample_k ? 1'b1 : se_in;
  wire [20:0] pn = pe + 21'd16;
  wire        wrap_k = (pn >= 21'd64);
  wire [20:0] pn2 = wrap_k ? (pn - 21'd64) : pn;
  wire        se_out = wrap_k ? 1'b0 : se_mid;

  wire fb = line ^ cg[31];
  wire [31:0] c_step = ((cg << 1) ^ (fb ? POLY5 : 32'd0)) & MASK5;

  always @(posedge clk) begin
    lp <= line;
    if (!rst_n || t == 8'd3) begin
      pg <= 21'd0;
      sg <= 1'b0;
      rl <= 1'b1;
      cg <= 32'd0;
      rr <= 3'd0;
    end else if (t >= 8'd4) begin
      pg <= pn2;
      sg <= se_out;
      // rx_level follows every sample, dropped or not (ruling 16).
      if (sample_k) rl <= line;
      if (dat_k) cg <= c_step;
      if (stuff_c) begin
        if (due_k)              rr <= 3'd0;
        else if (sample_k && line) rr <= (rr == 3'd7) ? 3'd7 : rr + 3'd1;
        else if (sample_k)      rr <= 3'd0;
      end
    end
  end

  always @(*) begin
    if (rst_n && t >= 8'd4) begin
      assert (dbg_flags[18] == rl);
      assert (dbg_flags[19] == sg);
      assert (dbg_flags[20] == 1'b1);
      assert (dbg_flags[21] == 1'b0);
      assert (dbg_t == 17'd0);
      assert (dbg_flags[8:6] == rr);
      assert (dbg_flags[9] == (rr != 3'd0));
      assert ((crc & MASK5) == cg);
      assert ((crc & ~MASK5) == 32'd0);
    end
  end

`ifdef COVER
  always @(*) begin
    if (rst_n) begin
      cover (sample_k && line == 1'b0);                 // a sample of 0 (d = 0)
      cover (sample_k && line == 1'b1 && rl == 1'b0);   // a 1 after a 0 (rx_level follows)
      cover (edge_k && sg);                             // an edge while a sample is pending
      cover (due_k);                                    // a stuff bit is dropped
      cover (due_k && line == 1'b1);                    // ... and it is a stuffing error (a 1)
    end
  end
`endif

endmodule
