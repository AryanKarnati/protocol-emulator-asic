// Formal harness for the block 5 LCU, property S3: the serial CRC equals a combinational CRC.
//
// Sources: DESIGN 10.2 and docs/lcu.md 4.4 (TX CRC takes raw OUT bits when CRC_EN = 1 and
// CRC_DIR = 0), 4.1 (set lcu, CLR gives the initial value), 5 (the window, the initial value,
// and the two forms). Ports only.
//
// Setup: cycle 1 writes LCU_POLY, cycle 2 writes LCU_CFG (width, reflect, init; CRC_DIR = 0),
// cycle 3 sets CRC_EN with CLR. From cycle 4 the harness issues raw OUT PINS, 1 (TXCODE_EN = 0)
// with free data, and never more than 32 of them (L <= 32). The configuration is anyconst, so
// POLY, the width (1 to 32), the reflection and the initial value are all free.
//
// Reference: the message as a polynomial, M(x) = m_0 x^(L-1) + ... + m_(L-1), with m_0 the first
// bit fed. For the normal form (CRC_REFLECT = 0), R = (I x^L + M x^w) mod G, where
// G = x^w + P, P the polynomial whose coefficient j is POLY bit (32 - w + j), and I the initial
// polynomial (all ones or zero). The register is R with coefficient j at bit (32 - w + j).
// For the reflected form (CRC_REFLECT = 1), the same computation on the reversed polynomial
// gives R' with P'_j = POLY bit (w - 1 - j), and the register is R' reversed within w bits
// (coefficient j at bit w - 1 - j). The reference is the polynomial remainder by long division
// of the whole dividend, not a copy of the serial step.
//
// Claim (BMC, depth 40, covers every L from 0 to 32): after each step, the window bits of crc
// equal R, and the bits outside the window are 0.

module lcu_crc_harness (input clk);

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  reg [4:0] cyc = 5'd0;
  always @(posedge clk) if (cyc != 5'd31) cyc <= cyc + 5'd1;

  (* anyconst *) reg [31:0] poly_c;
  (* anyconst *) reg [4:0] wm1_c;     // CRC_WIDTH - 1
  (* anyconst *) reg refl_c;          // CRC_REFLECT
  (* anyconst *) reg init_c;          // CRC_INIT_ONES

  // LCU_CFG (DESIGN 10.1): CRC_WIDTH-1 at [17:13], CRC_REFLECT [18], CRC_INIT_ONES [19].
  wire [23:0] cfg24 = {4'd0, init_c, refl_c, wm1_c, 13'd0};

  wire wr = (cyc == 5'd1) || (cyc == 5'd2);
  wire [1:0] wr_reg = (cyc == 5'd1) ? 2'd1 : 2'd0;
  wire [31:0] wdata = (cyc == 5'd1) ? poly_c : {8'd0, cfg24};
  wire set_fire = (cyc == 5'd3);
  wire [4:0] set_imm = 5'b10001;   // CLR and CRC_EN; TXCODE_EN = 0 (raw OUT), STUFF_EN = 0
  (* anyseq *) wire pin_free;
  (* anyseq *) wire data_in;
  reg [5:0] fed = 6'd0;
  reg [31:0] m_acc = 32'd0;
  wire out_pins1 = (cyc >= 5'd4) && pin_free && (fed < 6'd32);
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

  // The reference (see the header). w is the width, L = fed.
  wire [5:0] w = {1'b0, wm1_c} + 6'd1;
  wire [5:0] L = fed;
  reg [31:0] pn;        // P, in bits w-1:0 (coefficient j at bit j)
  reg [31:0] in_w;      // I, in bits w-1:0
  reg [31:0] mask_w;    // the low w bits
  reg [63:0] dividend;
  reg [63:0] gfull;
  reg [63:0] rem;
  reg [31:0] rnorm;     // R, in bits w-1:0 (coefficient j at bit j)
  reg [31:0] expect_win;
  reg [31:0] mask_win;
  integer j;
  integer i;
  always @(*) begin
    pn = 32'd0;
    for (j = 0; j < 32; j = j + 1) begin
      if (j < w) begin
        if (refl_c) pn[j] = poly_c[w - 1 - j];          // reversed polynomial, w bits
        else        pn[j] = poly_c[32 - w + j];         // left-aligned POLY
      end
    end
    mask_w = (32'd1 << w) - 32'd1;                       // w = 32 gives all ones
    in_w = init_c ? mask_w : 32'd0;
    dividend = ({32'd0, in_w} << L) ^ ({32'd0, m_acc} << w);
    gfull = {32'd0, pn} | (64'd1 << w);                  // x^w + P
    rem = dividend;
    for (i = 63; i >= 0; i = i - 1) begin
      if (i >= w && rem[i]) rem = rem ^ (gfull << (i - w));
    end
    rnorm = rem[31:0];
    if (refl_c) begin
      // The register is R reversed within w bits, right-aligned.
      expect_win = 32'd0;
      for (j = 0; j < 32; j = j + 1) begin
        if (j < w) expect_win[j] = rnorm[w - 1 - j];
      end
      mask_win = mask_w;
    end else begin
      // The register is R left-aligned in bits 31 to 32 - w.
      expect_win = rnorm << (32 - w);
      mask_win = ~((32'd1 << (32 - w)) - 32'd1);
    end
  end

  // Claim: the window of crc equals the reference, and nothing outside the window is set.
  // Checked from the first cycle after CLR (cycle 4 on).
  always @(*) begin
    if (cyc >= 5'd4 && rst_n) begin
      assert ((crc & mask_win) == expect_win);
      assert ((crc & ~mask_win) == 32'd0);
    end
  end

endmodule
