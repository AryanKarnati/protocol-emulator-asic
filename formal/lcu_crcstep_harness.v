// Formal harness for the block 5 LCU, property S3a: the serial CRC step (lcu.md 5, DESIGN 10.2).
//
// The claim: in every cycle in which a bit enters the CRC, the CRC after the cycle equals the
// one-bit serial update of the CRC before it, with that bit. The update is written here from the
// lcu.md 5 text (a ghost register that steps alongside the hardware, not a copy of the RTL):
//   reflected: fb = d ^ g[0];  g = ((g >> 1) ^ (fb ? POLY : 0)) & window, window = bits w-1:0;
//   normal:    fb = d ^ g[31]; g = ((g << 1) ^ (fb ? POLY : 0)) & window, window = bits 31:32-w.
// CLR sets the ghost to the initial value (all ones or zeros in the window). In cycles with no bit
// the ghost does not change. Both are checked against crc, with the bits outside the window zero.
//
// Two variants (define):
//   default (TX): CRC_DIR = 0, raw OUT PINS, 1 with free data. A bit enters the CRC when the OUT
//                 proceeds (out_pins1 and out_proc), and the bit is out_data0 (lcu.md 4.4, ruling 9).
//                 Proven by k-induction (lcu_crcstep.sby prove).
//   RX_MODE:      CRC_DIR = 1, RX_EN = 1, PERIOD 64, RX_RESYNC 1, the line a free bit per slot.
//                 A bit enters the CRC at each sample cycle (cycles 3 mod 4 from cycle 7 on), and the
//                 bit is the line at that cycle. This is bounded (lcu_crcstep.sby rx, BMC): the
//                 sample event is taken from the schedule, not from the DPLL state, so it is not
//                 one-step inductive from arbitrary states.
//
// Setup (both variants): cycle 1 writes LCU_POLY, cycle 2 writes LCU_CFG (width, reflect, init,
// CRC_DIR, RX_RESYNC), cycle 3 writes LCU_RXCFG (PERIOD 64), cycle 4 sets CRC_EN (and RX_EN in RX_MODE)
// with CLR. From cycle 5 the bits flow. The configuration is anyconst: POLY, width (1 to 32),
// reflection and init are free. The configuration registers are asserted to read back as the
// harness wrote them (poly_rd from cycle 2, cfg_rd from cycle 3, rxcfg_rd from cycle 4, enables from
// cycle 5). The harness writes nothing else.

