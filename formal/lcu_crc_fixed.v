// Formal harness for the block 5 LCU, property S3b: the hardware CRC equals the combinational
// reference, for each catalogue configuration, with the polynomial, width, reflection and initial
// value fixed (lcu.md 5 table), and the message free: any bits, any length L from 0 to 32.
//
// The reference is the one of lcu_crc_harness.v (long division by G = x^w + P, written as the
// table x^k mod G, combined with the initial value and the message). The check is in every cycle
// from the first after CLR; the message bits are free (out_data0), and out_pins1 is free while
// fewer than MAXL (32) bits are fed, so L is symbolic. Bounded: BMC at the depth given in lcu_crc_fixed.sby.
//
// Define one of CRC5, CRC16, CRC32, CRC15, CRC7 (the configuration).

module lcu_crc_fixed (input clk);

`ifdef CRC5
  localparam [31:0] POLY = 32'h14;
  localparam [4:0] WM1 = 5'd4;
  localparam REFL = 1'b1;
  localparam INIT = 1'b1;
`elsif CRC16
  localparam [31:0] POLY = 32'hA001;
  localparam [4:0] WM1 = 5'd15;
  localparam REFL = 1'b1;
  localparam INIT = 1'b1;
`elsif CRC32
  localparam [31:0] POLY = 32'hEDB88320;
  localparam [4:0] WM1 = 5'd31;
  localparam REFL = 1'b1;
  localparam INIT = 1'b1;
`elsif CRC15
  localparam [31:0] POLY = 32'h4599 << 17;
  localparam [4:0] WM1 = 5'd14;
  localparam REFL = 1'b0;
  localparam INIT = 1'b0;
`else
  localparam [31:0] POLY = 32'h09 << 25;
  localparam [4:0] WM1 = 5'd6;
  localparam REFL = 1'b0;
  localparam INIT = 1'b0;
`endif

  // The message cap: 32 by default; MAXL8 or MAXL16 bound the symbolic length to 8 or 16 bits
  // (the CRC-32 attempts in make crc32_slow).
`ifdef MAXL8
  localparam [5:0] MAXL = 6'd8;
`elsif MAXL16
  localparam [5:0] MAXL = 6'd16;
`else
  localparam [5:0] MAXL = 6'd32;
`endif

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  reg [4:0] cyc = 5'd0;
  always @(posedge clk) if (cyc != 5'd31) cyc <= cyc + 5'd1;

  localparam [23:0] CFG = ({23'd0, INIT} << 19) | ({23'd0, REFL} << 18) | ({19'd0, WM1} << 13);
  wire wr = (cyc == 5'd1) || (cyc == 5'd2);
  wire [1:0] wr_reg = (cyc == 5'd1) ? 2'd1 : 2'd0;
  wire [31:0] wdata = (cyc == 5'd1) ? POLY : {8'd0, CFG};
  wire set_fire = (cyc == 5'd3);
  wire [4:0] set_imm = 5'b10001;

  (* anyseq *) wire pin_free;
  (* anyseq *) wire data_in;
  reg [5:0] fed = 6'd0;
  reg [31:0] m_acc = 32'd0;
  wire out_pins1 = (cyc >= 5'd4) && pin_free && (fed < MAXL);
  always @(posedge clk) begin
    if (!rst_n) begin
      fed <= 6'd0;
      m_acc <= 32'd0;
    end else if (out_pins1) begin
      fed <= fed + 6'd1;
      m_acc <= {m_acc[30:0], data_in};
    end
  end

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
    .wr(wr), .wr_reg(wr_reg), .wdata(wdata), .pins(32'd0),
    .set_fire(set_fire), .set_imm(set_imm),
    .out_pins1(out_pins1), .out_proc(out_pins1), .out_base(5'd0), .out_data0(data_in),
    .in_fire(1'b0), .in_n(6'd1), .in_right(1'b0),
    .vpins(vpins), .stuff_out(stuff_out), .no_shift(no_shift), .coded(coded), .level(level),
    .dm(dm), .in_val(in_val), .in_short(in_short), .crc(crc), .cfg_rd(cfg_rd),
    .poly_rd(poly_rd), .rxcfg_rd(rxcfg_rd), .dbg_flags(dbg_flags), .dbg_stage(dbg_stage),
    .dbg_p(dbg_p), .dbg_t(dbg_t), .dbg_i(dbg_i)
  );

  // Reference (constant configuration).
  localparam [5:0] W = {1'b0, WM1} + 6'd1;
  wire [5:0] L = fed;
  reg [31:0] pn;
  reg [31:0] mask_w;
  reg [31:0] in_w;
  reg [31:0] pw [0:63];
  reg [31:0] rnorm;
  reg [31:0] expect_win;
  reg [31:0] mask_win;
  reg [63:0] g_full;
  reg [63:0] shifted;
  integer j;
  integer k;
  integer b;
  always @(*) begin
    pn = 32'd0;
    for (j = 0; j < 32; j = j + 1) begin
      if (j < W) begin
        if (REFL) pn[j] = POLY[W - 1 - j];
        else      pn[j] = POLY[32 - W + j];
      end
    end
    mask_w = (32'd1 << W) - 32'd1;
    in_w = INIT ? mask_w : 32'd0;
    g_full = {32'd0, pn} | (64'd1 << W);
    pw[0] = 32'd1 & mask_w;
    for (k = 0; k < 63; k = k + 1) begin
      shifted = {31'd0, pw[k], 1'b0};
      if (shifted[W]) shifted = shifted ^ g_full;
      pw[k + 1] = shifted[31:0] & mask_w;
    end
    rnorm = 32'd0;
    for (j = 0; j < 32; j = j + 1) begin
      if (j < W && in_w[j]) rnorm = rnorm ^ pw[j + L];
    end
    for (b = 0; b < 32; b = b + 1) begin
      if (m_acc[b]) rnorm = rnorm ^ pw[b + W];
    end
    if (REFL) begin
      expect_win = 32'd0;
      for (j = 0; j < 32; j = j + 1) begin
        if (j < W) expect_win[j] = rnorm[W - 1 - j];
      end
      mask_win = mask_w;
    end else begin
      expect_win = rnorm << (32 - W);
      mask_win = ~((32'd1 << (32 - W)) - 32'd1);
    end
  end

  always @(*) begin
    if (cyc >= 5'd4 && rst_n) begin
      assert ((crc & mask_win) == expect_win);
      assert ((crc & ~mask_win) == 32'd0);
    end
  end

endmodule
