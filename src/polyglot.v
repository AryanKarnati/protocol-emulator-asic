module decode (
    side_en,
    sideset_count,
    instr,
    legal,
    is_jmp,
    is_wait,
    is_in,
    is_out,
    is_push,
    is_pull,
    is_mov,
    is_irq,
    is_set,
    uses_lcu,
    side_valid,
    side_value,
    delay,
    bit_count
);

    input side_en;
    input [2:0] sideset_count;
    input [15:0] instr;
    output legal;
    output is_jmp;
    output is_wait;
    output is_in;
    output is_out;
    output is_push;
    output is_pull;
    output is_mov;
    output is_irq;
    output is_set;
    output uses_lcu;
    output side_valid;
    output [4:0] side_value;
    output [4:0] delay;
    output [5:0] bit_count;

    wire [5:0] _69;
    wire [5:0] _68;
    wire [4:0] _65;
    wire _66;
    wire [5:0] _70;
    wire [5:0] _64;
    wire _63;
    wire [5:0] bit_count_0;
    wire _82;
    wire [3:0] _81;
    wire [4:0] _83;
    wire [1:0] _79;
    wire [2:0] _78;
    wire [4:0] _80;
    wire [2:0] _76;
    wire [1:0] _75;
    wire [4:0] _77;
    wire [3:0] _73;
    wire [4:0] _74;
    reg [4:0] delay_0;
    wire [3:0] _118;
    wire [4:0] _119;
    wire [2:0] _116;
    wire [4:0] _117;
    wire [1:0] _113;
    wire [4:0] _114;
    wire _110;
    wire [4:0] _111;
    reg [4:0] _120;
    wire [3:0] _104;
    wire gnd;
    wire [4:0] _105;
    wire [2:0] _102;
    wire [4:0] _103;
    wire [1:0] _99;
    wire [4:0] _100;
    wire _96;
    wire [4:0] _97;
    reg [4:0] _106;
    wire [4:0] _121;
    wire [4:0] side_value_0;
    wire [4:0] _72;
    wire _90;
    wire _5;
    wire _89;
    wire _91;
    wire [2:0] _7;
    wire _87;
    wire _88;
    wire side_valid_0;
    wire [2:0] _137;
    wire _138;
    wire [2:0] _135;
    wire _136;
    wire _139;
    wire [2:0] _131;
    wire [2:0] _130;
    wire _132;
    wire [2:0] _128;
    wire _129;
    wire _133;
    wire _126;
    wire [2:0] _123;
    wire _124;
    wire _127;
    wire _134;
    wire _140;
    wire uses_lcu_0;
    wire _143;
    wire is_set_0;
    wire [2:0] _145;
    wire _146;
    wire is_irq_0;
    wire _149;
    wire is_mov_0;
    wire _154;
    wire _152;
    wire _153;
    wire is_pull_0;
    wire _159;
    wire _160;
    wire _157;
    wire _158;
    wire is_push_0;
    wire _61;
    wire is_out_0;
    wire _58;
    wire is_in_0;
    wire [2:0] _162;
    wire _163;
    wire is_wait_0;
    wire _166;
    wire is_jmp_0;
    wire _55;
    wire _51;
    wire _52;
    wire _49;
    wire _50;
    wire _53;
    wire [1:0] _45;
    wire [1:0] _44;
    wire _46;
    wire _47;
    wire _42;
    wire _43;
    wire _48;
    wire [4:0] _38;
    wire _40;
    wire [2:0] _34;
    wire _36;
    wire _37;
    wire _30;
    wire [1:0] _28;
    wire _29;
    wire _31;
    wire _32;
    wire [1:0] _24;
    wire _26;
    wire _27;
    wire _33;
    wire vdd;
    wire [15:0] _20;
    wire [2:0] _22;
    reg legal_0;
    assign _69 = 6'b100000;
    assign _68 = { gnd,
                   _38 };
    assign _65 = 5'b00000;
    assign _66 = _38 == _65;
    assign _70 = _66 ? _69 : _68;
    assign _64 = 6'b000000;
    assign _63 = is_in_0 | is_out_0;
    assign bit_count_0 = _63 ? _70 : _64;
    assign _82 = _72[0:0];
    assign _81 = 4'b0000;
    assign _83 = { _81,
                   _82 };
    assign _79 = _72[1:0];
    assign _78 = 3'b000;
    assign _80 = { _78,
                   _79 };
    assign _76 = _72[2:0];
    assign _75 = 2'b00;
    assign _77 = { _75,
                   _76 };
    assign _73 = _72[3:0];
    assign _74 = { gnd,
                   _73 };
    always @* begin
        case (_7)
        0:
            delay_0 <= _72;
        1:
            delay_0 <= _74;
        2:
            delay_0 <= _77;
        3:
            delay_0 <= _80;
        4:
            delay_0 <= _83;
        default:
            delay_0 <= _65;
        endcase
    end
    assign _118 = _72[3:0];
    assign _119 = { gnd,
                    _118 };
    assign _116 = _72[3:1];
    assign _117 = { _75,
                    _116 };
    assign _113 = _72[3:2];
    assign _114 = { _78,
                    _113 };
    assign _110 = _72[3:3];
    assign _111 = { _81,
                    _110 };
    always @* begin
        case (_7)
        0:
            _120 <= _65;
        1:
            _120 <= _65;
        2:
            _120 <= _111;
        3:
            _120 <= _114;
        4:
            _120 <= _117;
        default:
            _120 <= _119;
        endcase
    end
    assign _104 = _72[4:1];
    assign gnd = 1'b0;
    assign _105 = { gnd,
                    _104 };
    assign _102 = _72[4:2];
    assign _103 = { _75,
                    _102 };
    assign _99 = _72[4:3];
    assign _100 = { _78,
                    _99 };
    assign _96 = _72[4:4];
    assign _97 = { _81,
                   _96 };
    always @* begin
        case (_7)
        0:
            _106 <= _65;
        1:
            _106 <= _97;
        2:
            _106 <= _100;
        3:
            _106 <= _103;
        4:
            _106 <= _105;
        default:
            _106 <= _72;
        endcase
    end
    assign _121 = _5 ? _120 : _106;
    assign side_value_0 = side_valid_0 ? _121 : _65;
    assign _72 = _20[12:8];
    assign _90 = _72[4:4];
    assign _5 = side_en;
    assign _89 = ~ _5;
    assign _91 = _89 | _90;
    assign _7 = sideset_count;
    assign _87 = _7 == _78;
    assign _88 = ~ _87;
    assign side_valid_0 = _88 & _91;
    assign _137 = 3'b011;
    assign _138 = _34 == _137;
    assign _135 = 3'b111;
    assign _136 = _22 == _135;
    assign _139 = _136 & _138;
    assign _131 = 3'b100;
    assign _130 = _20[2:0];
    assign _132 = _130 == _131;
    assign _128 = 3'b101;
    assign _129 = _22 == _128;
    assign _133 = _129 & _132;
    assign _126 = _34 == _131;
    assign _123 = 3'b010;
    assign _124 = _22 == _123;
    assign _127 = _124 & _126;
    assign _134 = _127 | _133;
    assign _140 = _134 | _139;
    assign uses_lcu_0 = legal_0 & _140;
    assign _143 = _22 == _135;
    assign is_set_0 = legal_0 & _143;
    assign _145 = 3'b110;
    assign _146 = _22 == _145;
    assign is_irq_0 = legal_0 & _146;
    assign _149 = _22 == _128;
    assign is_mov_0 = legal_0 & _149;
    assign _154 = _20[7:7];
    assign _152 = _22 == _131;
    assign _153 = legal_0 & _152;
    assign is_pull_0 = _153 & _154;
    assign _159 = _20[7:7];
    assign _160 = ~ _159;
    assign _157 = _22 == _131;
    assign _158 = legal_0 & _157;
    assign is_push_0 = _158 & _160;
    assign _61 = _22 == _137;
    assign is_out_0 = legal_0 & _61;
    assign _58 = _22 == _123;
    assign is_in_0 = legal_0 & _58;
    assign _162 = 3'b001;
    assign _163 = _22 == _162;
    assign is_wait_0 = legal_0 & _163;
    assign _166 = _22 == _78;
    assign is_jmp_0 = legal_0 & _166;
    assign _55 = _34 < _128;
    assign _51 = _20[3:3];
    assign _52 = ~ _51;
    assign _49 = _20[7:7];
    assign _50 = ~ _49;
    assign _53 = _50 & _52;
    assign _45 = 2'b11;
    assign _44 = _20[4:3];
    assign _46 = _44 == _45;
    assign _47 = ~ _46;
    assign _42 = _34 == _137;
    assign _43 = ~ _42;
    assign _48 = _43 & _47;
    assign _38 = _20[4:0];
    assign _40 = _38 == _65;
    assign _34 = _20[7:5];
    assign _36 = _34 == _128;
    assign _37 = ~ _36;
    assign _30 = _20[3:3];
    assign _28 = 2'b10;
    assign _29 = _24 == _28;
    assign _31 = _29 & _30;
    assign _32 = ~ _31;
    assign _24 = _20[6:5];
    assign _26 = _24 == _45;
    assign _27 = ~ _26;
    assign _33 = _27 & _32;
    assign vdd = 1'b1;
    assign _20 = instr;
    assign _22 = _20[15:13];
    always @* begin
        case (_22)
        0:
            legal_0 <= vdd;
        1:
            legal_0 <= _33;
        2:
            legal_0 <= _37;
        3:
            legal_0 <= vdd;
        4:
            legal_0 <= _40;
        5:
            legal_0 <= _48;
        6:
            legal_0 <= _53;
        default:
            legal_0 <= _55;
        endcase
    end
    assign legal = legal_0;
    assign is_jmp = is_jmp_0;
    assign is_wait = is_wait_0;
    assign is_in = is_in_0;
    assign is_out = is_out_0;
    assign is_push = is_push_0;
    assign is_pull = is_pull_0;
    assign is_mov = is_mov_0;
    assign is_irq = is_irq_0;
    assign is_set = is_set_0;
    assign uses_lcu = uses_lcu_0;
    assign side_valid = side_valid_0;
    assign side_value = side_value_0;
    assign delay = delay_0;
    assign bit_count = bit_count_0;

endmodule
module clkdiv_dbg (
    rst_n,
    clk,
    frac,
    int_,
    restart,
    tick,
    phase
);

    input rst_n;
    input clk;
    input [7:0] frac;
    input [15:0] int_;
    input restart;
    output tick;
    output [24:0] phase;

    wire [24:0] _14;
    wire vdd;
    wire [24:0] _30;
    wire _3;
    wire _5;
    wire [24:0] _21;
    wire [7:0] _7;
    wire [23:0] _19;
    wire gnd;
    wire [24:0] _20;
    wire [15:0] _16;
    wire [15:0] _9;
    wire int_is_zero;
    wire [24:0] divisor;
    wire [24:0] _25;
    wire [24:0] _26;
    wire _11;
    wire [24:0] _28;
    reg [24:0] phase_q;
    wire [24:0] _12;
    wire [24:0] phase_sum;
    wire _23;
    wire tick_now;
    assign _14 = 25'b0000000000000000100000000;
    assign vdd = 1'b1;
    assign _30 = 25'b0000000000000000000000000;
    assign _3 = rst_n;
    assign _5 = clk;
    assign _21 = 25'b1000000000000000000000000;
    assign _7 = frac;
    assign _19 = { _9,
                   _7 };
    assign gnd = 1'b0;
    assign _20 = { gnd,
                   _19 };
    assign _16 = 16'b0000000000000000;
    assign _9 = int_;
    assign int_is_zero = _9 == _16;
    assign divisor = int_is_zero ? _21 : _20;
    assign _25 = phase_sum - divisor;
    assign _26 = tick_now ? _25 : phase_sum;
    assign _11 = restart;
    assign _28 = _11 ? _30 : _26;
    always @(posedge _5 or negedge _3) begin
        if (_3 == 0)
            phase_q <= _30;
        else
            phase_q <= _28;
    end
    assign _12 = phase_q;
    assign phase_sum = _12 + _14;
    assign _23 = phase_sum < divisor;
    assign tick_now = ~ _23;
    assign tick = tick_now;
    assign phase = phase_q;

