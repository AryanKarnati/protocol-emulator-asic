// Formal harness for the block 5 LCU, two rules that need a long run (bounded, depth 140):
//   IDLE   the idle count I saturates at 31 (lcu.md 4.6, "I counts DPLL wraps since the last
//          edge, saturating at 31"), and
//   OVF    a staging overrun (a bit delivered while staging holds 32 and no IN takes one) sets
//          ERR and is dropped (lcu.md 4.6, step 3).
//
// One LCU, NRZ receive (RX_CODE 0), RX_RESYNC 0, PERIOD 64 (4 cycles per bit), RX_PIN 0, STUFF_EN 0.
// The RX CRC is on (CRC_EN, CRC_DIR 1, a 5-bit non-reflected CRC with init 0, POLY 0x14000000),
// and it takes every delivered bit, including a bit that the overrun drops (lcu.md 4.6 step 2
// runs before step 3). CRC claim: from t >= 4, the DUT CRC equals a ghost that resets at CLR and
// steps once per delivery (t >= 6 with t mod 4 = 2), with the same serial step as lcu_feed.
// The line is constant 1 (idle), so there are no edges: the DPLL runs free from CLR, wraps every
// 4 cycles and samples every 4 cycles (cycle 6 mod 4, from the CLR at cycle 3), and every sample is
// delivered as a data bit. No IN takes a bit, so the staging fills.
//
// Schedule, from the DPLL (lcu.md 4.6; P in 1/16 cycle, PERIOD 64, H = 32): after CLR at cycle 3,
// P = 0 at cycle 4; a wrap is at cycles 7, 11, 15, ...; a sample (and a delivered bit) is at cycles
// 6, 10, 14, ... The t counter below is the cycle number since reset (saturating at 255, so it
// never wraps; the schedule is then exact). Claims, at the start of each cycle t >= 4:
//   IDLE: I = min(W, 31), where W = the number of wraps so far = max(0, (t - 4) / 4);
//   OVF:  the staging count = min(D, 32), where D = the deliveries so far (D = (t - 7) / 4 + 1 from
//         t = 7 on, else 0), and ERR = 1 from the 33rd delivery on (t >= 135).
// The DUT's values are compared with these fixed expressions, and the covers reach I = 31 and
// the overrun. Claims are exact for this schedule only (no edges, no IN, no stuffing).

module lcu_rxlong_harness (input clk);

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  // Cycle number since reset, saturating at 255.
  reg [7:0] t = 8'd0;
  always @(posedge clk) if (t != 8'hff) t <= t + 8'd1;

  // LCU_CFG = 0 (RX_CODE 0 = NRZ, RX_RESYNC 0, no stuffing); LCU_RXCFG: PERIOD 64, RX_PIN 0.
  // CRC_DIR [12] = 1, CRC_WIDTH-1 [17:13] = 4 (5 bits), CRC_REFLECT 0, CRC_INIT_ONES 0.
  wire wr = (t == 8'd1) || (t == 8'd2) || (t == 8'd3);
  wire [1:0] wr_reg = (t == 8'd1) ? 2'd0 : (t == 8'd2) ? 2'd2 : 2'd1;
  wire [31:0] wdata = (t == 8'd1) ? 32'h0000_9000 : (t == 8'd2) ? 32'h0000_4000 : 32'h1400_0000;
  wire set_fire = (t == 8'd3);
  wire [4:0] set_imm = 5'b11001;     // CLR, RX_EN, CRC_EN; STUFF_EN, TXCODE_EN = 0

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
    .wr(wr), .wr_reg(wr_reg), .wdata(wdata), .pins(32'd1),
    .set_fire(set_fire), .set_imm(set_imm),
    .out_pins1(1'b0), .out_proc(1'b0), .out_base(5'd0), .out_data0(1'b0),
    .in_fire(1'b0), .in_n(6'd1), .in_right(1'b1),
    .vpins(vpins), .stuff_out(stuff_out), .no_shift(no_shift), .coded(coded), .level(level),
    .dm(dm), .in_val(in_val), .in_short(in_short), .crc(crc), .cfg_rd(cfg_rd),
    .poly_rd(poly_rd), .rxcfg_rd(rxcfg_rd), .dbg_flags(dbg_flags), .dbg_stage(dbg_stage),
    .dbg_p(dbg_p), .dbg_t(dbg_t), .dbg_i(dbg_i)
  );

  // Expected values at the start of cycle t (t >= 4, after the CLR at cycle 3).
  wire [7:0] wraps = (t >= 8'd4) ? ((t - 8'd4) >> 2) : 8'd0;
  wire [7:0] i_exp = (wraps > 8'd31) ? 8'd31 : wraps;
  wire [7:0] dels = (t >= 8'd7) ? (((t - 8'd7) >> 2) + 8'd1) : 8'd0;
  wire [7:0] cnt_exp = (dels > 8'd32) ? 8'd32 : dels;
  wire [5:0] cnt = dbg_flags[5:0];

  // CRC ghost (5-bit window in the top bits, the same serial step as lcu_feed): reset at the CLR
  // cycle, one step per delivered bit (every delivery is a 1 on the constant line).
  localparam [31:0] MASK5 = 32'hF800_0000;
  localparam [31:0] POLY5 = 32'h1400_0000;
  reg [31:0] g_crc = 32'd0;
  wire fb = 1'b1 ^ g_crc[31];
  wire [31:0] g_step = ((g_crc << 1) ^ (fb ? POLY5 : 32'd0)) & MASK5;
  wire delivered = (t >= 8'd6) && (t[1:0] == 2'd2);
  always @(posedge clk) begin
    if (!rst_n || t == 8'd3) g_crc <= 32'd0;
    else if (delivered) g_crc <= g_step;
  end

  always @(*) begin
    if (rst_n && t >= 8'd4) begin
      assert (dbg_i == i_exp[4:0]);
      assert (cnt == cnt_exp[5:0]);
      assert (vpins[2] == (t >= 8'd135));
      assert ((crc & MASK5) == g_crc);
      assert ((crc & ~MASK5) == 32'd0);
    end
  end

`ifdef COVER
  always @(*) begin
    if (rst_n) begin
      cover (dbg_i == 5'd31);
      cover (vpins[2]);
      cover (cnt == 6'd32);
    end
  end
`endif

endmodule
