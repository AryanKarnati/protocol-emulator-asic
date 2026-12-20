`default_nettype none
`timescale 1ns / 1ps

/* Testbench for the Tiny Tapeout top. cocotb (test.py) drives the pins through the
   regs below, so the SPI host is an ordinary cocotbext-spi master on three signals:

     spi_sck  = ui_in[5], spi_mosi = ui_in[6], spi_cs_n = ui_in[7], spi_miso = uo_out[7]
     ext_ui   = ui_in[4:0], the external levels of pins 16 to 20
     ext_uio  = the far end's drive on each uio pad: 1 = released (pulled up), 0 = pulled low

   Every uio pad is an open-drain wired AND: the pad level is the chip's driver
   (uio_oe ? uio_out : 1) AND the far end (ext_uio), with a pull-up to 1. A pad the
   chip drives push-pull with uio_oe = 1 and a 1 reads 1 only while ext_uio is 1, so
   a test that wants the chip's level alone keeps ext_uio at 0xFF. This is the pad rule
   of engine.md R1 at the chip level.

   The protocol tests (test_proto_*.py) also need the far-end and bus levels as single
   bits for the VCD that sigrok-cli decodes. The probe_* wires are those bits. The
   VCD is written only when the test is built with -DVCD_DUMP (make PROTO=1), and then
   it holds this module's own signals only.
*/
module tb ();

  // Dump the signals. FST by default (view with gtkwave or surfer). With -DVCD_DUMP the
  // dump is a VCD of this module's own signals, for sigrok-cli (test/sigrok_check.py).
  // At gate level (GATES=yes defines GL_TEST) only the testbench's own pins are dumped:
  // a full dump of every gate net over a whole run is too large.
  initial begin
`ifdef VCD_DUMP
    $dumpfile("tb.vcd");
    $dumpvars(1, tb);
`else
    $dumpfile("tb.fst");
`ifdef GL_TEST
    $dumpvars(1, tb);
`else
    $dumpvars(0, tb);
`endif
`endif
    #1;
  end

  reg clk;
  reg rst_n;
  reg ena;
  reg spi_sck;
  reg spi_mosi;
  reg spi_cs_n;
  reg [4:0] ext_ui;
  reg [7:0] ext_uio;

  // spi_target far end (protocols.md 3): when spit_en is 1, ui_in[2:0] (pins 16, 17, 18) come from
  // these 1-bit regs, so cocotbext-spi's SpiMaster can drive them as signal handles. Otherwise the
  // pins are ext_ui as before, so the other tests are unchanged.
  reg spit_en = 1'b0;
  reg spit_sck = 1'b0, spit_mosi = 1'b0, spit_cs_n = 1'b1;
  // spi controller far end (protocols.md 5, spi): when spic_en is 1, ui_in[0] (pin 16, the controller's
  // MISO) comes from spic_miso, driven by a cocotbext-spi SpiSlaveBase subclass. The program has no CS
  // pin, so spic_cs_n is a dummy reg the far end holds active (low) for the whole test.
  reg spic_en = 1'b0;
  reg spic_miso = 1'b0;
  // The frame select of the far end (active low). The test drives it after configuration and before
  // the SM is enabled, so the PAD_INV setup edge on SCK (before the frame) is outside any frame.
  reg spic_cs_n = 1'b1;
  wire probe_spic_cs = spic_cs_n;
  wire spic_bit0 = spic_en ? spic_miso : (spit_en ? spit_sck : ext_ui[0]);
  // CAN loopback (block 5, test_proto_lcu.py): with can_loop = 1, pin 20 is a wired AND of pin 11
  // (the chip's TX pad, uo_out[3]) and the far end's drive ext_ui[4], as on a CAN bus. Otherwise
  // pin 20 is ext_ui[4] as before.
  reg can_loop = 1'b0;
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;
  wire can_rx_pin = ext_ui[4] & (~can_loop | uo_out[3]);
  wire [4:0] ext_ui_drv = {can_rx_pin, ext_ui[3], spit_en ? spit_cs_n : ext_ui[2], spit_en ? spit_mosi : ext_ui[1], spic_bit0};
  wire [7:0] ui_in = {spi_cs_n, spi_mosi, spi_sck, ext_ui_drv};
  wire [7:0] uio_in = ((uio_oe & uio_out) | ~uio_oe) & ext_uio;  // bitwise: uio_oe ? uio_out : 1
  wire       spi_miso = uo_out[7];

  // One-bit probes for the protocol tests' VCD (pins as protocols.md section 3 numbers them).
  wire probe_uart_tx = uo_out[4];   // pin 12
  wire probe_ws2812  = uo_out[5];   // pin 13
  wire probe_spi_sck = uo_out[0];   // pin 8
  wire probe_spi_mosi = uo_out[1];  // pin 9
  wire probe_spi_miso = ui_in[0];   // pin 16 (SPI controller MISO)
  wire probe_i2c_sda = uio_in[0];   // pin 0 (the bus, after the wired AND)
  wire probe_i2c_scl = uio_in[1];   // pin 1
  wire probe_uart_rx = ui_in[3];    // pin 19 (uart_rx input, driven by the far end through ext_ui)
  // Block 5 (test_proto_lcu.py): the LCU lines. pin 11 is the CAN and Manchester TX pad (uo_out[3]);
  // probe_can_bus is that pin with the far end's drive on it (the CAN wired AND, ACK dominant);
  // probe_usb_dp and probe_usb_dm are D+ and D- (uio 4 and 5) after the pad model.
  wire probe_pin11 = uo_out[3];
  // Before the first TX drive (the first rise of pin 11) there is no transmitter, so the bus
  // reads recessive; otherwise the pad's reset level 0 would decode as SOFs before the frame.
  // can_tx_clr (set by proto_common.start before each test) clears the latch, so no test depends on
  // what an earlier test in the same simulation transmitted.
  reg can_tx_seen = 1'b0;
  reg can_tx_clr = 1'b0;
  always @(posedge uo_out[3] or posedge can_tx_clr)
    if (can_tx_clr) can_tx_seen <= 1'b0;
    else            can_tx_seen <= 1'b1;
  wire probe_can_bus = (uo_out[3] & ext_ui[4]) | ~can_tx_seen;
  wire probe_usb_dp = uio_in[4];
  wire probe_usb_dm = uio_in[5];
  // spi_target (protocols.md 3): SCK 16, MOSI 17, CS_N 18 (ui_in[2:0]), MISO 10 (uo_out[2])
  wire probe_spit_sck  = ui_in[0];  // pin 16
  wire probe_spit_mosi = ui_in[1];  // pin 17
  wire probe_spit_cs   = ui_in[2];  // pin 18
  wire probe_spit_miso = uo_out[2]; // pin 10
  // i2c_target (protocols.md 3): SDA 2 (uio[2]), SCL 3 (uio[3]); the bus after the wired AND
  wire probe_i2t_sda = uio_in[2];
  wire probe_i2t_scl = uio_in[3];
  wire probe_i2t_sda_drv = uio_oe[2] & ~uio_out[2];  // 1 while the chip pulls SDA low

  tt_um_aryankarnati_polyglot user_project (
      .ui_in  (ui_in),    // Dedicated inputs
      .uo_out (uo_out),   // Dedicated outputs
      .uio_in (uio_in),   // IOs: Input path
      .uio_out(uio_out),  // IOs: Output path
      .uio_oe (uio_oe),   // IOs: Enable path (active high: 0=input, 1=output)
      .ena    (ena),      // enable - goes high when design is selected
      .clk    (clk),      // clock
      .rst_n  (rst_n)     // not reset
  );

endmodule