endmodule
module sm (
    page,
    imem_abandon,
    irq_q,
    sm_num,
    instr_data,
    tx_head,
    rx_full,
    rx_level,
    tx_level,
    execctrl,
    in_sel,
    pinctrl,
    step,
    clkdiv_restart,
    clkdiv_frac,
    clkdiv_int,
    rst_n,
    clk,
    halt,
    enable,
    tx_empty,
    shiftctrl,
    imem_word,
    restart,
    instr_write,
    lcu_reg,
    lcu_wdata,
    lcu_wr,
    pc,
    lvl_mask,
    lvl_val,
    dir_mask,
    dir_val,
    irq_set,
    irq_clr,
    tx_pop,
    rx_push,
    rx_push_data,
    txstall,
    rxstall,
    illegal,
    x,
    y,
    isr,
    osr,
    dbg_cnt,
    exec_stalled,
    phase,
    lcu_cfg_rd,
    lcu_poly_rd,
    lcu_rxcfg_rd,
    lcu_crc_rd,
    lcu_flags,
    lcu_stage,
    lcu_p,
    lcu_t,
    lcu_i
);

    input page;
    input imem_abandon;
    input [7:0] irq_q;
    input [1:0] sm_num;
    input [15:0] instr_data;
    input [31:0] tx_head;
    input rx_full;
    input [3:0] rx_level;
    input [3:0] tx_level;
    input [31:0] execctrl;
    input [31:0] in_sel;
    input [31:0] pinctrl;
    input step;
    input clkdiv_restart;
    input [7:0] clkdiv_frac;
    input [15:0] clkdiv_int;
    input rst_n;
    input clk;
    input halt;
    input enable;
    input tx_empty;
    input [31:0] shiftctrl;
    input [15:0] imem_word;
    input restart;
    input instr_write;
    input [1:0] lcu_reg;
    input [31:0] lcu_wdata;
    input lcu_wr;
    output [4:0] pc;
    output [31:0] lvl_mask;
    output [31:0] lvl_val;
    output [31:0] dir_mask;
    output [31:0] dir_val;
    output [7:0] irq_set;
    output [7:0] irq_clr;
    output tx_pop;
    output rx_push;
    output [31:0] rx_push_data;
    output txstall;
    output rxstall;
    output illegal;
    output [31:0] x;
    output [31:0] y;
    output [31:0] isr;
    output [31:0] osr;
    output [31:0] dbg_cnt;
    output exec_stalled;
    output [24:0] phase;
    output [31:0] lcu_cfg_rd;
    output [31:0] lcu_poly_rd;
    output [31:0] lcu_rxcfg_rd;
    output [31:0] lcu_crc_rd;
    output [31:0] lcu_flags;
    output [31:0] lcu_stage;
    output [20:0] lcu_p;
    output [16:0] lcu_t;
    output [4:0] lcu_i;

    wire [4:0] _111;
    wire [16:0] _112;
    wire [20:0] _113;
    wire [31:0] _114;
    wire [24:0] _121;
    wire _370;
    wire _11;
    wire _367;
    wire _368;
    wire exec_stalled_next;
    reg exec_stalled_q;
    wire [1:0] _491;
    wire [2:0] _489;
    wire [3:0] _467;
    wire [3:0] imem_stall_base;
    wire [3:0] _463;
    wire [3:0] imem_stall_next;
    reg [3:0] imem_stall_q;
    wire [3:0] _13;
    wire [3:0] _460;
    wire [3:0] _458;
    wire [3:0] _456;
    wire [3:0] _454;
    wire [3:0] _451;
    wire [3:0] _449;
    wire [3:0] _448;
    reg [3:0] _452;
    wire [3:0] _446;
    wire [3:0] _447;
    wire [3:0] _453;
    wire [3:0] _455;
    wire [3:0] _457;
    wire _444;
    wire [3:0] _459;
    wire [3:0] stall_code;
    wire [3:0] stall_reason_now;
    wire [3:0] _478;
    wire [3:0] latch_stall_next;
    reg [3:0] latch_stall_q;
    wire [3:0] _14;
    wire _486;
    wire _487;
    wire [3:0] stall_reason;
    wire [31:0] dbg_cnt_0;
    wire _940;
    wire illegal_0;
    wire _942;
    wire rxstall_0;
    wire out_empty_stall;
    wire txstall_0;
    wire [31:0] rx_push_data_0;
    wire rx_push_0;
    wire _948;
    wire _949;
    wire tx_pop_0;
    wire _980;
    wire _981;
    wire [2:0] _976;
    wire _977;
    wire _978;
    wire [2:0] _973;
    wire _974;
    wire _975;
    wire [2:0] _970;
    wire _971;
    wire _972;
    wire [2:0] _967;
    wire _968;
    wire _969;
    wire [2:0] _964;
    wire _965;
    wire _966;
    wire [2:0] _961;
    wire _962;
    wire _963;
    wire [2:0] _958;
    wire _959;
    wire [1:0] _953;
    wire _954;
    wire wait_done;
    wire _955;
    wire wait_irq_clr;
    wire irq_clr_now;
    wire _957;
    wire _960;
    wire [7:0] irq_clr_out;
    wire _1007;
    wire _1008;
    wire _1004;
    wire _1005;
    wire _1001;
    wire _1002;
    wire _998;
    wire _999;
    wire _995;
    wire _996;
    wire _992;
    wire _993;
    wire _989;
    wire _990;
    wire _986;
    wire _983;
    wire irq_set_now;
    wire _987;
    wire [7:0] irq_set_out;
    wire [31:0] _1321;
    wire _1176;
    wire [1:0] _1177;
    wire [3:0] _1178;
    wire [7:0] _1179;
    wire [15:0] _1180;
    wire [31:0] _1181;
    wire [31:0] _1182;
    wire [31:0] dir_eff_val;
    wire [31:0] _1322;
    wire [31:0] ss_dir_val;
    wire [31:0] dir_val_out;
    wire _1324;
    wire [1:0] _1325;
    wire [3:0] _1326;
    wire [7:0] _1327;
    wire [15:0] _1328;
    wire [31:0] _1329;
    wire [31:0] _1330;
    wire [31:0] dir_eff_mask;
    wire [31:0] ss_dir_mask;
    wire [31:0] dir_mask_out;
    wire [31:0] _1373;
    wire [1:0] _1183;
    wire [3:0] _1184;
    wire [7:0] _1185;
    wire [15:0] _1186;
    wire [31:0] _1187;
    wire [31:0] dir_new_val;
    wire _1346;
    wire [1:0] _1347;
    wire [3:0] _1348;
    wire [7:0] _1349;
    wire [15:0] _1350;
    wire [31:0] _1351;
    wire [31:0] _1352;
    wire [31:0] _1344;
    wire [15:0] _1219;
    wire [15:0] _1218;
    wire [31:0] _1220;
    wire [7:0] _1215;
    wire [23:0] _1214;
    wire [31:0] _1216;
    wire [3:0] _1211;
    wire [27:0] _1210;
    wire [31:0] _1212;
    wire [1:0] _1207;
    wire [29:0] _1206;
    wire [31:0] _1208;
    wire _1203;
    wire [30:0] _1202;
    wire [31:0] _1204;
    wire _30;
    wire [30:0] _1199;
    wire [31:0] _1200;
    wire [31:0] _1197;
    wire [31:0] _1198;
    wire _31;
    wire [31:0] pin_data;
    wire _1196;
    wire [31:0] _1205;
    wire _1195;
    wire [31:0] _1209;
    wire _1194;
    wire [31:0] _1213;
    wire _1193;
    wire [31:0] _1217;
    wire _1192;
    wire [31:0] _1221;
    wire [31:0] pin_val;
    wire [31:0] _1345;
    wire [31:0] _1353;
    wire [1:0] _1339;
    wire [3:0] _1340;
    wire [7:0] _1341;
    wire [15:0] _1342;
    wire [31:0] _1343;
    wire [31:0] lvl_new_val;
    wire [31:0] _1355;
    wire [31:0] _1356;
    wire [31:0] _1357;
    reg [31:0] sticky_val_q;
    wire [31:0] _32;
    wire _1362;
    wire _1363;
    wire [1:0] _1364;
    wire [3:0] _1365;
    wire [7:0] _1366;
    wire [15:0] _1367;
    wire [31:0] _1368;
    wire [31:0] _1369;
    wire [31:0] lvl_eff_val;
    wire [31:0] _1374;
    wire [31:0] _1360;
    wire [15:0] _1036;
    wire [15:0] _1035;
    wire [31:0] _1037;
    wire [7:0] _1032;
    wire [23:0] _1031;
    wire [31:0] _1033;
    wire [3:0] _1028;
    wire [27:0] _1027;
    wire [31:0] _1029;
    wire [1:0] _1024;
    wire [29:0] _1023;
    wire [31:0] _1025;
    wire _1020;
    wire [30:0] _1019;
    wire [31:0] _1021;
    wire [4:0] _1017;
    wire [26:0] _1016;
    wire [31:0] _1018;
    wire _1015;
    wire [31:0] _1022;
    wire _1014;
    wire [31:0] _1026;
    wire _1013;
    wire [31:0] _1030;
    wire _1012;
    wire [31:0] _1034;
    wire _1011;
    wire [31:0] _1038;
    wire [31:0] ss_val;
    wire [31:0] ss_lvl_val;
    wire [31:0] lvl_val_out;
    wire [1:0] _1331;
    wire [3:0] _1332;
    wire [7:0] _1333;
    wire [15:0] _1334;
    wire [31:0] _1335;
    wire [31:0] dir_new_mask;
    wire [31:0] _34;
    wire [15:0] _1314;
    wire [15:0] _1313;
    wire [31:0] _1315;
    wire [7:0] _1310;
    wire [23:0] _1309;
    wire [31:0] _1311;
    wire [3:0] _1306;
    wire [27:0] _1305;
    wire [31:0] _1307;
    wire [1:0] _1302;
    wire [29:0] _1301;
    wire [31:0] _1303;
    wire _1298;
    wire [30:0] _1297;
    wire [31:0] _1299;
    wire [5:0] _1294;
    wire _1295;
    wire [5:0] _1292;
    wire _1293;
    wire [5:0] _1290;
    wire _1291;
    wire [5:0] _1288;
    wire _1289;
    wire [5:0] _1286;
    wire _1287;
    wire [5:0] _1284;
    wire _1285;
    wire [5:0] _1282;
    wire _1283;
    wire [5:0] _1280;
    wire _1281;
    wire [5:0] _1278;
    wire _1279;
    wire [5:0] _1276;
    wire _1277;
    wire [5:0] _1274;
    wire _1275;
    wire [5:0] _1272;
    wire _1273;
    wire [5:0] _1270;
    wire _1271;
    wire [5:0] _1268;
    wire _1269;
    wire [5:0] _1266;
    wire _1267;
    wire [5:0] _1264;
    wire _1265;
    wire [5:0] _1262;
    wire _1263;
    wire [5:0] _1260;
    wire _1261;
    wire [5:0] _1258;
    wire _1259;
    wire [5:0] _1256;
    wire _1257;
    wire [5:0] _1254;
    wire _1255;
    wire [5:0] _1252;
    wire _1253;
    wire [5:0] _1250;
    wire _1251;
    wire [5:0] _1248;
    wire _1249;
    wire [5:0] _1246;
    wire _1247;
    wire [5:0] _1244;
    wire _1245;
    wire [5:0] _1242;
    wire _1243;
    wire [5:0] _1240;
    wire _1241;
    wire [5:0] _1238;
    wire _1239;
    wire [5:0] _1236;
    wire _1237;
    wire [5:0] _1234;
    wire _1235;
    wire [2:0] _1230;
    wire [5:0] _1231;
    wire [5:0] _1228;
    wire [5:0] _1232;
    wire [5:0] _1227;
    wire _1233;
    wire [31:0] _1296;
    wire _1226;
    wire [31:0] _1300;
    wire _1225;
    wire [31:0] _1304;
    wire _1224;
    wire [31:0] _1308;
    wire _1223;
    wire [31:0] _1312;
    wire [4:0] _1190;
    wire [4:0] _1189;
    wire set_write;
    wire [4:0] _1191;
    wire _1222;
    wire [31:0] pin_mask;
    wire [31:0] _1382;
    wire [1:0] _1377;
    wire [3:0] _1378;
    wire [7:0] _1379;
    wire [15:0] _1380;
    wire [31:0] _1381;
    wire [31:0] lvl_new_mask;
    wire [31:0] _1384;
    wire [31:0] _1385;
    wire [31:0] _1386;
    reg [31:0] sticky_mask_q;
    wire [31:0] _35;
    wire _1389;
    wire _1390;
    reg sticky_isdir_q;
    wire _36;
    wire _1401;
    wire _1174;
    wire _1175;
    wire _1402;
    wire [1:0] _1403;
    wire [3:0] _1404;
    wire [7:0] _1405;
    wire [15:0] _1406;
    wire [31:0] _1407;
    wire [31:0] _1408;
    wire _1170;
    wire set_dirs;
    wire _1167;
    wire out_dirs;
    wire dir_write_now;
    wire _1163;
    wire set_pins;
    wire _1159;
    wire mov_pins;
    wire _1156;
    wire out_pins;
    wire _1161;
    wire lvl_write_now;
    wire write_any;
    wire [31:0] lvl_eff_mask;
    wire _1148;
    wire [1:0] _1149;
    wire [3:0] _1150;
    wire [7:0] _1151;
    wire [15:0] _1152;
    wire [31:0] _1153;
    wire [31:0] _1371;
    wire _1139;
    wire _1393;
    wire latch_ss_next;
    reg latch_ss_q;
    wire _37;
    wire _1134;
    wire _1397;
    wire imem_ss_next;
    reg imem_ss_q;
    wire _38;
    wire imem_ss_base;
    wire ss_flag;
    wire _1137;
    wire _1138;
    wire ss_apply;
    wire [1:0] _1141;
    wire [3:0] _1142;
    wire [7:0] _1143;
    wire [15:0] _1144;
    wire [31:0] _1145;
    wire [15:0] _1131;
    wire [15:0] _1130;
    wire [31:0] _1132;
    wire [7:0] _1127;
    wire [23:0] _1126;
    wire [31:0] _1128;
    wire [3:0] _1123;
    wire [27:0] _1122;
    wire [31:0] _1124;
    wire [1:0] _1119;
    wire [29:0] _1118;
    wire [31:0] _1120;
    wire _1115;
    wire [30:0] _1114;
    wire [31:0] _1116;
    wire _1112;
    wire _1110;
    wire _1108;
    wire _1106;
    wire _1104;
    wire _1102;
    wire _1100;
    wire _1098;
    wire _1096;
    wire _1094;
    wire _1092;
    wire _1090;
    wire _1088;
    wire _1086;
    wire _1084;
    wire _1082;
    wire _1080;
    wire _1078;
    wire _1076;
    wire _1074;
    wire _1072;
    wire _1070;
    wire _1068;
    wire _1066;
    wire _1064;
    wire _1062;
    wire _1060;
    wire _1058;
    wire _1056;
    wire _1054;
    wire _1052;
    wire [5:0] _1048;
    wire [5:0] _1046;
    wire [5:0] ss_nbits;
    wire _1050;
    wire [31:0] _1113;
    wire _1043;
    wire [31:0] _1117;
    wire _1042;
    wire [31:0] _1121;
    wire _1041;
    wire [31:0] _1125;
    wire _1040;
    wire [31:0] _1129;
    wire [4:0] _1010;
    wire _1039;
    wire [31:0] _1133;
    wire [31:0] ss_mask;
    wire [31:0] ss_lvl_mask;
    wire [31:0] lvl_mask_out;
    wire [4:0] _1423;
    wire [4:0] _1421;
    wire [4:0] _1420;
    wire [4:0] _1422;
    wire [4:0] pc_target;
    wire [4:0] _1417;
    wire [4:0] _1415;
    wire [4:0] _1416;
    wire [4:0] _1413;
    wire _1414;
    wire [4:0] pc_adv;
    wire [4:0] _40;
    wire _1411;
    wire imem_done;
    wire [4:0] _1419;
    wire _435;
    wire mov_pc;
    wire _427;
    wire out_pc;
    wire _420;
    wire _418;
    wire _417;
    wire _416;
    wire _415;
    wire _414;
    wire _413;
    wire _412;
    wire _411;
    wire _410;
    wire _409;
    wire _408;
    wire _407;
    wire _406;
    wire _405;
    wire _404;
    wire _403;
    wire _402;
    wire _401;
    wire _400;
    wire _399;
    wire _398;
    wire _397;
    wire _396;
    wire _395;
    wire _394;
    wire _393;
    wire _392;
    wire _391;
    wire _390;
    wire _389;
    wire _388;
    wire _387;
    wire [4:0] _386;
    reg _419;
    wire _384;
    wire _385;
    wire _383;
    wire _382;
    wire _380;
    wire _379;
    reg jmp_cond_val;
    wire _375;
    wire _123;
    wire _124;
    wire _132;
    wire _135;
    wire _1429;
    wire latch_forced_next;
    reg latch_forced_q;
    wire _41;
    wire _1433;
    wire _469;
    wire clr_latch_scope;
    wire latch_irqw_next;
    reg latch_irqw_q;
    wire _42;
    reg page_prev_q;
    wire _43;
    wire _45;
    wire page_chg;
    wire _360;
    wire [4:0] _1453;
    wire [4:0] _1448;
    wire exec_form;
    wire [4:0] _1450;
    wire _1445;
    wire _1443;
    wire complete;
    wire _1446;
    wire [4:0] _1451;
    wire _1441;
    wire _1439;
    wire _1440;
    wire dec_now;
    wire [4:0] delay_next;
    wire [4:0] _1456;
    reg [4:0] delay_q;
    wire [4:0] _46;
    wire delay_zero;
    wire _137;
    wire _138;
    wire attempt_imem;
    wire _1460;
    wire _48;
    wire pc_write_latch;
    wire _439;
    wire imem_clr;
    wire imem_irqw_next;
    reg imem_irqw_q;
    wire _49;
    wire imem_irqw_base;
    wire irq_state;
    wire _363;
    wire _364;
    wire _357;
    wire _354;
    wire _355;
    wire _352;
    wire _351;
    wire _353;
    wire irq_set_form;
    wire irqw_form;
    wire irq_stall;
    wire _346;
    wire _343;
    wire _342;
    wire _341;
    wire _340;
    wire _339;
    wire _338;
    wire _337;
    wire [7:0] _51;
    wire _336;
    wire [1:0] _53;
    wire [1:0] _332;
    wire [1:0] _333;
    wire _331;
    wire [2:0] _334;
    wire [2:0] _330;
    wire _329;
    wire [2:0] flag_idx;
    reg flag_val;
    wire _327;
    wire _326;
    wire _325;
    wire _324;
    wire _323;
    wire _322;
    wire _321;
    wire _320;
    wire _319;
    wire _318;
    wire _317;
    wire _316;
    wire _315;
    wire _314;
    wire _313;
    wire _312;
    wire _311;
    wire _310;
    wire _309;
    wire _308;
    wire _307;
    wire _306;
    wire _305;
    wire _304;
    wire _303;
    wire _302;
    wire _301;
    wire _300;
    wire _299;
    wire _298;
    wire _297;
    wire _296;
    reg _328;
    wire _268;
    wire _267;
    wire _266;
    wire _265;
    wire _264;
    wire _263;
    wire _262;
    wire _261;
    wire _260;
    wire _259;
    wire _258;
    wire _257;
    wire _256;
    wire _255;
    wire _254;
    wire _253;
    wire _252;
    wire _251;
    wire _250;
    wire _249;
    wire _248;
    wire _247;
    wire _246;
    wire _245;
    wire _244;
    wire _243;
    wire _242;
    wire _241;
    wire _240;
    wire _239;
    wire _238;
    wire _237;
    wire [4:0] _234;
    reg _269;
    wire [1:0] _233;
    reg wait_bit;
    wire wait_cond;
    wire _348;
    wire _231;
    wire _230;
    wire _232;
    wire wait_stall;
    wire _216;
    wire in_stall;
    wire _188;
    wire pull_stall;
    wire _166;
    wire push_stall;
    wire _191;
    wire _218;
    wire _219;
    wire _229;
    wire _350;
    wire stall;
    wire _372;
    wire latch_done;
    wire _1500;
    wire _471;
    wire _423;
    wire _221;
    wire _147;
    wire _148;
    wire _143;
    wire [2:0] _142;
    wire [15:0] _1498;
    wire [15:0] _55;
    wire [15:0] _1493;
    wire [31:0] _885;
    wire _878;
    wire _877;
    wire _876;
    wire _875;
    wire _874;
    wire _873;
    wire _872;
    wire _871;
    wire _870;
    wire _869;
    wire _868;
    wire _867;
    wire _866;
    wire _865;
    wire _864;
    wire _863;
    wire _862;
    wire _861;
    wire _860;
    wire _859;
    wire _858;
    wire _857;
    wire _856;
    wire _855;
    wire _854;
    wire _853;
    wire _852;
    wire _851;
    wire _850;
    wire _849;
    wire _848;
    wire _847;
    wire [31:0] _879;
    wire [15:0] _843;
    wire [31:0] _844;
    wire [23:0] _839;
    wire [7:0] _838;
    wire [31:0] _840;
    wire [27:0] _835;
    wire [31:0] _836;
    wire [29:0] _831;
    wire [31:0] _832;
    wire [30:0] _827;
    wire [31:0] _828;
    wire _823;
    wire _822;
    wire _821;
    wire _820;
    wire _819;
    wire _818;
    wire _817;
    wire _816;
    wire _815;
    wire _814;
    wire _813;
    wire _812;
    wire _811;
    wire _810;
    wire _809;
    wire _808;
    wire _807;
    wire _806;
    wire _805;
    wire _804;
    wire _803;
    wire _802;
    wire _801;
    wire _800;
    wire _799;
    wire _798;
    wire _797;
    wire _796;
    wire _795;
    wire _794;
    wire _793;
    wire _792;
    wire [31:0] _824;
    wire [31:0] _57;
    wire _585;
    wire _584;
    wire _583;
    wire _582;
    wire _581;
    wire _580;
    wire _579;
    wire _578;
    wire _577;
    wire _576;
    wire _575;
    wire _574;
    wire _573;
    wire _572;
    wire _571;
    wire _570;
    wire _569;
    wire _568;
    wire _567;
    wire _566;
    wire _565;
    wire _564;
    wire _563;
    wire _562;
    wire _561;
    wire _560;
    wire _559;
    wire _558;
    wire _557;
    wire _556;
    wire _555;
    wire _554;
    wire [31:0] _586;
    wire [31:0] _553;
    wire _779;
    wire _777;
    wire _775;
    wire _773;
    wire _771;
    wire _769;
    wire _767;
    wire _765;
    wire _763;
    wire _761;
    wire _759;
    wire _757;
    wire _755;
    wire _753;
    wire _751;
    wire _749;
    wire _747;
    wire _745;
    wire _743;
    wire _741;
    wire _739;
    wire _737;
    wire _735;
    wire _733;
    wire _731;
    wire _729;
    wire _727;
    wire _725;
    wire _723;
    wire _721;
    wire _719;
    wire _717;
    wire [31:0] _780;
    wire [31:0] _58;
    reg [31:0] _715;
    wire [31:0] in_data;
    wire [31:0] _881;
    wire _690;
    wire _689;
    wire _688;
    wire _687;
    wire _686;
    wire _685;
    wire _684;
    wire _683;
    wire _682;
    wire _681;
    wire _680;
    wire _679;
    wire _678;
    wire _677;
    wire _676;
    wire _675;
    wire _674;
    wire _673;
    wire _672;
    wire _671;
    wire _670;
    wire _669;
    wire _668;
    wire _667;
    wire _666;
    wire _665;
    wire _664;
    wire _663;
    wire _662;
    wire _661;
    wire _660;
    wire _659;
    wire [31:0] _691;
    wire [15:0] _655;
    wire [31:0] _656;
    wire [23:0] _651;
    wire [31:0] _652;
    wire [27:0] _647;
    wire [31:0] _648;
    wire [29:0] _643;
    wire [31:0] _644;
    wire [30:0] _639;
    wire [31:0] _640;
    wire _635;
    wire _634;
    wire _633;
    wire _632;
    wire _631;
    wire _630;
    wire _629;
    wire _628;
    wire _627;
    wire _626;
    wire _625;
    wire _624;
    wire _623;
    wire _622;
    wire _621;
    wire _620;
    wire _619;
    wire _618;
    wire _617;
    wire _616;
    wire _615;
    wire _614;
    wire _613;
    wire _612;
    wire _611;
    wire _610;
    wire _609;
    wire _608;
    wire _607;
    wire _606;
    wire _605;
    wire _604;
    wire [31:0] _636;
    wire [31:0] _603;
    wire [31:0] _637;
    wire _602;
    wire [31:0] _641;
    wire _601;
    wire [31:0] _645;
    wire _600;
    wire [31:0] _649;
    wire _599;
    wire [31:0] _653;
    wire [4:0] _597;
    wire _598;
    wire [31:0] _657;
    wire [5:0] _595;
    wire _596;
    wire [31:0] _658;
    wire _592;
    wire _593;
    wire _591;
    wire shift_a_left;
    wire [31:0] osr_shifted;
    wire [31:0] shift_a_out;
    wire [31:0] isr_new_in;
    wire [31:0] _883;
    wire _704;
    wire [5:0] _210;
    wire [6:0] _207;
    wire [6:0] _205;
    wire _713;
    wire in_shift;
    wire [5:0] _1466;
    wire _709;
    wire push_fire;
    wire _60;
    wire _165;
    wire _706;
    wire [5:0] _158;
    wire [4:0] _155;
    wire _157;
    wire [5:0] _160;
    wire _161;
    wire _153;
    wire _154;
    wire push_noop;
    wire _163;
    wire _151;
    wire _150;
    wire _152;
    wire push_try;
    wire _707;
    wire push_drop;
    wire push_clr;
    wire _1465;
    wire [5:0] _1468;
    wire [5:0] _1469;
    wire [5:0] isr_cnt_next;
    wire [5:0] _1473;
    reg [5:0] isr_cnt_q;
    wire [5:0] _61;
    wire [6:0] _203;
    wire [6:0] _206;
    wire _208;
    wire _209;
    wire [5:0] isr_cnt_new;
    wire _213;
    wire _214;
    wire _202;
    wire in_thr_hit;
    wire _62;
    wire [2:0] _195;
    wire _197;
    wire in_lcu;
    wire lcu_short;
    wire _200;
    wire _192;
    wire _194;
    wire in_now;
    wire _703;
    wire in_push;
    wire _712;
    wire [31:0] _884;
    wire _701;
    wire out_isr;
    wire [31:0] _887;
    wire _698;
    wire mov_isr;
    wire [31:0] isr_next;
    wire [31:0] _890;
    reg [31:0] isr_q;
    wire [31:0] _63;
    wire [3:0] _65;
    wire _545;
    wire [3:0] _543;
    wire [3:0] _67;
    wire _544;
    wire [31:0] _69;
    wire _542;
    wire status_bit;
    wire [1:0] _547;
    wire [3:0] _548;
    wire [7:0] _549;
    wire [15:0] _550;
    wire [31:0] _551;
    wire [31:0] _70;
    wire [31:0] _915;
    wire [31:0] _916;
    wire _907;
    wire set_y;
    wire [31:0] _912;
    wire _900;
    wire out_y;
    wire [31:0] _913;
    wire _897;
    wire mov_y;
    wire [31:0] _914;
    wire _894;
    wire y_dec;
    wire [31:0] y_next;
    reg [31:0] y_q;
    wire [31:0] _71;
    wire [31:0] _936;
    wire [4:0] _910;
    wire [31:0] _911;
    wire [2:0] _905;
    wire _930;
    wire _903;
    wire _902;
    wire _904;
    wire set_x;
    wire [31:0] _932;
    wire [2:0] _425;
    wire _927;
    wire out_x;
    wire [31:0] _933;
    wire _924;
    wire mov_x;
    wire [31:0] _934;
    wire [2:0] _377;
    wire _921;
    wire x_dec;
    wire [31:0] x_next;
    reg [31:0] x_q;
    wire [31:0] _72;
    wire [15:0] _293;
    wire [15:0] _292;
    wire [31:0] _294;
    wire [23:0] _289;
    wire [7:0] _288;
    wire [31:0] _290;
    wire [27:0] _285;
    wire [3:0] _284;
    wire [31:0] _286;
    wire [29:0] _281;
    wire [1:0] _280;
    wire [31:0] _282;
    wire [30:0] _277;
    wire _276;
    wire [31:0] _278;
    wire [31:0] _74;
    wire [23:0] _235;
    wire [7:0] _75;
    wire [31:0] in_sel_0;
    wire _275;
    wire [31:0] _279;
    wire _274;
    wire [31:0] _283;
    wire _273;
    wire [31:0] _287;
    wire _272;
    wire [31:0] _291;
    wire [31:0] _77;
    wire [4:0] _270;
    wire _271;
    wire [31:0] _295;
    wire [2:0] _540;
    reg [31:0] mov_src_val;
    wire [1:0] _539;
    reg [31:0] mov_data;
    wire [31:0] _588;
    wire [31:0] _589;
    wire [31:0] _693;
    wire _508;
    wire [5:0] _502;
    wire [6:0] _497;
    wire [5:0] _1485;
    wire _536;
    wire _531;
    wire _525;
    wire _522;
    wire _523;
    wire _519;
    wire _520;
    wire _517;
    wire vdd;
    wire _79;
    reg step_q;
    wire _81;
    wire [7:0] _83;
    wire [15:0] _85;
    wire _87;
    wire _89;
    wire [25:0] _120;
    wire _125;
    wire _91;
    wire tick;
    wire _93;
    wire tick_en;
    wire _516;
    wire _518;
    wire _521;
    wire _524;
    wire _526;
    wire _532;
    wire tx_pop_refill;
    wire _534;
    wire mov_osr;
    wire _189;
    wire _528;
    wire _527;
    wire pull_nb_empty;
    wire _513;
    wire _182;
    wire _175;
    wire _183;
    wire _173;
    wire _174;
    wire _184;
    wire pull_noop;
    wire _186;
    wire _169;
    wire _168;
    wire _170;
    wire pull_try;
    wire pull_data;
    wire pull_clr;
    wire _95;
    wire _510;
    wire _96;
    wire _227;
    wire [5:0] _179;
    wire [4:0] _176;
    wire _178;
    wire [5:0] _181;
    wire _223;
    wire _224;
    wire autopull_hit;
    wire _226;
    wire out_hit;
    wire out_refill_stall;
    wire _1479;
    wire _1480;
    wire _1481;
    wire [5:0] _1483;
    wire [5:0] osr_cnt_next;
    wire [5:0] _1488;
    reg [5:0] osr_cnt_q;
    wire [5:0] _97;
    wire [6:0] _496;
    wire [6:0] _498;
    wire _500;
    wire _501;
    wire [5:0] osr_cnt_after;
    wire _505;
    wire _506;
    wire _171;
    wire gnd;
    wire _98;
    wire _493;
    wire out_shift;
    wire _495;
    wire _507;
    wire out_refill_after;
    wire _512;
    wire _515;
    wire _538;
    wire [31:0] osr_next;
    reg [31:0] osr_q;
    wire [31:0] _99;
    wire [31:0] _825;
    wire _791;
    wire [31:0] _829;
    wire _790;
    wire [31:0] _833;
    wire _789;
    wire [31:0] _837;
    wire _788;
    wire [31:0] _841;
    wire [4:0] _786;
    wire _787;
    wire [31:0] _845;
    wire [5:0] _204;
    wire [5:0] _783;
    wire _785;
    wire [31:0] _846;
    wire _193;
    wire [31:0] shift_b_out;
    wire [31:0] _101;
    wire _590;
    wire [31:0] out_data;
    wire [15:0] _1492;
    wire [2:0] _433;
    wire _474;
    wire _431;
    wire _430;
    wire _432;
    wire mov_exec;
    wire [15:0] exec_lo16;
    wire [15:0] _1495;
    wire [15:0] latch_instr_next;
    reg [15:0] latch_instr_q;
    wire [15:0] _102;
    wire [15:0] _104;
    wire [15:0] word;
    wire [27:0] _145;
    wire _146;
    wire ok;
    wire _220;
    wire _222;
    wire out_run;
    wire out_exec;
    wire exec_set;
    wire _1501;
    wire _106;
    wire _1502;
    wire _108;
    wire latch_valid_next;
    reg latch_valid_q;
    wire _109;
    wire forced_act;
    wire attempt_latch;
    wire attempt;
    wire _374;
    wire _376;
    wire jmp_taken;
    wire _429;
    wire pc_write_now;
    wire [4:0] pc_next;
    reg [4:0] pc_q;
    assign _111 = 5'b00000;
    assign _112 = 17'b00000000000000000;
    assign _113 = 21'b000000000000000000000;
    assign _114 = 32'b00000000000000000000000000000000;
    assign _121 = _120[25:1];
    assign _370 = 1'b0;
    assign _11 = exec_stalled_q;
    assign _367 = forced_act ? stall : _11;
    assign _368 = _108 ? gnd : _367;
    assign exec_stalled_next = _106 ? gnd : _368;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            exec_stalled_q <= gnd;
        else
            exec_stalled_q <= exec_stalled_next;
    end
    assign _491 = 2'b00;
    assign _489 = 3'b000;
    assign _467 = 4'b0000;
    assign imem_stall_base = page_chg ? _467 : _13;
    assign _463 = attempt_imem ? stall_reason_now : imem_stall_base;
    assign imem_stall_next = imem_clr ? _467 : _463;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            imem_stall_q <= _467;
        else
            imem_stall_q <= imem_stall_next;
    end
    assign _13 = imem_stall_q;
    assign _460 = 4'b1000;
    assign _458 = 4'b0010;
    assign _456 = 4'b0001;
    assign _454 = 4'b0011;
    assign _451 = 4'b0110;
    assign _449 = 4'b0101;
    assign _448 = 4'b0100;
    always @* begin
        case (_233)
        0:
            _452 <= _448;
        1:
            _452 <= _449;
        2:
            _452 <= _451;
        default:
            _452 <= _451;
        endcase
    end
    assign _446 = 4'b0111;
    assign _447 = irq_stall ? _446 : _467;
    assign _453 = wait_stall ? _452 : _447;
    assign _455 = out_hit ? _454 : _453;
    assign _457 = pull_stall ? _456 : _455;
    assign _444 = push_stall | in_stall;
    assign _459 = _444 ? _458 : _457;
    assign stall_code = lcu_short ? _460 : _459;
    assign stall_reason_now = stall ? stall_code : _467;
    assign _478 = attempt_latch ? stall_reason_now : _14;
    assign latch_stall_next = clr_latch_scope ? _467 : _478;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            latch_stall_q <= _467;
        else
            latch_stall_q <= latch_stall_next;
    end
    assign _14 = latch_stall_q;
    assign _486 = _14 == _467;
    assign _487 = ~ _486;
    assign stall_reason = _487 ? _14 : _13;
    assign dbg_cnt_0 = { _467,
                         stall_reason,
                         _489,
                         _46,
                         _491,
                         _97,
                         _491,
                         _61 };
    assign _940 = ~ ok;
    assign illegal_0 = attempt & _940;
    assign _942 = push_stall | push_drop;
    assign rxstall_0 = _942 | in_stall;
    assign out_empty_stall = out_hit & _95;
    assign txstall_0 = pull_stall | out_empty_stall;
    assign rx_push_data_0 = in_push ? isr_new_in : _63;
    assign rx_push_0 = push_fire | in_push;
    assign _948 = pull_data | out_refill_stall;
    assign _949 = _948 | out_refill_after;
    assign tx_pop_0 = _949 | tx_pop_refill;
    assign _980 = flag_idx == _489;
    assign _981 = _957 & _980;
    assign _976 = 3'b001;
    assign _977 = flag_idx == _976;
    assign _978 = _957 & _977;
    assign _973 = 3'b010;
    assign _974 = flag_idx == _973;
    assign _975 = _957 & _974;
    assign _970 = 3'b011;
    assign _971 = flag_idx == _970;
    assign _972 = _957 & _971;
    assign _967 = 3'b100;
    assign _968 = flag_idx == _967;
    assign _969 = _957 & _968;
    assign _964 = 3'b101;
    assign _965 = flag_idx == _964;
    assign _966 = _957 & _965;
    assign _961 = 3'b110;
    assign _962 = flag_idx == _961;
    assign _963 = _957 & _962;
    assign _958 = 3'b111;
    assign _959 = flag_idx == _958;
    assign _953 = 2'b10;
    assign _954 = _233 == _953;
    assign wait_done = _232 & wait_cond;
    assign _955 = wait_done & _954;
    assign wait_irq_clr = _955 & _346;
    assign irq_clr_now = _353 & _354;
    assign _957 = irq_clr_now | wait_irq_clr;
    assign _960 = _957 & _959;
    assign irq_clr_out = { _960,
                           _963,
                           _966,
                           _969,
                           _972,
                           _975,
                           _978,
                           _981 };
    assign _1007 = flag_idx == _489;
    assign _1008 = irq_set_now & _1007;
    assign _1004 = flag_idx == _976;
    assign _1005 = irq_set_now & _1004;
    assign _1001 = flag_idx == _973;
    assign _1002 = irq_set_now & _1001;
    assign _998 = flag_idx == _970;
    assign _999 = irq_set_now & _998;
    assign _995 = flag_idx == _967;
    assign _996 = irq_set_now & _995;
    assign _992 = flag_idx == _964;
    assign _993 = irq_set_now & _992;
    assign _989 = flag_idx == _961;
    assign _990 = irq_set_now & _989;
    assign _986 = flag_idx == _958;
    assign _983 = ~ irq_state;
    assign irq_set_now = irq_set_form & _983;
    assign _987 = irq_set_now & _986;
    assign irq_set_out = { _987,
                           _990,
                           _993,
                           _996,
                           _999,
                           _1002,
                           _1005,
                           _1008 };
    assign _1321 = ~ ss_dir_mask;
    assign _1176 = _1175 & _36;
    assign _1177 = { _1176,
                     _1176 };
    assign _1178 = { _1177,
                     _1177 };
    assign _1179 = { _1178,
                     _1178 };
    assign _1180 = { _1179,
                     _1179 };
    assign _1181 = { _1180,
                     _1180 };
    assign _1182 = _1181 & _32;
    assign dir_eff_val = write_any ? dir_new_val : _1182;
    assign _1322 = dir_eff_val & _1321;
    assign ss_dir_val = ss_val & _1153;
    assign dir_val_out = ss_dir_val | _1322;
    assign _1324 = _1175 & _36;
    assign _1325 = { _1324,
                     _1324 };
    assign _1326 = { _1325,
                     _1325 };
    assign _1327 = { _1326,
                     _1326 };
    assign _1328 = { _1327,
                     _1327 };
    assign _1329 = { _1328,
                     _1328 };
    assign _1330 = _1329 & _35;
    assign dir_eff_mask = write_any ? dir_new_mask : _1330;
    assign ss_dir_mask = ss_mask & _1153;
    assign dir_mask_out = ss_dir_mask | dir_eff_mask;
    assign _1373 = ~ ss_lvl_mask;
    assign _1183 = { dir_write_now,
                     dir_write_now };
    assign _1184 = { _1183,
                     _1183 };
    assign _1185 = { _1184,
                     _1184 };
    assign _1186 = { _1185,
                     _1185 };
    assign _1187 = { _1186,
                     _1186 };
    assign dir_new_val = _1187 & pin_val;
    assign _1346 = ~ _30;
    assign _1347 = { _1346,
                     _1346 };
    assign _1348 = { _1347,
                     _1347 };
    assign _1349 = { _1348,
                     _1348 };
    assign _1350 = { _1349,
                     _1349 };
    assign _1351 = { _1350,
                     _1350 };
    assign _1352 = _34 & _1351;
    assign _1344 = ~ _34;
    assign _1219 = _1217[31:16];
    assign _1218 = _1217[15:0];
    assign _1220 = { _1218,
                     _1219 };
    assign _1215 = _1213[31:24];
    assign _1214 = _1213[23:0];
    assign _1216 = { _1214,
                     _1215 };
    assign _1211 = _1209[31:28];
    assign _1210 = _1209[27:0];
    assign _1212 = { _1210,
                     _1211 };
    assign _1207 = _1205[31:30];
    assign _1206 = _1205[29:0];
    assign _1208 = { _1206,
                     _1207 };
    assign _1203 = pin_data[31:31];
    assign _1202 = pin_data[30:0];
    assign _1204 = { _1202,
                     _1203 };
    assign _30 = gnd;
    assign _1199 = 31'b0000000000000000000000000000000;
    assign _1200 = { _1199,
                     _30 };
    assign _1197 = set_write ? _911 : out_data;
    assign _1198 = mov_pins ? mov_data : _1197;
    assign _31 = gnd;
    assign pin_data = _31 ? _1200 : _1198;
    assign _1196 = _1191[0:0];
    assign _1205 = _1196 ? _1204 : pin_data;
    assign _1195 = _1191[1:1];
    assign _1209 = _1195 ? _1208 : _1205;
    assign _1194 = _1191[2:2];
    assign _1213 = _1194 ? _1212 : _1209;
    assign _1193 = _1191[3:3];
    assign _1217 = _1193 ? _1216 : _1213;
    assign _1192 = _1191[4:4];
    assign _1221 = _1192 ? _1220 : _1217;
    assign pin_val = _1221 & pin_mask;
    assign _1345 = pin_val & _1344;
    assign _1353 = _1345 | _1352;
    assign _1339 = { lvl_write_now,
                     lvl_write_now };
    assign _1340 = { _1339,
                     _1339 };
    assign _1341 = { _1340,
                     _1340 };
    assign _1342 = { _1341,
                     _1341 };
    assign _1343 = { _1342,
                     _1342 };
    assign lvl_new_val = _1343 & _1353;
    assign _1355 = dir_write_now ? dir_new_val : lvl_new_val;
    assign _1356 = write_any ? _1355 : _32;
    assign _1357 = _106 ? _114 : _1356;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            sticky_val_q <= _114;
        else
            sticky_val_q <= _1357;
    end
    assign _32 = sticky_val_q;
    assign _1362 = ~ _36;
    assign _1363 = _1175 & _1362;
    assign _1364 = { _1363,
                     _1363 };
    assign _1365 = { _1364,
                     _1364 };
    assign _1366 = { _1365,
                     _1365 };
    assign _1367 = { _1366,
                     _1366 };
    assign _1368 = { _1367,
                     _1367 };
    assign _1369 = _1368 & _32;
    assign lvl_eff_val = write_any ? lvl_new_val : _1369;
    assign _1374 = lvl_eff_val & _1373;
    assign _1360 = ~ _1153;
    assign _1036 = _1034[31:16];
    assign _1035 = _1034[15:0];
    assign _1037 = { _1035,
                     _1036 };
    assign _1032 = _1030[31:24];
    assign _1031 = _1030[23:0];
    assign _1033 = { _1031,
                     _1032 };
    assign _1028 = _1026[31:28];
    assign _1027 = _1026[27:0];
    assign _1029 = { _1027,
                     _1028 };
    assign _1024 = _1022[31:30];
    assign _1023 = _1022[29:0];
    assign _1025 = { _1023,
                     _1024 };
    assign _1020 = _1018[31:31];
    assign _1019 = _1018[30:0];
    assign _1021 = { _1019,
                     _1020 };
    assign _1017 = _145[16:12];
    assign _1016 = 27'b000000000000000000000000000;
    assign _1018 = { _1016,
                     _1017 };
    assign _1015 = _1010[0:0];
    assign _1022 = _1015 ? _1021 : _1018;
    assign _1014 = _1010[1:1];
    assign _1026 = _1014 ? _1025 : _1022;
    assign _1013 = _1010[2:2];
    assign _1030 = _1013 ? _1029 : _1026;
    assign _1012 = _1010[3:3];
    assign _1034 = _1012 ? _1033 : _1030;
    assign _1011 = _1010[4:4];
    assign _1038 = _1011 ? _1037 : _1034;
    assign ss_val = _1038 & ss_mask;
    assign ss_lvl_val = ss_val & _1360;
    assign lvl_val_out = ss_lvl_val | _1374;
    assign _1331 = { dir_write_now,
                     dir_write_now };
    assign _1332 = { _1331,
                     _1331 };
    assign _1333 = { _1332,
                     _1332 };
    assign _1334 = { _1333,
                     _1333 };
    assign _1335 = { _1334,
                     _1334 };
    assign dir_new_mask = _1335 & pin_mask;
    assign _34 = _114;
    assign _1314 = _1312[31:16];
    assign _1313 = _1312[15:0];
    assign _1315 = { _1313,
                     _1314 };
    assign _1310 = _1308[31:24];
    assign _1309 = _1308[23:0];
    assign _1311 = { _1309,
                     _1310 };
    assign _1306 = _1304[31:28];
    assign _1305 = _1304[27:0];
    assign _1307 = { _1305,
                     _1306 };
    assign _1302 = _1300[31:30];
    assign _1301 = _1300[29:0];
    assign _1303 = { _1301,
                     _1302 };
    assign _1298 = _1296[31:31];
    assign _1297 = _1296[30:0];
    assign _1299 = { _1297,
                     _1298 };
    assign _1294 = 6'b000000;
    assign _1295 = _1294 < _1232;
    assign _1292 = 6'b000001;
    assign _1293 = _1292 < _1232;
    assign _1290 = 6'b000010;
    assign _1291 = _1290 < _1232;
    assign _1288 = 6'b000011;
    assign _1289 = _1288 < _1232;
    assign _1286 = 6'b000100;
    assign _1287 = _1286 < _1232;
    assign _1284 = 6'b000101;
    assign _1285 = _1284 < _1232;
    assign _1282 = 6'b000110;
    assign _1283 = _1282 < _1232;
    assign _1280 = 6'b000111;
    assign _1281 = _1280 < _1232;
    assign _1278 = 6'b001000;
    assign _1279 = _1278 < _1232;
    assign _1276 = 6'b001001;
    assign _1277 = _1276 < _1232;
    assign _1274 = 6'b001010;
    assign _1275 = _1274 < _1232;
    assign _1272 = 6'b001011;
    assign _1273 = _1272 < _1232;
    assign _1270 = 6'b001100;
    assign _1271 = _1270 < _1232;
    assign _1268 = 6'b001101;
    assign _1269 = _1268 < _1232;
    assign _1266 = 6'b001110;
    assign _1267 = _1266 < _1232;
    assign _1264 = 6'b001111;
    assign _1265 = _1264 < _1232;
    assign _1262 = 6'b010000;
    assign _1263 = _1262 < _1232;
    assign _1260 = 6'b010001;
    assign _1261 = _1260 < _1232;
    assign _1258 = 6'b010010;
    assign _1259 = _1258 < _1232;
    assign _1256 = 6'b010011;
    assign _1257 = _1256 < _1232;
    assign _1254 = 6'b010100;
    assign _1255 = _1254 < _1232;
    assign _1252 = 6'b010101;
    assign _1253 = _1252 < _1232;
    assign _1250 = 6'b010110;
    assign _1251 = _1250 < _1232;
    assign _1248 = 6'b010111;
    assign _1249 = _1248 < _1232;
    assign _1246 = 6'b011000;
    assign _1247 = _1246 < _1232;
    assign _1244 = 6'b011001;
    assign _1245 = _1244 < _1232;
    assign _1242 = 6'b011010;
    assign _1243 = _1242 < _1232;
    assign _1240 = 6'b011011;
    assign _1241 = _1240 < _1232;
    assign _1238 = 6'b011100;
    assign _1239 = _1238 < _1232;
    assign _1236 = 6'b011101;
    assign _1237 = _1236 < _1232;
    assign _1234 = 6'b011110;
    assign _1235 = _1234 < _1232;
    assign _1230 = _77[28:26];
    assign _1231 = { _489,
                     _1230 };
    assign _1228 = _77[25:20];
    assign _1232 = set_write ? _1231 : _1228;
    assign _1227 = 6'b011111;
    assign _1233 = _1227 < _1232;
    assign _1296 = { _1233,
                     _1235,
                     _1237,
                     _1239,
                     _1241,
                     _1243,
                     _1245,
                     _1247,
                     _1249,
                     _1251,
                     _1253,
                     _1255,
                     _1257,
                     _1259,
                     _1261,
                     _1263,
                     _1265,
                     _1267,
                     _1269,
                     _1271,
                     _1273,
                     _1275,
                     _1277,
                     _1279,
                     _1281,
                     _1283,
                     _1285,
                     _1287,
                     _1289,
                     _1291,
                     _1293,
                     _1295 };
    assign _1226 = _1191[0:0];
    assign _1300 = _1226 ? _1299 : _1296;
    assign _1225 = _1191[1:1];
    assign _1304 = _1225 ? _1303 : _1300;
    assign _1224 = _1191[2:2];
    assign _1308 = _1224 ? _1307 : _1304;
    assign _1223 = _1191[3:3];
    assign _1312 = _1223 ? _1311 : _1308;
    assign _1190 = _77[9:5];
    assign _1189 = _77[4:0];
    assign set_write = set_pins | set_dirs;
    assign _1191 = set_write ? _1190 : _1189;
    assign _1222 = _1191[4:4];
    assign pin_mask = _1222 ? _1315 : _1312;
    assign _1382 = pin_mask | _34;
    assign _1377 = { lvl_write_now,
                     lvl_write_now };
    assign _1378 = { _1377,
                     _1377 };
    assign _1379 = { _1378,
                     _1378 };
    assign _1380 = { _1379,
                     _1379 };
    assign _1381 = { _1380,
                     _1380 };
    assign lvl_new_mask = _1381 & _1382;
    assign _1384 = dir_write_now ? dir_new_mask : lvl_new_mask;
    assign _1385 = write_any ? _1384 : _35;
    assign _1386 = _106 ? _114 : _1385;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            sticky_mask_q <= _114;
        else
            sticky_mask_q <= _1386;
    end
    assign _35 = sticky_mask_q;
    assign _1389 = write_any ? dir_write_now : _36;
    assign _1390 = _106 ? gnd : _1389;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            sticky_isdir_q <= gnd;
        else
            sticky_isdir_q <= _1390;
    end
    assign _36 = sticky_isdir_q;
    assign _1401 = ~ _36;
    assign _1174 = _69[17:17];
    assign _1175 = _1174 & _93;
    assign _1402 = _1175 & _1401;
    assign _1403 = { _1402,
                     _1402 };
    assign _1404 = { _1403,
                     _1403 };
    assign _1405 = { _1404,
                     _1404 };
    assign _1406 = { _1405,
                     _1405 };
    assign _1407 = { _1406,
                     _1406 };
    assign _1408 = _1407 & _35;
    assign _1170 = _905 == _967;
    assign set_dirs = _904 & _1170;
    assign _1167 = _425 == _967;
    assign out_dirs = out_run & _1167;
    assign dir_write_now = out_dirs | set_dirs;
    assign _1163 = _905 == _489;
    assign set_pins = _904 & _1163;
    assign _1159 = _433 == _489;
    assign mov_pins = _432 & _1159;
    assign _1156 = _425 == _489;
    assign out_pins = out_run & _1156;
    assign _1161 = out_pins | mov_pins;
    assign lvl_write_now = _1161 | set_pins;
    assign write_any = lvl_write_now | dir_write_now;
    assign lvl_eff_mask = write_any ? lvl_new_mask : _1408;
    assign _1148 = _69[29:29];
    assign _1149 = { _1148,
                     _1148 };
    assign _1150 = { _1149,
                     _1149 };
    assign _1151 = { _1150,
                     _1150 };
    assign _1152 = { _1151,
                     _1151 };
    assign _1153 = { _1152,
                     _1152 };
    assign _1371 = ~ _1153;
    assign _1139 = _145[11:11];
    assign _1393 = attempt_latch ? stall : _37;
    assign latch_ss_next = clr_latch_scope ? gnd : _1393;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            latch_ss_q <= gnd;
        else
            latch_ss_q <= latch_ss_next;
    end
    assign _37 = latch_ss_q;
    assign _1134 = ~ page_chg;
    assign _1397 = attempt_imem ? stall : imem_ss_base;
    assign imem_ss_next = imem_clr ? gnd : _1397;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            imem_ss_q <= gnd;
        else
            imem_ss_q <= imem_ss_next;
    end
    assign _38 = imem_ss_q;
    assign imem_ss_base = _38 & _1134;
    assign ss_flag = _109 ? _37 : imem_ss_base;
    assign _1137 = ~ ss_flag;
    assign _1138 = attempt & _1137;
    assign ss_apply = _1138 & _1139;
    assign _1141 = { ss_apply,
                     ss_apply };
    assign _1142 = { _1141,
                     _1141 };
    assign _1143 = { _1142,
                     _1142 };
    assign _1144 = { _1143,
                     _1143 };
    assign _1145 = { _1144,
                     _1144 };
    assign _1131 = _1129[31:16];
    assign _1130 = _1129[15:0];
    assign _1132 = { _1130,
                     _1131 };
    assign _1127 = _1125[31:24];
    assign _1126 = _1125[23:0];
    assign _1128 = { _1126,
                     _1127 };
    assign _1123 = _1121[31:28];
    assign _1122 = _1121[27:0];
    assign _1124 = { _1122,
                     _1123 };
    assign _1119 = _1117[31:30];
    assign _1118 = _1117[29:0];
    assign _1120 = { _1118,
                     _1119 };
    assign _1115 = _1113[31:31];
    assign _1114 = _1113[30:0];
    assign _1116 = { _1114,
                     _1115 };
    assign _1112 = _1294 < ss_nbits;
    assign _1110 = _1292 < ss_nbits;
    assign _1108 = _1290 < ss_nbits;
    assign _1106 = _1288 < ss_nbits;
    assign _1104 = _1286 < ss_nbits;
    assign _1102 = _1284 < ss_nbits;
    assign _1100 = _1282 < ss_nbits;
    assign _1098 = _1280 < ss_nbits;
    assign _1096 = _1278 < ss_nbits;
    assign _1094 = _1276 < ss_nbits;
    assign _1092 = _1274 < ss_nbits;
    assign _1090 = _1272 < ss_nbits;
    assign _1088 = _1270 < ss_nbits;
    assign _1086 = _1268 < ss_nbits;
    assign _1084 = _1266 < ss_nbits;
    assign _1082 = _1264 < ss_nbits;
    assign _1080 = _1262 < ss_nbits;
    assign _1078 = _1260 < ss_nbits;
    assign _1076 = _1258 < ss_nbits;
    assign _1074 = _1256 < ss_nbits;
    assign _1072 = _1254 < ss_nbits;
    assign _1070 = _1252 < ss_nbits;
    assign _1068 = _1250 < ss_nbits;
    assign _1066 = _1248 < ss_nbits;
    assign _1064 = _1246 < ss_nbits;
    assign _1062 = _1244 < ss_nbits;
    assign _1060 = _1242 < ss_nbits;
    assign _1058 = _1240 < ss_nbits;
    assign _1056 = _1238 < ss_nbits;
    assign _1054 = _1236 < ss_nbits;
    assign _1052 = _1234 < ss_nbits;
    assign _1048 = { _111,
                     _143 };
    assign _1046 = { _489,
                     _142 };
    assign ss_nbits = _1046 - _1048;
    assign _1050 = _1227 < ss_nbits;
    assign _1113 = { _1050,
                     _1052,
                     _1054,
                     _1056,
                     _1058,
                     _1060,
                     _1062,
                     _1064,
                     _1066,
                     _1068,
                     _1070,
                     _1072,
                     _1074,
                     _1076,
                     _1078,
                     _1080,
                     _1082,
                     _1084,
                     _1086,
                     _1088,
                     _1090,
                     _1092,
                     _1094,
                     _1096,
                     _1098,
                     _1100,
                     _1102,
                     _1104,
                     _1106,
                     _1108,
                     _1110,
                     _1112 };
    assign _1043 = _1010[0:0];
    assign _1117 = _1043 ? _1116 : _1113;
    assign _1042 = _1010[1:1];
    assign _1121 = _1042 ? _1120 : _1117;
    assign _1041 = _1010[2:2];
    assign _1125 = _1041 ? _1124 : _1121;
    assign _1040 = _1010[3:3];
    assign _1129 = _1040 ? _1128 : _1125;
    assign _1010 = _77[14:10];
    assign _1039 = _1010[4:4];
    assign _1133 = _1039 ? _1132 : _1129;
    assign ss_mask = _1133 & _1145;
    assign ss_lvl_mask = ss_mask & _1371;
    assign lvl_mask_out = ss_lvl_mask | lvl_eff_mask;
    assign _1423 = word[4:0];
    assign _1421 = out_data[4:0];
    assign _1420 = mov_data[4:0];
    assign _1422 = out_pc ? _1421 : _1420;
    assign pc_target = jmp_taken ? _1423 : _1422;
    assign _1417 = _69[11:7];
    assign _1415 = 5'b00001;
    assign _1416 = _40 + _1415;
    assign _1413 = _69[16:12];
    assign _1414 = _40 == _1413;
    assign pc_adv = _1414 ? _1417 : _1416;
    assign _40 = pc_q;
    assign _1411 = ~ stall;
    assign imem_done = attempt_imem & _1411;
    assign _1419 = imem_done ? pc_adv : _40;
    assign _435 = _433 == _964;
    assign mov_pc = _432 & _435;
    assign _427 = _425 == _964;
    assign out_pc = out_run & _427;
    assign _420 = _97 < _181;
    assign _418 = in_sel_0[31:31];
    assign _417 = in_sel_0[30:30];
    assign _416 = in_sel_0[29:29];
    assign _415 = in_sel_0[28:28];
    assign _414 = in_sel_0[27:27];
    assign _413 = in_sel_0[26:26];
    assign _412 = in_sel_0[25:25];
    assign _411 = in_sel_0[24:24];
    assign _410 = in_sel_0[23:23];
    assign _409 = in_sel_0[22:22];
    assign _408 = in_sel_0[21:21];
    assign _407 = in_sel_0[20:20];
    assign _406 = in_sel_0[19:19];
    assign _405 = in_sel_0[18:18];
    assign _404 = in_sel_0[17:17];
    assign _403 = in_sel_0[16:16];
    assign _402 = in_sel_0[15:15];
    assign _401 = in_sel_0[14:14];
    assign _400 = in_sel_0[13:13];
    assign _399 = in_sel_0[12:12];
    assign _398 = in_sel_0[11:11];
    assign _397 = in_sel_0[10:10];
    assign _396 = in_sel_0[9:9];
    assign _395 = in_sel_0[8:8];
    assign _394 = in_sel_0[7:7];
    assign _393 = in_sel_0[6:6];
    assign _392 = in_sel_0[5:5];
    assign _391 = in_sel_0[4:4];
    assign _390 = in_sel_0[3:3];
    assign _389 = in_sel_0[2:2];
    assign _388 = in_sel_0[1:1];
    assign _387 = in_sel_0[0:0];
    assign _386 = _69[28:24];
    always @* begin
        case (_386)
        0:
            _419 <= _387;
        1:
            _419 <= _388;
        2:
            _419 <= _389;
        3:
            _419 <= _390;
        4:
            _419 <= _391;
        5:
            _419 <= _392;
        6:
            _419 <= _393;
        7:
            _419 <= _394;
        8:
            _419 <= _395;
        9:
            _419 <= _396;
        10:
            _419 <= _397;
        11:
            _419 <= _398;
        12:
            _419 <= _399;
        13:
            _419 <= _400;
        14:
            _419 <= _401;
        15:
            _419 <= _402;
        16:
            _419 <= _403;
        17:
            _419 <= _404;
        18:
            _419 <= _405;
        19:
            _419 <= _406;
        20:
            _419 <= _407;
        21:
            _419 <= _408;
        22:
            _419 <= _409;
        23:
            _419 <= _410;
        24:
            _419 <= _411;
        25:
            _419 <= _412;
        26:
            _419 <= _413;
        27:
            _419 <= _414;
        28:
            _419 <= _415;
        29:
            _419 <= _416;
        30:
            _419 <= _417;
        default:
            _419 <= _418;
        endcase
    end
    assign _384 = _72 == _71;
    assign _385 = ~ _384;
    assign _383 = ~ _382;
    assign _382 = _71 == _114;
    assign _380 = ~ _379;
    assign _379 = _72 == _114;
    always @* begin
        case (_377)
        0:
            jmp_cond_val <= vdd;
        1:
            jmp_cond_val <= _379;
        2:
            jmp_cond_val <= _380;
        3:
            jmp_cond_val <= _382;
        4:
            jmp_cond_val <= _383;
        5:
            jmp_cond_val <= _385;
        6:
            jmp_cond_val <= _419;
        default:
            jmp_cond_val <= _420;
        endcase
    end
    assign _375 = _145[1:1];
    assign _123 = ~ _41;
    assign _124 = _109 & _123;
    assign _132 = _124 & tick_en;
    assign _135 = _132 & delay_zero;
    assign _1429 = exec_set ? gnd : _41;
    assign latch_forced_next = _108 ? vdd : _1429;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            latch_forced_q <= gnd;
        else
            latch_forced_q <= latch_forced_next;
    end
    assign _41 = latch_forced_q;
    assign _1433 = attempt_latch ? irq_stall : _42;
    assign _469 = _106 | _108;
    assign clr_latch_scope = _469 | exec_set;
    assign latch_irqw_next = clr_latch_scope ? gnd : _1433;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            latch_irqw_q <= gnd;
        else
            latch_irqw_q <= latch_irqw_next;
    end
    assign _42 = latch_irqw_q;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            page_prev_q <= gnd;
        else
            page_prev_q <= _45;
    end
    assign _43 = page_prev_q;
    assign _45 = page;
    assign page_chg = _45 ^ _43;
    assign _360 = ~ page_chg;
    assign _1453 = _46 - _1415;
    assign _1448 = _145[21:17];
    assign exec_form = out_exec | mov_exec;
    assign _1450 = exec_form ? _111 : _1448;
    assign _1445 = ~ forced_act;
    assign _1443 = ~ stall;
    assign complete = attempt & _1443;
    assign _1446 = complete & _1445;
    assign _1451 = _1446 ? _1450 : _46;
    assign _1441 = ~ delay_zero;
    assign _1439 = ~ forced_act;
    assign _1440 = tick_en & _1439;
    assign dec_now = _1440 & _1441;
    assign delay_next = dec_now ? _1453 : _1451;
    assign _1456 = _106 ? _111 : delay_next;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            delay_q <= _111;
        else
            delay_q <= _1456;
    end
    assign _46 = delay_q;
    assign delay_zero = _46 == _111;
    assign _137 = ~ _109;
    assign _138 = _137 & tick_en;
    assign attempt_imem = _138 & delay_zero;
    assign _1460 = attempt_imem ? irq_stall : imem_irqw_base;
    assign _48 = imem_abandon;
    assign pc_write_latch = latch_done & pc_write_now;
    assign _439 = _106 | pc_write_latch;
    assign imem_clr = _439 | _48;
    assign imem_irqw_next = imem_clr ? gnd : _1460;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            imem_irqw_q <= gnd;
        else
            imem_irqw_q <= imem_irqw_next;
    end
    assign _49 = imem_irqw_q;
    assign imem_irqw_base = _49 & _360;
    assign irq_state = _109 ? _42 : imem_irqw_base;
    assign _363 = ~ irq_state;
    assign _364 = _363 | flag_val;
    assign _357 = word[5:5];
    assign _354 = word[6:6];
    assign _355 = ~ _354;
    assign _352 = _145[8:8];
    assign _351 = attempt & ok;
    assign _353 = _351 & _352;
    assign irq_set_form = _353 & _355;
    assign irqw_form = irq_set_form & _357;
    assign irq_stall = irqw_form & _364;
    assign _346 = word[7:7];
    assign _343 = _51[7:7];
    assign _342 = _51[6:6];
    assign _341 = _51[5:5];
    assign _340 = _51[4:4];
    assign _339 = _51[3:3];
    assign _338 = _51[2:2];
    assign _337 = _51[1:1];
    assign _51 = irq_q;
    assign _336 = _51[0:0];
    assign _53 = sm_num;
    assign _332 = _330[1:0];
    assign _333 = _332 + _53;
    assign _331 = _330[2:2];
    assign _334 = { _331,
                    _333 };
    assign _330 = word[2:0];
    assign _329 = word[4:4];
    assign flag_idx = _329 ? _334 : _330;
    always @* begin
        case (flag_idx)
        0:
            flag_val <= _336;
        1:
            flag_val <= _337;
        2:
            flag_val <= _338;
        3:
            flag_val <= _339;
        4:
            flag_val <= _340;
        5:
            flag_val <= _341;
        6:
            flag_val <= _342;
        default:
            flag_val <= _343;
        endcase
    end
    assign _327 = _295[31:31];
    assign _326 = _295[30:30];
    assign _325 = _295[29:29];
    assign _324 = _295[28:28];
    assign _323 = _295[27:27];
    assign _322 = _295[26:26];
    assign _321 = _295[25:25];
    assign _320 = _295[24:24];
    assign _319 = _295[23:23];
    assign _318 = _295[22:22];
    assign _317 = _295[21:21];
    assign _316 = _295[20:20];
    assign _315 = _295[19:19];
    assign _314 = _295[18:18];
    assign _313 = _295[17:17];
    assign _312 = _295[16:16];
    assign _311 = _295[15:15];
    assign _310 = _295[14:14];
    assign _309 = _295[13:13];
    assign _308 = _295[12:12];
    assign _307 = _295[11:11];
    assign _306 = _295[10:10];
    assign _305 = _295[9:9];
    assign _304 = _295[8:8];
    assign _303 = _295[7:7];
    assign _302 = _295[6:6];
    assign _301 = _295[5:5];
    assign _300 = _295[4:4];
    assign _299 = _295[3:3];
    assign _298 = _295[2:2];
    assign _297 = _295[1:1];
    assign _296 = _295[0:0];
    always @* begin
        case (_234)
        0:
            _328 <= _296;
        1:
            _328 <= _297;
        2:
            _328 <= _298;
        3:
            _328 <= _299;
        4:
            _328 <= _300;
        5:
            _328 <= _301;
        6:
            _328 <= _302;
        7:
            _328 <= _303;
        8:
            _328 <= _304;
        9:
            _328 <= _305;
        10:
            _328 <= _306;
        11:
            _328 <= _307;
        12:
            _328 <= _308;
        13:
            _328 <= _309;
        14:
            _328 <= _310;
        15:
            _328 <= _311;
        16:
            _328 <= _312;
        17:
            _328 <= _313;
        18:
            _328 <= _314;
        19:
            _328 <= _315;
        20:
            _328 <= _316;
        21:
            _328 <= _317;
        22:
            _328 <= _318;
        23:
            _328 <= _319;
        24:
            _328 <= _320;
        25:
            _328 <= _321;
        26:
            _328 <= _322;
        27:
            _328 <= _323;
        28:
            _328 <= _324;
        29:
            _328 <= _325;
        30:
            _328 <= _326;
        default:
            _328 <= _327;
        endcase
    end
    assign _268 = in_sel_0[31:31];
    assign _267 = in_sel_0[30:30];
    assign _266 = in_sel_0[29:29];
    assign _265 = in_sel_0[28:28];
    assign _264 = in_sel_0[27:27];
    assign _263 = in_sel_0[26:26];
    assign _262 = in_sel_0[25:25];
    assign _261 = in_sel_0[24:24];
    assign _260 = in_sel_0[23:23];
    assign _259 = in_sel_0[22:22];
    assign _258 = in_sel_0[21:21];
    assign _257 = in_sel_0[20:20];
    assign _256 = in_sel_0[19:19];
    assign _255 = in_sel_0[18:18];
    assign _254 = in_sel_0[17:17];
    assign _253 = in_sel_0[16:16];
    assign _252 = in_sel_0[15:15];
    assign _251 = in_sel_0[14:14];
    assign _250 = in_sel_0[13:13];
    assign _249 = in_sel_0[12:12];
    assign _248 = in_sel_0[11:11];
    assign _247 = in_sel_0[10:10];
    assign _246 = in_sel_0[9:9];
    assign _245 = in_sel_0[8:8];
    assign _244 = in_sel_0[7:7];
    assign _243 = in_sel_0[6:6];
    assign _242 = in_sel_0[5:5];
    assign _241 = in_sel_0[4:4];
    assign _240 = in_sel_0[3:3];
    assign _239 = in_sel_0[2:2];
    assign _238 = in_sel_0[1:1];
    assign _237 = in_sel_0[0:0];
    assign _234 = word[4:0];
    always @* begin
        case (_234)
        0:
            _269 <= _237;
        1:
            _269 <= _238;
        2:
            _269 <= _239;
        3:
            _269 <= _240;
        4:
            _269 <= _241;
        5:
            _269 <= _242;
        6:
            _269 <= _243;
        7:
            _269 <= _244;
        8:
            _269 <= _245;
        9:
            _269 <= _246;
        10:
            _269 <= _247;
        11:
            _269 <= _248;
        12:
            _269 <= _249;
        13:
            _269 <= _250;
        14:
            _269 <= _251;
        15:
            _269 <= _252;
        16:
            _269 <= _253;
        17:
            _269 <= _254;
        18:
            _269 <= _255;
        19:
            _269 <= _256;
        20:
            _269 <= _257;
        21:
            _269 <= _258;
        22:
            _269 <= _259;
        23:
            _269 <= _260;
        24:
            _269 <= _261;
        25:
            _269 <= _262;
        26:
            _269 <= _263;
        27:
            _269 <= _264;
        28:
            _269 <= _265;
        29:
            _269 <= _266;
        30:
            _269 <= _267;
        default:
            _269 <= _268;
        endcase
    end
    assign _233 = word[6:5];
    always @* begin
        case (_233)
        0:
            wait_bit <= _269;
        1:
            wait_bit <= _328;
        2:
            wait_bit <= flag_val;
        default:
            wait_bit <= vdd;
        endcase
    end
    assign wait_cond = wait_bit == _346;
    assign _348 = ~ wait_cond;
    assign _231 = _145[2:2];
    assign _230 = attempt & ok;
    assign _232 = _230 & _231;
    assign wait_stall = _232 & _348;
    assign _216 = in_now & in_thr_hit;
    assign in_stall = _216 & _60;
    assign _188 = pull_try & _95;
    assign pull_stall = _188 & _189;
    assign _166 = push_try & _165;
    assign push_stall = _166 & _60;
    assign _191 = push_stall | pull_stall;
    assign _218 = _191 | in_stall;
    assign _219 = _218 | lcu_short;
    assign _229 = _219 | out_hit;
    assign _350 = _229 | wait_stall;
    assign stall = _350 | irq_stall;
    assign _372 = ~ stall;
    assign latch_done = attempt_latch & _372;
    assign _1500 = latch_done ? gnd : _109;
    assign _471 = _425 == _958;
    assign _423 = ~ out_hit;
    assign _221 = _145[4:4];
    assign _147 = _145[10:10];
    assign _148 = ~ _147;
    assign _143 = _69[30:30];
    assign _142 = _77[31:29];
    assign _1498 = 16'b0000000000000000;
    assign _55 = instr_data;
    assign _1493 = mov_data[15:0];
    assign _885 = _99 & _780;
    assign _878 = _846[31:31];
    assign _877 = _846[30:30];
    assign _876 = _846[29:29];
    assign _875 = _846[28:28];
    assign _874 = _846[27:27];
    assign _873 = _846[26:26];
    assign _872 = _846[25:25];
    assign _871 = _846[24:24];
    assign _870 = _846[23:23];
    assign _869 = _846[22:22];
    assign _868 = _846[21:21];
    assign _867 = _846[20:20];
    assign _866 = _846[19:19];
    assign _865 = _846[18:18];
    assign _864 = _846[17:17];
    assign _863 = _846[16:16];
    assign _862 = _846[15:15];
    assign _861 = _846[14:14];
    assign _860 = _846[13:13];
    assign _859 = _846[12:12];
    assign _858 = _846[11:11];
    assign _857 = _846[10:10];
    assign _856 = _846[9:9];
    assign _855 = _846[8:8];
    assign _854 = _846[7:7];
    assign _853 = _846[6:6];
    assign _852 = _846[5:5];
    assign _851 = _846[4:4];
    assign _850 = _846[3:3];
    assign _849 = _846[2:2];
    assign _848 = _846[1:1];
    assign _847 = _846[0:0];
    assign _879 = { _847,
                    _848,
                    _849,
                    _850,
                    _851,
                    _852,
                    _853,
                    _854,
                    _855,
                    _856,
                    _857,
                    _858,
                    _859,
                    _860,
                    _861,
                    _862,
                    _863,
                    _864,
                    _865,
                    _866,
                    _867,
                    _868,
                    _869,
                    _870,
                    _871,
                    _872,
                    _873,
                    _874,
                    _875,
                    _876,
                    _877,
                    _878 };
    assign _843 = _841[31:16];
    assign _844 = { _1498,
                    _843 };
    assign _839 = _837[31:8];
    assign _838 = 8'b00000000;
    assign _840 = { _838,
                    _839 };
    assign _835 = _833[31:4];
    assign _836 = { _467,
                    _835 };
    assign _831 = _829[31:2];
    assign _832 = { _491,
                    _831 };
    assign _827 = _825[31:1];
    assign _828 = { _370,
                    _827 };
    assign _823 = in_data[31:31];
    assign _822 = in_data[30:30];
    assign _821 = in_data[29:29];
    assign _820 = in_data[28:28];
    assign _819 = in_data[27:27];
    assign _818 = in_data[26:26];
    assign _817 = in_data[25:25];
    assign _816 = in_data[24:24];
    assign _815 = in_data[23:23];
    assign _814 = in_data[22:22];
    assign _813 = in_data[21:21];
    assign _812 = in_data[20:20];
    assign _811 = in_data[19:19];
    assign _810 = in_data[18:18];
    assign _809 = in_data[17:17];
    assign _808 = in_data[16:16];
    assign _807 = in_data[15:15];
    assign _806 = in_data[14:14];
    assign _805 = in_data[13:13];
    assign _804 = in_data[12:12];
    assign _803 = in_data[11:11];
    assign _802 = in_data[10:10];
    assign _801 = in_data[9:9];
    assign _800 = in_data[8:8];
    assign _799 = in_data[7:7];
    assign _798 = in_data[6:6];
    assign _797 = in_data[5:5];
    assign _796 = in_data[4:4];
    assign _795 = in_data[3:3];
    assign _794 = in_data[2:2];
    assign _793 = in_data[1:1];
    assign _792 = in_data[0:0];
    assign _824 = { _792,
                    _793,
                    _794,
                    _795,
                    _796,
                    _797,
                    _798,
                    _799,
                    _800,
                    _801,
                    _802,
                    _803,
                    _804,
                    _805,
                    _806,
                    _807,
                    _808,
                    _809,
                    _810,
                    _811,
                    _812,
                    _813,
                    _814,
                    _815,
                    _816,
                    _817,
                    _818,
                    _819,
                    _820,
                    _821,
                    _822,
                    _823 };
    assign _57 = tx_head;
    assign _585 = mov_src_val[31:31];
    assign _584 = mov_src_val[30:30];
    assign _583 = mov_src_val[29:29];
    assign _582 = mov_src_val[28:28];
    assign _581 = mov_src_val[27:27];
    assign _580 = mov_src_val[26:26];
    assign _579 = mov_src_val[25:25];
    assign _578 = mov_src_val[24:24];
    assign _577 = mov_src_val[23:23];
    assign _576 = mov_src_val[22:22];
    assign _575 = mov_src_val[21:21];
    assign _574 = mov_src_val[20:20];
    assign _573 = mov_src_val[19:19];
    assign _572 = mov_src_val[18:18];
    assign _571 = mov_src_val[17:17];
    assign _570 = mov_src_val[16:16];
    assign _569 = mov_src_val[15:15];
    assign _568 = mov_src_val[14:14];
    assign _567 = mov_src_val[13:13];
    assign _566 = mov_src_val[12:12];
    assign _565 = mov_src_val[11:11];
    assign _564 = mov_src_val[10:10];
    assign _563 = mov_src_val[9:9];
    assign _562 = mov_src_val[8:8];
    assign _561 = mov_src_val[7:7];
    assign _560 = mov_src_val[6:6];
    assign _559 = mov_src_val[5:5];
    assign _558 = mov_src_val[4:4];
    assign _557 = mov_src_val[3:3];
    assign _556 = mov_src_val[2:2];
    assign _555 = mov_src_val[1:1];
    assign _554 = mov_src_val[0:0];
    assign _586 = { _554,
                    _555,
                    _556,
                    _557,
                    _558,
                    _559,
                    _560,
                    _561,
                    _562,
                    _563,
                    _564,
                    _565,
                    _566,
                    _567,
                    _568,
                    _569,
                    _570,
                    _571,
                    _572,
                    _573,
                    _574,
                    _575,
                    _576,
                    _577,
                    _578,
                    _579,
                    _580,
                    _581,
                    _582,
                    _583,
                    _584,
                    _585 };
    assign _553 = ~ mov_src_val;
    assign _779 = _1294 < _204;
    assign _777 = _1292 < _204;
    assign _775 = _1290 < _204;
    assign _773 = _1288 < _204;
    assign _771 = _1286 < _204;
    assign _769 = _1284 < _204;
    assign _767 = _1282 < _204;
    assign _765 = _1280 < _204;
    assign _763 = _1278 < _204;
    assign _761 = _1276 < _204;
    assign _759 = _1274 < _204;
    assign _757 = _1272 < _204;
    assign _755 = _1270 < _204;
    assign _753 = _1268 < _204;
    assign _751 = _1266 < _204;
    assign _749 = _1264 < _204;
    assign _747 = _1262 < _204;
    assign _745 = _1260 < _204;
    assign _743 = _1258 < _204;
    assign _741 = _1256 < _204;
    assign _739 = _1254 < _204;
    assign _737 = _1252 < _204;
    assign _735 = _1250 < _204;
    assign _733 = _1248 < _204;
    assign _731 = _1246 < _204;
    assign _729 = _1244 < _204;
    assign _727 = _1242 < _204;
    assign _725 = _1240 < _204;
    assign _723 = _1238 < _204;
    assign _721 = _1236 < _204;
    assign _719 = _1234 < _204;
    assign _717 = _1227 < _204;
    assign _780 = { _717,
                    _719,
                    _721,
                    _723,
                    _725,
                    _727,
                    _729,
                    _731,
                    _733,
                    _735,
                    _737,
                    _739,
                    _741,
                    _743,
                    _745,
                    _747,
                    _749,
                    _751,
                    _753,
                    _755,
                    _757,
                    _759,
                    _761,
                    _763,
                    _765,
                    _767,
                    _769,
                    _771,
                    _773,
                    _775,
                    _777,
                    _779 };
    assign _58 = _114;
    always @* begin
        case (_195)
        0:
            _715 <= _295;
        1:
            _715 <= _72;
        2:
            _715 <= _71;
        3:
            _715 <= _114;
        4:
            _715 <= _58;
        5:
            _715 <= _114;
        6:
            _715 <= _63;
        default:
            _715 <= _99;
        endcase
    end
    assign in_data = _715 & _780;
    assign _881 = _592 ? shift_b_out : in_data;
    assign _690 = _658[31:31];
    assign _689 = _658[30:30];
    assign _688 = _658[29:29];
    assign _687 = _658[28:28];
    assign _686 = _658[27:27];
    assign _685 = _658[26:26];
    assign _684 = _658[25:25];
    assign _683 = _658[24:24];
    assign _682 = _658[23:23];
    assign _681 = _658[22:22];
    assign _680 = _658[21:21];
    assign _679 = _658[20:20];
    assign _678 = _658[19:19];
    assign _677 = _658[18:18];
    assign _676 = _658[17:17];
    assign _675 = _658[16:16];
    assign _674 = _658[15:15];
    assign _673 = _658[14:14];
    assign _672 = _658[13:13];
    assign _671 = _658[12:12];
    assign _670 = _658[11:11];
    assign _669 = _658[10:10];
    assign _668 = _658[9:9];
    assign _667 = _658[8:8];
    assign _666 = _658[7:7];
    assign _665 = _658[6:6];
    assign _664 = _658[5:5];
    assign _663 = _658[4:4];
    assign _662 = _658[3:3];
    assign _661 = _658[2:2];
    assign _660 = _658[1:1];
    assign _659 = _658[0:0];
    assign _691 = { _659,
                    _660,
                    _661,
                    _662,
                    _663,
                    _664,
                    _665,
                    _666,
                    _667,
                    _668,
                    _669,
                    _670,
                    _671,
                    _672,
                    _673,
                    _674,
                    _675,
                    _676,
                    _677,
                    _678,
                    _679,
                    _680,
                    _681,
                    _682,
                    _683,
                    _684,
                    _685,
                    _686,
                    _687,
                    _688,
                    _689,
                    _690 };
    assign _655 = _653[31:16];
    assign _656 = { _1498,
                    _655 };
    assign _651 = _649[31:8];
    assign _652 = { _838,
                    _651 };
    assign _647 = _645[31:4];
    assign _648 = { _467,
                    _647 };
    assign _643 = _641[31:2];
    assign _644 = { _491,
                    _643 };
    assign _639 = _637[31:1];
    assign _640 = { _370,
                    _639 };
    assign _635 = _603[31:31];
    assign _634 = _603[30:30];
    assign _633 = _603[29:29];
    assign _632 = _603[28:28];
    assign _631 = _603[27:27];
    assign _630 = _603[26:26];
    assign _629 = _603[25:25];
    assign _628 = _603[24:24];
    assign _627 = _603[23:23];
    assign _626 = _603[22:22];
    assign _625 = _603[21:21];
    assign _624 = _603[20:20];
    assign _623 = _603[19:19];
    assign _622 = _603[18:18];
    assign _621 = _603[17:17];
    assign _620 = _603[16:16];
    assign _619 = _603[15:15];
    assign _618 = _603[14:14];
    assign _617 = _603[13:13];
    assign _616 = _603[12:12];
    assign _615 = _603[11:11];
    assign _614 = _603[10:10];
    assign _613 = _603[9:9];
    assign _612 = _603[8:8];
    assign _611 = _603[7:7];
    assign _610 = _603[6:6];
    assign _609 = _603[5:5];
    assign _608 = _603[4:4];
    assign _607 = _603[3:3];
    assign _606 = _603[2:2];
    assign _605 = _603[1:1];
    assign _604 = _603[0:0];
    assign _636 = { _604,
                    _605,
                    _606,
                    _607,
                    _608,
                    _609,
                    _610,
                    _611,
                    _612,
                    _613,
                    _614,
                    _615,
                    _616,
                    _617,
                    _618,
                    _619,
                    _620,
                    _621,
                    _622,
                    _623,
                    _624,
                    _625,
                    _626,
                    _627,
                    _628,
                    _629,
                    _630,
                    _631,
                    _632,
                    _633,
                    _634,
                    _635 };
    assign _603 = _193 ? _63 : _99;
    assign _637 = shift_a_left ? _636 : _603;
    assign _602 = _597[0:0];
    assign _641 = _602 ? _640 : _637;
    assign _601 = _597[1:1];
    assign _645 = _601 ? _644 : _641;
    assign _600 = _597[2:2];
    assign _649 = _600 ? _648 : _645;
    assign _599 = _597[3:3];
    assign _653 = _599 ? _652 : _649;
    assign _597 = _204[4:0];
    assign _598 = _597[4:4];
    assign _657 = _598 ? _656 : _653;
    assign _595 = 6'b100000;
    assign _596 = _204 == _595;
    assign _658 = _596 ? _114 : _657;
    assign _592 = _101[18:18];
    assign _593 = ~ _592;
    assign _591 = ~ _590;
    assign shift_a_left = _193 ? _593 : _591;
    assign osr_shifted = shift_a_left ? _691 : _658;
    assign isr_new_in = osr_shifted | _881;
    assign _883 = in_shift ? isr_new_in : _63;
    assign _704 = ~ _60;
    assign _210 = _206[5:0];
    assign _207 = 7'b0100000;
    assign _205 = { gnd,
                    _204 };
    assign _713 = ~ in_thr_hit;
    assign in_shift = in_now & _713;
    assign _1466 = in_shift ? isr_cnt_new : _61;
    assign _709 = ~ _60;
    assign push_fire = push_try & _709;
    assign _60 = rx_full;
    assign _165 = word[5:5];
    assign _706 = ~ _165;
    assign _158 = { gnd,
                    _155 };
    assign _155 = _101[24:20];
    assign _157 = _155 == _111;
    assign _160 = _157 ? _595 : _158;
    assign _161 = _61 < _160;
    assign _153 = word[6:6];
    assign _154 = _152 & _153;
    assign push_noop = _154 & _161;
    assign _163 = ~ push_noop;
    assign _151 = _145[5:5];
    assign _150 = attempt & ok;
    assign _152 = _150 & _151;
    assign push_try = _152 & _163;
    assign _707 = push_try & _706;
    assign push_drop = _707 & _60;
    assign push_clr = push_drop | push_fire;
    assign _1465 = in_push | push_clr;
    assign _1468 = _1465 ? _1294 : _1466;
    assign _1469 = out_isr ? _204 : _1468;
    assign isr_cnt_next = mov_isr ? _1294 : _1469;
    assign _1473 = _106 ? _1294 : isr_cnt_next;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            isr_cnt_q <= _1294;
        else
            isr_cnt_q <= _1473;
    end
    assign _61 = isr_cnt_q;
    assign _203 = { gnd,
                    _61 };
    assign _206 = _203 + _205;
    assign _208 = _206 < _207;
    assign _209 = ~ _208;
    assign isr_cnt_new = _209 ? _595 : _210;
    assign _213 = isr_cnt_new < _160;
    assign _214 = ~ _213;
    assign _202 = _101[16:16];
    assign in_thr_hit = _202 & _214;
    assign _62 = gnd;
    assign _195 = word[7:5];
    assign _197 = _195 == _967;
    assign in_lcu = _194 & _197;
    assign lcu_short = in_lcu & _62;
    assign _200 = ~ lcu_short;
    assign _192 = attempt & ok;
    assign _194 = _192 & _193;
    assign in_now = _194 & _200;
    assign _703 = in_now & in_thr_hit;
    assign in_push = _703 & _704;
    assign _712 = in_push | push_clr;
    assign _884 = _712 ? _114 : _883;
    assign _701 = _425 == _961;
    assign out_isr = out_run & _701;
    assign _887 = out_isr ? out_data : _884;
    assign _698 = _433 == _961;
    assign mov_isr = _432 & _698;
    assign isr_next = mov_isr ? mov_data : _887;
    assign _890 = _106 ? _114 : isr_next;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            isr_q <= _114;
        else
            isr_q <= _890;
    end
    assign _63 = isr_q;
    assign _65 = rx_level;
    assign _545 = _65 < _543;
    assign _543 = _69[3:0];
    assign _67 = tx_level;
    assign _544 = _67 < _543;
    assign _69 = execctrl;
    assign _542 = _69[4:4];
    assign status_bit = _542 ? _545 : _544;
    assign _547 = { status_bit,
                    status_bit };
    assign _548 = { _547,
                    _547 };
    assign _549 = { _548,
                    _548 };
    assign _550 = { _549,
                    _549 };
    assign _551 = { _550,
                    _550 };
    assign _70 = _114;
    assign _915 = 32'b00000000000000000000000000000001;
    assign _916 = _71 - _915;
    assign _907 = _905 == _973;
    assign set_y = _904 & _907;
    assign _912 = set_y ? _911 : _71;
    assign _900 = _425 == _973;
    assign out_y = out_run & _900;
    assign _913 = out_y ? out_data : _912;
    assign _897 = _433 == _973;
    assign mov_y = _432 & _897;
    assign _914 = mov_y ? mov_data : _913;
    assign _894 = _377 == _967;
    assign y_dec = _376 & _894;
    assign y_next = y_dec ? _916 : _914;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            y_q <= _114;
        else
            y_q <= y_next;
    end
    assign _71 = y_q;
    assign _936 = _72 - _915;
    assign _910 = word[4:0];
    assign _911 = { _1016,
                    _910 };
    assign _905 = word[7:5];
    assign _930 = _905 == _976;
    assign _903 = _145[9:9];
    assign _902 = attempt & ok;
    assign _904 = _902 & _903;
    assign set_x = _904 & _930;
    assign _932 = set_x ? _911 : _72;
    assign _425 = word[7:5];
    assign _927 = _425 == _976;
    assign out_x = out_run & _927;
    assign _933 = out_x ? out_data : _932;
    assign _924 = _433 == _976;
    assign mov_x = _432 & _924;
    assign _934 = mov_x ? mov_data : _933;
    assign _377 = word[7:5];
    assign _921 = _377 == _973;
    assign x_dec = _376 & _921;
    assign x_next = x_dec ? _936 : _934;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            x_q <= _114;
        else
            x_q <= x_next;
    end
    assign _72 = x_q;
    assign _293 = _291[31:16];
    assign _292 = _291[15:0];
    assign _294 = { _292,
                    _293 };
    assign _289 = _287[31:8];
    assign _288 = _287[7:0];
    assign _290 = { _288,
                    _289 };
    assign _285 = _283[31:4];
    assign _284 = _283[3:0];
    assign _286 = { _284,
                    _285 };
    assign _281 = _279[31:2];
    assign _280 = _279[1:0];
    assign _282 = { _280,
                    _281 };
    assign _277 = in_sel_0[31:1];
    assign _276 = in_sel_0[0:0];
    assign _278 = { _276,
                    _277 };
    assign _74 = in_sel;
    assign _235 = _74[23:0];
    assign _75 = _838;
    assign in_sel_0 = { _75,
                        _235 };
    assign _275 = _270[0:0];
    assign _279 = _275 ? _278 : in_sel_0;
    assign _274 = _270[1:1];
    assign _283 = _274 ? _282 : _279;
    assign _273 = _270[2:2];
    assign _287 = _273 ? _286 : _283;
    assign _272 = _270[3:3];
    assign _291 = _272 ? _290 : _287;
    assign _77 = pinctrl;
    assign _270 = _77[19:15];
    assign _271 = _270[4:4];
    assign _295 = _271 ? _294 : _291;
    assign _540 = word[2:0];
    always @* begin
        case (_540)
        0:
            mov_src_val <= _295;
        1:
            mov_src_val <= _72;
        2:
            mov_src_val <= _71;
        3:
            mov_src_val <= _114;
        4:
            mov_src_val <= _70;
        5:
            mov_src_val <= _551;
        6:
            mov_src_val <= _63;
        default:
            mov_src_val <= _99;
        endcase
    end
    assign _539 = word[4:3];
    always @* begin
        case (_539)
        0:
            mov_data <= mov_src_val;
        1:
            mov_data <= _553;
        2:
            mov_data <= _586;
        default:
            mov_data <= mov_src_val;
        endcase
    end
    assign _588 = mov_osr ? mov_data : _99;
    assign _589 = pull_nb_empty ? _72 : _588;
    assign _693 = out_shift ? osr_shifted : _589;
    assign _508 = ~ _95;
    assign _502 = _498[5:0];
    assign _497 = { gnd,
                    _204 };
    assign _1485 = out_refill_after ? _1294 : osr_cnt_after;
    assign _536 = ~ mov_osr;
    assign _531 = ~ pull_clr;
    assign _525 = ~ _95;
    assign _522 = _97 < _181;
    assign _523 = ~ _522;
    assign _519 = ~ _222;
    assign _520 = _519 | _96;
    assign _517 = ~ forced_act;
    assign vdd = 1'b1;
    assign _79 = step;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            step_q <= gnd;
        else
            step_q <= _79;
    end
    assign _81 = clkdiv_restart;
    assign _83 = clkdiv_frac;
    assign _85 = clkdiv_int;
    assign _87 = rst_n;
    assign _89 = clk;
    clkdiv_dbg
        clkdiv_dbg
        ( .clk(_89),
          .rst_n(_87),
          .int_(_85),
          .frac(_83),
          .restart(_81),
          .phase(_120[25:1]),
          .tick(_120[0:0]) );
    assign _125 = _120[0:0];
    assign _91 = halt;
    assign tick = _91 ? step_q : _125;
    assign _93 = enable;
    assign tick_en = _93 & tick;
    assign _516 = _171 & tick_en;
    assign _518 = _516 & _517;
    assign _521 = _518 & _520;
    assign _524 = _521 & _523;
    assign _526 = _524 & _525;
    assign _532 = _526 & _531;
    assign tx_pop_refill = _532 & _536;
    assign _534 = _433 == _958;
    assign mov_osr = _432 & _534;
    assign _189 = word[5:5];
    assign _528 = ~ _189;
    assign _527 = pull_try & _95;
    assign pull_nb_empty = _527 & _528;
    assign _513 = ~ _95;
    assign _182 = _97 < _181;
    assign _175 = word[6:6];
    assign _183 = _175 & _182;
    assign _173 = _97 == _1294;
    assign _174 = _171 & _173;
    assign _184 = _174 | _183;
    assign pull_noop = _170 & _184;
    assign _186 = ~ pull_noop;
    assign _169 = _145[6:6];
    assign _168 = attempt & ok;
    assign _170 = _168 & _169;
    assign pull_try = _170 & _186;
    assign pull_data = pull_try & _513;
    assign pull_clr = pull_data | pull_nb_empty;
    assign _95 = tx_empty;
    assign _510 = ~ _95;
    assign _96 = gnd;
    assign _227 = ~ _96;
    assign _179 = { gnd,
                    _176 };
    assign _176 = _101[29:25];
    assign _178 = _176 == _111;
    assign _181 = _178 ? _595 : _179;
    assign _223 = _97 < _181;
    assign _224 = ~ _223;
    assign autopull_hit = _171 & _224;
    assign _226 = _222 & autopull_hit;
    assign out_hit = _226 & _227;
    assign out_refill_stall = out_hit & _510;
    assign _1479 = out_refill_stall | pull_clr;
    assign _1480 = _1479 | mov_osr;
    assign _1481 = _1480 | tx_pop_refill;
    assign _1483 = _1481 ? _1294 : _97;
    assign osr_cnt_next = out_shift ? _1485 : _1483;
    assign _1488 = _106 ? _595 : osr_cnt_next;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            osr_cnt_q <= _595;
        else
            osr_cnt_q <= _1488;
    end
    assign _97 = osr_cnt_q;
    assign _496 = { gnd,
                    _97 };
    assign _498 = _496 + _497;
    assign _500 = _498 < _207;
    assign _501 = ~ _500;
    assign osr_cnt_after = _501 ? _595 : _502;
    assign _505 = osr_cnt_after < _181;
    assign _506 = ~ _505;
    assign _171 = _101[17:17];
    assign gnd = 1'b0;
    assign _98 = gnd;
    assign _493 = ~ _98;
    assign out_shift = out_run & _493;
    assign _495 = out_shift & _171;
    assign _507 = _495 & _506;
    assign out_refill_after = _507 & _508;
    assign _512 = out_refill_after | out_refill_stall;
    assign _515 = _512 | pull_data;
    assign _538 = _515 | tx_pop_refill;
    assign osr_next = _538 ? _57 : _693;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            osr_q <= _114;
        else
            osr_q <= osr_next;
    end
    assign _99 = osr_q;
    assign _825 = _193 ? _824 : _99;
    assign _791 = _786[0:0];
    assign _829 = _791 ? _828 : _825;
    assign _790 = _786[1:1];
    assign _833 = _790 ? _832 : _829;
    assign _789 = _786[2:2];
    assign _837 = _789 ? _836 : _833;
    assign _788 = _786[3:3];
    assign _841 = _788 ? _840 : _837;
    assign _786 = _783[4:0];
    assign _787 = _786[4:4];
    assign _845 = _787 ? _844 : _841;
    assign _204 = _145[27:22];
    assign _783 = _595 - _204;
    assign _785 = _783 == _595;
    assign _846 = _785 ? _114 : _845;
    assign _193 = _145[3:3];
    assign shift_b_out = _193 ? _879 : _846;
    assign _101 = shiftctrl;
    assign _590 = _101[19:19];
    assign out_data = _590 ? _885 : shift_b_out;
    assign _1492 = out_data[15:0];
    assign _433 = word[7:5];
    assign _474 = _433 == _967;
    assign _431 = _145[7:7];
    assign _430 = attempt & ok;
    assign _432 = _430 & _431;
    assign mov_exec = _432 & _474;
    assign exec_lo16 = mov_exec ? _1493 : _1492;
    assign _1495 = exec_set ? exec_lo16 : _102;
    assign latch_instr_next = _108 ? _55 : _1495;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            latch_instr_q <= _1498;
        else
            latch_instr_q <= latch_instr_next;
    end
    assign _102 = latch_instr_q;
    assign _104 = imem_word;
    assign word = _109 ? _102 : _104;
    decode
        decode
        ( .instr(word),
          .sideset_count(_142),
          .side_en(_143),
          .bit_count(_145[27:22]),
          .delay(_145[21:17]),
          .side_value(_145[16:12]),
          .side_valid(_145[11:11]),
          .uses_lcu(_145[10:10]),
          .is_set(_145[9:9]),
          .is_irq(_145[8:8]),
          .is_mov(_145[7:7]),
          .is_pull(_145[6:6]),
          .is_push(_145[5:5]),
          .is_out(_145[4:4]),
          .is_in(_145[3:3]),
          .is_wait(_145[2:2]),
          .is_jmp(_145[1:1]),
          .legal(_145[0:0]) );
    assign _146 = _145[0:0];
    assign ok = _146 & _148;
    assign _220 = attempt & ok;
    assign _222 = _220 & _221;
    assign out_run = _222 & _423;
    assign out_exec = out_run & _471;
    assign exec_set = out_exec | mov_exec;
    assign _1501 = exec_set ? vdd : _1500;
    assign _106 = restart;
    assign _1502 = _106 ? gnd : _1501;
    assign _108 = instr_write;
    assign latch_valid_next = _108 ? vdd : _1502;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            latch_valid_q <= gnd;
        else
            latch_valid_q <= latch_valid_next;
    end
    assign _109 = latch_valid_q;
    assign forced_act = _109 & _41;
    assign attempt_latch = forced_act | _135;
    assign attempt = attempt_latch | attempt_imem;
    assign _374 = attempt & ok;
    assign _376 = _374 & _375;
    assign jmp_taken = _376 & jmp_cond_val;
    assign _429 = jmp_taken | out_pc;
    assign pc_write_now = _429 | mov_pc;
    assign pc_next = pc_write_now ? pc_target : _1419;
    always @(posedge _89 or negedge _87) begin
        if (_87 == 0)
            pc_q <= _111;
        else
            pc_q <= pc_next;
    end
    assign shift_a_out = osr_shifted;
    assign pc = pc_q;
    assign lvl_mask = lvl_mask_out;
    assign lvl_val = lvl_val_out;
    assign dir_mask = dir_mask_out;
    assign dir_val = dir_val_out;
    assign irq_set = irq_set_out;
    assign irq_clr = irq_clr_out;
    assign tx_pop = tx_pop_0;
    assign rx_push = rx_push_0;
    assign rx_push_data = rx_push_data_0;
    assign txstall = txstall_0;
    assign rxstall = rxstall_0;
    assign illegal = illegal_0;
    assign x = x_q;
    assign y = y_q;
    assign isr = isr_q;
    assign osr = osr_q;
    assign dbg_cnt = dbg_cnt_0;
    assign exec_stalled = exec_stalled_q;
    assign phase = _121;
    assign lcu_cfg_rd = _114;
    assign lcu_poly_rd = _114;
    assign lcu_rxcfg_rd = _114;
    assign lcu_crc_rd = _70;
    assign lcu_flags = _114;
    assign lcu_stage = _114;
    assign lcu_p = _113;
    assign lcu_t = _112;
    assign lcu_i = _111;