module lcu_crcstep_harness (input clk);

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  // Cycle counter, saturating (the setup is cycles 1 to 4).
  reg [6:0] cyc = 7'd0;
  always @(posedge clk) if (cyc != 7'd127) cyc <= cyc + 7'd1;

  (* anyconst *) reg [31:0] poly_c;
  (* anyconst *) reg [4:0] wm1_c;
  (* anyconst *) reg refl_c;
  (* anyconst *) reg init_c;

`ifdef RX_MODE
  localparam DIR = 1'b1;
`else
  localparam DIR = 1'b0;
`endif

  // LCU_CFG (DESIGN 10.1): CRC_DIR [12], CRC_WIDTH-1 [17:13], CRC_REFLECT [18], CRC_INIT_ONES [19],
  // RX_RESYNC [20].
  wire [23:0] cfg24 = ({23'd0, init_c} << 19) | ({23'd0, refl_c} << 18) | ({19'd0, wm1_c} << 13)
                    | ({23'd0, DIR} << 12) | (24'd1 << 20);
  // LCU_RXCFG: PERIOD 64 at bits 27:8, RX_PIN 0.
  localparam [31:0] RXCFG = 32'h0000_4000;

  wire wr = (cyc == 7'd1) || (cyc == 7'd2) || (cyc == 7'd3);
  wire [1:0] wr_reg = (cyc == 7'd1) ? 2'd1 : (cyc == 7'd2) ? 2'd0 : 2'd2;
  wire [31:0] wdata = (cyc == 7'd1) ? poly_c : (cyc == 7'd2) ? {8'd0, cfg24} : RXCFG;
  wire set_fire = (cyc == 7'd4);
  // CLR, RX_EN (RX_MODE only), TXCODE_EN = 0, STUFF_EN = 0, CRC_EN = 1.
  wire [4:0] set_imm = {1'b1, DIR, 1'b0, 1'b0, 1'b1};

  (* anyseq *) wire pin_free;
  (* anyseq *) wire data_in;
  (* anyseq *) wire line_in;
  reg line_r = 1'b1;
  always @(posedge clk) if (cyc[1:0] == 2'd0) line_r <= line_in;   // latched at cycle 0 mod 4

`ifdef RX_MODE
  wire out_pins1 = 1'b0;
  wire rx_pin_val = line_r;
`else
  wire out_pins1 = (cyc >= 7'd5) && pin_free;
  wire rx_pin_val = 1'b0;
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
    .wr(wr), .wr_reg(wr_reg), .wdata(wdata), .pins({31'd0, rx_pin_val}),
    .set_fire(set_fire), .set_imm(set_imm),
    .out_pins1(out_pins1), .out_proc(out_pins1), .out_base(5'd0), .out_data0(data_in),
    .in_fire(1'b0), .in_n(6'd1), .in_right(1'b0),
    .vpins(vpins), .stuff_out(stuff_out), .no_shift(no_shift), .coded(coded), .level(level),
    .dm(dm), .in_val(in_val), .in_short(in_short), .crc(crc), .cfg_rd(cfg_rd),
    .poly_rd(poly_rd), .rxcfg_rd(rxcfg_rd), .dbg_flags(dbg_flags), .dbg_stage(dbg_stage),
    .dbg_p(dbg_p), .dbg_t(dbg_t), .dbg_i(dbg_i)
  );

  // Config read-back assumptions (see the header).
  always @(*) begin
    if (cyc >= 7'd2 && rst_n) assert (poly_rd == poly_c);
    if (cyc >= 7'd3 && rst_n) assert (cfg_rd[23:0] == cfg24);
    if (cyc >= 7'd4 && rst_n) assert (rxcfg_rd == RXCFG);
    if (cyc >= 7'd5 && rst_n) assert (cfg_rd[27:24] == {DIR, 1'b0, 1'b0, 1'b1});
  end

  // The window and the initial value, from the configuration (lcu.md 5).
  wire [5:0] w = {1'b0, wm1_c} + 6'd1;
  wire [31:0] mask_w = (32'd1 << w) - 32'd1;                    // reflected window, bits w-1:0
  wire [31:0] mask_n = ~((32'd1 << (32 - w)) - 32'd1);           // normal window, bits 31:32-w
  wire [31:0] mask = refl_c ? mask_w : mask_n;
  wire [31:0] init_w = init_c ? mask : 32'd0;

  // The ghost register and its one-bit update.
  reg [31:0] g = 32'd0;
  wire clr_now = set_fire && set_imm[4];
`ifdef RX_MODE
  // A sample at cycle 3 mod 4 from cycle 7 on, when RX is enabled (cycle 5 on).
  wire ev = (cyc >= 7'd7) && (cyc[1:0] == 2'd3);
  wire bit_in = line_r;
`else
  wire ev = out_pins1 && cfg_rd[24];
  wire bit_in = data_in;
`endif
  wire fb_r = bit_in ^ g[0];
  wire fb_n = bit_in ^ g[31];
  wire [31:0] step_r = ((g >> 1) ^ (fb_r ? poly_c : 32'd0)) & mask;
  wire [31:0] step_n = ((g << 1) ^ (fb_n ? poly_c : 32'd0)) & mask;
  wire [31:0] step = refl_c ? step_r : step_n;

  always @(posedge clk) begin
    if (!rst_n || clr_now) g <= init_w;
    else if (ev && cyc >= 7'd5) g <= step;
  end

  // Claim: the CRC equals the ghost, with the bits outside the window zero, from cycle 5 on.
  always @(*) begin
    if (rst_n && cyc >= 7'd5) begin
      assert ((crc & mask) == g);
      assert ((crc & ~mask) == 32'd0);
    end
  end

`ifdef COVER
  always @(*) begin
    if (rst_n && cyc >= 7'd5) begin
      cover (ev && bit_in);
      cover (ev && !bit_in);
      cover (ev && crc != 32'd0);
    end
  end
`endif

endmodule
