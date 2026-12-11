// Formal harness for the block 5 LCU, property S3c: the catalogue check values (lcu.md 5).
//
// Each case feeds the 9 bytes "123456789" (72 bits) through the TX CRC as raw OUT PINS, 1
// (TXCODE_EN = 0, CRC_EN = 1, CRC_DIR = 0). Reflected: each byte LSB first. Normal: MSB first.
// After the 72 bits the final value is the register, with the final XOR (invert, the program's
// mov ~crc) applied where the catalogue has one. It must equal the check value.
// Concrete constants, one run per case (define CHK_CRC5, CHK_CRC16, CHK_CRC32, CHK_CRC15,
// CHK_CRC7). Setup as in lcu_crc_harness.v.
//
// Table (lcu.md 5): name, w, POLY (hardware form), reflect, init, final XOR, check.

module lcu_crc_check (input clk);

`ifdef CHK_CRC5
  localparam [31:0] POLY = 32'h14;
  localparam [4:0] WM1 = 5'd4;
  localparam REFL = 1'b1;
  localparam INIT = 1'b1;
  localparam INV = 1'b1;
  localparam [31:0] CHK = 32'h19;          // right-aligned, w bits
`elsif CHK_CRC16
  localparam [31:0] POLY = 32'hA001;
  localparam [4:0] WM1 = 5'd15;
  localparam REFL = 1'b1;
  localparam INIT = 1'b1;
  localparam INV = 1'b1;
  localparam [31:0] CHK = 32'hB4C8;
`elsif CHK_CRC32
  localparam [31:0] POLY = 32'hEDB88320;
  localparam [4:0] WM1 = 5'd31;
  localparam REFL = 1'b1;
  localparam INIT = 1'b1;
  localparam INV = 1'b1;
  localparam [31:0] CHK = 32'hCBF43926;
`elsif CHK_CRC15
  localparam [31:0] POLY = 32'h4599 << 17;
  localparam [4:0] WM1 = 5'd14;
  localparam REFL = 1'b0;
  localparam INIT = 1'b0;
  localparam INV = 1'b0;
  localparam [31:0] CHK = 32'h059E;        // left-aligned in the window, see below
`else
  localparam [31:0] POLY = 32'h09 << 25;
  localparam [4:0] WM1 = 5'd6;
  localparam REFL = 1'b0;
  localparam INIT = 1'b0;
  localparam INV = 1'b0;
  localparam [31:0] CHK = 32'h75;
`endif

  localparam [71:0] MSG = 72'h313233343536373839;   // "123456789", first byte at the top

  reg started = 1'b0;
  always @(posedge clk) started <= 1'b1;
  wire rst_n = started;

  reg [4:0] cyc = 5'd0;
  always @(posedge clk) if (cyc != 5'd31) cyc <= cyc + 5'd1;

  localparam [23:0] CFG = ({4'd0, INIT[0], REFL[0], WM1, 13'd0});
  wire wr = (cyc == 5'd1) || (cyc == 5'd2);
  wire [1:0] wr_reg = (cyc == 5'd1) ? 2'd1 : 2'd0;
  wire [31:0] wdata = (cyc == 5'd1) ? POLY : {8'd0, CFG};
  wire set_fire = (cyc == 5'd3);
  wire [4:0] set_imm = 5'b10001;

  reg [6:0] fed = 7'd0;
  always @(posedge clk) if (!rst_n) fed <= 7'd0; else if (out_pins1) fed <= fed + 7'd1;
  wire out_pins1 = (cyc >= 5'd4) && (fed < 7'd72);

  // Bit fed at index k: byte j = k / 8 (the first byte is the top byte of MSG), LSB first when
  // reflected, MSB first when normal.
  wire [2:0] kb = fed[2:0];
  wire [71:0] msg_shift = MSG >> (8 * (8 - fed[6:3]));
  wire [7:0] cur_byte = msg_shift[7:0];
  wire data_in = REFL ? cur_byte[kb] : cur_byte[~kb];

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

  // Window and expected value. Normal: the window is bits 31 to 32 - w, and the check value is
  // left-aligned (for CRC-15 and CRC-7 the catalogue value is written CHK << (32 - w) in lcu.md 5).
  localparam [5:0] W = {1'b0, WM1} + 6'd1;
  localparam [31:0] MASK = REFL ? ((32'd1 << W) - 32'd1) : ~((32'd1 << (32 - W)) - 32'd1);
  localparam [31:0] CHK_WIN = REFL ? CHK : (CHK << (32 - W));
  localparam [31:0] EXPECT = INV ? (~CHK_WIN & MASK) : (CHK_WIN & MASK);

  // After the 72 bits: the final value (window, with the final XOR) is the check value.
  always @(*) begin
    if (cyc >= 5'd4 && rst_n && fed == 7'd72) begin
      assert ((crc & MASK) == EXPECT);
    end
  end

`ifdef COVER
  // The cover (task cover, depth 120): the 72 bits are fed, so the check above is reached. The
  // bounded check (depth 80) reaches fed == 72 at cycle 76; this cover has 44 cycles of margin.
  always @(*) begin
    if (rst_n) cover (fed == 7'd72);
  end
`endif

endmodule