endmodule
module fifo_join (
    host_rx_pop,
    sm_rx_push,
    host_tx_data,
    sm_rx_data,
    rst_n,
    clk,
    join_tx,
    join_rx,
    host_tx_push,
    sm_tx_pop,
    flush,
    tx_head,
    tx_level,
    tx_full,
    tx_empty,
    tx_dropped,
    rx_head,
    rx_level,
    rx_full,
    rx_empty,
    rx_underflow
);

    input host_rx_pop;
    input sm_rx_push;
    input [31:0] host_tx_data;
    input [31:0] sm_rx_data;
    input rst_n;
    input clk;
    input join_tx;
    input join_rx;
    input host_tx_push;
    input sm_tx_pop;
    input flush;
    output [31:0] tx_head;
    output [3:0] tx_level;
    output tx_full;
    output tx_empty;
    output tx_dropped;
    output [31:0] rx_head;
    output [3:0] rx_level;
    output rx_full;
    output rx_empty;
    output rx_underflow;

    wire rx_underflow_0;
    wire [2:0] _64;
    wire [2:0] _56;
    wire [2:0] _57;
    wire _55;
    wire [2:0] _59;
    wire [2:0] _60;
    wire [2:0] _62;
    reg [2:0] rx_rd_q;
    wire [2:0] _5;
    wire [2:0] rx_rd_phys;
    reg [31:0] rx_head_0;
    wire tx_dropped_0;
    wire [2:0] _193;
    wire _194;
    wire _195;
    wire _191;
    wire _192;
    wire word_7_en;
    wire [31:0] _189;
    wire _185;
    wire _186;
    wire [31:0] _187;
    reg [31:0] word_7;
    wire [2:0] _179;
    wire _180;
    wire _181;
    wire _177;
    wire _178;
    wire word_6_en;
    wire _171;
    wire _172;
    wire [31:0] _173;
    reg [31:0] word_6;
    wire [2:0] _165;
    wire _166;
    wire _167;
    wire _163;
    wire _164;
    wire word_5_en;
    wire _157;
    wire _158;
    wire [31:0] _159;
    reg [31:0] word_5;
    wire [2:0] _151;
    wire _152;
    wire _153;
    wire _149;
    wire _150;
    wire word_4_en;
    wire _143;
    wire _144;
    wire [31:0] _145;
    reg [31:0] word_4;
    wire [2:0] _137;
    wire _138;
    wire _139;
    wire _135;
    wire _136;
    wire word_3_en;
    wire _129;
    wire _130;
    wire [31:0] _131;
    reg [31:0] word_3;
    wire [2:0] _123;
    wire _124;
    wire _125;
    wire _121;
    wire _122;
    wire word_2_en;
    wire _115;
    wire _116;
    wire [31:0] _117;
    reg [31:0] word_2;
    wire _110;
    wire _111;
    wire _107;
    wire _108;
    wire word_1_en;
    wire _101;
    wire _102;
    wire [31:0] _103;
    reg [31:0] word_1;
    wire [2:0] rx_base;
    wire [2:0] _204;
    wire [2:0] _52;
    wire [2:0] rx_last;
    wire _202;
    wire [2:0] _206;
    wire [2:0] _207;
    wire [2:0] _209;
    reg [2:0] rx_wr_q;
    wire [2:0] _11;
    wire [2:0] rx_wr_phys;
    wire _96;
    wire _92;
    wire [3:0] _45;
    wire [3:0] _43;
    wire [3:0] _42;
    wire [3:0] _44;
    wire [3:0] rx_cap;
    wire rx_empty_0;
    wire _48;
    wire _13;
    wire rx_pop_ok;
    wire [3:0] _216;
    wire [3:0] _213;
    wire [3:0] _214;
    wire [3:0] _217;
    wire [3:0] _219;
    reg [3:0] rx_level_q;
    wire [3:0] _14;
    wire rx_full_0;
    wire _90;
    wire _16;
    wire _91;
    wire rx_store;
    wire _97;
    wire _88;
    wire _89;
    wire word_0_en;
    wire [31:0] _18;
    wire [31:0] _20;
    wire [2:0] _230;
    wire _228;
    wire [2:0] _232;
    wire [2:0] _233;
    wire [2:0] _235;
    reg [2:0] tx_wr_q;
    wire [2:0] tx_wr_phys;
    wire _82;
    wire _83;
    wire [31:0] _84;
    reg [31:0] word_0;
    wire [2:0] _253;
    wire [2:0] _225;
    wire [2:0] tx_last;
    wire _251;
    wire [2:0] _255;
    wire vdd;
    wire _23;
    wire _25;
    wire [3:0] _244;
    wire _79;
    wire _27;
    wire [3:0] _73;
    wire _29;
    wire [3:0] tx_cap;
    wire tx_full_0;
    wire _77;
    wire _31;
    wire _78;
    wire tx_store;
    wire [3:0] _239;
    wire [3:0] _240;
    wire [3:0] _245;
    wire [3:0] _247;
    reg [3:0] tx_level_q;
    wire [3:0] _32;
    wire tx_empty_0;
    wire _242;
    wire _34;
    wire tx_pop_ok;
    wire [2:0] _256;
    wire _36;
    wire [2:0] _258;
    reg [2:0] tx_rd_q;
    wire [2:0] tx_rd_phys;
    reg [31:0] tx_head_0;
    assign rx_underflow_0 = _13 & rx_empty_0;
    assign _64 = 3'b000;
    assign _56 = 3'b001;
    assign _57 = _5 + _56;
    assign _55 = _5 == rx_last;
    assign _59 = _55 ? _64 : _57;
    assign _60 = rx_pop_ok ? _59 : _5;
    assign _62 = _36 ? _64 : _60;
    always @(posedge _25 or negedge _23) begin
        if (_23 == 0)
            rx_rd_q <= _64;
        else
            rx_rd_q <= _62;
    end
    assign _5 = rx_rd_q;
    assign rx_rd_phys = _5 + rx_base;
    always @* begin
        case (rx_rd_phys)
        0:
            rx_head_0 <= word_0;
        1:
            rx_head_0 <= word_1;
        2:
            rx_head_0 <= word_2;
        3:
            rx_head_0 <= word_3;
        4:
            rx_head_0 <= word_4;
        5:
            rx_head_0 <= word_5;
        6:
            rx_head_0 <= word_6;
        default:
            rx_head_0 <= word_7;
        endcase
    end
    assign tx_dropped_0 = _31 & tx_full_0;
    assign _193 = 3'b111;
    assign _194 = rx_wr_phys == _193;
    assign _195 = rx_store & _194;
    assign _191 = tx_wr_phys == _193;
    assign _192 = tx_store & _191;
    assign word_7_en = _192 | _195;
    assign _189 = 32'b00000000000000000000000000000000;
    assign _185 = tx_wr_phys == _193;
    assign _186 = tx_store & _185;
    assign _187 = _186 ? _18 : _20;
    always @(posedge _25) begin
        if (word_7_en)
            word_7 <= _187;
    end
    assign _179 = 3'b110;
    assign _180 = rx_wr_phys == _179;
    assign _181 = rx_store & _180;
    assign _177 = tx_wr_phys == _179;
    assign _178 = tx_store & _177;
    assign word_6_en = _178 | _181;
    assign _171 = tx_wr_phys == _179;
    assign _172 = tx_store & _171;
    assign _173 = _172 ? _18 : _20;
    always @(posedge _25) begin
        if (word_6_en)
            word_6 <= _173;
    end
    assign _165 = 3'b101;
    assign _166 = rx_wr_phys == _165;
    assign _167 = rx_store & _166;
    assign _163 = tx_wr_phys == _165;
    assign _164 = tx_store & _163;
    assign word_5_en = _164 | _167;
    assign _157 = tx_wr_phys == _165;
    assign _158 = tx_store & _157;
    assign _159 = _158 ? _18 : _20;
    always @(posedge _25) begin
        if (word_5_en)
            word_5 <= _159;
    end
    assign _151 = 3'b100;
    assign _152 = rx_wr_phys == _151;
    assign _153 = rx_store & _152;
    assign _149 = tx_wr_phys == _151;
    assign _150 = tx_store & _149;
    assign word_4_en = _150 | _153;
    assign _143 = tx_wr_phys == _151;
    assign _144 = tx_store & _143;
    assign _145 = _144 ? _18 : _20;
    always @(posedge _25) begin
        if (word_4_en)
            word_4 <= _145;
    end
    assign _137 = 3'b011;
    assign _138 = rx_wr_phys == _137;
    assign _139 = rx_store & _138;
    assign _135 = tx_wr_phys == _137;
    assign _136 = tx_store & _135;
    assign word_3_en = _136 | _139;
    assign _129 = tx_wr_phys == _137;
    assign _130 = tx_store & _129;
    assign _131 = _130 ? _18 : _20;
    always @(posedge _25) begin
        if (word_3_en)
            word_3 <= _131;
    end
    assign _123 = 3'b010;
    assign _124 = rx_wr_phys == _123;
    assign _125 = rx_store & _124;
    assign _121 = tx_wr_phys == _123;
    assign _122 = tx_store & _121;
    assign word_2_en = _122 | _125;
    assign _115 = tx_wr_phys == _123;
    assign _116 = tx_store & _115;
    assign _117 = _116 ? _18 : _20;
    always @(posedge _25) begin
        if (word_2_en)
            word_2 <= _117;
    end
    assign _110 = rx_wr_phys == _56;
    assign _111 = rx_store & _110;
    assign _107 = tx_wr_phys == _56;
    assign _108 = tx_store & _107;
    assign word_1_en = _108 | _111;
    assign _101 = tx_wr_phys == _56;
    assign _102 = tx_store & _101;
    assign _103 = _102 ? _18 : _20;
    always @(posedge _25) begin
        if (word_1_en)
            word_1 <= _103;
    end
    assign rx_base = _29 ? _64 : _151;
    assign _204 = _11 + _56;
    assign _52 = _29 ? _193 : _137;
    assign rx_last = _27 ? _64 : _52;
    assign _202 = _11 == rx_last;
    assign _206 = _202 ? _64 : _204;
    assign _207 = rx_store ? _206 : _11;
    assign _209 = _36 ? _64 : _207;
    always @(posedge _25 or negedge _23) begin
        if (_23 == 0)
            rx_wr_q <= _64;
        else
            rx_wr_q <= _209;
    end
    assign _11 = rx_wr_q;
    assign rx_wr_phys = _11 + rx_base;
    assign _96 = rx_wr_phys == _64;
    assign _92 = ~ _36;
    assign _45 = 4'b0000;
    assign _43 = 4'b1000;
    assign _42 = 4'b0100;
    assign _44 = _29 ? _43 : _42;
    assign rx_cap = _27 ? _45 : _44;
    assign rx_empty_0 = _14 == _45;
    assign _48 = ~ rx_empty_0;
    assign _13 = host_rx_pop;
    assign rx_pop_ok = _13 & _48;
    assign _216 = { _64,
                    rx_pop_ok };
    assign _213 = { _64,
                    rx_store };
    assign _214 = _14 + _213;
    assign _217 = _214 - _216;
    assign _219 = _36 ? _45 : _217;
    always @(posedge _25 or negedge _23) begin
        if (_23 == 0)
            rx_level_q <= _45;
        else
            rx_level_q <= _219;
    end
    assign _14 = rx_level_q;
    assign rx_full_0 = _14 == rx_cap;
    assign _90 = ~ rx_full_0;
    assign _16 = sm_rx_push;
    assign _91 = _16 & _90;
    assign rx_store = _91 & _92;
    assign _97 = rx_store & _96;
    assign _88 = tx_wr_phys == _64;
    assign _89 = tx_store & _88;
    assign word_0_en = _89 | _97;
    assign _18 = host_tx_data;
    assign _20 = sm_rx_data;
    assign _230 = tx_wr_phys + _56;
    assign _228 = tx_wr_phys == tx_last;
    assign _232 = _228 ? _64 : _230;
    assign _233 = tx_store ? _232 : tx_wr_phys;
    assign _235 = _36 ? _64 : _233;
    always @(posedge _25 or negedge _23) begin
        if (_23 == 0)
            tx_wr_q <= _64;
        else
            tx_wr_q <= _235;
    end
    assign tx_wr_phys = tx_wr_q;
    assign _82 = tx_wr_phys == _64;
    assign _83 = tx_store & _82;
    assign _84 = _83 ? _18 : _20;
    always @(posedge _25) begin
        if (word_0_en)
            word_0 <= _84;
    end
    assign _253 = tx_rd_phys + _56;
    assign _225 = _27 ? _193 : _137;
    assign tx_last = _29 ? _64 : _225;
    assign _251 = tx_rd_phys == tx_last;
    assign _255 = _251 ? _64 : _253;
    assign vdd = 1'b1;
    assign _23 = rst_n;
    assign _25 = clk;
    assign _244 = { _64,
                    tx_pop_ok };
    assign _79 = ~ _36;
    assign _27 = join_tx;
    assign _73 = _27 ? _43 : _42;
    assign _29 = join_rx;
    assign tx_cap = _29 ? _45 : _73;
    assign tx_full_0 = _32 == tx_cap;
    assign _77 = ~ tx_full_0;
    assign _31 = host_tx_push;
    assign _78 = _31 & _77;
    assign tx_store = _78 & _79;
    assign _239 = { _64,
                    tx_store };
    assign _240 = _32 + _239;
    assign _245 = _240 - _244;
    assign _247 = _36 ? _45 : _245;
    always @(posedge _25 or negedge _23) begin
        if (_23 == 0)
            tx_level_q <= _45;
        else
            tx_level_q <= _247;
    end
    assign _32 = tx_level_q;
    assign tx_empty_0 = _32 == _45;
    assign _242 = ~ tx_empty_0;
    assign _34 = sm_tx_pop;
    assign tx_pop_ok = _34 & _242;
    assign _256 = tx_pop_ok ? _255 : tx_rd_phys;
    assign _36 = flush;
    assign _258 = _36 ? _64 : _256;
    always @(posedge _25 or negedge _23) begin
        if (_23 == 0)
            tx_rd_q <= _64;
        else
            tx_rd_q <= _258;
    end
    assign tx_rd_phys = tx_rd_q;
    always @* begin
        case (tx_rd_phys)
        0:
            tx_head_0 <= word_0;
        1:
            tx_head_0 <= word_1;
        2:
            tx_head_0 <= word_2;
        3:
            tx_head_0 <= word_3;
        4:
            tx_head_0 <= word_4;
        5:
            tx_head_0 <= word_5;
        6:
            tx_head_0 <= word_6;
        default:
            tx_head_0 <= word_7;
        endcase
    end
    assign tx_head = tx_head_0;
    assign tx_level = _32;
    assign tx_full = tx_full_0;
    assign tx_empty = tx_empty_0;
    assign tx_dropped = tx_dropped_0;
    assign rx_head = rx_head_0;
    assign rx_level = _14;
    assign rx_full = rx_full_0;
    assign rx_empty = rx_empty_0;
    assign rx_underflow = rx_underflow_0;

