// Formal harness for the block 5 LCU, property S2: decode(encode(x)) = x (bounded).
//
// Two LCUs with the same configuration. A is the transmitter: coded OUT PINS, 1, from the
// harness, with data bits free (out_data0). Its line output (level, when coded) is held in a
// register and drives B's RX pin (RX_PIN = 0) through pins[0], so the line changes one cycle
// after the OUT, as a pin does. B is the receiver: RX_RESYNC = 1, PERIOD = 64 (4.0 cycles per bit).
// B's staged bits are consumed one per cycle with in_n = 1 (in_val bit 0 is the oldest bit).
//
// Claim checked (bounded BMC): the bits B stages, in order, are the data bits A sent (every
// stuff bit removed), and ERR (B's virtual pin 26) is never set.
//
// Ghost queue: A's data bits, pushed when a data bit is shifted out (not a stuff bit, and for
// Manchester at the first half), popped when B consumes a bit, and compared. A pop must find a
// pushed bit, and the number of bits in flight is at most 3 (a latency bound used to rule out
// loss; the proof does not assume it follows from the spec).
//
// Cases (defines): CASE_NRZI (TX code 1, NRZI_ONES 0, STUFF_N 6, STUFF_SAME 0: USB),
// CASE_NRZ5 (TX code 0, STUFF_N 5, STUFF_SAME 1: CAN-style), CASE_MAN (TX code 2, MANCH_INV 0,
// no stuffing). The line is idle high for NRZ and NRZI (the reset level of tx_level and rx_level).
// For Manchester the idle level is the anyconst idle_m, and the first data bit is the one that
// makes the first edge a mid-bit edge (lcu.md 4.6): the first bit is NOT idle_m.
//
// BMC only: depth 96 in CI (about 16 data bits are delivered), depth 160 as a manual run (loop_slow).

module lcu_loop_harness (input clk);

`ifdef CASE_NRZI
  localparam [1:0] CODE = 2'd1;
  localparam NRZI_ONES = 1'b0;
  localparam MANCH_INV = 1'b0;
  localparam [2:0] NSTUFF = 3'd6;
  localparam SAME = 1'b0;
`elsif CASE_NRZ5
  localparam [1:0] CODE = 2'd0;
  localparam NRZI_ONES = 1'b0;
  localparam MANCH_INV = 1'b0;
  localparam [2:0] NSTUFF = 3'd5;
  localparam SAME = 1'b1;