endmodule
module pio_block (
    dbg_sel,
    fdebug_set,
    fdebug_clear,
    ext3,
    pinctrl3,
    shiftctrl3,
    execctrl3,
    clkdiv3,
    irq_force,
    irq_clear,
    ext1,
    pinctrl1,
    shiftctrl1,
    execctrl1,
    clkdiv1,
    lcu_wdata,
    lcu_reg,
    lcu_write,
    step,
    halt,
    ext0,
    pinctrl0,
    shiftctrl0,
    execctrl0,
    clkdiv0,
    rxf_sm,
    rxf_pop,
    txf_data,
    txf_sm,
    txf_push,
    fifo_flush,
    pins_in,
    sync_bypass,
    imem_addr,
    imem_write,
    imem_data,
    ext2,
    instr_data,
    instr_sm,
    instr_write,
    pinctrl2,
    shiftctrl2,
    execctrl2,
    clkdiv2,
    clkdiv_restart,
    sm_restart,
    sm_enable,
    rst_n,
    clock,
    pins_out,
    pins_oe,
    irq,
    rxf_data,
    fstat,
    flevel,
    fdebug,
    dbg_pc0,
    dbg_pc1,
    dbg_pc2,
    dbg_pc3,
    dbg_x0,
    dbg_x1,
    dbg_x2,
    dbg_x3,
    dbg_y0,
    dbg_y1,
    dbg_y2,
    dbg_y3,
    dbg_isr0,
    dbg_isr1,
    dbg_isr2,
    dbg_isr3,
    dbg_osr0,
    dbg_osr1,
    dbg_osr2,
    dbg_osr3,
    dbg_cnt0,
    dbg_cnt1,
    dbg_cnt2,
    dbg_cnt3,
    dbg_exec_stalled0,
    dbg_exec_stalled1,
    dbg_exec_stalled2,
    dbg_exec_stalled3,
    dbg_phase0,
    dbg_phase1,
    dbg_phase2,
    dbg_phase3,
    dbg_instr0,
    dbg_instr1,
    dbg_instr2,
    dbg_instr3,
    dbg_word0,
    dbg_word1,
    dbg_word2,
    dbg_word3,
    dbg_lcu_flags0,
    dbg_lcu_flags1,
    dbg_lcu_flags2,
    dbg_lcu_flags3,
    dbg_lcu_stage0,
    dbg_lcu_stage1,
    dbg_lcu_stage2,
    dbg_lcu_stage3,
    dbg_lcu_p0,
    dbg_lcu_p1,
    dbg_lcu_p2,
    dbg_lcu_p3,
    dbg_lcu_t0,
    dbg_lcu_t1,
    dbg_lcu_t2,
    dbg_lcu_t3,
    dbg_lcu_i0,
    dbg_lcu_i1,
    dbg_lcu_i2,
    dbg_lcu_i3
);

    input [3:0] dbg_sel;
    input [31:0] fdebug_set;
    input [31:0] fdebug_clear;
    input [31:0] ext3;
    input [31:0] pinctrl3;
    input [31:0] shiftctrl3;
    input [31:0] execctrl3;
    input [31:0] clkdiv3;
    input [7:0] irq_force;
    input [7:0] irq_clear;
    input [31:0] ext1;
    input [31:0] pinctrl1;
    input [31:0] shiftctrl1;
    input [31:0] execctrl1;
    input [31:0] clkdiv1;
    input [31:0] lcu_wdata;
    input [1:0] lcu_reg;
    input [3:0] lcu_write;
    input [3:0] step;
    input [3:0] halt;
    input [31:0] ext0;
    input [31:0] pinctrl0;
    input [31:0] shiftctrl0;
    input [31:0] execctrl0;
    input [31:0] clkdiv0;
    input [1:0] rxf_sm;
    input rxf_pop;
    input [31:0] txf_data;
    input [1:0] txf_sm;
    input txf_push;
    input [3:0] fifo_flush;
    input [31:0] pins_in;
    input [31:0] sync_bypass;
    input [5:0] imem_addr;
    input imem_write;
    input [15:0] imem_data;
    input [31:0] ext2;
    input [15:0] instr_data;
    input [1:0] instr_sm;
    input instr_write;
    input [31:0] pinctrl2;
    input [31:0] shiftctrl2;
    input [31:0] execctrl2;
    input [31:0] clkdiv2;
    input [3:0] clkdiv_restart;
    input [3:0] sm_restart;
    input [3:0] sm_enable;
    input rst_n;
    input clock;
    output [31:0] pins_out;
    output [31:0] pins_oe;
    output [7:0] irq;
    output [31:0] rxf_data;
    output [31:0] fstat;
    output [31:0] flevel;
    output [31:0] fdebug;
    output [4:0] dbg_pc0;
    output [4:0] dbg_pc1;
    output [4:0] dbg_pc2;
    output [4:0] dbg_pc3;
    output [31:0] dbg_x0;
    output [31:0] dbg_x1;
    output [31:0] dbg_x2;
    output [31:0] dbg_x3;
    output [31:0] dbg_y0;
    output [31:0] dbg_y1;
    output [31:0] dbg_y2;
    output [31:0] dbg_y3;
    output [31:0] dbg_isr0;
    output [31:0] dbg_isr1;
    output [31:0] dbg_isr2;
    output [31:0] dbg_isr3;
    output [31:0] dbg_osr0;
    output [31:0] dbg_osr1;
    output [31:0] dbg_osr2;
    output [31:0] dbg_osr3;
    output [31:0] dbg_cnt0;
    output [31:0] dbg_cnt1;
    output [31:0] dbg_cnt2;
    output [31:0] dbg_cnt3;
    output dbg_exec_stalled0;
    output dbg_exec_stalled1;
    output dbg_exec_stalled2;
    output dbg_exec_stalled3;
    output [24:0] dbg_phase0;
    output [24:0] dbg_phase1;
    output [24:0] dbg_phase2;
    output [24:0] dbg_phase3;
    output [15:0] dbg_instr0;
    output [15:0] dbg_instr1;
    output [15:0] dbg_instr2;
    output [15:0] dbg_instr3;
    output [31:0] dbg_word0;
    output [31:0] dbg_word1;
    output [31:0] dbg_word2;
    output [31:0] dbg_word3;
    output [31:0] dbg_lcu_flags0;
    output [31:0] dbg_lcu_flags1;
    output [31:0] dbg_lcu_flags2;
    output [31:0] dbg_lcu_flags3;
    output [31:0] dbg_lcu_stage0;
    output [31:0] dbg_lcu_stage1;
    output [31:0] dbg_lcu_stage2;
    output [31:0] dbg_lcu_stage3;
    output [20:0] dbg_lcu_p0;
    output [20:0] dbg_lcu_p1;
    output [20:0] dbg_lcu_p2;
    output [20:0] dbg_lcu_p3;
    output [16:0] dbg_lcu_t0;
    output [16:0] dbg_lcu_t1;
    output [16:0] dbg_lcu_t2;
    output [16:0] dbg_lcu_t3;
    output [4:0] dbg_lcu_i0;
    output [4:0] dbg_lcu_i1;
    output [4:0] dbg_lcu_i2;
    output [4:0] dbg_lcu_i3;

    wire [4:0] _213;
    wire [4:0] _212;
    wire [4:0] _214;
    wire [4:0] _369;
    wire [4:0] _385;
    wire [4:0] _401;
    wire [16:0] _403;
    wire [16:0] _402;
    wire [16:0] _404;
    wire [16:0] _405;
    wire [16:0] _406;
    wire [16:0] _407;
    wire [20:0] _409;
    wire [20:0] _408;
    wire [20:0] _410;
    wire [20:0] _411;
    wire [20:0] _412;
    wire [20:0] _413;
    wire [31:0] _414;
    wire [31:0] _415;
    wire [31:0] _416;
    wire [31:0] _417;
    wire [31:0] _418;
    wire [31:0] _419;
    wire [31:0] _420;
    wire [31:0] _421;
    wire [31:0] _422;
    wire [31:0] _435;
    wire [31:0] _434;
    wire [31:0] _433;
    wire [31:0] _432;
    wire [15:0] _430;
    wire [31:0] _431;
    wire [26:0] _427;
    wire [31:0] _429;
    wire [30:0] _425;
    wire [31:0] _426;
    reg [31:0] _441;
    wire [31:0] _454;
    wire [31:0] _453;
    wire [31:0] _452;
    wire [31:0] _451;
    wire [31:0] _450;
    wire [31:0] _448;
    wire [31:0] _445;
    reg [31:0] _460;
    wire [31:0] _473;
    wire [31:0] _472;
    wire [31:0] _471;
    wire [31:0] _470;
    wire [31:0] _469;
    wire [31:0] _467;
    wire [31:0] _464;
    wire [3:0] _25;
    reg [31:0] _479;
    wire [15:0] _481;
    wire [15:0] _480;
    wire [15:0] _482;
    wire [24:0] _484;
    wire [24:0] _483;
    wire [24:0] _485;
    wire [24:0] _486;
    wire [24:0] _487;
    wire [24:0] _488;
    wire _490;
    wire _489;
    wire _491;
    wire _424;
    wire _443;
    wire _462;
    wire [31:0] _492;
    wire [31:0] _440;
    wire [31:0] _459;
    wire [31:0] _478;
    wire [31:0] _493;
    wire [31:0] _439;
    wire [31:0] _458;
    wire [31:0] _477;
    wire [31:0] _494;
    wire [31:0] _438;
    wire [31:0] _457;
    wire [31:0] _476;
    wire [31:0] _495;
    wire [31:0] _437;
    wire [31:0] _456;
    wire [31:0] _475;
    wire [31:0] _496;
    wire [31:0] _436;
    wire [31:0] _455;
    wire [31:0] _474;
    wire [4:0] _498;
    wire [4:0] _497;
    wire [4:0] _499;
    wire _582;
    wire _581;
    wire _580;
    wire [4:0] _579;
    wire _578;
    wire _577;
    wire _576;
    wire _574;
    wire _573;
    wire _572;
    wire _570;
    wire _569;
    wire _568;
    wire _567;
    wire _566;
    wire [31:0] _64;
    wire _565;
    wire [31:0] _583;
    wire _562;
    wire _561;
    wire _560;
    wire _558;
    wire _557;
    wire _556;
    wire _554;
    wire _539;
    wire _524;
    wire _508;
    wire _507;
    wire _506;
    wire _505;
    wire _504;
    wire _503;
    wire gnd;
    wire [31:0] _563;
    wire [31:0] _66;
    wire [31:0] _500;
    wire [31:0] _67;
    wire [31:0] _501;
    wire [31:0] _564;
    wire [31:0] _584;
    reg [31:0] fdebug_q;
    wire _618;
    wire _617;
    wire _616;
    wire _615;
    wire _613;
    wire _612;
    wire _611;
    wire _610;
    wire _608;
    wire _607;
    wire _606;
    wire _605;
    wire _603;
    wire _602;
    wire _601;
    wire _600;
    wire _598;
    wire _597;
    wire _596;
    wire _595;
    wire _593;
    wire _592;
    wire _591;
    wire _590;
    wire [7:0] _588;
    wire [31:0] _619;
    wire _627;
    wire _626;
    wire _625;
    wire [31:0] _636;
    wire [31:0] _643;
    wire _629;
    wire [31:0] _645;
    wire [31:0] _640;
    wire _630;
    wire [31:0] _642;
    wire [31:0] _637;
    wire _631;
    wire [31:0] _639;
    reg [31:0] rxf_data_0;
    wire _209;
    wire [31:0] _210;
    wire [5:0] _205;
    wire [25:0] _204;
    wire [31:0] _206;
    wire _199;
    wire _198;
    wire [1:0] _200;
    wire [29:0] _197;
    wire [31:0] _201;
    wire [31:0] _73;
    wire [31:0] _75;
    wire [31:0] _77;
    wire [31:0] _79;
    wire [31:0] _81;
    wire [31:0] _192;
    wire [31:0] _193;
    wire [31:0] _194;
    wire [31:0] _195;
    wire [31:0] _196;
    wire [31:0] _202;
    wire [31:0] _203;
    wire [31:0] _207;
    wire [31:0] _211;
    wire [31:0] _666;
    wire [7:0] _667;
    wire [7:0] _668;
    wire [31:0] _83;
    wire [31:0] _680;
    wire [31:0] _681;
    wire [31:0] _678;
    wire [31:0] _677;
    wire [31:0] _679;
    wire [31:0] _682;
    wire [31:0] _676;
    wire [31:0] _683;
    wire [31:0] _674;
    wire [31:0] _673;
    wire [31:0] _675;
    wire [31:0] _684;
    wire [31:0] _672;
    wire [31:0] _685;
    wire [31:0] _670;
    wire [31:0] _669;
    wire [31:0] _671;
    wire [31:0] _686;
    reg [31:0] pins_oe_q;
    wire [31:0] _85;
    wire [31:0] _701;
    wire [31:0] _702;
    wire [31:0] _699;
    wire [31:0] _698;
    wire [31:0] _700;
    wire [31:0] _703;
    wire [31:0] _697;
    wire [31:0] _704;
    wire [31:0] _695;
    wire [31:0] _694;
    wire [31:0] _696;
    wire [31:0] _705;
    wire [31:0] _693;
    wire [31:0] _706;
    wire [31:0] _691;
    wire _366;
    wire _365;
    wire _364;
    wire _363;
    wire _713;
    wire _714;
    wire _86;
    wire [7:0] _88;
    wire [7:0] _659;
    wire [7:0] _657;
    wire [7:0] _656;
    wire [7:0] _658;
    wire [7:0] _660;
    wire [7:0] _90;
    wire [7:0] _651;
    wire _382;
    wire _381;
    wire _380;
    wire _379;
    wire _717;
    wire _718;
    wire _91;
    wire [3:0] _599;
    wire [3:0] _92;
    wire _634;
    wire _93;
    wire [3:0] _604;
    wire [3:0] _94;
    wire _622;
    wire _95;
    wire [1:0] _534;
    wire _535;
    wire _536;
    wire [31:0] _533;
    wire _532;
    wire _531;
    wire _529;
    wire _530;
    wire _527;
    wire _526;
    wire _525;
    wire [77:0] _538;
    wire [31:0] _719;
    wire [31:0] _96;
    wire [4:0] _447;
    wire [31:0] _98;
    wire _715;
    wire [5:0] _716;
    reg [15:0] _1104;
    wire [15:0] _99;
    wire _377;
    wire _378;
    wire [31:0] _101;
    wire [31:0] _103;
    wire [31:0] _105;
    wire [7:0] _375;
    wire [31:0] _107;
    wire [15:0] _374;
    wire _373;
    wire _372;
    wire _371;
    wire [606:0] _384;
    wire [7:0] _649;
    wire [31:0] _109;
    wire [1:0] _111;
    wire [3:0] _113;
    wire _398;
    wire [3:0] _115;
    wire _397;
    wire [3:0] _117;
    wire _396;
    wire _395;
    wire _1107;
    wire _1108;
    wire _118;
    wire [3:0] _609;
    wire [3:0] _119;
    wire _635;
    wire _120;
    wire [3:0] _614;
    wire [3:0] _121;
    wire _623;
    wire _122;
    wire [1:0] _549;
    wire _550;
    wire _551;
    wire [31:0] _548;
    wire _547;
    wire _546;
    wire _544;
    wire _545;
    wire _542;
    wire _541;
    wire _540;
    wire [77:0] _553;
    wire [31:0] _1109;
    wire [31:0] _123;
    wire [4:0] _466;
    wire [31:0] _125;
    wire _1105;
    wire [5:0] _1106;
    reg [15:0] _1110;
    wire [15:0] _126;
    wire _393;
    wire _394;
    wire [31:0] _128;
    wire [31:0] _130;
    wire [31:0] _132;
    wire [7:0] _391;
    wire [31:0] _134;
    wire [15:0] _390;
    wire _389;
    wire _388;
    wire _387;
    wire [606:0] _400;
    wire [7:0] _648;
    wire [7:0] _650;
    wire [7:0] _652;
    wire [7:0] _653;
    wire [7:0] _654;
    wire [7:0] _655;
    wire [7:0] _661;
    wire [7:0] _662;
    reg [7:0] irq_q;
    wire [7:0] _135;
    wire [3:0] _589;
    wire [3:0] _136;
    wire _633;
    wire _137;
    wire [3:0] _594;
    wire [3:0] _138;
    wire _621;
    wire _139;
    wire [1:0] _519;
    wire [1:0] _141;
    wire _520;
    wire _143;
    wire _521;
    wire [31:0] _518;
    wire _517;
    wire _516;
    wire [31:0] _145;
    wire [1:0] _147;
    wire _514;
    wire _149;
    wire _515;
    wire [3:0] _151;
    wire _512;
    wire _511;
    wire _510;
    wire [77:0] _523;
    wire [31:0] _1111;
    wire [31:0] _152;
    wire _360;
    wire _359;
    wire _358;
    wire _361;
    wire _356;
    wire _355;
    wire _354;
    wire _357;
    wire _352;
    wire _351;
    wire _350;
    wire _353;
    wire _348;
    wire _347;
    wire _346;
    wire _349;
    wire _344;
    wire _343;
    wire _342;
    wire _345;
    wire _340;
    wire _339;
    wire _338;
    wire _341;
    wire _336;
    wire _335;
    wire _334;
    wire _337;
    wire _332;
    wire _331;
    wire _330;
    wire _333;
    wire _328;
    wire _327;
    wire _326;
    wire _329;
    wire _324;
    wire _323;
    wire _322;
    wire _325;
    wire _320;
    wire _319;
    wire _318;
    wire _321;
    wire _316;
    wire _315;
    wire _314;
    wire _317;
    wire _312;
    wire _311;
    wire _310;
    wire _313;
    wire _308;
    wire _307;
    wire _306;
    wire _309;
    wire _304;
    wire _303;
    wire _302;
    wire _305;
    wire _300;
    wire _299;
    wire _298;
    wire _301;
    wire _296;
    wire _295;
    wire _294;
    wire _297;
    wire _292;
    wire _291;
    wire _290;
    wire _293;
    wire _288;
    wire _287;
    wire _286;
    wire _289;
    wire _284;
    wire _283;
    wire _282;
    wire _285;
    wire _280;
    wire _279;
    wire _278;
    wire _281;
    wire _276;
    wire _275;
    wire _274;
    wire _277;
    wire _272;
    wire _271;
    wire _270;
    wire _273;
    wire _268;
    wire _267;
    wire _266;
    wire _269;
    wire _264;
    wire _263;
    wire _262;
    wire _265;
    wire _260;
    wire _259;
    wire _258;
    wire _261;
    wire _256;
    wire _255;
    wire _254;
    wire _257;
    wire _252;
    wire _251;
    wire _250;
    wire _253;
    wire _248;
    wire _247;
    wire _246;
    wire _249;
    wire _244;
    wire _243;
    wire _242;
    wire _245;
    wire _240;
    wire _239;
    wire _238;
    wire _241;
    wire _236;
    wire vdd;
    wire [31:0] _154;
    reg [31:0] in_r1;
    reg [31:0] in_r2;
    reg [31:0] in_r3;
    wire _235;
    wire [31:0] _156;
    wire _224;
    wire _237;
    wire [31:0] in_sel;
    wire [5:0] _1100;
    wire _1101;
    wire _1102;
    reg [15:0] imem_63;
    wire [5:0] _1094;
    wire _1095;
    wire _1096;
    reg [15:0] imem_62;
    wire [5:0] _1088;
    wire _1089;
    wire _1090;
    reg [15:0] imem_61;
    wire [5:0] _1082;
    wire _1083;
    wire _1084;
    reg [15:0] imem_60;
    wire [5:0] _1076;
    wire _1077;
    wire _1078;
    reg [15:0] imem_59;
    wire [5:0] _1070;
    wire _1071;
    wire _1072;
    reg [15:0] imem_58;
    wire [5:0] _1064;
    wire _1065;
    wire _1066;
    reg [15:0] imem_57;
    wire [5:0] _1058;
    wire _1059;
    wire _1060;
    reg [15:0] imem_56;
    wire [5:0] _1052;
    wire _1053;
    wire _1054;
    reg [15:0] imem_55;
    wire [5:0] _1046;
    wire _1047;
    wire _1048;
    reg [15:0] imem_54;
    wire [5:0] _1040;
    wire _1041;
    wire _1042;
    reg [15:0] imem_53;
    wire [5:0] _1034;
    wire _1035;
    wire _1036;
    reg [15:0] imem_52;
    wire [5:0] _1028;
    wire _1029;
    wire _1030;
    reg [15:0] imem_51;
    wire [5:0] _1022;
    wire _1023;
    wire _1024;
    reg [15:0] imem_50;
    wire [5:0] _1016;
    wire _1017;
    wire _1018;
    reg [15:0] imem_49;
    wire [5:0] _1010;
    wire _1011;
    wire _1012;
    reg [15:0] imem_48;
    wire [5:0] _1004;
    wire _1005;
    wire _1006;
    reg [15:0] imem_47;
    wire [5:0] _998;
    wire _999;
    wire _1000;
    reg [15:0] imem_46;
    wire [5:0] _992;
    wire _993;
    wire _994;
    reg [15:0] imem_45;
    wire [5:0] _986;
    wire _987;
    wire _988;
    reg [15:0] imem_44;
    wire [5:0] _980;
    wire _981;
    wire _982;
    reg [15:0] imem_43;
    wire [5:0] _974;
    wire _975;
    wire _976;
    reg [15:0] imem_42;
    wire [5:0] _968;
    wire _969;
    wire _970;
    reg [15:0] imem_41;
    wire [5:0] _962;
    wire _963;
    wire _964;
    reg [15:0] imem_40;
    wire [5:0] _956;
    wire _957;
    wire _958;
    reg [15:0] imem_39;
    wire [5:0] _950;
    wire _951;
    wire _952;
    reg [15:0] imem_38;
    wire [5:0] _944;
    wire _945;
    wire _946;
    reg [15:0] imem_37;
    wire [5:0] _938;
    wire _939;
    wire _940;
    reg [15:0] imem_36;
    wire [5:0] _932;
    wire _933;
    wire _934;
    reg [15:0] imem_35;
    wire [5:0] _926;
    wire _927;
    wire _928;
    reg [15:0] imem_34;
    wire [5:0] _920;
    wire _921;
    wire _922;
    reg [15:0] imem_33;
    wire [5:0] _914;
    wire _915;
    wire _916;
    reg [15:0] imem_32;
    wire [5:0] _908;
    wire _909;
    wire _910;
    reg [15:0] imem_31;
    wire [5:0] _902;
    wire _903;
    wire _904;
    reg [15:0] imem_30;
    wire [5:0] _896;
    wire _897;
    wire _898;
    reg [15:0] imem_29;
    wire [5:0] _890;
    wire _891;
    wire _892;
    reg [15:0] imem_28;
    wire [5:0] _884;
    wire _885;
    wire _886;
    reg [15:0] imem_27;
    wire [5:0] _878;
    wire _879;
    wire _880;
    reg [15:0] imem_26;
    wire [5:0] _872;
    wire _873;
    wire _874;
    reg [15:0] imem_25;
    wire [5:0] _866;
    wire _867;
    wire _868;
    reg [15:0] imem_24;
    wire [5:0] _860;
    wire _861;
    wire _862;
    reg [15:0] imem_23;
    wire [5:0] _854;
    wire _855;
    wire _856;
    reg [15:0] imem_22;
    wire [5:0] _848;
    wire _849;
    wire _850;
    reg [15:0] imem_21;
    wire [5:0] _842;
    wire _843;
    wire _844;
    reg [15:0] imem_20;
    wire [5:0] _836;
    wire _837;
    wire _838;
    reg [15:0] imem_19;
    wire [5:0] _830;
    wire _831;
    wire _832;
    reg [15:0] imem_18;
    wire [5:0] _824;
    wire _825;
    wire _826;
    reg [15:0] imem_17;
    wire [5:0] _818;
    wire _819;
    wire _820;
    reg [15:0] imem_16;
    wire [5:0] _812;
    wire _813;
    wire _814;
    reg [15:0] imem_15;
    wire [5:0] _806;
    wire _807;
    wire _808;
    reg [15:0] imem_14;
    wire [5:0] _800;
    wire _801;
    wire _802;
    reg [15:0] imem_13;
    wire [5:0] _794;
    wire _795;
    wire _796;
    reg [15:0] imem_12;
    wire [5:0] _788;
    wire _789;
    wire _790;
    reg [15:0] imem_11;
    wire [5:0] _782;
    wire _783;
    wire _784;
    reg [15:0] imem_10;
    wire [5:0] _776;
    wire _777;
    wire _778;
    reg [15:0] imem_9;
    wire [5:0] _770;
    wire _771;
    wire _772;
    reg [15:0] imem_8;
    wire [5:0] _764;
    wire _765;
    wire _766;
    reg [15:0] imem_7;
    wire [5:0] _758;
    wire _759;
    wire _760;
    reg [15:0] imem_6;
    wire [5:0] _752;
    wire _753;
    wire _754;
    reg [15:0] imem_5;
    wire [5:0] _746;
    wire _747;
    wire _748;
    reg [15:0] imem_4;
    wire [5:0] _740;
    wire _741;
    wire _742;
    reg [15:0] imem_3;
    wire [5:0] _734;
    wire _735;
    wire _736;
    reg [15:0] imem_2;
    wire [5:0] _728;
    wire _729;
    wire _730;
    reg [15:0] imem_1;
    wire [5:0] _722;
    wire [5:0] imem_write_idx;
    wire _723;
    wire _160;
    wire _724;
    wire [15:0] _162;
    reg [15:0] imem_0;
    wire [4:0] _428;
    wire [31:0] _164;
    wire _711;
    wire [5:0] _712;
    reg [15:0] _1112;
    wire [15:0] _165;
    wire [15:0] _167;
    wire [1:0] _169;
    wire _222;
    wire _171;
    wire _223;
    wire [31:0] _173;
    wire [31:0] _175;
    wire [31:0] _177;
    wire [7:0] _220;
    wire [31:0] _179;
    wire [15:0] _219;
    wire [3:0] _181;
    wire _218;
    wire [3:0] _183;
    wire _217;
    wire [3:0] _185;
    wire _216;
    wire _187;
    wire _189;
    wire [606:0] _368;
    wire [31:0] _690;
    wire [31:0] _692;
    wire [31:0] _707;
    reg [31:0] pins_out_q;
    assign _213 = _211[4:0];
    assign _212 = _211[4:0];
    assign _214 = _212 ^ _213;
    assign _369 = _368[606:602];
    assign _385 = _384[606:602];
    assign _401 = _400[606:602];
    assign _403 = _211[16:0];
    assign _402 = _211[16:0];
    assign _404 = _402 ^ _403;
    assign _405 = _368[601:585];
    assign _406 = _384[601:585];
    assign _407 = _400[601:585];
    assign _409 = _211[20:0];
    assign _408 = _211[20:0];
    assign _410 = _408 ^ _409;
    assign _411 = _368[584:564];
    assign _412 = _384[584:564];
    assign _413 = _400[584:564];
    assign _414 = _211 ^ _211;
    assign _415 = _368[563:532];
    assign _416 = _384[563:532];
    assign _417 = _400[563:532];
    assign _418 = _211 ^ _211;
    assign _419 = _368[531:500];
    assign _420 = _384[531:500];
    assign _421 = _400[531:500];
    assign _422 = 32'b00000000000000000000000000000000;
    assign _435 = _368[499:468];
    assign _434 = _368[467:436];
    assign _433 = _368[435:404];
    assign _432 = _368[403:372];
    assign _430 = 16'b0000000000000000;
    assign _431 = { _430,
                    _165 };
    assign _427 = 27'b000000000000000000000000000;
    assign _429 = { _427,
                    _428 };
    assign _425 = 31'b0000000000000000000000000000000;
    assign _426 = { _424,
                    _425 };
    always @* begin
        case (_25)
        0:
            _441 <= _422;
        1:
            _441 <= _426;
        2:
            _441 <= _422;
        3:
            _441 <= _429;
        4:
            _441 <= _431;
        5:
            _441 <= _422;
        6:
            _441 <= _422;
        7:
            _441 <= _432;
        8:
            _441 <= _433;
        9:
            _441 <= _434;
        10:
            _441 <= _435;
        11:
            _441 <= _436;
        12:
            _441 <= _437;
        13:
            _441 <= _438;
        14:
            _441 <= _439;
        default:
            _441 <= _440;
        endcase
    end
    assign _454 = _384[499:468];
    assign _453 = _384[467:436];
    assign _452 = _384[435:404];
    assign _451 = _384[403:372];
    assign _450 = { _430,
                    _99 };
    assign _448 = { _427,
                    _447 };
    assign _445 = { _443,
                    _425 };
    always @* begin
        case (_25)
        0:
            _460 <= _422;
        1:
            _460 <= _445;
        2:
            _460 <= _422;
        3:
            _460 <= _448;
        4:
            _460 <= _450;
        5:
            _460 <= _422;
        6:
            _460 <= _422;
        7:
            _460 <= _451;
        8:
            _460 <= _452;
        9:
            _460 <= _453;
        10:
            _460 <= _454;
        11:
            _460 <= _455;
        12:
            _460 <= _456;
        13:
            _460 <= _457;
        14:
            _460 <= _458;
        default:
            _460 <= _459;
        endcase
    end
    assign _473 = _400[499:468];
    assign _472 = _400[467:436];
    assign _471 = _400[435:404];
    assign _470 = _400[403:372];
    assign _469 = { _430,
                    _126 };
    assign _467 = { _427,
                    _466 };
    assign _464 = { _462,
                    _425 };
    assign _25 = dbg_sel;
    always @* begin
        case (_25)
        0:
            _479 <= _422;
        1:
            _479 <= _464;
        2:
            _479 <= _422;
        3:
            _479 <= _467;
        4:
            _479 <= _469;
        5:
            _479 <= _422;
        6:
            _479 <= _422;
        7:
            _479 <= _470;
        8:
            _479 <= _471;
        9:
            _479 <= _472;
        10:
            _479 <= _473;
        11:
            _479 <= _474;
        12:
            _479 <= _475;
        13:
            _479 <= _476;
        14:
            _479 <= _477;
        default:
            _479 <= _478;
        endcase
    end
    assign _481 = _211[15:0];
    assign _480 = _211[15:0];
    assign _482 = _480 ^ _481;
    assign _484 = _211[24:0];
    assign _483 = _211[24:0];
    assign _485 = _483 ^ _484;
    assign _486 = _368[371:347];
    assign _487 = _384[371:347];
    assign _488 = _400[371:347];
    assign _490 = _211[0:0];
    assign _489 = _211[0:0];
    assign _491 = _489 ^ _490;
    assign _424 = _368[346:346];
    assign _443 = _384[346:346];
    assign _462 = _400[346:346];
    assign _492 = _211 ^ _211;
    assign _440 = _368[345:314];
    assign _459 = _384[345:314];
    assign _478 = _400[345:314];
    assign _493 = _211 ^ _211;
    assign _439 = _368[313:282];
    assign _458 = _384[313:282];
    assign _477 = _400[313:282];
    assign _494 = _211 ^ _211;
    assign _438 = _368[281:250];
    assign _457 = _384[281:250];
    assign _476 = _400[281:250];
    assign _495 = _211 ^ _211;
    assign _437 = _368[249:218];
    assign _456 = _384[249:218];
    assign _475 = _400[249:218];
    assign _496 = _211 ^ _211;
    assign _436 = _368[217:186];
    assign _455 = _384[217:186];
    assign _474 = _400[217:186];
    assign _498 = _211[4:0];
    assign _497 = _211[4:0];
    assign _499 = _497 ^ _498;
    assign _582 = _64[0:0];
    assign _581 = _64[1:1];
    assign _580 = _64[2:2];
    assign _579 = 5'b00000;
    assign _578 = _64[8:8];
    assign _577 = _64[9:9];
    assign _576 = _64[10:10];
    assign _574 = _64[16:16];
    assign _573 = _64[17:17];
    assign _572 = _64[18:18];
    assign _570 = _64[24:24];
    assign _569 = _64[25:25];
    assign _568 = _64[26:26];
    assign _567 = _64[28:28];
    assign _566 = _64[29:29];
    assign _64 = fdebug_set;
    assign _565 = _64[30:30];
    assign _583 = { gnd,
                    _565,
                    _566,
                    _567,
                    gnd,
                    _568,
                    _569,
                    _570,
                    _579,
                    _572,
                    _573,
                    _574,
                    _579,
                    _576,
                    _577,
                    _578,
                    _579,
                    _580,
                    _581,
                    _582 };
    assign _562 = _400[184:184];
    assign _561 = _384[184:184];
    assign _560 = _368[184:184];
    assign _558 = _553[77:77];
    assign _557 = _538[77:77];
    assign _556 = _523[77:77];
    assign _554 = _553[38:38];
    assign _539 = _538[38:38];
    assign _524 = _523[38:38];
    assign _508 = _400[183:183];
    assign _507 = _384[183:183];
    assign _506 = _368[183:183];
    assign _505 = _400[185:185];
    assign _504 = _384[185:185];
    assign _503 = _368[185:185];
    assign gnd = 1'b0;
    assign _563 = { gnd,
                    _503,
                    _504,
                    _505,
                    gnd,
                    _506,
                    _507,
                    _508,
                    _579,
                    _524,
                    _539,
                    _554,
                    _579,
                    _556,
                    _557,
                    _558,
                    _579,
                    _560,
                    _561,
                    _562 };
    assign _66 = fdebug_clear;
    assign _500 = ~ _66;
    assign _67 = fdebug_q;
    assign _501 = _67 & _500;
    assign _564 = _501 | _563;
    assign _584 = _564 | _583;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            fdebug_q <= _422;
        else
            fdebug_q <= _584;
    end
    assign _618 = _614[0:0];
    assign _617 = _614[1:1];
    assign _616 = _614[2:2];
    assign _615 = _614[3:3];
    assign _613 = _609[0:0];
    assign _612 = _609[1:1];
    assign _611 = _609[2:2];
    assign _610 = _609[3:3];
    assign _608 = _604[0:0];
    assign _607 = _604[1:1];
    assign _606 = _604[2:2];
    assign _605 = _604[3:3];
    assign _603 = _599[0:0];
    assign _602 = _599[1:1];
    assign _601 = _599[2:2];
    assign _600 = _599[3:3];
    assign _598 = _594[0:0];
    assign _597 = _594[1:1];
    assign _596 = _594[2:2];
    assign _595 = _594[3:3];
    assign _593 = _589[0:0];
    assign _592 = _589[1:1];
    assign _591 = _589[2:2];
    assign _590 = _589[3:3];
    assign _588 = 8'b00000000;
    assign _619 = { _588,
                    _590,
                    _591,
                    _592,
                    _593,
                    _595,
                    _596,
                    _597,
                    _598,
                    _600,
                    _601,
                    _602,
                    _603,
                    _605,
                    _606,
                    _607,
                    _608,
                    _610,
                    _611,
                    _612,
                    _613,
                    _615,
                    _616,
                    _617,
                    _618 };
    assign _627 = _553[36:36];
    assign _626 = _538[36:36];
    assign _625 = _523[36:36];
    assign _636 = { _579,
                    _621,
                    _622,
                    _623,
                    _579,
                    _625,
                    _626,
                    _627,
                    _579,
                    _629,
                    _630,
                    _631,
                    _579,
                    _633,
                    _634,
                    _635 };
    assign _643 = _523[70:39];
    assign _629 = _523[76:76];
    assign _645 = _629 ? _422 : _643;
    assign _640 = _538[70:39];
    assign _630 = _538[76:76];
    assign _642 = _630 ? _422 : _640;
    assign _637 = _553[70:39];
    assign _631 = _553[76:76];
    assign _639 = _631 ? _422 : _637;
    always @* begin
        case (_141)
        0:
            rxf_data_0 <= _639;
        1:
            rxf_data_0 <= _642;
        2:
            rxf_data_0 <= _645;
        default:
            rxf_data_0 <= _422;
        endcase
    end
    assign _209 = _113[3:3];
    assign _210 = { _425,
                    _209 };
    assign _205 = { _111,
                    _113 };
    assign _204 = 26'b00000000000000000000000000;
    assign _206 = { _204,
                    _205 };
    assign _199 = _115[3:3];
    assign _198 = _117[3:3];
    assign _200 = { _198,
                    _199 };
    assign _197 = 30'b000000000000000000000000000000;
    assign _201 = { _197,
                    _200 };
    assign _73 = ext3;
    assign _75 = pinctrl3;
    assign _77 = shiftctrl3;
    assign _79 = execctrl3;
    assign _81 = clkdiv3;
    assign _192 = _422 ^ _81;
    assign _193 = _192 ^ _79;
    assign _194 = _193 ^ _77;
    assign _195 = _194 ^ _75;
    assign _196 = _195 ^ _73;
    assign _202 = _196 ^ _201;
    assign _203 = _202 ^ _109;
    assign _207 = _203 ^ _206;
    assign _211 = _207 ^ _210;
    assign _666 = _211 ^ _211;
    assign _667 = _666[7:0];
    assign _668 = irq_q | _667;
    assign _83 = pins_oe_q;
    assign _680 = ~ _677;
    assign _681 = _680 & _83;
    assign _678 = _400[132:101];
    assign _677 = _400[100:69];
    assign _679 = _677 & _678;
    assign _682 = _679 | _681;
    assign _676 = ~ _673;
    assign _683 = _676 & _682;
    assign _674 = _384[132:101];
    assign _673 = _384[100:69];
    assign _675 = _673 & _674;
    assign _684 = _675 | _683;
    assign _672 = ~ _669;
    assign _685 = _672 & _684;
    assign _670 = _368[132:101];
    assign _669 = _368[100:69];
    assign _671 = _669 & _670;
    assign _686 = _671 | _685;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            pins_oe_q <= _422;
        else
            pins_oe_q <= _686;
    end
    assign _85 = pins_out_q;
    assign _701 = ~ _698;
    assign _702 = _701 & _85;
    assign _699 = _400[68:37];
    assign _698 = _400[36:5];
    assign _700 = _698 & _699;
    assign _703 = _700 | _702;
    assign _697 = ~ _694;
    assign _704 = _697 & _703;
    assign _695 = _384[68:37];
    assign _694 = _384[36:5];
    assign _696 = _694 & _695;
    assign _705 = _696 | _704;
    assign _693 = ~ _690;
    assign _706 = _693 & _705;
    assign _691 = _368[68:37];
    assign _366 = _113[2:2];
    assign _365 = _115[2:2];
    assign _364 = _117[2:2];
    assign _363 = _164[0:0];
    assign _713 = imem_write_idx == _712;
    assign _714 = _160 & _713;
    assign _86 = _714;
    assign _88 = irq_force;
    assign _659 = _368[140:133];
    assign _657 = _384[140:133];
    assign _656 = _400[140:133];
    assign _658 = _656 | _657;
    assign _660 = _658 | _659;
    assign _90 = irq_clear;
    assign _651 = _368[148:141];
    assign _382 = _113[1:1];
    assign _381 = _115[1:1];
    assign _380 = _117[1:1];
    assign _379 = _98[0:0];
    assign _717 = imem_write_idx == _716;
    assign _718 = _160 & _717;
    assign _91 = _718;
    assign _599 = _538[74:71];
    assign _92 = _599;
    assign _634 = _538[75:75];
    assign _93 = _634;
    assign _604 = _538[35:32];
    assign _94 = _604;
    assign _622 = _538[37:37];
    assign _95 = _622;
    assign _534 = 2'b01;
    assign _535 = _141 == _534;
    assign _536 = _143 & _535;
    assign _533 = _384[182:151];
    assign _532 = _384[150:150];
    assign _531 = _384[149:149];
    assign _529 = _147 == _534;
    assign _530 = _149 & _529;
    assign _527 = _151[1:1];
    assign _526 = _103[31:31];
    assign _525 = _103[30:30];
    fifo_join
        fifo_join_0
        ( .clk(_189),
          .rst_n(_187),
          .join_tx(_525),
          .join_rx(_526),
          .flush(_527),
          .host_tx_push(_530),
          .host_tx_data(_145),
          .sm_tx_pop(_531),
          .sm_rx_push(_532),
          .sm_rx_data(_533),
          .host_rx_pop(_536),
          .rx_underflow(_538[77:77]),
          .rx_empty(_538[76:76]),
          .rx_full(_538[75:75]),
          .rx_level(_538[74:71]),
          .rx_head(_538[70:39]),
          .tx_dropped(_538[38:38]),
          .tx_empty(_538[37:37]),
          .tx_full(_538[36:36]),
          .tx_level(_538[35:32]),
          .tx_head(_538[31:0]) );
    assign _719 = _538[31:0];
    assign _96 = _719;
    assign _447 = _384[4:0];
    assign _98 = ext1;
    assign _715 = _98[0:0];
    assign _716 = { _715,
                    _447 };
    always @* begin
        case (_716)
        0:
            _1104 <= imem_0;
        1:
            _1104 <= imem_1;
        2:
            _1104 <= imem_2;
        3:
            _1104 <= imem_3;
        4:
            _1104 <= imem_4;
        5:
            _1104 <= imem_5;
        6:
            _1104 <= imem_6;
        7:
            _1104 <= imem_7;
        8:
            _1104 <= imem_8;
        9:
            _1104 <= imem_9;
        10:
            _1104 <= imem_10;
        11:
            _1104 <= imem_11;
        12:
            _1104 <= imem_12;
        13:
            _1104 <= imem_13;
        14:
            _1104 <= imem_14;
        15:
            _1104 <= imem_15;
        16:
            _1104 <= imem_16;
        17:
            _1104 <= imem_17;
        18:
            _1104 <= imem_18;
        19:
            _1104 <= imem_19;
        20:
            _1104 <= imem_20;
        21:
            _1104 <= imem_21;
        22:
            _1104 <= imem_22;
        23:
            _1104 <= imem_23;
        24:
            _1104 <= imem_24;
        25:
            _1104 <= imem_25;
        26:
            _1104 <= imem_26;
        27:
            _1104 <= imem_27;
        28:
            _1104 <= imem_28;
        29:
            _1104 <= imem_29;
        30:
            _1104 <= imem_30;
        31:
            _1104 <= imem_31;
        32:
            _1104 <= imem_32;
        33:
            _1104 <= imem_33;
        34:
            _1104 <= imem_34;
        35:
            _1104 <= imem_35;
        36:
            _1104 <= imem_36;
        37:
            _1104 <= imem_37;
        38:
            _1104 <= imem_38;
        39:
            _1104 <= imem_39;
        40:
            _1104 <= imem_40;
        41:
            _1104 <= imem_41;
        42:
            _1104 <= imem_42;
        43:
            _1104 <= imem_43;
        44:
            _1104 <= imem_44;
        45:
            _1104 <= imem_45;
        46:
            _1104 <= imem_46;
        47:
            _1104 <= imem_47;
        48:
            _1104 <= imem_48;
        49:
            _1104 <= imem_49;
        50:
            _1104 <= imem_50;
        51:
            _1104 <= imem_51;
        52:
            _1104 <= imem_52;
        53:
            _1104 <= imem_53;
        54:
            _1104 <= imem_54;
        55:
            _1104 <= imem_55;
        56:
            _1104 <= imem_56;
        57:
            _1104 <= imem_57;
        58:
            _1104 <= imem_58;
        59:
            _1104 <= imem_59;
        60:
            _1104 <= imem_60;
        61:
            _1104 <= imem_61;
        62:
            _1104 <= imem_62;
        default:
            _1104 <= imem_63;
        endcase
    end
    assign _99 = _1104;
    assign _377 = _169 == _534;
    assign _378 = _171 & _377;
    assign _101 = pinctrl1;
    assign _103 = shiftctrl1;
    assign _105 = execctrl1;
    assign _375 = _107[15:8];
    assign _107 = clkdiv1;
    assign _374 = _107[31:16];
    assign _373 = _181[1:1];
    assign _372 = _183[1:1];
    assign _371 = _185[1:1];
    sm
        sm_0
        ( .clk(_189),
          .rst_n(_187),
          .sm_num(_534),
          .enable(_371),
          .restart(_372),
          .clkdiv_restart(_373),
          .clkdiv_int(_374),
          .clkdiv_frac(_375),
          .execctrl(_105),
          .shiftctrl(_103),
          .pinctrl(_101),
          .instr_write(_378),
          .instr_data(_167),
          .imem_word(_99),
          .in_sel(in_sel),
          .tx_head(_96),
          .tx_empty(_95),
          .tx_level(_94),
          .rx_full(_93),
          .rx_level(_92),
          .irq_q(_135),
          .imem_abandon(_91),
          .page(_379),
          .halt(_380),
          .step(_381),
          .lcu_wr(_382),
          .lcu_reg(_111),
          .lcu_wdata(_109),
          .lcu_i(_384[606:602]),
          .lcu_t(_384[601:585]),
          .lcu_p(_384[584:564]),
          .lcu_stage(_384[563:532]),
          .lcu_flags(_384[531:500]),
          .lcu_crc_rd(_384[499:468]),
          .lcu_rxcfg_rd(_384[467:436]),
          .lcu_poly_rd(_384[435:404]),
          .lcu_cfg_rd(_384[403:372]),
          .phase(_384[371:347]),
          .exec_stalled(_384[346:346]),
          .dbg_cnt(_384[345:314]),
          .osr(_384[313:282]),
          .isr(_384[281:250]),
          .y(_384[249:218]),
          .x(_384[217:186]),
          .illegal(_384[185:185]),
          .rxstall(_384[184:184]),
          .txstall(_384[183:183]),
          .rx_push_data(_384[182:151]),
          .rx_push(_384[150:150]),
          .tx_pop(_384[149:149]),
          .irq_clr(_384[148:141]),
          .irq_set(_384[140:133]),
          .dir_val(_384[132:101]),
          .dir_mask(_384[100:69]),
          .lvl_val(_384[68:37]),
          .lvl_mask(_384[36:5]),
          .pc(_384[4:0]) );
    assign _649 = _384[148:141];
    assign _109 = lcu_wdata;
    assign _111 = lcu_reg;
    assign _113 = lcu_write;
    assign _398 = _113[0:0];
    assign _115 = step;
    assign _397 = _115[0:0];
    assign _117 = halt;
    assign _396 = _117[0:0];
    assign _395 = _125[0:0];
    assign _1107 = imem_write_idx == _1106;
    assign _1108 = _160 & _1107;
    assign _118 = _1108;
    assign _609 = _553[74:71];
    assign _119 = _609;
    assign _635 = _553[75:75];
    assign _120 = _635;
    assign _614 = _553[35:32];
    assign _121 = _614;
    assign _623 = _553[37:37];
    assign _122 = _623;
    assign _549 = 2'b00;
    assign _550 = _141 == _549;
    assign _551 = _143 & _550;
    assign _548 = _400[182:151];
    assign _547 = _400[150:150];
    assign _546 = _400[149:149];
    assign _544 = _147 == _549;
    assign _545 = _149 & _544;
    assign _542 = _151[0:0];
    assign _541 = _130[31:31];
    assign _540 = _130[30:30];
    fifo_join
        fifo_join
        ( .clk(_189),
          .rst_n(_187),
          .join_tx(_540),
          .join_rx(_541),
          .flush(_542),
          .host_tx_push(_545),
          .host_tx_data(_145),
          .sm_tx_pop(_546),
          .sm_rx_push(_547),
          .sm_rx_data(_548),
          .host_rx_pop(_551),
          .rx_underflow(_553[77:77]),
          .rx_empty(_553[76:76]),
          .rx_full(_553[75:75]),
          .rx_level(_553[74:71]),
          .rx_head(_553[70:39]),
          .tx_dropped(_553[38:38]),
          .tx_empty(_553[37:37]),
          .tx_full(_553[36:36]),
          .tx_level(_553[35:32]),
          .tx_head(_553[31:0]) );
    assign _1109 = _553[31:0];
    assign _123 = _1109;
    assign _466 = _400[4:0];
    assign _125 = ext0;
    assign _1105 = _125[0:0];
    assign _1106 = { _1105,
                     _466 };
    always @* begin
        case (_1106)
        0:
            _1110 <= imem_0;
        1:
            _1110 <= imem_1;
        2:
            _1110 <= imem_2;
        3:
            _1110 <= imem_3;
        4:
            _1110 <= imem_4;
        5:
            _1110 <= imem_5;
        6:
            _1110 <= imem_6;
        7:
            _1110 <= imem_7;
        8:
            _1110 <= imem_8;
        9:
            _1110 <= imem_9;
        10:
            _1110 <= imem_10;
        11:
            _1110 <= imem_11;
        12:
            _1110 <= imem_12;
        13:
            _1110 <= imem_13;
        14:
            _1110 <= imem_14;
        15:
            _1110 <= imem_15;
        16:
            _1110 <= imem_16;
        17:
            _1110 <= imem_17;
        18:
            _1110 <= imem_18;
        19:
            _1110 <= imem_19;
        20:
            _1110 <= imem_20;
        21:
            _1110 <= imem_21;
        22:
            _1110 <= imem_22;
        23:
            _1110 <= imem_23;
        24:
            _1110 <= imem_24;
        25:
            _1110 <= imem_25;
        26:
            _1110 <= imem_26;
        27:
            _1110 <= imem_27;
        28:
            _1110 <= imem_28;
        29:
            _1110 <= imem_29;
        30:
            _1110 <= imem_30;
        31:
            _1110 <= imem_31;
        32:
            _1110 <= imem_32;
        33:
            _1110 <= imem_33;
        34:
            _1110 <= imem_34;
        35:
            _1110 <= imem_35;
        36:
            _1110 <= imem_36;
        37:
            _1110 <= imem_37;
        38:
            _1110 <= imem_38;
        39:
            _1110 <= imem_39;
        40:
            _1110 <= imem_40;
        41:
            _1110 <= imem_41;
        42:
            _1110 <= imem_42;
        43:
            _1110 <= imem_43;
        44:
            _1110 <= imem_44;
        45:
            _1110 <= imem_45;
        46:
            _1110 <= imem_46;
        47:
            _1110 <= imem_47;
        48:
            _1110 <= imem_48;
        49:
            _1110 <= imem_49;
        50:
            _1110 <= imem_50;
        51:
            _1110 <= imem_51;
        52:
            _1110 <= imem_52;
        53:
            _1110 <= imem_53;
        54:
            _1110 <= imem_54;
        55:
            _1110 <= imem_55;
        56:
            _1110 <= imem_56;
        57:
            _1110 <= imem_57;
        58:
            _1110 <= imem_58;
        59:
            _1110 <= imem_59;
        60:
            _1110 <= imem_60;
        61:
            _1110 <= imem_61;
        62:
            _1110 <= imem_62;
        default:
            _1110 <= imem_63;
        endcase
    end
    assign _126 = _1110;
    assign _393 = _169 == _549;
    assign _394 = _171 & _393;
    assign _128 = pinctrl0;
    assign _130 = shiftctrl0;
    assign _132 = execctrl0;
    assign _391 = _134[15:8];
    assign _134 = clkdiv0;
    assign _390 = _134[31:16];
    assign _389 = _181[0:0];
    assign _388 = _183[0:0];
    assign _387 = _185[0:0];
    sm
        sm
        ( .clk(_189),
          .rst_n(_187),
          .sm_num(_549),
          .enable(_387),
          .restart(_388),
          .clkdiv_restart(_389),
          .clkdiv_int(_390),
          .clkdiv_frac(_391),
          .execctrl(_132),
          .shiftctrl(_130),
          .pinctrl(_128),
          .instr_write(_394),
          .instr_data(_167),
          .imem_word(_126),
          .in_sel(in_sel),
          .tx_head(_123),
          .tx_empty(_122),
          .tx_level(_121),
          .rx_full(_120),
          .rx_level(_119),
          .irq_q(_135),
          .imem_abandon(_118),
          .page(_395),
          .halt(_396),
          .step(_397),
          .lcu_wr(_398),
          .lcu_reg(_111),
          .lcu_wdata(_109),
          .lcu_i(_400[606:602]),
          .lcu_t(_400[601:585]),
          .lcu_p(_400[584:564]),
          .lcu_stage(_400[563:532]),
          .lcu_flags(_400[531:500]),
          .lcu_crc_rd(_400[499:468]),
          .lcu_rxcfg_rd(_400[467:436]),
          .lcu_poly_rd(_400[435:404]),
          .lcu_cfg_rd(_400[403:372]),
          .phase(_400[371:347]),
          .exec_stalled(_400[346:346]),
          .dbg_cnt(_400[345:314]),
          .osr(_400[313:282]),
          .isr(_400[281:250]),
          .y(_400[249:218]),
          .x(_400[217:186]),
          .illegal(_400[185:185]),
          .rxstall(_400[184:184]),
          .txstall(_400[183:183]),
          .rx_push_data(_400[182:151]),
          .rx_push(_400[150:150]),
          .tx_pop(_400[149:149]),
          .irq_clr(_400[148:141]),
          .irq_set(_400[140:133]),
          .dir_val(_400[132:101]),
          .dir_mask(_400[100:69]),
          .lvl_val(_400[68:37]),
          .lvl_mask(_400[36:5]),
          .pc(_400[4:0]) );
    assign _648 = _400[148:141];
    assign _650 = _648 | _649;
    assign _652 = _650 | _651;
    assign _653 = _652 | _90;
    assign _654 = ~ _653;
    assign _655 = _135 & _654;
    assign _661 = _655 | _660;
    assign _662 = _661 | _88;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            irq_q <= _588;
        else
            irq_q <= _662;
    end
    assign _135 = irq_q;
    assign _589 = _523[74:71];
    assign _136 = _589;
    assign _633 = _523[75:75];
    assign _137 = _633;
    assign _594 = _523[35:32];
    assign _138 = _594;
    assign _621 = _523[37:37];
    assign _139 = _621;
    assign _519 = 2'b10;
    assign _141 = rxf_sm;
    assign _520 = _141 == _519;
    assign _143 = rxf_pop;
    assign _521 = _143 & _520;
    assign _518 = _368[182:151];
    assign _517 = _368[150:150];
    assign _516 = _368[149:149];
    assign _145 = txf_data;
    assign _147 = txf_sm;
    assign _514 = _147 == _519;
    assign _149 = txf_push;
    assign _515 = _149 & _514;
    assign _151 = fifo_flush;
    assign _512 = _151[2:2];
    assign _511 = _175[31:31];
    assign _510 = _175[30:30];
    fifo_join
        fifo_join_1
        ( .clk(_189),
          .rst_n(_187),
          .join_tx(_510),
          .join_rx(_511),
          .flush(_512),
          .host_tx_push(_515),
          .host_tx_data(_145),
          .sm_tx_pop(_516),
          .sm_rx_push(_517),
          .sm_rx_data(_518),
          .host_rx_pop(_521),
          .rx_underflow(_523[77:77]),
          .rx_empty(_523[76:76]),
          .rx_full(_523[75:75]),
          .rx_level(_523[74:71]),
          .rx_head(_523[70:39]),
          .tx_dropped(_523[38:38]),
          .tx_empty(_523[37:37]),
          .tx_full(_523[36:36]),
          .tx_level(_523[35:32]),
          .tx_head(_523[31:0]) );
    assign _1111 = _523[31:0];
    assign _152 = _1111;
    assign _360 = in_r1[0:0];
    assign _359 = in_r3[0:0];
    assign _358 = _156[0:0];
    assign _361 = _358 ? _360 : _359;
    assign _356 = in_r1[1:1];
    assign _355 = in_r3[1:1];
    assign _354 = _156[1:1];
    assign _357 = _354 ? _356 : _355;
    assign _352 = in_r1[2:2];
    assign _351 = in_r3[2:2];
    assign _350 = _156[2:2];
    assign _353 = _350 ? _352 : _351;
    assign _348 = in_r1[3:3];
    assign _347 = in_r3[3:3];
    assign _346 = _156[3:3];
    assign _349 = _346 ? _348 : _347;
    assign _344 = in_r1[4:4];
    assign _343 = in_r3[4:4];
    assign _342 = _156[4:4];
    assign _345 = _342 ? _344 : _343;
    assign _340 = in_r1[5:5];
    assign _339 = in_r3[5:5];
    assign _338 = _156[5:5];
    assign _341 = _338 ? _340 : _339;
    assign _336 = in_r1[6:6];
    assign _335 = in_r3[6:6];
    assign _334 = _156[6:6];
    assign _337 = _334 ? _336 : _335;
    assign _332 = in_r1[7:7];
    assign _331 = in_r3[7:7];
    assign _330 = _156[7:7];
    assign _333 = _330 ? _332 : _331;
    assign _328 = in_r1[8:8];
    assign _327 = in_r3[8:8];
    assign _326 = _156[8:8];
    assign _329 = _326 ? _328 : _327;
    assign _324 = in_r1[9:9];
    assign _323 = in_r3[9:9];
    assign _322 = _156[9:9];
    assign _325 = _322 ? _324 : _323;
    assign _320 = in_r1[10:10];
    assign _319 = in_r3[10:10];
    assign _318 = _156[10:10];
    assign _321 = _318 ? _320 : _319;
    assign _316 = in_r1[11:11];
    assign _315 = in_r3[11:11];
    assign _314 = _156[11:11];
    assign _317 = _314 ? _316 : _315;
    assign _312 = in_r1[12:12];
    assign _311 = in_r3[12:12];
    assign _310 = _156[12:12];
    assign _313 = _310 ? _312 : _311;
    assign _308 = in_r1[13:13];
    assign _307 = in_r3[13:13];
    assign _306 = _156[13:13];
    assign _309 = _306 ? _308 : _307;
    assign _304 = in_r1[14:14];
    assign _303 = in_r3[14:14];
    assign _302 = _156[14:14];
    assign _305 = _302 ? _304 : _303;
    assign _300 = in_r1[15:15];
    assign _299 = in_r3[15:15];
    assign _298 = _156[15:15];
    assign _301 = _298 ? _300 : _299;
    assign _296 = in_r1[16:16];
    assign _295 = in_r3[16:16];
    assign _294 = _156[16:16];
    assign _297 = _294 ? _296 : _295;
    assign _292 = in_r1[17:17];
    assign _291 = in_r3[17:17];
    assign _290 = _156[17:17];
    assign _293 = _290 ? _292 : _291;
    assign _288 = in_r1[18:18];
    assign _287 = in_r3[18:18];
    assign _286 = _156[18:18];
    assign _289 = _286 ? _288 : _287;
    assign _284 = in_r1[19:19];
    assign _283 = in_r3[19:19];
    assign _282 = _156[19:19];
    assign _285 = _282 ? _284 : _283;
    assign _280 = in_r1[20:20];
    assign _279 = in_r3[20:20];
    assign _278 = _156[20:20];
    assign _281 = _278 ? _280 : _279;
    assign _276 = in_r1[21:21];
    assign _275 = in_r3[21:21];
    assign _274 = _156[21:21];
    assign _277 = _274 ? _276 : _275;
    assign _272 = in_r1[22:22];
    assign _271 = in_r3[22:22];
    assign _270 = _156[22:22];
    assign _273 = _270 ? _272 : _271;
    assign _268 = in_r1[23:23];
    assign _267 = in_r3[23:23];
    assign _266 = _156[23:23];
    assign _269 = _266 ? _268 : _267;
    assign _264 = in_r1[24:24];
    assign _263 = in_r3[24:24];
    assign _262 = _156[24:24];
    assign _265 = _262 ? _264 : _263;
    assign _260 = in_r1[25:25];
    assign _259 = in_r3[25:25];
    assign _258 = _156[25:25];
    assign _261 = _258 ? _260 : _259;
    assign _256 = in_r1[26:26];
    assign _255 = in_r3[26:26];
    assign _254 = _156[26:26];
    assign _257 = _254 ? _256 : _255;
    assign _252 = in_r1[27:27];
    assign _251 = in_r3[27:27];
    assign _250 = _156[27:27];
    assign _253 = _250 ? _252 : _251;
    assign _248 = in_r1[28:28];
    assign _247 = in_r3[28:28];
    assign _246 = _156[28:28];
    assign _249 = _246 ? _248 : _247;
    assign _244 = in_r1[29:29];
    assign _243 = in_r3[29:29];
    assign _242 = _156[29:29];
    assign _245 = _242 ? _244 : _243;
    assign _240 = in_r1[30:30];
    assign _239 = in_r3[30:30];
    assign _238 = _156[30:30];
    assign _241 = _238 ? _240 : _239;
    assign _236 = in_r1[31:31];
    assign vdd = 1'b1;
    assign _154 = pins_in;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            in_r1 <= _422;
        else
            in_r1 <= _154;
    end
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            in_r2 <= _422;
        else
            in_r2 <= in_r1;
    end
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            in_r3 <= _422;
        else
            in_r3 <= in_r2;
    end
    assign _235 = in_r3[31:31];
    assign _156 = sync_bypass;
    assign _224 = _156[31:31];
    assign _237 = _224 ? _236 : _235;
    assign in_sel = { _237,
                      _241,
                      _245,
                      _249,
                      _253,
                      _257,
                      _261,
                      _265,
                      _269,
                      _273,
                      _277,
                      _281,
                      _285,
                      _289,
                      _293,
                      _297,
                      _301,
                      _305,
                      _309,
                      _313,
                      _317,
                      _321,
                      _325,
                      _329,
                      _333,
                      _337,
                      _341,
                      _345,
                      _349,
                      _353,
                      _357,
                      _361 };
    assign _1100 = 6'b111111;
    assign _1101 = imem_write_idx == _1100;
    assign _1102 = _160 & _1101;
    always @(posedge _189) begin
        if (_1102)
            imem_63 <= _162;
    end
    assign _1094 = 6'b111110;
    assign _1095 = imem_write_idx == _1094;
    assign _1096 = _160 & _1095;
    always @(posedge _189) begin
        if (_1096)
            imem_62 <= _162;
    end
    assign _1088 = 6'b111101;
    assign _1089 = imem_write_idx == _1088;
    assign _1090 = _160 & _1089;
    always @(posedge _189) begin
        if (_1090)
            imem_61 <= _162;
    end
    assign _1082 = 6'b111100;
    assign _1083 = imem_write_idx == _1082;
    assign _1084 = _160 & _1083;
    always @(posedge _189) begin
        if (_1084)
            imem_60 <= _162;
    end
    assign _1076 = 6'b111011;
    assign _1077 = imem_write_idx == _1076;
    assign _1078 = _160 & _1077;
    always @(posedge _189) begin
        if (_1078)
            imem_59 <= _162;
    end
    assign _1070 = 6'b111010;
    assign _1071 = imem_write_idx == _1070;
    assign _1072 = _160 & _1071;
    always @(posedge _189) begin
        if (_1072)
            imem_58 <= _162;
    end
    assign _1064 = 6'b111001;
    assign _1065 = imem_write_idx == _1064;
    assign _1066 = _160 & _1065;
    always @(posedge _189) begin
        if (_1066)
            imem_57 <= _162;
    end
    assign _1058 = 6'b111000;
    assign _1059 = imem_write_idx == _1058;
    assign _1060 = _160 & _1059;
    always @(posedge _189) begin
        if (_1060)
            imem_56 <= _162;
    end
    assign _1052 = 6'b110111;
    assign _1053 = imem_write_idx == _1052;
    assign _1054 = _160 & _1053;
    always @(posedge _189) begin
        if (_1054)
            imem_55 <= _162;
    end
    assign _1046 = 6'b110110;
    assign _1047 = imem_write_idx == _1046;
    assign _1048 = _160 & _1047;
    always @(posedge _189) begin
        if (_1048)
            imem_54 <= _162;
    end
    assign _1040 = 6'b110101;
    assign _1041 = imem_write_idx == _1040;
    assign _1042 = _160 & _1041;
    always @(posedge _189) begin
        if (_1042)
            imem_53 <= _162;
    end
    assign _1034 = 6'b110100;
    assign _1035 = imem_write_idx == _1034;
    assign _1036 = _160 & _1035;
    always @(posedge _189) begin
        if (_1036)
            imem_52 <= _162;
    end
    assign _1028 = 6'b110011;
    assign _1029 = imem_write_idx == _1028;
    assign _1030 = _160 & _1029;
    always @(posedge _189) begin
        if (_1030)
            imem_51 <= _162;
    end
    assign _1022 = 6'b110010;
    assign _1023 = imem_write_idx == _1022;
    assign _1024 = _160 & _1023;
    always @(posedge _189) begin
        if (_1024)
            imem_50 <= _162;
    end
    assign _1016 = 6'b110001;
    assign _1017 = imem_write_idx == _1016;
    assign _1018 = _160 & _1017;
    always @(posedge _189) begin
        if (_1018)
            imem_49 <= _162;
    end
    assign _1010 = 6'b110000;
    assign _1011 = imem_write_idx == _1010;
    assign _1012 = _160 & _1011;
    always @(posedge _189) begin
        if (_1012)
            imem_48 <= _162;
    end
    assign _1004 = 6'b101111;
    assign _1005 = imem_write_idx == _1004;
    assign _1006 = _160 & _1005;
    always @(posedge _189) begin
        if (_1006)
            imem_47 <= _162;
    end
    assign _998 = 6'b101110;
    assign _999 = imem_write_idx == _998;
    assign _1000 = _160 & _999;
    always @(posedge _189) begin
        if (_1000)
            imem_46 <= _162;
    end
    assign _992 = 6'b101101;
    assign _993 = imem_write_idx == _992;
    assign _994 = _160 & _993;
    always @(posedge _189) begin
        if (_994)
            imem_45 <= _162;
    end
    assign _986 = 6'b101100;
    assign _987 = imem_write_idx == _986;
    assign _988 = _160 & _987;
    always @(posedge _189) begin
        if (_988)
            imem_44 <= _162;
    end
    assign _980 = 6'b101011;
    assign _981 = imem_write_idx == _980;
    assign _982 = _160 & _981;
    always @(posedge _189) begin
        if (_982)
            imem_43 <= _162;
    end
    assign _974 = 6'b101010;
    assign _975 = imem_write_idx == _974;
    assign _976 = _160 & _975;
    always @(posedge _189) begin
        if (_976)
            imem_42 <= _162;
    end
    assign _968 = 6'b101001;
    assign _969 = imem_write_idx == _968;
    assign _970 = _160 & _969;
    always @(posedge _189) begin
        if (_970)
            imem_41 <= _162;
    end
    assign _962 = 6'b101000;
    assign _963 = imem_write_idx == _962;
    assign _964 = _160 & _963;
    always @(posedge _189) begin
        if (_964)
            imem_40 <= _162;
    end
    assign _956 = 6'b100111;
    assign _957 = imem_write_idx == _956;
    assign _958 = _160 & _957;
    always @(posedge _189) begin
        if (_958)
            imem_39 <= _162;
    end
    assign _950 = 6'b100110;
    assign _951 = imem_write_idx == _950;
    assign _952 = _160 & _951;
    always @(posedge _189) begin
        if (_952)
            imem_38 <= _162;
    end
    assign _944 = 6'b100101;
    assign _945 = imem_write_idx == _944;
    assign _946 = _160 & _945;
    always @(posedge _189) begin
        if (_946)
            imem_37 <= _162;
    end
    assign _938 = 6'b100100;
    assign _939 = imem_write_idx == _938;
    assign _940 = _160 & _939;
    always @(posedge _189) begin
        if (_940)
            imem_36 <= _162;
    end
    assign _932 = 6'b100011;
    assign _933 = imem_write_idx == _932;
    assign _934 = _160 & _933;
    always @(posedge _189) begin
        if (_934)
            imem_35 <= _162;
    end
    assign _926 = 6'b100010;
    assign _927 = imem_write_idx == _926;
    assign _928 = _160 & _927;
    always @(posedge _189) begin
        if (_928)
            imem_34 <= _162;
    end
    assign _920 = 6'b100001;
    assign _921 = imem_write_idx == _920;
    assign _922 = _160 & _921;
    always @(posedge _189) begin
        if (_922)
            imem_33 <= _162;
    end
    assign _914 = 6'b100000;
    assign _915 = imem_write_idx == _914;
    assign _916 = _160 & _915;
    always @(posedge _189) begin
        if (_916)
            imem_32 <= _162;
    end
    assign _908 = 6'b011111;
    assign _909 = imem_write_idx == _908;
    assign _910 = _160 & _909;
    always @(posedge _189) begin
        if (_910)
            imem_31 <= _162;
    end
    assign _902 = 6'b011110;
    assign _903 = imem_write_idx == _902;
    assign _904 = _160 & _903;
    always @(posedge _189) begin
        if (_904)
            imem_30 <= _162;
    end
    assign _896 = 6'b011101;
    assign _897 = imem_write_idx == _896;
    assign _898 = _160 & _897;
    always @(posedge _189) begin
        if (_898)
            imem_29 <= _162;
    end
    assign _890 = 6'b011100;
    assign _891 = imem_write_idx == _890;
    assign _892 = _160 & _891;
    always @(posedge _189) begin
        if (_892)
            imem_28 <= _162;
    end
    assign _884 = 6'b011011;
    assign _885 = imem_write_idx == _884;
    assign _886 = _160 & _885;
    always @(posedge _189) begin
        if (_886)
            imem_27 <= _162;
    end
    assign _878 = 6'b011010;
    assign _879 = imem_write_idx == _878;
    assign _880 = _160 & _879;
    always @(posedge _189) begin
        if (_880)
            imem_26 <= _162;
    end
    assign _872 = 6'b011001;
    assign _873 = imem_write_idx == _872;
    assign _874 = _160 & _873;
    always @(posedge _189) begin
        if (_874)
            imem_25 <= _162;
    end
    assign _866 = 6'b011000;
    assign _867 = imem_write_idx == _866;
    assign _868 = _160 & _867;
    always @(posedge _189) begin
        if (_868)
            imem_24 <= _162;
    end
    assign _860 = 6'b010111;
    assign _861 = imem_write_idx == _860;
    assign _862 = _160 & _861;
    always @(posedge _189) begin
        if (_862)
            imem_23 <= _162;
    end
    assign _854 = 6'b010110;
    assign _855 = imem_write_idx == _854;
    assign _856 = _160 & _855;
    always @(posedge _189) begin
        if (_856)
            imem_22 <= _162;
    end
    assign _848 = 6'b010101;
    assign _849 = imem_write_idx == _848;
    assign _850 = _160 & _849;
    always @(posedge _189) begin
        if (_850)
            imem_21 <= _162;
    end
    assign _842 = 6'b010100;
    assign _843 = imem_write_idx == _842;
    assign _844 = _160 & _843;
    always @(posedge _189) begin
        if (_844)
            imem_20 <= _162;
    end
    assign _836 = 6'b010011;
    assign _837 = imem_write_idx == _836;
    assign _838 = _160 & _837;
    always @(posedge _189) begin
        if (_838)
            imem_19 <= _162;
    end
    assign _830 = 6'b010010;
    assign _831 = imem_write_idx == _830;
    assign _832 = _160 & _831;
    always @(posedge _189) begin
        if (_832)
            imem_18 <= _162;
    end
    assign _824 = 6'b010001;
    assign _825 = imem_write_idx == _824;
    assign _826 = _160 & _825;
    always @(posedge _189) begin
        if (_826)
            imem_17 <= _162;
    end
    assign _818 = 6'b010000;
    assign _819 = imem_write_idx == _818;
    assign _820 = _160 & _819;
    always @(posedge _189) begin
        if (_820)
            imem_16 <= _162;
    end
    assign _812 = 6'b001111;
    assign _813 = imem_write_idx == _812;
    assign _814 = _160 & _813;
    always @(posedge _189) begin
        if (_814)
            imem_15 <= _162;
    end
    assign _806 = 6'b001110;
    assign _807 = imem_write_idx == _806;
    assign _808 = _160 & _807;
    always @(posedge _189) begin
        if (_808)
            imem_14 <= _162;
    end
    assign _800 = 6'b001101;
    assign _801 = imem_write_idx == _800;
    assign _802 = _160 & _801;
    always @(posedge _189) begin
        if (_802)
            imem_13 <= _162;
    end
    assign _794 = 6'b001100;
    assign _795 = imem_write_idx == _794;
    assign _796 = _160 & _795;
    always @(posedge _189) begin
        if (_796)
            imem_12 <= _162;
    end
    assign _788 = 6'b001011;
    assign _789 = imem_write_idx == _788;
    assign _790 = _160 & _789;
    always @(posedge _189) begin
        if (_790)
            imem_11 <= _162;
    end
    assign _782 = 6'b001010;
    assign _783 = imem_write_idx == _782;
    assign _784 = _160 & _783;
    always @(posedge _189) begin
        if (_784)
            imem_10 <= _162;
    end
    assign _776 = 6'b001001;
    assign _777 = imem_write_idx == _776;
    assign _778 = _160 & _777;
    always @(posedge _189) begin
        if (_778)
            imem_9 <= _162;
    end
    assign _770 = 6'b001000;
    assign _771 = imem_write_idx == _770;
    assign _772 = _160 & _771;
    always @(posedge _189) begin
        if (_772)
            imem_8 <= _162;
    end
    assign _764 = 6'b000111;
    assign _765 = imem_write_idx == _764;
    assign _766 = _160 & _765;
    always @(posedge _189) begin
        if (_766)
            imem_7 <= _162;
    end
    assign _758 = 6'b000110;
    assign _759 = imem_write_idx == _758;
    assign _760 = _160 & _759;
    always @(posedge _189) begin
        if (_760)
            imem_6 <= _162;
    end
    assign _752 = 6'b000101;
    assign _753 = imem_write_idx == _752;
    assign _754 = _160 & _753;
    always @(posedge _189) begin
        if (_754)
            imem_5 <= _162;
    end
    assign _746 = 6'b000100;
    assign _747 = imem_write_idx == _746;
    assign _748 = _160 & _747;
    always @(posedge _189) begin
        if (_748)
            imem_4 <= _162;
    end
    assign _740 = 6'b000011;
    assign _741 = imem_write_idx == _740;
    assign _742 = _160 & _741;
    always @(posedge _189) begin
        if (_742)
            imem_3 <= _162;
    end
    assign _734 = 6'b000010;
    assign _735 = imem_write_idx == _734;
    assign _736 = _160 & _735;
    always @(posedge _189) begin
        if (_736)
            imem_2 <= _162;
    end
    assign _728 = 6'b000001;
    assign _729 = imem_write_idx == _728;
    assign _730 = _160 & _729;
    always @(posedge _189) begin
        if (_730)
            imem_1 <= _162;
    end
    assign _722 = 6'b000000;
    assign imem_write_idx = imem_addr;
    assign _723 = imem_write_idx == _722;
    assign _160 = imem_write;
    assign _724 = _160 & _723;
    assign _162 = imem_data;
    always @(posedge _189) begin
        if (_724)
            imem_0 <= _162;
    end
    assign _428 = _368[4:0];
    assign _164 = ext2;
    assign _711 = _164[0:0];
    assign _712 = { _711,
                    _428 };
    always @* begin
        case (_712)
        0:
            _1112 <= imem_0;
        1:
            _1112 <= imem_1;
        2:
            _1112 <= imem_2;
        3:
            _1112 <= imem_3;
        4:
            _1112 <= imem_4;
        5:
            _1112 <= imem_5;
        6:
            _1112 <= imem_6;
        7:
            _1112 <= imem_7;
        8:
            _1112 <= imem_8;
        9:
            _1112 <= imem_9;
        10:
            _1112 <= imem_10;
        11:
            _1112 <= imem_11;
        12:
            _1112 <= imem_12;
        13:
            _1112 <= imem_13;
        14:
            _1112 <= imem_14;
        15:
            _1112 <= imem_15;
        16:
            _1112 <= imem_16;
        17:
            _1112 <= imem_17;
        18:
            _1112 <= imem_18;
        19:
            _1112 <= imem_19;
        20:
            _1112 <= imem_20;
        21:
            _1112 <= imem_21;
        22:
            _1112 <= imem_22;
        23:
            _1112 <= imem_23;
        24:
            _1112 <= imem_24;
        25:
            _1112 <= imem_25;
        26:
            _1112 <= imem_26;
        27:
            _1112 <= imem_27;
        28:
            _1112 <= imem_28;
        29:
            _1112 <= imem_29;
        30:
            _1112 <= imem_30;
        31:
            _1112 <= imem_31;
        32:
            _1112 <= imem_32;
        33:
            _1112 <= imem_33;
        34:
            _1112 <= imem_34;
        35:
            _1112 <= imem_35;
        36:
            _1112 <= imem_36;
        37:
            _1112 <= imem_37;
        38:
            _1112 <= imem_38;
        39:
            _1112 <= imem_39;
        40:
            _1112 <= imem_40;
        41:
            _1112 <= imem_41;
        42:
            _1112 <= imem_42;
        43:
            _1112 <= imem_43;
        44:
            _1112 <= imem_44;
        45:
            _1112 <= imem_45;
        46:
            _1112 <= imem_46;
        47:
            _1112 <= imem_47;
        48:
            _1112 <= imem_48;
        49:
            _1112 <= imem_49;
        50:
            _1112 <= imem_50;
        51:
            _1112 <= imem_51;
        52:
            _1112 <= imem_52;
        53:
            _1112 <= imem_53;
        54:
            _1112 <= imem_54;
        55:
            _1112 <= imem_55;
        56:
            _1112 <= imem_56;
        57:
            _1112 <= imem_57;
        58:
            _1112 <= imem_58;
        59:
            _1112 <= imem_59;
        60:
            _1112 <= imem_60;
        61:
            _1112 <= imem_61;
        62:
            _1112 <= imem_62;
        default:
            _1112 <= imem_63;
        endcase
    end
    assign _165 = _1112;
    assign _167 = instr_data;
    assign _169 = instr_sm;
    assign _222 = _169 == _519;
    assign _171 = instr_write;
    assign _223 = _171 & _222;
    assign _173 = pinctrl2;
    assign _175 = shiftctrl2;
    assign _177 = execctrl2;
    assign _220 = _179[15:8];
    assign _179 = clkdiv2;
    assign _219 = _179[31:16];
    assign _181 = clkdiv_restart;
    assign _218 = _181[2:2];
    assign _183 = sm_restart;
    assign _217 = _183[2:2];
    assign _185 = sm_enable;
    assign _216 = _185[2:2];
    assign _187 = rst_n;
    assign _189 = clock;
    sm
        sm_1
        ( .clk(_189),
          .rst_n(_187),
          .sm_num(_519),
          .enable(_216),
          .restart(_217),
          .clkdiv_restart(_218),
          .clkdiv_int(_219),
          .clkdiv_frac(_220),
          .execctrl(_177),
          .shiftctrl(_175),
          .pinctrl(_173),
          .instr_write(_223),
          .instr_data(_167),
          .imem_word(_165),
          .in_sel(in_sel),
          .tx_head(_152),
          .tx_empty(_139),
          .tx_level(_138),
          .rx_full(_137),
          .rx_level(_136),
          .irq_q(_135),
          .imem_abandon(_86),
          .page(_363),
          .halt(_364),
          .step(_365),
          .lcu_wr(_366),
          .lcu_reg(_111),
          .lcu_wdata(_109),
          .lcu_i(_368[606:602]),
          .lcu_t(_368[601:585]),
          .lcu_p(_368[584:564]),
          .lcu_stage(_368[563:532]),
          .lcu_flags(_368[531:500]),
          .lcu_crc_rd(_368[499:468]),
          .lcu_rxcfg_rd(_368[467:436]),
          .lcu_poly_rd(_368[435:404]),
          .lcu_cfg_rd(_368[403:372]),
          .phase(_368[371:347]),
          .exec_stalled(_368[346:346]),
          .dbg_cnt(_368[345:314]),
          .osr(_368[313:282]),
          .isr(_368[281:250]),
          .y(_368[249:218]),
          .x(_368[217:186]),
          .illegal(_368[185:185]),
          .rxstall(_368[184:184]),
          .txstall(_368[183:183]),
          .rx_push_data(_368[182:151]),
          .rx_push(_368[150:150]),
          .tx_pop(_368[149:149]),
          .irq_clr(_368[148:141]),
          .irq_set(_368[140:133]),
          .dir_val(_368[132:101]),
          .dir_mask(_368[100:69]),
          .lvl_val(_368[68:37]),
          .lvl_mask(_368[36:5]),
          .pc(_368[4:0]) );
    assign _690 = _368[36:5];
    assign _692 = _690 & _691;
    assign _707 = _692 | _706;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            pins_out_q <= _422;
        else
            pins_out_q <= _707;
    end
    assign pins_out = pins_out_q;
    assign pins_oe = pins_oe_q;
    assign irq = _668;
    assign rxf_data = rxf_data_0;
    assign fstat = _636;
    assign flevel = _619;
    assign fdebug = fdebug_q;
    assign dbg_pc0 = _466;
    assign dbg_pc1 = _447;
    assign dbg_pc2 = _428;
    assign dbg_pc3 = _499;
    assign dbg_x0 = _474;
    assign dbg_x1 = _455;
    assign dbg_x2 = _436;
    assign dbg_x3 = _496;
    assign dbg_y0 = _475;
    assign dbg_y1 = _456;
    assign dbg_y2 = _437;
    assign dbg_y3 = _495;
    assign dbg_isr0 = _476;
    assign dbg_isr1 = _457;
    assign dbg_isr2 = _438;
    assign dbg_isr3 = _494;
    assign dbg_osr0 = _477;
    assign dbg_osr1 = _458;
    assign dbg_osr2 = _439;
    assign dbg_osr3 = _493;
    assign dbg_cnt0 = _478;
    assign dbg_cnt1 = _459;
    assign dbg_cnt2 = _440;
    assign dbg_cnt3 = _492;
    assign dbg_exec_stalled0 = _462;
    assign dbg_exec_stalled1 = _443;
    assign dbg_exec_stalled2 = _424;
    assign dbg_exec_stalled3 = _491;
    assign dbg_phase0 = _488;
    assign dbg_phase1 = _487;
    assign dbg_phase2 = _486;
    assign dbg_phase3 = _485;
    assign dbg_instr0 = _126;
    assign dbg_instr1 = _99;
    assign dbg_instr2 = _165;
    assign dbg_instr3 = _482;
    assign dbg_word0 = _479;
    assign dbg_word1 = _460;
    assign dbg_word2 = _441;
    assign dbg_word3 = _422;
    assign dbg_lcu_flags0 = _421;
    assign dbg_lcu_flags1 = _420;
    assign dbg_lcu_flags2 = _419;
    assign dbg_lcu_flags3 = _418;
    assign dbg_lcu_stage0 = _417;
    assign dbg_lcu_stage1 = _416;
    assign dbg_lcu_stage2 = _415;
    assign dbg_lcu_stage3 = _414;
    assign dbg_lcu_p0 = _413;
    assign dbg_lcu_p1 = _412;
    assign dbg_lcu_p2 = _411;
    assign dbg_lcu_p3 = _410;
    assign dbg_lcu_t0 = _407;
    assign dbg_lcu_t1 = _406;
    assign dbg_lcu_t2 = _405;
    assign dbg_lcu_t3 = _404;
    assign dbg_lcu_i0 = _401;
    assign dbg_lcu_i1 = _385;
    assign dbg_lcu_i2 = _369;
    assign dbg_lcu_i3 = _214;