`else
  localparam [1:0] CODE = 2'd2;
  localparam NRZI_ONES = 1'b0;
  localparam MANCH_INV = 1'b0;
  localparam [2:0] NSTUFF = 3'd0;
  localparam SAME = 1'b0;
`endif
  localparam MAN = (CODE == 2'd2);

  // Reset: low in the first step only.
  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  // Time, saturating at 255, so it never wraps within the depths used (up to 160). A wrap
  // would restart the setup writes and the CLR at t = 1..3, and gate the OUTs off for four
  // cycles (t < 4), which a continuous line does not do. The CI depth (96) never reaches it.
  reg [7:0] t = 8'd0;
  always @(posedge clk) if (t != 8'hff) t <= t + 8'd1;

  // Setup: cycle 1 writes LCU_CFG to both LCUs; cycle 2 writes LCU_RXCFG; cycle 3 sets the
  // enables (A: TXCODE_EN, B: RX_EN) with CLR. OUTs start at cycle 4.
  // LCU_CFG (DESIGN 10.1): TX_CODE [1:0], NRZI_ONES [2], MANCH_INV [3], STUFF_N [7:5],
  // STUFF_SAME [8], RX_CODE [10:9], RX_RESYNC [20].
  localparam [23:0] CFG = (24'd1 << 20)                          // RX_RESYNC [20]
                        | ({22'd0, CODE} << 9) | ({23'd0, SAME} << 8) | ({21'd0, NSTUFF} << 5)
                        | ({23'd0, MANCH_INV} << 3) | ({23'd0, NRZI_ONES} << 2) | {22'd0, CODE};
  localparam [31:0] RXCFG = 32'h0000_4000;   // PERIOD 64 at bits 27:8, RX_PIN 0 at bits 4:0
  wire wr = (t == 7'd1) || (t == 7'd2);
  wire [1:0] wr_reg = (t == 7'd1) ? 2'd0 : 2'd2;
  wire [31:0] wdata = (t == 7'd1) ? {8'd0, CFG} : RXCFG;
  wire set_fire = (t == 7'd3);
  wire [4:0] set_imm_a = {1'b1, 1'b0, 1'b1, (NSTUFF != 3'd0), 1'b0};   // CLR, TXCODE_EN, STUFF_EN
  wire [4:0] set_imm_b = {1'b1, 1'b1, 1'b0, (NSTUFF != 3'd0), 1'b0};   // CLR, RX_EN, STUFF_EN

  // Transmitter A: a coded OUT every SPACING cycles from cycle 4.
  localparam SPACING = MAN ? 2 : 4;
  wire sched = (t >= 7'd4) && ((t % SPACING) == 0);
  (* anyseq *) wire data_in;     // A's out_data0 (the bit shifted out next)
  (* anyconst *) reg idle_m;     // Manchester: the idle line level before the frame
  wire [4:0] out_base = 5'd0;

  wire a_out_pins1 = sched;
  wire a_out_proc = sched;
  wire [7:0] a_vpins; wire a_stuff_out; wire a_no_shift; wire a_coded; wire a_level;
  wire [31:0] a_dm; wire [31:0] a_in_val; wire a_in_short; wire [31:0] a_crc;
  wire [31:0] a_cfg_rd; wire [31:0] a_poly_rd; wire [31:0] a_rxcfg_rd;
  wire [31:0] a_dbg_flags; wire [31:0] a_dbg_stage; wire [20:0] a_dbg_p; wire [16:0] a_dbg_t;
  wire [4:0] a_dbg_i;

  lcu tx (
    .clk(clk), .rst_n(rst_n),
    .wr(wr), .wr_reg(wr_reg), .wdata(wdata), .pins(32'd0),
    .set_fire(set_fire), .set_imm(set_imm_a),
    .out_pins1(a_out_pins1), .out_proc(a_out_proc), .out_base(out_base), .out_data0(data_in),
    .in_fire(1'b0), .in_n(6'd1), .in_right(1'b1),
    .vpins(a_vpins), .stuff_out(a_stuff_out), .no_shift(a_no_shift), .coded(a_coded),
    .level(a_level), .dm(a_dm), .in_val(a_in_val), .in_short(a_in_short), .crc(a_crc),
    .cfg_rd(a_cfg_rd), .poly_rd(a_poly_rd), .rxcfg_rd(a_rxcfg_rd), .dbg_flags(a_dbg_flags),
    .dbg_stage(a_dbg_stage), .dbg_p(a_dbg_p), .dbg_t(a_dbg_t), .dbg_i(a_dbg_i)
  );

  // The line: A's coded level, registered. Idle before the first coded OUT.
  reg line_r = 1'b1;
  always @(posedge clk) begin
    if (!started) line_r <= MAN ? idle_m : 1'b1;
    else if (a_coded && a_out_proc) line_r <= a_level;
  end

  // Receiver B: its RX pin is pins[0].
  wire b_in_fire;
  wire [7:0] b_vpins; wire b_stuff_out; wire b_no_shift; wire b_coded; wire b_level;
  wire [31:0] b_dm; wire [31:0] b_in_val; wire b_in_short; wire [31:0] b_crc;
  wire [31:0] b_cfg_rd; wire [31:0] b_poly_rd; wire [31:0] b_rxcfg_rd;
  wire [31:0] b_dbg_flags; wire [31:0] b_dbg_stage; wire [20:0] b_dbg_p; wire [16:0] b_dbg_t;
  wire [4:0] b_dbg_i;

  lcu rx (
    .clk(clk), .rst_n(rst_n),
    .wr(wr), .wr_reg(wr_reg), .wdata(wdata), .pins({31'd0, line_r}),
    .set_fire(set_fire), .set_imm(set_imm_b),
    .out_pins1(1'b0), .out_proc(1'b0), .out_base(out_base), .out_data0(1'b0),
    .in_fire(b_in_fire), .in_n(6'd1), .in_right(1'b1),
    .vpins(b_vpins), .stuff_out(b_stuff_out), .no_shift(b_no_shift), .coded(b_coded),
    .level(b_level), .dm(b_dm), .in_val(b_in_val), .in_short(b_in_short), .crc(b_crc),
    .cfg_rd(b_cfg_rd), .poly_rd(b_poly_rd), .rxcfg_rd(b_rxcfg_rd), .dbg_flags(b_dbg_flags),
    .dbg_stage(b_dbg_stage), .dbg_p(b_dbg_p), .dbg_t(b_dbg_t), .dbg_i(b_dbg_i)
  );

  // B consumes one staged bit whenever one is staged.
  wire [5:0] b_cnt = b_dbg_flags[5:0];
  assign b_in_fire = (b_cnt != 6'd0);

  // Input assumptions. A Manchester second half shifts a bit that is the first half's bit
  // (lcu.md 4.4: "in a normal program the two are the same bit"). The first bit of a Manchester
  // frame is NOT idle_m, so the first edge is a mid-bit edge (lcu.md 4.6).
  reg [0:0] held = 1'b0;
  wire a_second = a_dbg_flags[15];
  always @(*) begin
    if (MAN && a_second && a_coded) assume (data_in == held);
    if (MAN && sched && started && t == 7'd4) assume (data_in == ~idle_m);
  end

  // The ghost queue of A's data bits.
  reg [0:0] q [0:31];
  reg [4:0] wp = 5'd0;
  reg [4:0] rp = 5'd0;
  wire data_bit_sent = a_out_pins1 && a_out_proc && !a_stuff_out && (!MAN || !a_second);
  always @(posedge clk) begin
    if (!rst_n) begin
      wp <= 5'd0;
      rp <= 5'd0;
    end else begin
      if (data_bit_sent) begin
        q[wp] <= data_in;
        wp <= wp + 5'd1;
        if (MAN) held <= data_in;
      end
      if (b_in_fire) rp <= rp + 5'd1;
    end
  end

  // Checks.
  always @(*) begin
    if (rst_n) begin
      // Every consumed bit is a bit A sent, in order, and one was sent.
      if (b_in_fire) begin
        assert (wp != rp);
        assert (b_in_val[0] == q[rp]);
      end
      // No ERR anywhere on B: no stuffing error and no staging overrun.
      assert (b_vpins[2] == 1'b0);
      // Latency bound: at most 3 bits in flight.
      assert ((wp - rp) <= 5'd3);
    end
  end

`ifdef COVER
  // Covers: 16 data bits arrive at B.
  reg [4:0] npop = 5'd0;
  always @(posedge clk) if (!rst_n) npop <= 5'd0; else if (b_in_fire) npop <= npop + 5'd1;
  // A stuff bit sent before the 16th bit arrives (not in Manchester, which has no stuffing).
  reg seen_stuff = 1'b0;
  always @(posedge clk) if (!rst_n) seen_stuff <= 1'b0; else if (a_stuff_out) seen_stuff <= 1'b1;
  always @(*) begin
    if (rst_n) cover (npop == 5'd16);
  end
  // Only for the NRZI and NRZ tasks (a Manchester task has no stuff bits, so this cover would never
  // be reached and sby would report it as a failure). A generate block keeps it out of the man task.
  generate if (!MAN) begin : g_stuffcov
    always @(*) begin
      if (rst_n) cover (npop == 5'd16 && seen_stuff);
    end
  end endgenerate
`endif

endmodule