endmodule
module polyglot (
    uio_in,
    rst_n,
    clk,
    ui_in,
    uo_out,
    uio_out,
    uio_oe
);

    input [7:0] uio_in;
    input rst_n;
    input clk;
    input [7:0] ui_in;
    output [7:0] uo_out;
    output [7:0] uio_out;
    output [7:0] uio_oe;

    wire [7:0] _161;
    wire [7:0] _162;
    wire [7:0] _147;
    wire [7:0] _30;
    wire [7:0] _148;
    wire [7:0] _163;
    wire [7:0] _164;
    wire [7:0] _160;
    wire [7:0] _165;
    wire [5:0] _389;
    wire [11:0] _385;
    wire _382;
    wire _381;
    wire _380;
    wire _379;
    wire [11:0] _383;
    wire [11:0] _384;
    wire _386;
    wire _387;
    wire [14:0] _158;
    wire [14:0] _157;
    wire [14:0] _159;
    wire _378;
    wire _376;
    wire _377;
    wire _388;
    wire [31:0] _364;
    wire [23:0] _360;
    wire _176;
    wire _177;
    wire _174;
    wire _175;
    wire _172;
    wire _173;
    wire _170;
    wire _171;
    wire _168;
    wire _169;
    wire _166;
    wire _167;
    wire [7:0] _178;
    wire [7:0] _3;
    wire [31:0] _361;
    wire [27:0] _670;
    wire [31:0] _671;
    wire [31:0] _612;
    wire [31:0] _4;
    wire [5:0] _143;
    wire _144;
    wire _141;
    wire _145;
    wire [23:0] _44;
    wire [23:0] _43;
    wire [23:0] _45;
    reg [23:0] _146;
    wire [7:0] _668;
    wire [31:0] _669;
    wire [5:0] _664;
    wire _665;
    wire _663;
    wire _666;
    reg [31:0] _667;
    wire [31:0] _613;
    wire [31:0] _5;
    wire [31:0] _614;
    wire [31:0] _6;
    wire [31:0] _7;
    wire [31:0] _660;
    wire [5:0] _153;
    wire _154;
    wire _152;
    wire _155;
    wire [7:0] _149;
    reg [7:0] _156;
    wire [31:0] _658;
    wire [5:0] _371;
    wire _372;
    wire _370;
    wire _373;
    wire [11:0] _367;
    reg [11:0] _374;
    wire [19:0] _655;
    wire [31:0] _656;
    wire [7:0] _615;
    wire [7:0] _8;
    wire [31:0] _654;
    wire [31:0] _616;
    wire [31:0] _9;
    wire [31:0] _617;
    wire [31:0] _10;
    wire [31:0] _652;
    wire [31:0] _650;
    wire [31:0] _649;
    reg [31:0] _672;
    wire [31:0] _618;
    wire [31:0] _11;
    wire [30:0] _643;
    wire [31:0] _644;
    wire [30:0] _641;
    wire _640;
    wire [31:0] _642;
    reg [31:0] _645;
    wire [31:0] _646;
    wire [31:0] _619;
    wire [31:0] _12;
    wire [31:0] _637;
    wire [30:0] _634;
    wire [31:0] _635;
    reg [31:0] _638;
    wire [31:0] _639;
    wire [3:0] _607;
    wire [3:0] _608;
    wire [1:0] _609;
    wire [3:0] _606;
    wire [3:0] _605;
    wire _602;
    wire [5:0] _599;
    wire _600;
    wire _598;
    wire _601;
    wire _603;
    wire _596;
    wire _594;
    wire _592;
    wire _595;
    wire _597;
    wire _590;
    wire _588;
    wire _586;
    wire _589;
    wire _591;
    wire [3:0] _604;
    wire _583;
    wire _581;
    wire _584;
    wire [3:0] _577;
    wire [3:0] _576;
    wire [3:0] _578;
    reg [3:0] _585;
    wire [1:0] _571;
    wire _572;
    wire _569;
    wire _570;
    wire _573;
    wire [1:0] _566;
    wire _567;
    wire _564;
    wire _565;
    wire _568;
    wire [1:0] _561;
    wire _562;
    wire _559;
    wire _560;
    wire _563;
    wire [1:0] _556;
    wire _557;
    wire _554;
    wire _555;
    wire _558;
    wire [31:0] _575;
    wire [3:0] _547;
    wire _548;
    wire _545;
    wire _543;
    wire _546;
    wire _549;
    wire _540;
    reg _550;
    wire [31:0] _551;
    wire _535;
    wire _532;
    wire _530;
    wire _533;
    wire _536;
    wire _527;
    reg _537;
    wire [31:0] _538;
    wire [31:0] _525;
    wire [15:0] _512;
    wire _509;
    wire _506;
    wire _507;
    wire _508;
    wire _510;
    wire _511;
    wire [15:0] _505;
    wire _503;
    wire [3:0] _499;
    wire _500;
    wire _498;
    wire _501;
    wire _504;
    wire _491;
    wire _490;
    wire _489;
    wire [31:0] _620;
    wire [31:0] _13;
    wire _488;
    reg _492;
    reg _495;
    wire _496;
    wire _485;
    wire [3:0] _481;
    wire [3:0] _480;
    wire _482;
    wire _483;
    wire _486;
    wire [4:0] _477;
    wire _478;
    wire _475;
    wire _476;
    wire _479;
    wire _487;
    wire _497;
    wire [1:0] _471;
    wire _473;
    wire [3:0] _467;
    wire _469;
    wire _466;
    wire _470;
    wire _474;
    wire [5:0] _462;
    wire _463;
    wire _461;
    wire _464;
    wire [31:0] _465;
    wire [7:0] _459;
    wire [5:0] _455;
    wire _456;
    wire _454;
    wire _457;
    wire [7:0] _460;
    wire [7:0] _452;
    wire [5:0] _448;
    wire _449;
    wire _447;
    wire _450;
    wire [7:0] _453;
    wire [1:0] _442;
    wire [1:0] _441;
    wire _443;
    wire _444;
    wire [3:0] _438;
    wire _439;
    wire _436;
    wire _434;
    wire _437;
    wire _440;
    wire _445;
    wire [1:0] _430;
    wire [1:0] _429;
    wire _431;
    wire _432;
    wire _427;
    wire _424;
    wire _422;
    wire _425;
    wire _428;
    wire _433;
    wire [1:0] _418;
    wire [1:0] _417;
    wire _419;
    wire _420;
    wire _415;
    wire _412;
    wire _410;
    wire _413;
    wire _416;
    wire _421;
    wire [3:0] _446;
    wire _407;
    wire _408;
    wire _405;
    wire _406;
    wire _403;
    wire _404;
    wire [3:0] _409;
    wire _400;
    wire _401;
    wire _398;
    wire _399;
    wire _396;
    wire [5:0] _393;
    wire _394;
    wire _392;
    wire _395;
    wire _397;
    wire [3:0] _402;
    wire [7:0] _15;
    wire [31:0] _391;
    wire [5:0] _340;
    wire _341;
    wire _339;
    wire _342;
    wire [23:0] _336;
    reg [23:0] _343;
    wire [31:0] _344;
    wire _332;
    wire _329;
    wire _327;
    wire _330;
    wire _333;
    wire [31:0] _325;
    reg [31:0] _334;
    wire _322;
    wire _319;
    wire _317;
    wire _320;
    wire _323;
    reg [31:0] _324;
    wire _302;
    wire _299;
    wire _297;
    wire _300;
    wire _303;
    wire [31:0] _295;
    wire [31:0] _293;
    wire [31:0] _294;
    reg [31:0] _304;
    wire _290;
    wire _287;
    wire _285;
    wire _288;
    wire _291;
    wire [31:0] _282;
    reg [31:0] _292;
    wire _266;
    wire _263;
    wire _261;
    wire _264;
    wire _267;
    wire [31:0] _259;
    wire [31:0] _257;
    wire [31:0] _258;
    reg [31:0] _268;
    wire _254;
    wire _251;
    wire _249;
    wire _252;
    wire _255;
    wire [31:0] _246;
    reg [31:0] _256;
    wire _229;
    wire _226;
    wire _224;
    wire _227;
    wire _230;
    wire [31:0] _222;
    wire [31:0] _220;
    wire [31:0] _221;
    reg [31:0] _231;
    wire _217;
    wire _214;
    wire _212;
    wire _215;
    wire _218;
    wire [31:0] _209;
    reg [31:0] _219;
    wire [5:0] _142;
    wire _186;
    wire _184;
    wire _187;
    wire [3:0] _179;
    wire [3:0] _181;
    reg [3:0] _188;
    wire [1583:0] _611;
    wire [31:0] _621;
    wire [31:0] _16;
    wire _522;
    wire _519;
    wire _517;
    wire _520;
    wire _523;
    wire _514;
    reg _524;
    wire [31:0] _630;
    wire _312;
    wire _309;
    wire _307;
    wire _310;
    wire _313;
    reg [31:0] _314;
    wire _278;
    wire _275;
    wire _273;
    wire _276;
    wire _279;
    wire [31:0] _270;
    reg [31:0] _280;
    wire _242;
    wire _239;
    wire _237;
    wire _240;
    wire _243;
    wire [31:0] _234;
    reg [31:0] _244;
    wire [30:0] _627;
    wire [31:0] _628;
    wire _205;
    wire _201;
    wire [4:0] _102;
    wire _103;
    wire _100;
    wire _78;
    wire _101;
    wire _104;
    wire _198;
    wire _202;
    wire _206;
    wire [31:0] _190;
    reg [31:0] _207;
    wire [3:0] _203;
    reg [31:0] _631;
    wire [31:0] _632;
    wire [1:0] _199;
    reg [31:0] _647;
    wire _195;
    wire _196;
    wire _193;
    wire _194;
    wire _197;
    wire [31:0] _648;
    wire _138;
    wire _139;
    wire _135;
    wire _136;
    wire [5:0] _133;
    wire [15:0] _130;
    wire [30:0] _622;
    reg [30:0] _625;
    wire [30:0] _17;
    wire [31:0] _42;
    wire [13:0] _125;
    wire [15:0] _127;
    wire [15:0] _122;
    wire [15:0] _123;
    wire [15:0] _18;
    wire [4:0] _116;
    wire _117;
    wire _114;
    wire _115;
    wire _118;
    reg _119;
    wire _120;
    wire _110;
    wire _108;
    wire _111;
    wire _106;
    wire _112;
    wire _121;
    wire [15:0] _124;
    wire _105;
    wire [15:0] _128;
    reg [15:0] _131;
    wire [5:0] _132;
    wire _134;
    wire _137;
    wire _140;
    wire [31:0] _673;
    wire [31:0] _19;
    wire [30:0] _353;
    wire [31:0] _355;
    wire [4:0] _350;
    wire _351;
    wire [4:0] _96;
    wire _97;
    wire _80;
    wire _81;
    wire _98;
    wire _31;
    reg _39;
    reg _41;
    reg _99;
    wire [4:0] _71;
    wire [4:0] _87;
    wire _84;
    wire _82;
    wire _85;
    wire [4:0] _89;
    wire [4:0] _90;
    wire [4:0] _92;
    reg [4:0] _95;
    wire [4:0] _20;
    wire _72;
    wire _73;
    wire _21;
    wire _74;
    wire _70;
    wire _75;
    reg _77;
    wire _348;
    wire _349;
    wire _352;
    wire [31:0] _356;
    wire [31:0] _22;
    wire _66;
    wire _62;
    reg _54;
    wire _55;
    wire _48;
    reg _50;
    reg _52;
    wire _56;
    wire _63;
    wire _67;
    wire [31:0] _357;
    wire _346;
    wire _347;
    wire [31:0] _359;
    reg _65;
    wire gnd;
    wire _24;
    wire vdd;
    reg rst_sync1;
    reg core_rst_n;
    wire _26;
    wire [7:0] _28;
    wire _57;
    reg _59;
    reg _61;
    wire _68;
    wire _69;
    wire [31:0] _362;
    reg [31:0] _365;
    wire _366;
    wire [7:0] _390;
    assign _161 = _156 & _160;
    assign _162 = ~ _161;
    assign _147 = _146[23:16];
    assign _30 = _5[7:0];
    assign _148 = _30 ^ _147;
    assign _163 = _148 & _162;
    assign _164 = ~ _156;
    assign _160 = _159[7:0];
    assign _165 = _160 & _164;
    assign _389 = _159[13:8];
    assign _385 = 12'b000000000000;
    assign _382 = _8[0:0];
    assign _381 = _8[1:1];
    assign _380 = _8[2:2];
    assign _379 = _8[3:3];
    assign _383 = { gnd,
                    _167,
                    _169,
                    _171,
                    gnd,
                    _173,
                    _175,
                    _177,
                    _379,
                    _380,
                    _381,
                    _382 };
    assign _384 = _374 & _383;
    assign _386 = _384 == _385;
    assign _387 = ~ _386;
    assign _158 = _146[14:0];
    assign _157 = _6[14:0];
    assign _159 = _157 ^ _158;
    assign _378 = _159[14:14];
    assign _376 = _374 == _385;
    assign _377 = ~ _376;
    assign _388 = _377 ? _387 : _378;
    assign _364 = 32'b00000000000000000000000000000000;
    assign _360 = 24'b000000000000000000000000;
    assign _176 = _13[8:8];
    assign _177 = ~ _176;
    assign _174 = _13[9:9];
    assign _175 = ~ _174;
    assign _172 = _13[10:10];
    assign _173 = ~ _172;
    assign _170 = _13[16:16];
    assign _171 = ~ _170;
    assign _168 = _13[17:17];
    assign _169 = ~ _168;
    assign _166 = _13[18:18];
    assign _167 = ~ _166;
    assign _178 = { gnd,
                    _167,
                    _169,
                    _171,
                    gnd,
                    _173,
                    _175,
                    _177 };
    assign _3 = _178;
    assign _361 = { _3,
                    _360 };
    assign _670 = 28'b0000000000000000000000000000;
    assign _671 = { _670,
                    _585 };
    assign _612 = _611[103:72];
    assign _4 = _612;
    assign _143 = 6'b001111;
    assign _144 = _142 == _143;
    assign _141 = _104 & _140;
    assign _145 = _141 & _144;
    assign _44 = 24'b111111110111111111111111;
    assign _43 = _42[23:0];
    assign _45 = _43 & _44;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _146 <= _360;
        else
            if (_145)
                _146 <= _45;
    end
    assign _668 = 8'b00000000;
    assign _669 = { _668,
                    _146 };
    assign _664 = 6'b001110;
    assign _665 = _142 == _664;
    assign _663 = _104 & _140;
    assign _666 = _663 & _665;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _667 <= _364;
        else
            if (_666)
                _667 <= _42;
    end
    assign _613 = _611[63:32];
    assign _5 = _613;
    assign _614 = _611[31:0];
    assign _6 = _614;
    assign _7 = _391;
    assign _660 = { _668,
                    _343 };
    assign _153 = 6'b001001;
    assign _154 = _142 == _153;
    assign _152 = _104 & _140;
    assign _155 = _152 & _154;
    assign _149 = _42[7:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _156 <= _668;
        else
            if (_155)
                _156 <= _149;
    end
    assign _658 = { _360,
                    _156 };
    assign _371 = 6'b001000;
    assign _372 = _142 == _371;
    assign _370 = _104 & _140;
    assign _373 = _370 & _372;
    assign _367 = _42[11:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _374 <= _385;
        else
            if (_373)
                _374 <= _367;
    end
    assign _655 = 20'b00000000000000000000;
    assign _656 = { _655,
                    _374 };
    assign _615 = _611[71:64];
    assign _8 = _615;
    assign _654 = { _360,
                    _8 };
    assign _616 = _611[167:136];
    assign _9 = _616;
    assign _617 = _611[199:168];
    assign _10 = _617;
    assign _652 = { _670,
                    _188 };
    assign _650 = 32'b00110000010000000000001100000100;
    assign _649 = 32'b01010000010011000100011101010100;
    always @* begin
        case (_142)
        0:
            _672 <= _649;
        1:
            _672 <= _650;
        2:
            _672 <= _652;
        3:
            _672 <= _13;
        4:
            _672 <= _10;
        5:
            _672 <= _9;
        6:
            _672 <= _654;
        7:
            _672 <= _364;
        8:
            _672 <= _656;
        9:
            _672 <= _658;
        10:
            _672 <= _660;
        11:
            _672 <= _7;
        12:
            _672 <= _6;
        13:
            _672 <= _5;
        14:
            _672 <= _667;
        15:
            _672 <= _669;
        16:
            _672 <= _364;
        17:
            _672 <= _364;
        18:
            _672 <= _364;
        19:
            _672 <= _364;
        20:
            _672 <= _4;
        21:
            _672 <= _4;
        22:
            _672 <= _4;
        23:
            _672 <= _364;
        24:
            _672 <= _671;
        25:
            _672 <= _364;
        26:
            _672 <= _364;
        27:
            _672 <= _364;
        28:
            _672 <= _364;
        29:
            _672 <= _364;
        30:
            _672 <= _364;
        31:
            _672 <= _364;
        32:
            _672 <= _364;
        33:
            _672 <= _364;
        34:
            _672 <= _364;
        35:
            _672 <= _364;
        36:
            _672 <= _364;
        37:
            _672 <= _364;
        38:
            _672 <= _364;
        39:
            _672 <= _364;
        40:
            _672 <= _364;
        41:
            _672 <= _364;
        42:
            _672 <= _364;
        43:
            _672 <= _364;
        44:
            _672 <= _364;
        45:
            _672 <= _364;
        46:
            _672 <= _364;
        47:
            _672 <= _364;
        48:
            _672 <= _364;
        49:
            _672 <= _364;
        50:
            _672 <= _364;
        51:
            _672 <= _364;
        52:
            _672 <= _364;
        53:
            _672 <= _364;
        54:
            _672 <= _364;
        55:
            _672 <= _364;
        56:
            _672 <= _364;
        57:
            _672 <= _364;
        58:
            _672 <= _364;
        59:
            _672 <= _364;
        60:
            _672 <= _364;
        61:
            _672 <= _364;
        62:
            _672 <= _364;
        default:
            _672 <= _364;
        endcase
    end
    assign _618 = _611[1123:1092];
    assign _11 = _618;
    assign _643 = 31'b0000000000000000000000000000000;
    assign _644 = { _643,
                    _550 };
    assign _641 = _268[30:0];
    assign _640 = 1'b0;
    assign _642 = { _640,
                    _641 };
    always @* begin
        case (_203)
        0:
            _645 <= _231;
        1:
            _645 <= _642;
        2:
            _645 <= _304;
        3:
            _645 <= _364;
        4:
            _645 <= _364;
        5:
            _645 <= _334;
        6:
            _645 <= _644;
        7:
            _645 <= _364;
        8:
            _645 <= _364;
        9:
            _645 <= _364;
        10:
            _645 <= _364;
        11:
            _645 <= _364;
        12:
            _645 <= _364;
        13:
            _645 <= _364;
        14:
            _645 <= _364;
        default:
            _645 <= _364;
        endcase
    end
    assign _646 = _645 | _11;
    assign _619 = _611[1091:1060];
    assign _12 = _619;
    assign _637 = { _643,
                    _537 };
    assign _634 = _256[30:0];
    assign _635 = { _640,
                    _634 };
    always @* begin
        case (_203)
        0:
            _638 <= _219;
        1:
            _638 <= _635;
        2:
            _638 <= _292;
        3:
            _638 <= _364;
        4:
            _638 <= _364;
        5:
            _638 <= _324;
        6:
            _638 <= _637;
        7:
            _638 <= _364;
        8:
            _638 <= _364;
        9:
            _638 <= _364;
        10:
            _638 <= _364;
        11:
            _638 <= _364;
        12:
            _638 <= _364;
        13:
            _638 <= _364;
        14:
            _638 <= _364;
        default:
            _638 <= _364;
        endcase
    end
    assign _639 = _638 | _12;
    assign _607 = 4'b0001;
    assign _608 = _203 + _607;
    assign _609 = _608[1:0];
    assign _606 = 4'b0000;
    assign _605 = _131[5:2];
    assign _602 = _42[4:4];
    assign _599 = 6'b011000;
    assign _600 = _142 == _599;
    assign _598 = _104 & _140;
    assign _601 = _598 & _600;
    assign _603 = _601 & _602;
    assign _596 = _42[5:5];
    assign _594 = _142 == _599;
    assign _592 = _104 & _140;
    assign _595 = _592 & _594;
    assign _597 = _595 & _596;
    assign _590 = _42[6:6];
    assign _588 = _142 == _599;
    assign _586 = _104 & _140;
    assign _589 = _586 & _588;
    assign _591 = _589 & _590;
    assign _604 = { gnd,
                    _591,
                    _597,
                    _603 };
    assign _583 = _142 == _599;
    assign _581 = _104 & _140;
    assign _584 = _581 & _583;
    assign _577 = 4'b0111;
    assign _576 = _42[3:0];
    assign _578 = _576 & _577;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _585 <= _606;
        else
            if (_584)
                _585 <= _578;
    end
    assign _571 = 2'b00;
    assign _572 = _471 == _571;
    assign _569 = _479 & _486;
    assign _570 = _569 & _495;
    assign _573 = _570 & _572;
    assign _566 = 2'b01;
    assign _567 = _471 == _566;
    assign _564 = _479 & _486;
    assign _565 = _564 & _495;
    assign _568 = _565 & _567;
    assign _561 = 2'b10;
    assign _562 = _471 == _561;
    assign _559 = _479 & _486;
    assign _560 = _559 & _495;
    assign _563 = _560 & _562;
    assign _556 = 2'b11;
    assign _557 = _471 == _556;
    assign _554 = _479 & _486;
    assign _555 = _554 & _495;
    assign _558 = _555 & _557;
    assign _575 = { _655,
                    _558,
                    _563,
                    _568,
                    _573,
                    _668 };
    assign _547 = 4'b0110;
    assign _548 = _203 == _547;
    assign _545 = _199 == _561;
    assign _543 = _104 & _197;
    assign _546 = _543 & _545;
    assign _549 = _546 & _548;
    assign _540 = _42[0:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _550 <= _640;
        else
            if (_549)
                _550 <= _540;
    end
    assign _551 = { _643,
                    _550 };
    assign _535 = _203 == _547;
    assign _532 = _199 == _566;
    assign _530 = _104 & _197;
    assign _533 = _530 & _532;
    assign _536 = _533 & _535;
    assign _527 = _42[0:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _537 <= _640;
        else
            if (_536)
                _537 <= _527;
    end
    assign _538 = { _643,
                    _537 };
    assign _525 = { _643,
                    _524 };
    assign _512 = _42[15:0];
    assign _509 = _131[8:8];
    assign _506 = _131[9:9];
    assign _507 = ~ _506;
    assign _508 = _134 & _507;
    assign _510 = _508 & _509;
    assign _511 = _510 & _104;
    assign _505 = _42[15:0];
    assign _503 = _199 < _556;
    assign _499 = 4'b0100;
    assign _500 = _203 == _499;
    assign _498 = _104 & _197;
    assign _501 = _498 & _500;
    assign _504 = _501 & _503;
    assign _491 = _13[11:11];
    assign _490 = _13[10:10];
    assign _489 = _13[9:9];
    assign _620 = _611[135:104];
    assign _13 = _620;
    assign _488 = _13[8:8];
    always @* begin
        case (_471)
        0:
            _492 <= _488;
        1:
            _492 <= _489;
        2:
            _492 <= _490;
        default:
            _492 <= _491;
        endcase
    end
    always @(posedge _26) begin
        if (_352)
            _495 <= _492;
    end
    assign _496 = ~ _495;
    assign _485 = _471 < _556;
    assign _481 = 4'b0101;
    assign _480 = _142[5:2];
    assign _482 = _480 == _481;
    assign _483 = _140 & _482;
    assign _486 = _483 & _485;
    assign _477 = 5'b01000;
    assign _478 = _95 == _477;
    assign _475 = _67 & _77;
    assign _476 = _475 & _99;
    assign _479 = _476 & _478;
    assign _487 = _479 & _486;
    assign _497 = _487 & _496;
    assign _471 = _142[1:0];
    assign _473 = _471 < _556;
    assign _467 = _142[5:2];
    assign _469 = _467 == _499;
    assign _466 = _104 & _140;
    assign _470 = _466 & _469;
    assign _474 = _470 & _473;
    assign _462 = 6'b000100;
    assign _463 = _142 == _462;
    assign _461 = _104 & _140;
    assign _464 = _461 & _463;
    assign _465 = _464 ? _42 : _364;
    assign _459 = _42[7:0];
    assign _455 = 6'b000111;
    assign _456 = _142 == _455;
    assign _454 = _104 & _140;
    assign _457 = _454 & _456;
    assign _460 = _457 ? _459 : _668;
    assign _452 = _42[7:0];
    assign _448 = 6'b000110;
    assign _449 = _142 == _448;
    assign _447 = _104 & _140;
    assign _450 = _447 & _449;
    assign _453 = _450 ? _452 : _668;
    assign _442 = _280[31:30];
    assign _441 = _42[31:30];
    assign _443 = _441 == _442;
    assign _444 = ~ _443;
    assign _438 = 4'b0010;
    assign _439 = _203 == _438;
    assign _436 = _199 == _571;
    assign _434 = _104 & _197;
    assign _437 = _434 & _436;
    assign _440 = _437 & _439;
    assign _445 = _440 & _444;
    assign _430 = _292[31:30];
    assign _429 = _42[31:30];
    assign _431 = _429 == _430;
    assign _432 = ~ _431;
    assign _427 = _203 == _438;
    assign _424 = _199 == _566;
    assign _422 = _104 & _197;
    assign _425 = _422 & _424;
    assign _428 = _425 & _427;
    assign _433 = _428 & _432;
    assign _418 = _304[31:30];
    assign _417 = _42[31:30];
    assign _419 = _417 == _418;
    assign _420 = ~ _419;
    assign _415 = _203 == _438;
    assign _412 = _199 == _561;
    assign _410 = _104 & _197;
    assign _413 = _410 & _412;
    assign _416 = _413 & _415;
    assign _421 = _416 & _420;
    assign _446 = { gnd,
                    _421,
                    _433,
                    _445 };
    assign _407 = _42[8:8];
    assign _408 = _395 & _407;
    assign _405 = _42[9:9];
    assign _406 = _395 & _405;
    assign _403 = _42[10:10];
    assign _404 = _395 & _403;
    assign _409 = { gnd,
                    _404,
                    _406,
                    _408 };
    assign _400 = _42[4:4];
    assign _401 = _395 & _400;
    assign _398 = _42[5:5];
    assign _399 = _395 & _398;
    assign _396 = _42[6:6];
    assign _393 = 6'b000010;
    assign _394 = _142 == _393;
    assign _392 = _104 & _140;
    assign _395 = _392 & _394;
    assign _397 = _395 & _396;
    assign _402 = { gnd,
                    _397,
                    _399,
                    _401 };
    assign _15 = uio_in;
    assign _391 = { _668,
                    _28,
                    _390,
                    _15 };
    assign _340 = 6'b001010;
    assign _341 = _142 == _340;
    assign _339 = _104 & _140;
    assign _342 = _339 & _341;
    assign _336 = _42[23:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _343 <= _360;
        else
            if (_342)
                _343 <= _336;
    end
    assign _344 = { _668,
                    _343 };
    assign _332 = _203 == _481;
    assign _329 = _199 == _561;
    assign _327 = _104 & _197;
    assign _330 = _327 & _329;
    assign _333 = _330 & _332;
    assign _325 = 32'b00010100000000000000000000000000;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _334 <= _325;
        else
            if (_333)
                _334 <= _42;
    end
    assign _322 = _203 == _481;
    assign _319 = _199 == _566;
    assign _317 = _104 & _197;
    assign _320 = _317 & _319;
    assign _323 = _320 & _322;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _324 <= _325;
        else
            if (_323)
                _324 <= _42;
    end
    assign _302 = _203 == _438;
    assign _299 = _199 == _561;
    assign _297 = _104 & _197;
    assign _300 = _297 & _299;
    assign _303 = _300 & _302;
    assign _295 = 32'b00000000000011000000000000000000;
    assign _293 = 32'b11111111111111110000000000000000;
    assign _294 = _42 & _293;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _304 <= _295;
        else
            if (_303)
                _304 <= _294;
    end
    assign _290 = _203 == _438;
    assign _287 = _199 == _566;
    assign _285 = _104 & _197;
    assign _288 = _285 & _287;
    assign _291 = _288 & _290;
    assign _282 = _42 & _293;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _292 <= _295;
        else
            if (_291)
                _292 <= _282;
    end
    assign _266 = _203 == _607;
    assign _263 = _199 == _561;
    assign _261 = _104 & _197;
    assign _264 = _261 & _263;
    assign _267 = _264 & _266;
    assign _259 = 32'b00000000000000011111000000000000;
    assign _257 = 32'b01111111111111111111111110011111;
    assign _258 = _42 & _257;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _268 <= _259;
        else
            if (_267)
                _268 <= _258;
    end
    assign _254 = _203 == _607;
    assign _251 = _199 == _566;
    assign _249 = _104 & _197;
    assign _252 = _249 & _251;
    assign _255 = _252 & _254;
    assign _246 = _42 & _257;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _256 <= _259;
        else
            if (_255)
                _256 <= _246;
    end
    assign _229 = _203 == _606;
    assign _226 = _199 == _561;
    assign _224 = _104 & _197;
    assign _227 = _224 & _226;
    assign _230 = _227 & _229;
    assign _222 = 32'b00000000000000010000000000000000;
    assign _220 = 32'b11111111111111111111111100000000;
    assign _221 = _42 & _220;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _231 <= _222;
        else
            if (_230)
                _231 <= _221;
    end
    assign _217 = _203 == _606;
    assign _214 = _199 == _566;
    assign _212 = _104 & _197;
    assign _215 = _212 & _214;
    assign _218 = _215 & _217;
    assign _209 = _42 & _220;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _219 <= _222;
        else
            if (_218)
                _219 <= _209;
    end
    assign _142 = _131[7:2];
    assign _186 = _142 == _393;
    assign _184 = _104 & _140;
    assign _187 = _184 & _186;
    assign _179 = _42[3:0];
    assign _181 = _179 & _577;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _188 <= _606;
        else
            if (_187)
                _188 <= _181;
    end
    pio_block
        pio_block
        ( .clock(_26),
          .rst_n(core_rst_n),
          .sm_enable(_188),
          .clkdiv0(_207),
          .clkdiv1(_219),
          .clkdiv2(_231),
          .clkdiv3(_364),
          .execctrl0(_244),
          .execctrl1(_256),
          .execctrl2(_268),
          .execctrl3(_364),
          .shiftctrl0(_280),
          .shiftctrl1(_292),
          .shiftctrl2(_304),
          .shiftctrl3(_364),
          .pinctrl0(_314),
          .pinctrl1(_324),
          .pinctrl2(_334),
          .pinctrl3(_364),
          .sync_bypass(_344),
          .pins_in(_391),
          .sm_restart(_402),
          .clkdiv_restart(_409),
          .fifo_flush(_446),
          .irq_clear(_453),
          .irq_force(_460),
          .fdebug_clear(_465),
          .txf_push(_474),
          .txf_sm(_471),
          .txf_data(_42),
          .rxf_pop(_497),
          .rxf_sm(_471),
          .instr_write(_504),
          .instr_sm(_199),
          .instr_data(_505),
          .imem_write(_511),
          .imem_addr(_142),
          .imem_data(_512),
          .ext0(_525),
          .ext1(_538),
          .ext2(_551),
          .ext3(_364),
          .fdebug_set(_575),
          .halt(_585),
          .step(_604),
          .dbg_sel(_605),
          .lcu_write(_606),
          .lcu_reg(_609),
          .lcu_wdata(_42),
          .dbg_lcu_i3(_611[1583:1579]),
          .dbg_lcu_i2(_611[1578:1574]),
          .dbg_lcu_i1(_611[1573:1569]),
          .dbg_lcu_i0(_611[1568:1564]),
          .dbg_lcu_t3(_611[1563:1547]),
          .dbg_lcu_t2(_611[1546:1530]),
          .dbg_lcu_t1(_611[1529:1513]),
          .dbg_lcu_t0(_611[1512:1496]),
          .dbg_lcu_p3(_611[1495:1475]),
          .dbg_lcu_p2(_611[1474:1454]),
          .dbg_lcu_p1(_611[1453:1433]),
          .dbg_lcu_p0(_611[1432:1412]),
          .dbg_lcu_stage3(_611[1411:1380]),
          .dbg_lcu_stage2(_611[1379:1348]),
          .dbg_lcu_stage1(_611[1347:1316]),
          .dbg_lcu_stage0(_611[1315:1284]),
          .dbg_lcu_flags3(_611[1283:1252]),
          .dbg_lcu_flags2(_611[1251:1220]),
          .dbg_lcu_flags1(_611[1219:1188]),
          .dbg_lcu_flags0(_611[1187:1156]),
          .dbg_word3(_611[1155:1124]),
          .dbg_word2(_611[1123:1092]),
          .dbg_word1(_611[1091:1060]),
          .dbg_word0(_611[1059:1028]),
          .dbg_instr3(_611[1027:1012]),
          .dbg_instr2(_611[1011:996]),
          .dbg_instr1(_611[995:980]),
          .dbg_instr0(_611[979:964]),
          .dbg_phase3(_611[963:939]),
          .dbg_phase2(_611[938:914]),
          .dbg_phase1(_611[913:889]),
          .dbg_phase0(_611[888:864]),
          .dbg_exec_stalled3(_611[863:863]),
          .dbg_exec_stalled2(_611[862:862]),
          .dbg_exec_stalled1(_611[861:861]),
          .dbg_exec_stalled0(_611[860:860]),
          .dbg_cnt3(_611[859:828]),
          .dbg_cnt2(_611[827:796]),
          .dbg_cnt1(_611[795:764]),
          .dbg_cnt0(_611[763:732]),
          .dbg_osr3(_611[731:700]),
          .dbg_osr2(_611[699:668]),
          .dbg_osr1(_611[667:636]),
          .dbg_osr0(_611[635:604]),
          .dbg_isr3(_611[603:572]),
          .dbg_isr2(_611[571:540]),
          .dbg_isr1(_611[539:508]),
          .dbg_isr0(_611[507:476]),
          .dbg_y3(_611[475:444]),
          .dbg_y2(_611[443:412]),
          .dbg_y1(_611[411:380]),
          .dbg_y0(_611[379:348]),
          .dbg_x3(_611[347:316]),
          .dbg_x2(_611[315:284]),
          .dbg_x1(_611[283:252]),
          .dbg_x0(_611[251:220]),
          .dbg_pc3(_611[219:215]),
          .dbg_pc2(_611[214:210]),
          .dbg_pc1(_611[209:205]),
          .dbg_pc0(_611[204:200]),
          .fdebug(_611[199:168]),
          .flevel(_611[167:136]),
          .fstat(_611[135:104]),
          .rxf_data(_611[103:72]),
          .irq(_611[71:64]),
          .pins_oe(_611[63:32]),
          .pins_out(_611[31:0]) );
    assign _621 = _611[1059:1028];
    assign _16 = _621;
    assign _522 = _203 == _547;
    assign _519 = _199 == _571;
    assign _517 = _104 & _197;
    assign _520 = _517 & _519;
    assign _523 = _520 & _522;
    assign _514 = _42[0:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _524 <= _640;
        else
            if (_523)
                _524 <= _514;
    end
    assign _630 = { _643,
                    _524 };
    assign _312 = _203 == _481;
    assign _309 = _199 == _571;
    assign _307 = _104 & _197;
    assign _310 = _307 & _309;
    assign _313 = _310 & _312;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _314 <= _325;
        else
            if (_313)
                _314 <= _42;
    end
    assign _278 = _203 == _438;
    assign _275 = _199 == _571;
    assign _273 = _104 & _197;
    assign _276 = _273 & _275;
    assign _279 = _276 & _278;
    assign _270 = _42 & _293;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _280 <= _295;
        else
            if (_279)
                _280 <= _270;
    end
    assign _242 = _203 == _607;
    assign _239 = _199 == _571;
    assign _237 = _104 & _197;
    assign _240 = _237 & _239;
    assign _243 = _240 & _242;
    assign _234 = _42 & _257;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _244 <= _259;
        else
            if (_243)
                _244 <= _234;
    end
    assign _627 = _244[30:0];
    assign _628 = { _640,
                    _627 };
    assign _205 = _203 == _606;
    assign _201 = _199 == _571;
    assign _102 = 5'b11111;
    assign _103 = _95 == _102;
    assign _100 = ~ _99;
    assign _78 = _67 & _77;
    assign _101 = _78 & _100;
    assign _104 = _101 & _103;
    assign _198 = _104 & _197;
    assign _202 = _198 & _201;
    assign _206 = _202 & _205;
    assign _190 = _42 & _220;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _207 <= _222;
        else
            if (_206)
                _207 <= _190;
    end
    assign _203 = _131[5:2];
    always @* begin
        case (_203)
        0:
            _631 <= _207;
        1:
            _631 <= _628;
        2:
            _631 <= _280;
        3:
            _631 <= _364;
        4:
            _631 <= _364;
        5:
            _631 <= _314;
        6:
            _631 <= _630;
        7:
            _631 <= _364;
        8:
            _631 <= _364;
        9:
            _631 <= _364;
        10:
            _631 <= _364;
        11:
            _631 <= _364;
        12:
            _631 <= _364;
        13:
            _631 <= _364;
        14:
            _631 <= _364;
        default:
            _631 <= _364;
        endcase
    end
    assign _632 = _631 | _16;
    assign _199 = _131[7:6];
    always @* begin
        case (_199)
        0:
            _647 <= _632;
        1:
            _647 <= _639;
        2:
            _647 <= _646;
        default:
            _647 <= _364;
        endcase
    end
    assign _195 = _131[8:8];
    assign _196 = ~ _195;
    assign _193 = _131[9:9];
    assign _194 = _134 & _193;
    assign _197 = _194 & _196;
    assign _648 = _197 ? _647 : _364;
    assign _138 = _131[8:8];
    assign _139 = ~ _138;
    assign _135 = _131[9:9];
    assign _136 = ~ _135;
    assign _133 = 6'b000000;
    assign _130 = 16'b0000000000000000;
    assign _622 = _42[30:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _625 <= _643;
        else
            if (_67)
                _625 <= _622;
    end
    assign _17 = _625;
    assign _42 = { _17,
                   _41 };
    assign _125 = _42[15:2];
    assign _127 = { _125,
                    _571 };
    assign _122 = 16'b0000000000000100;
    assign _123 = _18 + _122;
    assign _18 = _131;
    assign _116 = 5'b00001;
    assign _117 = _95 == _116;
    assign _114 = ~ _77;
    assign _115 = _67 & _114;
    assign _118 = _115 & _117;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _119 <= gnd;
        else
            if (_118)
                _119 <= _41;
    end
    assign _120 = ~ _119;
    assign _110 = _95 == _477;
    assign _108 = _95 == _102;
    assign _111 = _99 ? _110 : _108;
    assign _106 = _67 & _77;
    assign _112 = _106 & _111;
    assign _121 = _112 & _120;
    assign _124 = _121 ? _123 : _18;
    assign _105 = _67 & _85;
    assign _128 = _105 ? _127 : _124;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _131 <= _130;
        else
            _131 <= _128;
    end
    assign _132 = _131[15:10];
    assign _134 = _132 == _133;
    assign _137 = _134 & _136;
    assign _140 = _137 & _139;
    assign _673 = _140 ? _672 : _648;
    assign _19 = _673;
    assign _353 = _22[30:0];
    assign _355 = { _353,
                    _640 };
    assign _350 = 5'b00111;
    assign _351 = _95 == _350;
    assign _96 = 5'b00000;
    assign _97 = _95 == _96;
    assign _80 = ~ _77;
    assign _81 = _67 & _80;
    assign _98 = _81 & _97;
    assign _31 = _28[6:6];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _39 <= gnd;
        else
            _39 <= _31;
    end
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _41 <= gnd;
        else
            _41 <= _39;
    end
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _99 <= gnd;
        else
            if (_98)
                _99 <= _41;
    end
    assign _71 = 5'b10111;
    assign _87 = _20 + _116;
    assign _84 = _20 == _71;
    assign _82 = ~ _21;
    assign _85 = _82 & _84;
    assign _89 = _85 ? _96 : _87;
    assign _90 = _67 ? _89 : _20;
    assign _92 = _69 ? _96 : _90;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _95 <= _96;
        else
            _95 <= _92;
    end
    assign _20 = _95;
    assign _72 = _20 == _71;
    assign _73 = _67 & _72;
    assign _21 = _77;
    assign _74 = _21 | _73;
    assign _70 = ~ _69;
    assign _75 = _70 & _74;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _77 <= gnd;
        else
            _77 <= _75;
    end
    assign _348 = _67 & _77;
    assign _349 = _348 & _99;
    assign _352 = _349 & _351;
    assign _356 = _352 ? _19 : _355;
    assign _22 = _365;
    assign _66 = ~ _65;
    assign _62 = ~ _61;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _54 <= gnd;
        else
            _54 <= _52;
    end
    assign _55 = ~ _54;
    assign _48 = _28[5:5];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _50 <= gnd;
        else
            _50 <= _48;
    end
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _52 <= gnd;
        else
            _52 <= _50;
    end
    assign _56 = _52 & _55;
    assign _63 = _56 & _62;
    assign _67 = _63 & _66;
    assign _357 = _67 ? _356 : _22;
    assign _346 = ~ _65;
    assign _347 = _61 & _346;
    assign _359 = _347 ? _364 : _357;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _65 <= vdd;
        else
            _65 <= _61;
    end
    assign gnd = 1'b0;
    assign _24 = rst_n;
    assign vdd = 1'b1;
    always @(posedge _26 or negedge _24) begin
        if (_24 == 0)
            rst_sync1 <= gnd;
        else
            rst_sync1 <= vdd;
    end
    always @(posedge _26 or negedge _24) begin
        if (_24 == 0)
            core_rst_n <= gnd;
        else
            core_rst_n <= rst_sync1;
    end
    assign _26 = clk;
    assign _28 = ui_in;
    assign _57 = _28[7:7];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _59 <= vdd;
        else
            _59 <= _57;
    end
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _61 <= vdd;
        else
            _61 <= _59;
    end
    assign _68 = ~ _61;
    assign _69 = _68 & _65;
    assign _362 = _69 ? _361 : _359;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _365 <= _364;
        else
            _365 <= _362;
    end
    assign _366 = _365[31:31];
    assign _390 = { _366,
                    _388,
                    _389 };
    assign uo_out = _390;
    assign uio_out = _165;
    assign uio_oe = _163;

endmodule
