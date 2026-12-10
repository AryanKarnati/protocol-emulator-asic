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
module sm_0 (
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
module lcu (
    in_right,
    out_base,
    in_n,
    in_fire,
    pins,
    out_data0,
    out_proc,
    out_pins1,
    wr_reg,
    wr,
    wdata,
    set_fire,
    rst_n,
    clk,
    set_imm,
    vpins,
    stuff_out,
    no_shift,
    coded,
    level,
    dm,
    in_val,
    in_short,
    crc,
    cfg_rd,
    poly_rd,
    rxcfg_rd,
    dbg_flags,
    dbg_stage,
    dbg_p,
    dbg_t,
    dbg_i
);

    input in_right;
    input [4:0] out_base;
    input [5:0] in_n;
    input in_fire;
    input [31:0] pins;
    input out_data0;
    input out_proc;
    input out_pins1;
    input [1:0] wr_reg;
    input wr;
    input [31:0] wdata;
    input set_fire;
    input rst_n;
    input clk;
    input [4:0] set_imm;
    output [7:0] vpins;
    output stuff_out;
    output no_shift;
    output coded;
    output level;
    output [31:0] dm;
    output [31:0] in_val;
    output in_short;
    output [31:0] crc;
    output [31:0] cfg_rd;
    output [31:0] poly_rd;
    output [31:0] rxcfg_rd;
    output [31:0] dbg_flags;
    output [31:0] dbg_stage;
    output [20:0] dbg_p;
    output [16:0] dbg_t;
    output [4:0] dbg_i;

    wire [7:0] _68;
    wire [31:0] _69;
    wire [31:0] cfg_rd_0;
    wire [31:0] _392;
    wire [31:0] _390;
    wire _387;
    wire [31:0] _388;
    wire _382;
    wire _381;
    wire _380;
    wire _379;
    wire _378;
    wire _377;
    wire _376;
    wire _375;
    wire _374;
    wire _373;
    wire _372;
    wire _371;
    wire _370;
    wire _369;
    wire _368;
    wire _367;
    wire _366;
    wire _365;
    wire _364;
    wire _363;
    wire _362;
    wire _361;
    wire _360;
    wire _359;
    wire _358;
    wire _357;
    wire _356;
    wire _355;
    wire _354;
    wire _353;
    wire _352;
    wire [5:0] _348;
    wire _349;
    wire [5:0] _346;
    wire _347;
    wire [5:0] _344;
    wire _345;
    wire [5:0] _342;
    wire _343;
    wire [5:0] _340;
    wire _341;
    wire [5:0] _338;
    wire _339;
    wire [5:0] _336;
    wire _337;
    wire [5:0] _334;
    wire _335;
    wire [5:0] _332;
    wire _333;
    wire [5:0] _330;
    wire _331;
    wire [5:0] _328;
    wire _329;
    wire [5:0] _326;
    wire _327;
    wire [5:0] _324;
    wire _325;
    wire [5:0] _322;
    wire _323;
    wire [5:0] _320;
    wire _321;
    wire [5:0] _318;
    wire _319;
    wire [5:0] _316;
    wire _317;
    wire [5:0] _314;
    wire _315;
    wire [5:0] _312;
    wire _313;
    wire [5:0] _310;
    wire _311;
    wire [5:0] _308;
    wire _309;
    wire [5:0] _306;
    wire _307;
    wire [5:0] _304;
    wire _305;
    wire [5:0] _302;
    wire _303;
    wire [5:0] _300;
    wire _301;
    wire [5:0] _298;
    wire _299;
    wire [5:0] _296;
    wire _297;
    wire [5:0] _294;
    wire _295;
    wire [5:0] _292;
    wire _293;
    wire [5:0] _290;
    wire _291;
    wire [5:0] _288;
    wire _289;
    wire [4:0] _283;
    wire [5:0] _284;
    wire [5:0] _286;
    wire [5:0] _282;
    wire _287;
    wire [31:0] _350;
    wire _351;
    wire [31:0] _383;
    wire [31:0] crc_step;
    wire [1:0] _79;
    wire _80;
    wire _81;
    reg [31:0] poly_q;
    wire _272;
    wire _271;
    wire fb;
    wire crc_bit;
    wire _274;
    wire [1:0] _275;
    wire [3:0] _276;
    wire [7:0] _277;
    wire [15:0] _278;
    wire [31:0] _279;
    wire [31:0] _280;
    wire [30:0] _250;
    wire _249;
    wire [31:0] _251;
    wire [30:0] _246;
    wire [31:0] _248;
    wire _245;
    wire [31:0] _252;
    wire [31:0] _281;
    wire [31:0] _385;
    wire _199;
    wire _198;
    wire _200;
    wire _201;
    wire _196;
    wire _178;
    wire _197;
    wire tx_crc_fire;
    wire _177;
    wire _243;
    wire _176;
    wire crc_fire;
    wire [31:0] _386;
    wire [31:0] _389;
    wire [1:0] _171;
    wire _172;
    wire _173;
    wire [31:0] _391;
    reg [31:0] _394;
    wire [31:0] _9;
    wire in_short_0;
    wire _721;
    wire _719;
    wire _717;
    wire _715;
    wire _713;
    wire _711;
    wire _709;
    wire _707;
    wire _705;
    wire _703;
    wire _701;
    wire _699;
    wire _697;
    wire _695;
    wire _693;
    wire _691;
    wire _689;
    wire _687;
    wire _685;
    wire _683;
    wire _681;
    wire _679;
    wire _677;
    wire _675;
    wire _673;
    wire _671;
    wire _669;
    wire _667;
    wire _665;
    wire _663;
    wire _661;
    wire _659;
    wire [31:0] _722;
    wire [31:0] _723;
    wire _655;
    wire _653;
    wire _651;
    wire _649;
    wire _647;
    wire _645;
    wire _643;
    wire _641;
    wire _639;
    wire _637;
    wire _635;
    wire _633;
    wire _631;
    wire _629;
    wire _627;
    wire _625;
    wire _623;
    wire _621;
    wire _619;
    wire _617;
    wire _615;
    wire _613;
    wire _611;
    wire _609;
    wire _607;
    wire _605;
    wire _603;
    wire _601;
    wire _599;
    wire _597;
    wire _595;
    wire _593;
    wire [31:0] _656;
    wire _590;
    wire _589;
    wire _588;
    wire _587;
    wire _586;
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
    wire [15:0] _419;
    wire [15:0] _418;
    wire [31:0] _420;
    wire [23:0] _415;
    wire [7:0] _414;
    wire [31:0] _416;
    wire [27:0] _411;
    wire [3:0] _410;
    wire [31:0] _412;
    wire [29:0] _407;
    wire [1:0] _406;
    wire [31:0] _408;
    wire [30:0] _403;
    wire _402;
    wire [31:0] _404;
    wire [15:0] _551;
    wire [15:0] _550;
    wire [31:0] _552;
    wire [23:0] _546;
    wire [31:0] _548;
    wire [3:0] _543;
    wire [27:0] _542;
    wire [31:0] _544;
    wire [1:0] _539;
    wire [29:0] _538;
    wire [31:0] _540;
    wire [31:0] _536;
    wire [31:0] _535;
    wire _534;
    wire [31:0] _537;
    wire _533;
    wire [31:0] _541;
    wire _532;
    wire [31:0] _545;
    wire _531;
    wire [31:0] _549;
    wire [4:0] _529;
    wire _530;
    wire [31:0] _553;
    wire _528;
    wire [31:0] _554;
    wire _518;
    wire _517;
    wire _516;
    wire _515;
    wire _514;
    wire _513;
    wire _512;
    wire _511;
    wire _510;
    wire _509;
    wire _508;
    wire _507;
    wire _506;
    wire _505;
    wire _504;
    wire _503;
    wire _502;
    wire _501;
    wire _500;
    wire _499;
    wire _498;
    wire _497;
    wire _496;
    wire _495;
    wire _494;
    wire _493;
    wire _492;
    wire _491;
    wire _490;
    wire _489;
    wire _488;
    wire _485;
    wire _483;
    wire _481;
    wire _479;
    wire _477;
    wire _475;
    wire _473;
    wire _471;
    wire _469;
    wire _467;
    wire _465;
    wire _463;
    wire _461;
    wire _459;
    wire _457;
    wire _455;
    wire _453;
    wire _451;
    wire _449;
    wire _447;
    wire _445;
    wire _443;
    wire _441;
    wire _439;
    wire _437;
    wire _435;
    wire _433;
    wire _431;
    wire _429;
    wire _427;
    wire _425;
    wire _423;
    wire [31:0] _486;
    wire _487;
    wire [31:0] _519;
    wire [31:0] _520;
    wire [31:0] _521;
    wire [31:0] _522;
    wire [31:0] _555;
    wire [31:0] _556;
    reg [31:0] _558;
    wire [31:0] _12;
    wire _401;
    wire [31:0] _405;
    wire _400;
    wire [31:0] _409;
    wire _399;
    wire [31:0] _413;
    wire _398;
    wire [31:0] _417;
    wire [4:0] _396;
    wire _397;
    wire [31:0] _421;
    wire _559;
    wire [31:0] _591;
    wire [31:0] _657;
    wire _14;
    wire [31:0] in_val_0;
    wire [4:0] _796;
    wire _797;
    wire [4:0] _794;
    wire _795;
    wire [4:0] _792;
    wire _793;
    wire [4:0] _790;
    wire _791;
    wire [4:0] _788;
    wire _789;
    wire [4:0] _786;
    wire _787;
    wire [4:0] _784;
    wire _785;
    wire [4:0] _782;
    wire _783;
    wire [4:0] _780;
    wire _781;
    wire [4:0] _778;
    wire _779;
    wire [4:0] _776;
    wire _777;
    wire [4:0] _774;
    wire _775;
    wire [4:0] _772;
    wire _773;
    wire [4:0] _770;
    wire _771;
    wire [4:0] _768;
    wire _769;
    wire [4:0] _766;
    wire _767;
    wire [4:0] _764;
    wire _765;
    wire [4:0] _762;
    wire _763;
    wire [4:0] _760;
    wire _761;
    wire [4:0] _758;
    wire _759;
    wire [4:0] _756;
    wire _757;
    wire [4:0] _754;
    wire _755;
    wire [4:0] _752;
    wire _753;
    wire [4:0] _750;
    wire _751;
    wire [4:0] _748;
    wire _749;
    wire [4:0] _746;
    wire _747;
    wire [4:0] _744;
    wire _745;
    wire [4:0] _742;
    wire _743;
    wire [4:0] _740;
    wire _741;
    wire [4:0] _738;
    wire _739;
    wire [4:0] _736;
    wire _737;
    wire [4:0] _734;
    wire [4:0] _17;
    wire [4:0] _733;
    wire _735;
    wire [31:0] _798;
    wire _725;
    wire _726;
    wire [1:0] _727;
    wire [3:0] _728;
    wire [7:0] _729;
    wire [15:0] _730;
    wire [31:0] _731;
    wire [31:0] _799;
    wire _812;
    wire _813;
    wire _814;
    wire _805;
    wire _803;
    wire _807;
    wire _808;
    reg _810;
    wire _19;
    wire _804;
    wire tx_level_new;
    wire _802;
    wire _811;
    wire level_0;
    wire _816;
    wire _817;
    wire _818;
    wire no_shift_0;
    wire _166;
    wire _165;
    wire _164;
    wire _163;
    wire _162;
    wire _161;
    wire _160;
    wire _159;
    wire _158;
    wire _157;
    wire _156;
    wire _155;
    wire _154;
    wire _153;
    wire _152;
    wire _151;
    wire _150;
    wire _149;
    wire _148;
    wire _147;
    wire _146;
    wire _145;
    wire _144;
    wire _143;
    wire [4:0] _142;
    reg s2;
    wire _168;
    wire _139;
    wire _112;
    wire _140;
    wire v24;
    wire _110;
    wire v25;
    wire [5:0] _884;
    wire [5:0] _25;
    wire [5:0] _523;
    wire _526;
    wire app;
    wire [5:0] _821;
    wire [5:0] _822;
    wire [5:0] _824;
    reg [5:0] _827;
    wire [5:0] _26;
    wire _28;
    wire [5:0] cnt_after;
    wire _885;
    wire _241;
    wire rx_data;
    wire ovf;
    wire _878;
    wire _879;
    wire _880;
    wire _881;
    wire [2:0] _862;
    wire [2:0] _855;
    wire [2:0] _856;
    wire _829;
    wire _830;
    wire _831;
    wire _832;
    reg _834;
    wire _29;
    wire _849;
    wire _847;
    wire _848;
    wire _850;
    wire [2:0] _852;
    wire [2:0] _843;
    wire [2:0] _840;
    wire _841;
    wire [2:0] _844;
    wire _267;
    wire _268;
    wire _835;
    wire _836;
    reg _838;
    wire _30;
    wire _263;
    wire _264;
    wire _262;
    wire _265;
    wire _261;
    wire _266;
    wire rx_bit;
    wire [2:0] _845;
    wire [2:0] _853;
    wire [2:0] _857;
    wire rx_upd;
    wire [2:0] _858;
    wire [2:0] _860;
    reg [2:0] _863;
    wire [2:0] _31;
    wire _238;
    wire _239;
    wire acc_g;
    wire _221;
    wire [18:0] _213;
    wire [20:0] _214;
    wire _215;
    wire _216;
    wire _872;
    wire _873;
    wire _874;
    wire _875;
    reg _877;
    wire _32;
    wire _206;
    wire _207;
    wire _208;
    wire sample;
    wire sample_nrzi;
    wire rx_del;
    wire _237;
    wire stuff_rx;
    wire rx_err_st;
    wire _883;
    wire _887;
    wire _888;
    reg _890;
    wire v26;
    wire [2:0] _98;
    wire [5:0] _99;
    wire [5:0] _101;
    wire [4:0] _102;
    wire [5:0] _104;
    wire [4:0] _903;
    wire _901;
    wire [4:0] _904;
    wire [20:0] _867;
    wire [21:0] _868;
    wire [20:0] _864;
    wire [20:0] _209;
    wire [20:0] _891;
    wire [20:0] _892;
    wire [20:0] _893;
    wire [20:0] _895;
    reg [20:0] _898;
    wire [20:0] _34;
    wire _203;
    wire _205;
    wire [20:0] _210;
    wire [20:0] _865;
    wire [21:0] _866;
    wire [21:0] _869;
    wire _870;
    wire _871;
    wire wrap;
    wire [4:0] _905;
    wire [4:0] _907;
    wire [4:0] _908;
    wire [4:0] _910;
    reg [4:0] _913;
    wire [4:0] _35;
    wire [5:0] _89;
    wire _105;
    wire idle_ge;
    wire _946;
    wire [21:0] _226;
    wire [22:0] _228;
    wire [22:0] _229;
    wire _232;
    wire [20:0] _917;
    wire [22:0] _919;
    wire [19:0] _212;
    wire [22:0] _225;
    wire [22:0] _920;
    wire [16:0] _936;
    wire [16:0] _930;
    wire [16:0] _927;
    wire [16:0] _924;
    wire _925;
    wire [16:0] _928;
    wire [16:0] _929;
    wire [16:0] _931;
    wire [16:0] _932;
    wire [16:0] _934;
    reg [16:0] _937;
    wire [16:0] _36;
    wire [22:0] _231;
    wire _921;
    wire _922;
    wire _915;
    wire _914;
    wire _916;
    wire vio_c;
    wire _938;
    wire _939;
    wire _940;
    wire _941;
    reg _943;
    wire _37;
    wire _233;
    reg _945;
    wire _38;
    wire _137;
    wire _136;
    wire _135;
    wire _134;
    wire _133;
    wire _132;
    wire _131;
    wire _130;
    wire _129;
    wire _128;
    wire _127;
    wire _126;
    wire _125;
    wire _124;
    wire _123;
    wire _122;
    wire _121;
    wire _120;
    wire _119;
    wire _118;
    wire _117;
    wire _116;
    wire _115;
    wire [31:0] _40;
    wire _114;
    wire [1:0] _74;
    wire _75;
    wire _76;
    wire [31:0] _70;
    wire [31:0] _71;
    reg [31:0] rxcfg_q;
    wire [4:0] _113;
    reg s;
    wire edge_0;
    wire acc;
    wire _947;
    wire [1:0] _218;
    wire _220;
    wire man_on;
    wire _948;
    wire _949;
    reg _951;
    wire _41;
    wire _107;
    wire _87;
    wire v27;
    wire _1007;
    wire _1006;
    wire _1008;
    wire [2:0] _996;
    wire _989;
    wire _987;
    wire _988;
    wire _990;
    wire [2:0] _992;
    wire [2:0] _983;
    wire _981;
    wire [2:0] _984;
    wire _955;
    wire _956;
    reg _958;
    wire _42;
    wire _963;
    wire _964;
    wire _965;
    wire _966;
    reg _968;
    wire _43;
    wire _256;
    wire _257;
    wire _45;
    wire _258;
    wire _253;
    wire coded_m2;
    wire b;
    wire [2:0] _985;
    wire _255;
    wire [2:0] _993;
    wire _953;
    wire _952;
    wire man_first_proc;
    wire _969;
    wire _970;
    reg _972;
    wire _46;
    wire _193;
    wire _194;
    wire stuff_out_0;
    wire [2:0] _997;
    wire vdd;
    wire gnd;
    wire _974;
    wire _973;
    wire _975;
    wire _976;
    reg _978;
    wire _47;
    wire [1:0] _181;
    wire _183;
    wire _959;
    wire _960;
    wire _49;
    wire _51;
    wire coded_0;
    wire coded_proc;
    wire _961;
    wire tx_run_en;
    wire [2:0] _998;
    wire _174;
    wire clr;
    wire [2:0] _1000;
    reg [2:0] _1003;
    wire [2:0] _52;
    wire _190;
    wire _191;
    wire [1:0] _54;
    wire _95;
    wire _56;
    wire _96;
    wire [23:0] _93;
    wire [31:0] _58;
    wire [23:0] _91;
    reg [23:0] cfg_q;
    wire [2:0] _185;
    wire _187;
    wire _188;
    wire _184;
    wire stuff_active;
    wire stuff_due_tx;
    wire _60;
    wire _62;
    wire _64;
    wire [4:0] _66;
    wire [3:0] _83;
    reg [3:0] en_q;
    wire _179;
    wire _1005;
    wire v28;
    wire [7:0] vpins_0;
    assign _68 = 8'b00000000;
    assign _69 = { _68,
                   v26,
                   _38,
                   _41,
                   _37,
                   _32,
                   _30,
                   _46,
                   _42,
                   _47,
                   _19,
                   _43,
                   _52,
                   _29,
                   _31,
                   _26 };
    assign cfg_rd_0 = { v27,
                        v26,
                        v25,
                        v24,
                        en_q,
                        cfg_q };
    assign _392 = 32'b00000000000000000000000000000000;
    assign _390 = _58 & crc_step;
    assign _387 = cfg_q[19:19];
    assign _388 = _387 ? crc_step : _392;
    assign _382 = _350[31:31];
    assign _381 = _350[30:30];
    assign _380 = _350[29:29];
    assign _379 = _350[28:28];
    assign _378 = _350[27:27];
    assign _377 = _350[26:26];
    assign _376 = _350[25:25];
    assign _375 = _350[24:24];
    assign _374 = _350[23:23];
    assign _373 = _350[22:22];
    assign _372 = _350[21:21];
    assign _371 = _350[20:20];
    assign _370 = _350[19:19];
    assign _369 = _350[18:18];
    assign _368 = _350[17:17];
    assign _367 = _350[16:16];
    assign _366 = _350[15:15];
    assign _365 = _350[14:14];
    assign _364 = _350[13:13];
    assign _363 = _350[12:12];
    assign _362 = _350[11:11];
    assign _361 = _350[10:10];
    assign _360 = _350[9:9];
    assign _359 = _350[8:8];
    assign _358 = _350[7:7];
    assign _357 = _350[6:6];
    assign _356 = _350[5:5];
    assign _355 = _350[4:4];
    assign _354 = _350[3:3];
    assign _353 = _350[2:2];
    assign _352 = _350[1:1];
    assign _348 = 6'b000000;
    assign _349 = _348 < _286;
    assign _346 = 6'b000001;
    assign _347 = _346 < _286;
    assign _344 = 6'b000010;
    assign _345 = _344 < _286;
    assign _342 = 6'b000011;
    assign _343 = _342 < _286;
    assign _340 = 6'b000100;
    assign _341 = _340 < _286;
    assign _338 = 6'b000101;
    assign _339 = _338 < _286;
    assign _336 = 6'b000110;
    assign _337 = _336 < _286;
    assign _334 = 6'b000111;
    assign _335 = _334 < _286;
    assign _332 = 6'b001000;
    assign _333 = _332 < _286;
    assign _330 = 6'b001001;
    assign _331 = _330 < _286;
    assign _328 = 6'b001010;
    assign _329 = _328 < _286;
    assign _326 = 6'b001011;
    assign _327 = _326 < _286;
    assign _324 = 6'b001100;
    assign _325 = _324 < _286;
    assign _322 = 6'b001101;
    assign _323 = _322 < _286;
    assign _320 = 6'b001110;
    assign _321 = _320 < _286;
    assign _318 = 6'b001111;
    assign _319 = _318 < _286;
    assign _316 = 6'b010000;
    assign _317 = _316 < _286;
    assign _314 = 6'b010001;
    assign _315 = _314 < _286;
    assign _312 = 6'b010010;
    assign _313 = _312 < _286;
    assign _310 = 6'b010011;
    assign _311 = _310 < _286;
    assign _308 = 6'b010100;
    assign _309 = _308 < _286;
    assign _306 = 6'b010101;
    assign _307 = _306 < _286;
    assign _304 = 6'b010110;
    assign _305 = _304 < _286;
    assign _302 = 6'b010111;
    assign _303 = _302 < _286;
    assign _300 = 6'b011000;
    assign _301 = _300 < _286;
    assign _298 = 6'b011001;
    assign _299 = _298 < _286;
    assign _296 = 6'b011010;
    assign _297 = _296 < _286;
    assign _294 = 6'b011011;
    assign _295 = _294 < _286;
    assign _292 = 6'b011100;
    assign _293 = _292 < _286;
    assign _290 = 6'b011101;
    assign _291 = _290 < _286;
    assign _288 = 6'b011110;
    assign _289 = _288 < _286;
    assign _283 = cfg_q[17:13];
    assign _284 = { gnd,
                    _283 };
    assign _286 = _284 + _346;
    assign _282 = 6'b011111;
    assign _287 = _282 < _286;
    assign _350 = { _287,
                    _289,
                    _291,
                    _293,
                    _295,
                    _297,
                    _299,
                    _301,
                    _303,
                    _305,
                    _307,
                    _309,
                    _311,
                    _313,
                    _315,
                    _317,
                    _319,
                    _321,
                    _323,
                    _325,
                    _327,
                    _329,
                    _331,
                    _333,
                    _335,
                    _337,
                    _339,
                    _341,
                    _343,
                    _345,
                    _347,
                    _349 };
    assign _351 = _350[0:0];
    assign _383 = { _351,
                    _352,
                    _353,
                    _354,
                    _355,
                    _356,
                    _357,
                    _358,
                    _359,
                    _360,
                    _361,
                    _362,
                    _363,
                    _364,
                    _365,
                    _366,
                    _367,
                    _368,
                    _369,
                    _370,
                    _371,
                    _372,
                    _373,
                    _374,
                    _375,
                    _376,
                    _377,
                    _378,
                    _379,
                    _380,
                    _381,
                    _382 };
    assign crc_step = _245 ? _350 : _383;
    assign _79 = 2'b01;
    assign _80 = _54 == _79;
    assign _81 = _56 & _80;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            poly_q <= _392;
        else
            if (_81)
                poly_q <= _58;
    end
    assign _272 = _9[0:0];
    assign _271 = _9[31:31];
    assign fb = _245 ? _272 : _271;
    assign crc_bit = _177 ? rx_bit : b;
    assign _274 = crc_bit ^ fb;
    assign _275 = { _274,
                    _274 };
    assign _276 = { _275,
                    _275 };
    assign _277 = { _276,
                    _276 };
    assign _278 = { _277,
                    _277 };
    assign _279 = { _278,
                    _278 };
    assign _280 = _279 & poly_q;
    assign _250 = _9[31:1];
    assign _249 = 1'b0;
    assign _251 = { _249,
                    _250 };
    assign _246 = _9[30:0];
    assign _248 = { _246,
                    _249 };
    assign _245 = cfg_q[18:18];
    assign _252 = _245 ? _251 : _248;
    assign _281 = _252 ^ _280;
    assign _385 = _281 & crc_step;
    assign _199 = ~ _47;
    assign _198 = coded_0 & _183;
    assign _200 = _198 & _199;
    assign _201 = ~ _200;
    assign _196 = ~ stuff_out_0;
    assign _178 = _51 & _49;
    assign _197 = _178 & _196;
    assign tx_crc_fire = _197 & _201;
    assign _177 = cfg_q[12:12];
    assign _243 = _177 ? rx_data : tx_crc_fire;
    assign _176 = en_q[0:0];
    assign crc_fire = _176 & _243;
    assign _386 = crc_fire ? _385 : _9;
    assign _389 = clr ? _388 : _386;
    assign _171 = 2'b11;
    assign _172 = _54 == _171;
    assign _173 = _56 & _172;
    assign _391 = _173 ? _390 : _389;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _394 <= _392;
        else
            _394 <= _391;
    end
    assign _9 = _394;
    assign in_short_0 = _26 < _25;
    assign _721 = _348 < _25;
    assign _719 = _346 < _25;
    assign _717 = _344 < _25;
    assign _715 = _342 < _25;
    assign _713 = _340 < _25;
    assign _711 = _338 < _25;
    assign _709 = _336 < _25;
    assign _707 = _334 < _25;
    assign _705 = _332 < _25;
    assign _703 = _330 < _25;
    assign _701 = _328 < _25;
    assign _699 = _326 < _25;
    assign _697 = _324 < _25;
    assign _695 = _322 < _25;
    assign _693 = _320 < _25;
    assign _691 = _318 < _25;
    assign _689 = _316 < _25;
    assign _687 = _314 < _25;
    assign _685 = _312 < _25;
    assign _683 = _310 < _25;
    assign _681 = _308 < _25;
    assign _679 = _306 < _25;
    assign _677 = _304 < _25;
    assign _675 = _302 < _25;
    assign _673 = _300 < _25;
    assign _671 = _298 < _25;
    assign _669 = _296 < _25;
    assign _667 = _294 < _25;
    assign _665 = _292 < _25;
    assign _663 = _290 < _25;
    assign _661 = _288 < _25;
    assign _659 = _282 < _25;
    assign _722 = { _659,
                    _661,
                    _663,
                    _665,
                    _667,
                    _669,
                    _671,
                    _673,
                    _675,
                    _677,
                    _679,
                    _681,
                    _683,
                    _685,
                    _687,
                    _689,
                    _691,
                    _693,
                    _695,
                    _697,
                    _699,
                    _701,
                    _703,
                    _705,
                    _707,
                    _709,
                    _711,
                    _713,
                    _715,
                    _717,
                    _719,
                    _721 };
    assign _723 = _12 & _722;
    assign _655 = _348 < _25;
    assign _653 = _346 < _25;
    assign _651 = _344 < _25;
    assign _649 = _342 < _25;
    assign _647 = _340 < _25;
    assign _645 = _338 < _25;
    assign _643 = _336 < _25;
    assign _641 = _334 < _25;
    assign _639 = _332 < _25;
    assign _637 = _330 < _25;
    assign _635 = _328 < _25;
    assign _633 = _326 < _25;
    assign _631 = _324 < _25;
    assign _629 = _322 < _25;
    assign _627 = _320 < _25;
    assign _625 = _318 < _25;
    assign _623 = _316 < _25;
    assign _621 = _314 < _25;
    assign _619 = _312 < _25;
    assign _617 = _310 < _25;
    assign _615 = _308 < _25;
    assign _613 = _306 < _25;
    assign _611 = _304 < _25;
    assign _609 = _302 < _25;
    assign _607 = _300 < _25;
    assign _605 = _298 < _25;
    assign _603 = _296 < _25;
    assign _601 = _294 < _25;
    assign _599 = _292 < _25;
    assign _597 = _290 < _25;
    assign _595 = _288 < _25;
    assign _593 = _282 < _25;
    assign _656 = { _593,
                    _595,
                    _597,
                    _599,
                    _601,
                    _603,
                    _605,
                    _607,
                    _609,
                    _611,
                    _613,
                    _615,
                    _617,
                    _619,
                    _621,
                    _623,
                    _625,
                    _627,
                    _629,
                    _631,
                    _633,
                    _635,
                    _637,
                    _639,
                    _641,
                    _643,
                    _645,
                    _647,
                    _649,
                    _651,
                    _653,
                    _655 };
    assign _590 = _421[31:31];
    assign _589 = _421[30:30];
    assign _588 = _421[29:29];
    assign _587 = _421[28:28];
    assign _586 = _421[27:27];
    assign _585 = _421[26:26];
    assign _584 = _421[25:25];
    assign _583 = _421[24:24];
    assign _582 = _421[23:23];
    assign _581 = _421[22:22];
    assign _580 = _421[21:21];
    assign _579 = _421[20:20];
    assign _578 = _421[19:19];
    assign _577 = _421[18:18];
    assign _576 = _421[17:17];
    assign _575 = _421[16:16];
    assign _574 = _421[15:15];
    assign _573 = _421[14:14];
    assign _572 = _421[13:13];
    assign _571 = _421[12:12];
    assign _570 = _421[11:11];
    assign _569 = _421[10:10];
    assign _568 = _421[9:9];
    assign _567 = _421[8:8];
    assign _566 = _421[7:7];
    assign _565 = _421[6:6];
    assign _564 = _421[5:5];
    assign _563 = _421[4:4];
    assign _562 = _421[3:3];
    assign _561 = _421[2:2];
    assign _560 = _421[1:1];
    assign _419 = _417[31:16];
    assign _418 = _417[15:0];
    assign _420 = { _418,
                    _419 };
    assign _415 = _413[31:8];
    assign _414 = _413[7:0];
    assign _416 = { _414,
                    _415 };
    assign _411 = _409[31:4];
    assign _410 = _409[3:0];
    assign _412 = { _410,
                    _411 };
    assign _407 = _405[31:2];
    assign _406 = _405[1:0];
    assign _408 = { _406,
                    _407 };
    assign _403 = _12[31:1];
    assign _402 = _12[0:0];
    assign _404 = { _402,
                    _403 };
    assign _551 = 16'b0000000000000000;
    assign _550 = _549[15:0];
    assign _552 = { _550,
                    _551 };
    assign _546 = _545[23:0];
    assign _548 = { _546,
                    _68 };
    assign _543 = 4'b0000;
    assign _542 = _541[27:0];
    assign _544 = { _542,
                    _543 };
    assign _539 = 2'b00;
    assign _538 = _537[29:0];
    assign _540 = { _538,
                    _539 };
    assign _536 = 32'b00000000000000000000000000000010;
    assign _535 = 32'b00000000000000000000000000000001;
    assign _534 = _529[0:0];
    assign _537 = _534 ? _536 : _535;
    assign _533 = _529[1:1];
    assign _541 = _533 ? _540 : _537;
    assign _532 = _529[2:2];
    assign _545 = _532 ? _544 : _541;
    assign _531 = _529[3:3];
    assign _549 = _531 ? _548 : _545;
    assign _529 = cnt_after[4:0];
    assign _530 = _529[4:4];
    assign _553 = _530 ? _552 : _549;
    assign _528 = app & rx_bit;
    assign _554 = _528 ? _553 : _392;
    assign _518 = _486[31:31];
    assign _517 = _486[30:30];
    assign _516 = _486[29:29];
    assign _515 = _486[28:28];
    assign _514 = _486[27:27];
    assign _513 = _486[26:26];
    assign _512 = _486[25:25];
    assign _511 = _486[24:24];
    assign _510 = _486[23:23];
    assign _509 = _486[22:22];
    assign _508 = _486[21:21];
    assign _507 = _486[20:20];
    assign _506 = _486[19:19];
    assign _505 = _486[18:18];
    assign _504 = _486[17:17];
    assign _503 = _486[16:16];
    assign _502 = _486[15:15];
    assign _501 = _486[14:14];
    assign _500 = _486[13:13];
    assign _499 = _486[12:12];
    assign _498 = _486[11:11];
    assign _497 = _486[10:10];
    assign _496 = _486[9:9];
    assign _495 = _486[8:8];
    assign _494 = _486[7:7];
    assign _493 = _486[6:6];
    assign _492 = _486[5:5];
    assign _491 = _486[4:4];
    assign _490 = _486[3:3];
    assign _489 = _486[2:2];
    assign _488 = _486[1:1];
    assign _485 = _348 < _25;
    assign _483 = _346 < _25;
    assign _481 = _344 < _25;
    assign _479 = _342 < _25;
    assign _477 = _340 < _25;
    assign _475 = _338 < _25;
    assign _473 = _336 < _25;
    assign _471 = _334 < _25;
    assign _469 = _332 < _25;
    assign _467 = _330 < _25;
    assign _465 = _328 < _25;
    assign _463 = _326 < _25;
    assign _461 = _324 < _25;
    assign _459 = _322 < _25;
    assign _457 = _320 < _25;
    assign _455 = _318 < _25;
    assign _453 = _316 < _25;
    assign _451 = _314 < _25;
    assign _449 = _312 < _25;
    assign _447 = _310 < _25;
    assign _445 = _308 < _25;
    assign _443 = _306 < _25;
    assign _441 = _304 < _25;
    assign _439 = _302 < _25;
    assign _437 = _300 < _25;
    assign _435 = _298 < _25;
    assign _433 = _296 < _25;
    assign _431 = _294 < _25;
    assign _429 = _292 < _25;
    assign _427 = _290 < _25;
    assign _425 = _288 < _25;
    assign _423 = _282 < _25;
    assign _486 = { _423,
                    _425,
                    _427,
                    _429,
                    _431,
                    _433,
                    _435,
                    _437,
                    _439,
                    _441,
                    _443,
                    _445,
                    _447,
                    _449,
                    _451,
                    _453,
                    _455,
                    _457,
                    _459,
                    _461,
                    _463,
                    _465,
                    _467,
                    _469,
                    _471,
                    _473,
                    _475,
                    _477,
                    _479,
                    _481,
                    _483,
                    _485 };
    assign _487 = _486[0:0];
    assign _519 = { _487,
                    _488,
                    _489,
                    _490,
                    _491,
                    _492,
                    _493,
                    _494,
                    _495,
                    _496,
                    _497,
                    _498,
                    _499,
                    _500,
                    _501,
                    _502,
                    _503,
                    _504,
                    _505,
                    _506,
                    _507,
                    _508,
                    _509,
                    _510,
                    _511,
                    _512,
                    _513,
                    _514,
                    _515,
                    _516,
                    _517,
                    _518 };
    assign _520 = ~ _519;
    assign _521 = _421 & _520;
    assign _522 = _28 ? _521 : _12;
    assign _555 = _522 | _554;
    assign _556 = clr ? _392 : _555;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _558 <= _392;
        else
            _558 <= _556;
    end
    assign _12 = _558;
    assign _401 = _396[0:0];
    assign _405 = _401 ? _404 : _12;
    assign _400 = _396[1:1];
    assign _409 = _400 ? _408 : _405;
    assign _399 = _396[2:2];
    assign _413 = _399 ? _412 : _409;
    assign _398 = _396[3:3];
    assign _417 = _398 ? _416 : _413;
    assign _396 = _25[4:0];
    assign _397 = _396[4:4];
    assign _421 = _397 ? _420 : _417;
    assign _559 = _421[0:0];
    assign _591 = { _559,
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
                    _585,
                    _586,
                    _587,
                    _588,
                    _589,
                    _590 };
    assign _657 = _591 & _656;
    assign _14 = in_right;
    assign in_val_0 = _14 ? _723 : _657;
    assign _796 = 5'b00000;
    assign _797 = _733 == _796;
    assign _794 = 5'b00001;
    assign _795 = _733 == _794;
    assign _792 = 5'b00010;
    assign _793 = _733 == _792;
    assign _790 = 5'b00011;
    assign _791 = _733 == _790;
    assign _788 = 5'b00100;
    assign _789 = _733 == _788;
    assign _786 = 5'b00101;
    assign _787 = _733 == _786;
    assign _784 = 5'b00110;
    assign _785 = _733 == _784;
    assign _782 = 5'b00111;
    assign _783 = _733 == _782;
    assign _780 = 5'b01000;
    assign _781 = _733 == _780;
    assign _778 = 5'b01001;
    assign _779 = _733 == _778;
    assign _776 = 5'b01010;
    assign _777 = _733 == _776;
    assign _774 = 5'b01011;
    assign _775 = _733 == _774;
    assign _772 = 5'b01100;
    assign _773 = _733 == _772;
    assign _770 = 5'b01101;
    assign _771 = _733 == _770;
    assign _768 = 5'b01110;
    assign _769 = _733 == _768;
    assign _766 = 5'b01111;
    assign _767 = _733 == _766;
    assign _764 = 5'b10000;
    assign _765 = _733 == _764;
    assign _762 = 5'b10001;
    assign _763 = _733 == _762;
    assign _760 = 5'b10010;
    assign _761 = _733 == _760;
    assign _758 = 5'b10011;
    assign _759 = _733 == _758;
    assign _756 = 5'b10100;
    assign _757 = _733 == _756;
    assign _754 = 5'b10101;
    assign _755 = _733 == _754;
    assign _752 = 5'b10110;
    assign _753 = _733 == _752;
    assign _750 = 5'b10111;
    assign _751 = _733 == _750;
    assign _748 = 5'b11000;
    assign _749 = _733 == _748;
    assign _746 = 5'b11001;
    assign _747 = _733 == _746;
    assign _744 = 5'b11010;
    assign _745 = _733 == _744;
    assign _742 = 5'b11011;
    assign _743 = _733 == _742;
    assign _740 = 5'b11100;
    assign _741 = _733 == _740;
    assign _738 = 5'b11101;
    assign _739 = _733 == _738;
    assign _736 = 5'b11110;
    assign _737 = _733 == _736;
    assign _734 = 5'b11111;
    assign _17 = out_base;
    assign _733 = _17 + _794;
    assign _735 = _733 == _734;
    assign _798 = { _735,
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
                    _779,
                    _781,
                    _783,
                    _785,
                    _787,
                    _789,
                    _791,
                    _793,
                    _795,
                    _797 };
    assign _725 = cfg_q[4:4];
    assign _726 = coded_0 & _725;
    assign _727 = { _726,
                    _726 };
    assign _728 = { _727,
                    _727 };
    assign _729 = { _728,
                    _728 };
    assign _730 = { _729,
                    _729 };
    assign _731 = { _730,
                    _730 };
    assign _799 = _731 & _798;
    assign _812 = ~ b;
    assign _813 = _47 ? b : _812;
    assign _814 = _813 ^ _267;
    assign _805 = ~ _19;
    assign _803 = coded_proc & _802;
    assign _807 = _803 ? tx_level_new : _19;
    assign _808 = clr ? vdd : _807;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _810 <= vdd;
        else
            _810 <= _808;
    end
    assign _19 = _810;
    assign _804 = b == _262;
    assign tx_level_new = _804 ? _805 : _19;
    assign _802 = _181 == _79;
    assign _811 = _802 ? tx_level_new : b;
    assign level_0 = _183 ? _814 : _811;
    assign _816 = ~ _47;
    assign _817 = _183 & _816;
    assign _818 = stuff_out_0 | _817;
    assign no_shift_0 = coded_0 & _818;
    assign _166 = _40[23:23];
    assign _165 = _40[22:22];
    assign _164 = _40[21:21];
    assign _163 = _40[20:20];
    assign _162 = _40[19:19];
    assign _161 = _40[18:18];
    assign _160 = _40[17:17];
    assign _159 = _40[16:16];
    assign _158 = _40[15:15];
    assign _157 = _40[14:14];
    assign _156 = _40[13:13];
    assign _155 = _40[12:12];
    assign _154 = _40[11:11];
    assign _153 = _40[10:10];
    assign _152 = _40[9:9];
    assign _151 = _40[8:8];
    assign _150 = _40[7:7];
    assign _149 = _40[6:6];
    assign _148 = _40[5:5];
    assign _147 = _40[4:4];
    assign _146 = _40[3:3];
    assign _145 = _40[2:2];
    assign _144 = _40[1:1];
    assign _143 = _40[0:0];
    assign _142 = _113 + _794;
    always @* begin
        case (_142)
        0:
            s2 <= _143;
        1:
            s2 <= _144;
        2:
            s2 <= _145;
        3:
            s2 <= _146;
        4:
            s2 <= _147;
        5:
            s2 <= _148;
        6:
            s2 <= _149;
        7:
            s2 <= _150;
        8:
            s2 <= _151;
        9:
            s2 <= _152;
        10:
            s2 <= _153;
        11:
            s2 <= _154;
        12:
            s2 <= _155;
        13:
            s2 <= _156;
        14:
            s2 <= _157;
        15:
            s2 <= _158;
        16:
            s2 <= _159;
        17:
            s2 <= _160;
        18:
            s2 <= _161;
        19:
            s2 <= _162;
        20:
            s2 <= _163;
        21:
            s2 <= _164;
        22:
            s2 <= _165;
        23:
            s2 <= _166;
        24:
            s2 <= gnd;
        25:
            s2 <= gnd;
        26:
            s2 <= gnd;
        27:
            s2 <= gnd;
        28:
            s2 <= gnd;
        29:
            s2 <= gnd;
        30:
            s2 <= gnd;
        default:
            s2 <= gnd;
        endcase
    end
    assign _168 = ~ s2;
    assign _139 = ~ s;
    assign _112 = cfg_q[11:11];
    assign _140 = _112 & _139;
    assign v24 = _140 & _168;
    assign _110 = _26 == _348;
    assign v25 = ~ _110;
    assign _884 = 6'b100000;
    assign _25 = in_n;
    assign _523 = _26 - _25;
    assign _526 = cnt_after < _884;
    assign app = rx_data & _526;
    assign _821 = { _796,
                    app };
    assign _822 = cnt_after + _821;
    assign _824 = clr ? _348 : _822;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _827 <= _348;
        else
            _827 <= _824;
    end
    assign _26 = _827;
    assign _28 = in_fire;
    assign cnt_after = _28 ? _523 : _26;
    assign _885 = cnt_after == _884;
    assign _241 = ~ stuff_rx;
    assign rx_data = rx_del & _241;
    assign ovf = rx_data & _885;
    assign _878 = ~ _29;
    assign _879 = _255 ? _878 : gnd;
    assign _880 = rx_bit == _879;
    assign _881 = ~ _880;
    assign _862 = 3'b000;
    assign _855 = 3'b001;
    assign _856 = _255 ? _855 : _862;
    assign _829 = _255 ? rx_bit : gnd;
    assign _830 = stuff_rx ? _829 : rx_bit;
    assign _831 = rx_upd ? _830 : _29;
    assign _832 = clr ? gnd : _831;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _834 <= gnd;
        else
            _834 <= _832;
    end
    assign _29 = _834;
    assign _849 = rx_bit == _29;
    assign _847 = _31 == _862;
    assign _848 = ~ _847;
    assign _850 = _848 & _849;
    assign _852 = _850 ? _844 : _855;
    assign _843 = _31 + _855;
    assign _840 = 3'b111;
    assign _841 = _31 == _840;
    assign _844 = _841 ? _31 : _843;
    assign _267 = cfg_q[3:3];
    assign _268 = s ^ _267;
    assign _835 = sample_nrzi ? s : _30;
    assign _836 = clr ? vdd : _835;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _838 <= vdd;
        else
            _838 <= _836;
    end
    assign _30 = _838;
    assign _263 = s ^ _30;
    assign _264 = ~ _263;
    assign _262 = cfg_q[2:2];
    assign _265 = _262 ? _263 : _264;
    assign _261 = _218 == _79;
    assign _266 = _261 ? _265 : s;
    assign rx_bit = _220 ? _268 : _266;
    assign _845 = rx_bit ? _844 : _862;
    assign _853 = _255 ? _852 : _845;
    assign _857 = stuff_rx ? _856 : _853;
    assign rx_upd = rx_del & stuff_active;
    assign _858 = rx_upd ? _857 : _31;
    assign _860 = clr ? _862 : _858;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _863 <= _862;
        else
            _863 <= _860;
    end
    assign _31 = _863;
    assign _238 = _31 < _185;
    assign _239 = ~ _238;
    assign acc_g = man_on & acc;
    assign _221 = ~ _220;
    assign _213 = _212[19:1];
    assign _214 = { _539,
                    _213 };
    assign _215 = _210 < _214;
    assign _216 = ~ _215;
    assign _872 = _206 | _216;
    assign _873 = _871 ? gnd : _872;
    assign _874 = _87 ? _873 : _32;
    assign _875 = clr ? gnd : _874;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _877 <= gnd;
        else
            _877 <= _875;
    end
    assign _32 = _877;
    assign _206 = _205 ? gnd : _32;
    assign _207 = ~ _206;
    assign _208 = _87 & _207;
    assign sample = _208 & _216;
    assign sample_nrzi = sample & _221;
    assign rx_del = sample_nrzi | acc_g;
    assign _237 = rx_del & stuff_active;
    assign stuff_rx = _237 & _239;
    assign rx_err_st = stuff_rx & _881;
    assign _883 = v26 | rx_err_st;
    assign _887 = _883 | ovf;
    assign _888 = clr ? gnd : _887;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _890 <= gnd;
        else
            _890 <= _888;
    end
    assign v26 = _890;
    assign _98 = cfg_q[23:21];
    assign _99 = { _862,
                   _98 };
    assign _101 = _99 + _346;
    assign _102 = _101[4:0];
    assign _104 = { _102,
                    _249 };
    assign _903 = _35 + _794;
    assign _901 = _35 == _734;
    assign _904 = _901 ? _35 : _903;
    assign _867 = { gnd,
                    _212 };
    assign _868 = { gnd,
                    _867 };
    assign _864 = 21'b000000000000000010000;
    assign _209 = 21'b000000000000000000000;
    assign _891 = _869[20:0];
    assign _892 = _871 ? _891 : _865;
    assign _893 = _87 ? _892 : _34;
    assign _895 = clr ? _209 : _893;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _898 <= _209;
        else
            _898 <= _895;
    end
    assign _34 = _898;
    assign _203 = cfg_q[20:20];
    assign _205 = _203 & edge_0;
    assign _210 = _205 ? _209 : _34;
    assign _865 = _210 + _864;
    assign _866 = { gnd,
                    _865 };
    assign _869 = _866 - _868;
    assign _870 = _869[21:21];
    assign _871 = ~ _870;
    assign wrap = _87 & _871;
    assign _905 = wrap ? _904 : _35;
    assign _907 = edge_0 ? _796 : _905;
    assign _908 = _87 ? _907 : _35;
    assign _910 = clr ? _796 : _908;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _913 <= _796;
        else
            _913 <= _910;
    end
    assign _35 = _913;
    assign _89 = { gnd,
                   _35 };
    assign _105 = _89 < _104;
    assign idle_ge = ~ _105;
    assign _946 = vio_c ? vdd : _41;
    assign _226 = _225[21:0];
    assign _228 = { _226,
                    _249 };
    assign _229 = _225 + _228;
    assign _232 = _229 < _231;
    assign _917 = _225[20:0];
    assign _919 = { _917,
                    _539 };
    assign _212 = rxcfg_q[27:8];
    assign _225 = { _862,
                    _212 };
    assign _920 = _225 + _919;
    assign _936 = 17'b00000000000000000;
    assign _930 = 17'b00000000000000001;
    assign _927 = _36 + _930;
    assign _924 = 17'b11111111111111111;
    assign _925 = _36 == _924;
    assign _928 = _925 ? _36 : _927;
    assign _929 = vio_c ? _36 : _928;
    assign _931 = acc ? _930 : _929;
    assign _932 = man_on ? _931 : _36;
    assign _934 = clr ? _936 : _932;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _937 <= _936;
        else
            _937 <= _934;
    end
    assign _36 = _937;
    assign _231 = { _36,
                    _348 };
    assign _921 = _231 < _920;
    assign _922 = ~ _921;
    assign _915 = ~ _37;
    assign _914 = ~ acc;
    assign _916 = _914 & _915;
    assign vio_c = _916 & _922;
    assign _938 = vio_c ? vdd : _37;
    assign _939 = acc ? gnd : _938;
    assign _940 = man_on ? _939 : _37;
    assign _941 = clr ? vdd : _940;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _943 <= vdd;
        else
            _943 <= _941;
    end
    assign _37 = _943;
    assign _233 = _37 | _232;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _945 <= gnd;
        else
            _945 <= s;
    end
    assign _38 = _945;
    assign _137 = _40[23:23];
    assign _136 = _40[22:22];
    assign _135 = _40[21:21];
    assign _134 = _40[20:20];
    assign _133 = _40[19:19];
    assign _132 = _40[18:18];
    assign _131 = _40[17:17];
    assign _130 = _40[16:16];
    assign _129 = _40[15:15];
    assign _128 = _40[14:14];
    assign _127 = _40[13:13];
    assign _126 = _40[12:12];
    assign _125 = _40[11:11];
    assign _124 = _40[10:10];
    assign _123 = _40[9:9];
    assign _122 = _40[8:8];
    assign _121 = _40[7:7];
    assign _120 = _40[6:6];
    assign _119 = _40[5:5];
    assign _118 = _40[4:4];
    assign _117 = _40[3:3];
    assign _116 = _40[2:2];
    assign _115 = _40[1:1];
    assign _40 = pins;
    assign _114 = _40[0:0];
    assign _74 = 2'b10;
    assign _75 = _54 == _74;
    assign _76 = _56 & _75;
    assign _70 = 32'b00001111111111111111111100011111;
    assign _71 = _58 & _70;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            rxcfg_q <= _392;
        else
            if (_76)
                rxcfg_q <= _71;
    end
    assign _113 = rxcfg_q[4:0];
    always @* begin
        case (_113)
        0:
            s <= _114;
        1:
            s <= _115;
        2:
            s <= _116;
        3:
            s <= _117;
        4:
            s <= _118;
        5:
            s <= _119;
        6:
            s <= _120;
        7:
            s <= _121;
        8:
            s <= _122;
        9:
            s <= _123;
        10:
            s <= _124;
        11:
            s <= _125;
        12:
            s <= _126;
        13:
            s <= _127;
        14:
            s <= _128;
        15:
            s <= _129;
        16:
            s <= _130;
        17:
            s <= _131;
        18:
            s <= _132;
        19:
            s <= _133;
        20:
            s <= _134;
        21:
            s <= _135;
        22:
            s <= _136;
        23:
            s <= _137;
        24:
            s <= gnd;
        25:
            s <= gnd;
        26:
            s <= gnd;
        27:
            s <= gnd;
        28:
            s <= gnd;
        29:
            s <= gnd;
        30:
            s <= gnd;
        default:
            s <= gnd;
        endcase
    end
    assign edge_0 = s ^ _38;
    assign acc = edge_0 & _233;
    assign _947 = acc ? gnd : _946;
    assign _218 = cfg_q[10:9];
    assign _220 = _218 == _74;
    assign man_on = _87 & _220;
    assign _948 = man_on ? _947 : _41;
    assign _949 = clr ? gnd : _948;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _951 <= gnd;
        else
            _951 <= _949;
    end
    assign _41 = _951;
    assign _107 = _41 | idle_ge;
    assign _87 = en_q[3:3];
    assign v27 = _87 & _107;
    assign _1007 = ~ _47;
    assign _1006 = ~ _183;
    assign _1008 = _1006 | _1007;
    assign _996 = _255 ? _855 : _862;
    assign _989 = b == _43;
    assign _987 = _52 == _862;
    assign _988 = ~ _987;
    assign _990 = _988 & _989;
    assign _992 = _990 ? _984 : _855;
    assign _983 = _52 + _855;
    assign _981 = _52 == _840;
    assign _984 = _981 ? _52 : _983;
    assign _955 = man_first_proc ? b : _42;
    assign _956 = clr ? gnd : _955;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _958 <= gnd;
        else
            _958 <= _956;
    end
    assign _42 = _958;
    assign _963 = _255 ? b : gnd;
    assign _964 = stuff_out_0 ? _963 : b;
    assign _965 = tx_run_en ? _964 : _43;
    assign _966 = clr ? gnd : _965;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _968 <= gnd;
        else
            _968 <= _966;
    end
    assign _43 = _968;
    assign _256 = ~ _43;
    assign _257 = _255 ? _256 : gnd;
    assign _45 = out_data0;
    assign _258 = stuff_out_0 ? _257 : _45;
    assign _253 = coded_0 & _183;
    assign coded_m2 = _253 & _47;
    assign b = coded_m2 ? _42 : _258;
    assign _985 = b ? _984 : _862;
    assign _255 = cfg_q[8:8];
    assign _993 = _255 ? _992 : _985;
    assign _953 = ~ _47;
    assign _952 = coded_proc & _183;
    assign man_first_proc = _952 & _953;
    assign _969 = man_first_proc ? stuff_out_0 : _46;
    assign _970 = clr ? gnd : _969;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _972 <= gnd;
        else
            _972 <= _970;
    end
    assign _46 = _972;
    assign _193 = _47 ? _46 : stuff_due_tx;
    assign _194 = _183 ? _193 : stuff_due_tx;
    assign stuff_out_0 = coded_0 & _194;
    assign _997 = stuff_out_0 ? _996 : _993;
    assign vdd = 1'b1;
    assign gnd = 1'b0;
    assign _974 = ~ _47;
    assign _973 = coded_proc & _183;
    assign _975 = _973 ? _974 : _47;
    assign _976 = clr ? gnd : _975;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _978 <= gnd;
        else
            _978 <= _976;
    end
    assign _47 = _978;
    assign _181 = cfg_q[1:0];
    assign _183 = _181 == _74;
    assign _959 = ~ _183;
    assign _960 = _959 | _47;
    assign _49 = out_proc;
    assign _51 = out_pins1;
    assign coded_0 = _179 & _51;
    assign coded_proc = coded_0 & _49;
    assign _961 = coded_proc & _960;
    assign tx_run_en = _961 & stuff_active;
    assign _998 = tx_run_en ? _997 : _52;
    assign _174 = _66[4:4];
    assign clr = _60 & _174;
    assign _1000 = clr ? _862 : _998;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _1003 <= _862;
        else
            _1003 <= _1000;
    end
    assign _52 = _1003;
    assign _190 = _52 < _185;
    assign _191 = ~ _190;
    assign _54 = wr_reg;
    assign _95 = _54 == _539;
    assign _56 = wr;
    assign _96 = _56 & _95;
    assign _93 = 24'b000000000000000000000000;
    assign _58 = wdata;
    assign _91 = _58[23:0];
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            cfg_q <= _93;
        else
            if (_96)
                cfg_q <= _91;
    end
    assign _185 = cfg_q[7:5];
    assign _187 = _185 == _862;
    assign _188 = ~ _187;
    assign _184 = en_q[1:1];
    assign stuff_active = _184 & _188;
    assign stuff_due_tx = stuff_active & _191;
    assign _60 = set_fire;
    assign _62 = rst_n;
    assign _64 = clk;
    assign _66 = set_imm;
    assign _83 = _66[3:0];
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            en_q <= _543;
        else
            if (_60)
                en_q <= _83;
    end
    assign _179 = en_q[2:2];
    assign _1005 = _179 & stuff_due_tx;
    assign v28 = _1005 & _1008;
    assign vpins_0 = { _862,
                       v28,
                       v27,
                       v26,
                       v25,
                       v24 };
    assign vpins = vpins_0;
    assign stuff_out = stuff_out_0;
    assign no_shift = no_shift_0;
    assign coded = coded_0;
    assign level = level_0;
    assign dm = _799;
    assign in_val = in_val_0;
    assign in_short = in_short_0;
    assign crc = _9;
    assign cfg_rd = cfg_rd_0;
    assign poly_rd = poly_q;
    assign rxcfg_rd = rxcfg_q;
    assign dbg_flags = _69;
    assign dbg_stage = _12;
    assign dbg_p = _34;
    assign dbg_t = _36;
    assign dbg_i = _35;

endmodule
module sm (
    page,
    imem_abandon,
    irq_q,
    sm_num,
    instr_data,
    tx_head,
    rx_level,
    tx_level,
    execctrl,
    step,
    clkdiv_restart,
    clkdiv_frac,
    clkdiv_int,
    halt,
    enable,
    tx_empty,
    rx_full,
    pinctrl,
    in_sel,
    lcu_wdata,
    lcu_reg,
    lcu_wr,
    rst_n,
    clk,
    shiftctrl,
    imem_word,
    restart,
    instr_write,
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
    input [3:0] rx_level;
    input [3:0] tx_level;
    input [31:0] execctrl;
    input step;
    input clkdiv_restart;
    input [7:0] clkdiv_frac;
    input [15:0] clkdiv_int;
    input halt;
    input enable;
    input tx_empty;
    input rx_full;
    input [31:0] pinctrl;
    input [31:0] in_sel;
    input [31:0] lcu_wdata;
    input [1:0] lcu_reg;
    input lcu_wr;
    input rst_n;
    input clk;
    input [31:0] shiftctrl;
    input [15:0] imem_word;
    input restart;
    input instr_write;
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

    wire [4:0] _416;
    wire [16:0] _417;
    wire [20:0] _418;
    wire [31:0] _419;
    wire [31:0] _420;
    wire [31:0] _421;
    wire [31:0] _422;
    wire [31:0] _423;
    wire [24:0] _424;
    wire _569;
    wire _11;
    wire _566;
    wire _567;
    wire exec_stalled_next;
    reg exec_stalled_q;
    wire [1:0] _687;
    wire [2:0] _685;
    wire [3:0] _663;
    wire [3:0] imem_stall_base;
    wire [3:0] _659;
    wire [3:0] imem_stall_next;
    reg [3:0] imem_stall_q;
    wire [3:0] _13;
    wire [3:0] _656;
    wire [3:0] _654;
    wire [3:0] _652;
    wire [3:0] _650;
    wire [3:0] _647;
    wire [3:0] _645;
    wire [3:0] _644;
    reg [3:0] _648;
    wire [3:0] _642;
    wire [3:0] _643;
    wire [3:0] _649;
    wire [3:0] _651;
    wire [3:0] _653;
    wire _640;
    wire [3:0] _655;
    wire [3:0] stall_code;
    wire [3:0] stall_reason_now;
    wire [3:0] _674;
    wire [3:0] latch_stall_next;
    reg [3:0] latch_stall_q;
    wire [3:0] _14;
    wire _682;
    wire _683;
    wire [3:0] stall_reason;
    wire [31:0] dbg_cnt_0;
    wire _960;
    wire illegal_0;
    wire _962;
    wire rxstall_0;
    wire out_empty_stall;
    wire txstall_0;
    wire [31:0] rx_push_data_0;
    wire rx_push_0;
    wire _968;
    wire _969;
    wire tx_pop_0;
    wire _1000;
    wire _1001;
    wire [2:0] _996;
    wire _997;
    wire _998;
    wire [2:0] _993;
    wire _994;
    wire _995;
    wire [2:0] _990;
    wire _991;
    wire _992;
    wire [2:0] _987;
    wire _988;
    wire _989;
    wire [2:0] _984;
    wire _985;
    wire _986;
    wire [2:0] _981;
    wire _982;
    wire _983;
    wire [2:0] _978;
    wire _979;
    wire [1:0] _973;
    wire _974;
    wire wait_done;
    wire _975;
    wire wait_irq_clr;
    wire irq_clr_now;
    wire _977;
    wire _980;
    wire [7:0] irq_clr_out;
    wire _1027;
    wire _1028;
    wire _1024;
    wire _1025;
    wire _1021;
    wire _1022;
    wire _1018;
    wire _1019;
    wire _1015;
    wire _1016;
    wire _1012;
    wire _1013;
    wire _1009;
    wire _1010;
    wire _1006;
    wire _1003;
    wire irq_set_now;
    wire _1007;
    wire [7:0] irq_set_out;
    wire [31:0] _1340;
    wire _1196;
    wire [1:0] _1197;
    wire [3:0] _1198;
    wire [7:0] _1199;
    wire [15:0] _1200;
    wire [31:0] _1201;
    wire [31:0] _1202;
    wire [31:0] dir_eff_val;
    wire [31:0] _1341;
    wire [31:0] ss_dir_val;
    wire [31:0] dir_val_out;
    wire _1343;
    wire [1:0] _1344;
    wire [3:0] _1345;
    wire [7:0] _1346;
    wire [15:0] _1347;
    wire [31:0] _1348;
    wire [31:0] _1349;
    wire [31:0] dir_eff_mask;
    wire [31:0] ss_dir_mask;
    wire [31:0] dir_mask_out;
    wire [31:0] _1394;
    wire [31:0] _1379;
    wire [1:0] _1203;
    wire [3:0] _1204;
    wire [7:0] _1205;
    wire [15:0] _1206;
    wire [31:0] _1207;
    wire [31:0] dir_new_val;
    wire _1367;
    wire [1:0] _1368;
    wire [3:0] _1369;
    wire [7:0] _1370;
    wire [15:0] _1371;
    wire [31:0] _1372;
    wire [31:0] _1373;
    wire [31:0] _1365;
    wire [15:0] _1238;
    wire [15:0] _1237;
    wire [31:0] _1239;
    wire [7:0] _1234;
    wire [23:0] _1233;
    wire [31:0] _1235;
    wire [3:0] _1230;
    wire [27:0] _1229;
    wire [31:0] _1231;
    wire [1:0] _1226;
    wire [29:0] _1225;
    wire [31:0] _1227;
    wire _1222;
    wire [30:0] _1221;
    wire [31:0] _1223;
    wire _1358;
    wire _30;
    wire [30:0] _1218;
    wire [31:0] _1219;
    wire [31:0] _1216;
    wire [31:0] _1217;
    wire _1359;
    wire _31;
    wire [31:0] pin_data;
    wire _1215;
    wire [31:0] _1224;
    wire _1214;
    wire [31:0] _1228;
    wire _1213;
    wire [31:0] _1232;
    wire _1212;
    wire [31:0] _1236;
    wire _1211;
    wire [31:0] _1240;
    wire [31:0] pin_val;
    wire [31:0] _1366;
    wire [31:0] _1374;
    wire [1:0] _1360;
    wire [3:0] _1361;
    wire [7:0] _1362;
    wire [15:0] _1363;
    wire [31:0] _1364;
    wire [31:0] lvl_new_val;
    wire [31:0] _1376;
    wire [31:0] _1377;
    wire [31:0] _1378;
    reg [31:0] sticky_val_q;
    wire [31:0] _32;
    wire _1383;
    wire _1384;
    wire [1:0] _1385;
    wire [3:0] _1386;
    wire [7:0] _1387;
    wire [15:0] _1388;
    wire [31:0] _1389;
    wire [31:0] _1390;
    wire [31:0] lvl_eff_val;
    wire [31:0] _1395;
    wire [31:0] _1381;
    wire [15:0] _1056;
    wire [15:0] _1055;
    wire [31:0] _1057;
    wire [7:0] _1052;
    wire [23:0] _1051;
    wire [31:0] _1053;
    wire [3:0] _1048;
    wire [27:0] _1047;
    wire [31:0] _1049;
    wire [1:0] _1044;
    wire [29:0] _1043;
    wire [31:0] _1045;
    wire _1040;
    wire [30:0] _1039;
    wire [31:0] _1041;
    wire [4:0] _1037;
    wire [26:0] _1036;
    wire [31:0] _1038;
    wire _1035;
    wire [31:0] _1042;
    wire _1034;
    wire [31:0] _1046;
    wire _1033;
    wire [31:0] _1050;
    wire _1032;
    wire [31:0] _1054;
    wire _1031;
    wire [31:0] _1058;
    wire [31:0] ss_val;
    wire [31:0] ss_lvl_val;
    wire [31:0] lvl_val_out;
    wire [1:0] _1350;
    wire [3:0] _1351;
    wire [7:0] _1352;
    wire [15:0] _1353;
    wire [31:0] _1354;
    wire [31:0] dir_new_mask;
    wire [31:0] _1397;
    wire [31:0] _34;
    wire [15:0] _1333;
    wire [15:0] _1332;
    wire [31:0] _1334;
    wire [7:0] _1329;
    wire [23:0] _1328;
    wire [31:0] _1330;
    wire [3:0] _1325;
    wire [27:0] _1324;
    wire [31:0] _1326;
    wire [1:0] _1321;
    wire [29:0] _1320;
    wire [31:0] _1322;
    wire _1317;
    wire [30:0] _1316;
    wire [31:0] _1318;
    wire [5:0] _1313;
    wire _1314;
    wire [5:0] _1311;
    wire _1312;
    wire [5:0] _1309;
    wire _1310;
    wire [5:0] _1307;
    wire _1308;
    wire [5:0] _1305;
    wire _1306;
    wire [5:0] _1303;
    wire _1304;
    wire [5:0] _1301;
    wire _1302;
    wire [5:0] _1299;
    wire _1300;
    wire [5:0] _1297;
    wire _1298;
    wire [5:0] _1295;
    wire _1296;
    wire [5:0] _1293;
    wire _1294;
    wire [5:0] _1291;
    wire _1292;
    wire [5:0] _1289;
    wire _1290;
    wire [5:0] _1287;
    wire _1288;
    wire [5:0] _1285;
    wire _1286;
    wire [5:0] _1283;
    wire _1284;
    wire [5:0] _1281;
    wire _1282;
    wire [5:0] _1279;
    wire _1280;
    wire [5:0] _1277;
    wire _1278;
    wire [5:0] _1275;
    wire _1276;
    wire [5:0] _1273;
    wire _1274;
    wire [5:0] _1271;
    wire _1272;
    wire [5:0] _1269;
    wire _1270;
    wire [5:0] _1267;
    wire _1268;
    wire [5:0] _1265;
    wire _1266;
    wire [5:0] _1263;
    wire _1264;
    wire [5:0] _1261;
    wire _1262;
    wire [5:0] _1259;
    wire _1260;
    wire [5:0] _1257;
    wire _1258;
    wire [5:0] _1255;
    wire _1256;
    wire [5:0] _1253;
    wire _1254;
    wire [2:0] _1249;
    wire [5:0] _1250;
    wire [5:0] _1247;
    wire [5:0] _1251;
    wire [5:0] _1246;
    wire _1252;
    wire [31:0] _1315;
    wire _1245;
    wire [31:0] _1319;
    wire _1244;
    wire [31:0] _1323;
    wire _1243;
    wire [31:0] _1327;
    wire _1242;
    wire [31:0] _1331;
    wire [4:0] _1209;
    wire set_write;
    wire [4:0] _1210;
    wire _1241;
    wire [31:0] pin_mask;
    wire [31:0] _1403;
    wire [1:0] _1398;
    wire [3:0] _1399;
    wire [7:0] _1400;
    wire [15:0] _1401;
    wire [31:0] _1402;
    wire [31:0] lvl_new_mask;
    wire [31:0] _1405;
    wire [31:0] _1406;
    wire [31:0] _1407;
    reg [31:0] sticky_mask_q;
    wire [31:0] _35;
    wire _1410;
    wire _1411;
    reg sticky_isdir_q;
    wire _36;
    wire _1422;
    wire _1194;
    wire _1195;
    wire _1423;
    wire [1:0] _1424;
    wire [3:0] _1425;
    wire [7:0] _1426;
    wire [15:0] _1427;
    wire [31:0] _1428;
    wire [31:0] _1429;
    wire _1190;
    wire set_dirs;
    wire _1187;
    wire out_dirs;
    wire dir_write_now;
    wire _1183;
    wire set_pins;
    wire _1179;
    wire mov_pins;
    wire _1176;
    wire out_pins;
    wire _1181;
    wire lvl_write_now;
    wire write_any;
    wire [31:0] lvl_eff_mask;
    wire _1168;
    wire [1:0] _1169;
    wire [3:0] _1170;
    wire [7:0] _1171;
    wire [15:0] _1172;
    wire [31:0] _1173;
    wire [31:0] _1392;
    wire _1159;
    wire _1414;
    wire latch_ss_next;
    reg latch_ss_q;
    wire _37;
    wire _1154;
    wire _1418;
    wire imem_ss_next;
    reg imem_ss_q;
    wire _38;
    wire imem_ss_base;
    wire ss_flag;
    wire _1157;
    wire _1158;
    wire ss_apply;
    wire [1:0] _1161;
    wire [3:0] _1162;
    wire [7:0] _1163;
    wire [15:0] _1164;
    wire [31:0] _1165;
    wire [15:0] _1151;
    wire [15:0] _1150;
    wire [31:0] _1152;
    wire [7:0] _1147;
    wire [23:0] _1146;
    wire [31:0] _1148;
    wire [3:0] _1143;
    wire [27:0] _1142;
    wire [31:0] _1144;
    wire [1:0] _1139;
    wire [29:0] _1138;
    wire [31:0] _1140;
    wire _1135;
    wire [30:0] _1134;
    wire [31:0] _1136;
    wire _1132;
    wire _1130;
    wire _1128;
    wire _1126;
    wire _1124;
    wire _1122;
    wire _1120;
    wire _1118;
    wire _1116;
    wire _1114;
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
    wire [4:0] _1067;
    wire [5:0] _1068;
    wire [5:0] _1066;
    wire [5:0] ss_nbits;
    wire _1070;
    wire [31:0] _1133;
    wire _1063;
    wire [31:0] _1137;
    wire _1062;
    wire [31:0] _1141;
    wire _1061;
    wire [31:0] _1145;
    wire _1060;
    wire [31:0] _1149;
    wire [4:0] _1030;
    wire _1059;
    wire [31:0] _1153;
    wire [31:0] ss_mask;
    wire [31:0] ss_lvl_mask;
    wire [31:0] lvl_mask_out;
    wire [4:0] _1444;
    wire [4:0] _1442;
    wire [4:0] _1441;
    wire [4:0] _1443;
    wire [4:0] pc_target;
    wire [4:0] _1438;
    wire [4:0] _1436;
    wire [4:0] _1437;
    wire [4:0] _1434;
    wire _1435;
    wire [4:0] pc_adv;
    wire [4:0] _40;
    wire _1432;
    wire imem_done;
    wire [4:0] _1440;
    wire _631;
    wire mov_pc;
    wire _623;
    wire out_pc;
    wire _619;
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
    wire _603;
    wire _602;
    wire _601;
    wire _600;
    wire _599;
    wire _598;
    wire _597;
    wire _596;
    wire _595;
    wire _594;
    wire _593;
    wire _592;
    wire _591;
    wire _590;
    wire _589;
    wire _588;
    wire _587;
    wire _586;
    wire [4:0] _585;
    reg _618;
    wire _583;
    wire _584;
    wire _582;
    wire _581;
    wire _579;
    wire _578;
    reg jmp_cond_val;
    wire _574;
    wire _118;
    wire _119;
    wire _129;
    wire _132;
    wire _1450;
    wire latch_forced_next;
    reg latch_forced_q;
    wire _41;
    wire _1454;
    wire _665;
    wire clr_latch_scope;
    wire latch_irqw_next;
    reg latch_irqw_q;
    wire _42;
    reg page_prev_q;
    wire _43;
    wire _45;
    wire page_chg;
    wire _559;
    wire [4:0] _1474;
    wire [4:0] _1469;
    wire exec_form;
    wire [4:0] _1471;
    wire _1466;
    wire _1464;
    wire complete;
    wire _1467;
    wire [4:0] _1472;
    wire _1462;
    wire _1460;
    wire _1461;
    wire dec_now;
    wire [4:0] delay_next;
    wire [4:0] _1477;
    reg [4:0] delay_q;
    wire [4:0] _46;
    wire delay_zero;
    wire _134;
    wire _135;
    wire attempt_imem;
    wire _1481;
    wire _48;
    wire pc_write_latch;
    wire _635;
    wire imem_clr;
    wire imem_irqw_next;
    reg imem_irqw_q;
    wire _49;
    wire imem_irqw_base;
    wire irq_state;
    wire _562;
    wire _563;
    wire _556;
    wire _553;
    wire _554;
    wire _551;
    wire _550;
    wire _552;
    wire irq_set_form;
    wire irqw_form;
    wire irq_stall;
    wire _545;
    wire _542;
    wire _541;
    wire _540;
    wire _539;
    wire _538;
    wire _537;
    wire _536;
    wire [7:0] _51;
    wire _535;
    wire [1:0] _53;
    wire [1:0] _531;
    wire [1:0] _532;
    wire _530;
    wire [2:0] _533;
    wire [2:0] _529;
    wire _528;
    wire [2:0] flag_idx;
    reg flag_val;
    wire _526;
    wire _525;
    wire _524;
    wire _523;
    wire _522;
    wire _521;
    wire _520;
    wire _519;
    wire _518;
    wire _517;
    wire _516;
    wire _515;
    wire _514;
    wire _513;
    wire _512;
    wire _511;
    wire _510;
    wire _509;
    wire _508;
    wire _507;
    wire _506;
    wire _505;
    wire _504;
    wire _503;
    wire _502;
    wire _501;
    wire _500;
    wire _499;
    wire _498;
    wire _497;
    wire _496;
    wire _495;
    reg _527;
    wire _493;
    wire _492;
    wire _491;
    wire _490;
    wire _489;
    wire _488;
    wire _487;
    wire _486;
    wire _485;
    wire _484;
    wire _483;
    wire _482;
    wire _481;
    wire _480;
    wire _479;
    wire _478;
    wire _477;
    wire _476;
    wire _475;
    wire _474;
    wire _473;
    wire _472;
    wire _471;
    wire _470;
    wire _469;
    wire _468;
    wire _467;
    wire _466;
    wire _465;
    wire _464;
    wire _463;
    wire _462;
    wire [4:0] _461;
    reg _494;
    wire [1:0] _460;
    reg wait_bit;
    wire wait_cond;
    wire _547;
    wire _458;
    wire _457;
    wire _459;
    wire wait_stall;
    wire _450;
    wire pull_stall;
    wire _435;
    wire push_stall;
    wire _453;
    wire _454;
    wire _455;
    wire _456;
    wire _549;
    wire stall;
    wire _571;
    wire latch_done;
    wire _1524;
    wire _667;
    wire _176;
    wire _153;
    wire _140;
    wire [2:0] _139;
    wire [15:0] _1522;
    wire [15:0] _55;
    wire [15:0] _1517;
    wire [31:0] _377;
    wire _374;
    wire _373;
    wire _372;
    wire _371;
    wire _370;
    wire _369;
    wire _368;
    wire _367;
    wire _366;
    wire _365;
    wire _364;
    wire _363;
    wire _362;
    wire _361;
    wire _360;
    wire _359;
    wire _358;
    wire _357;
    wire _356;
    wire _355;
    wire _354;
    wire _353;
    wire _352;
    wire _351;
    wire _350;
    wire _349;
    wire _348;
    wire _347;
    wire _346;
    wire _345;
    wire _344;
    wire _343;
    wire [31:0] _375;
    wire [15:0] _339;
    wire [31:0] _340;
    wire [23:0] _335;
    wire [7:0] _334;
    wire [31:0] _336;
    wire [27:0] _331;
    wire [31:0] _332;
    wire [29:0] _327;
    wire [31:0] _328;
    wire [30:0] _323;
    wire [31:0] _324;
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
    wire _295;
    wire _294;
    wire _293;
    wire _292;
    wire _291;
    wire _290;
    wire _289;
    wire _288;
    wire [31:0] _320;
    wire [31:0] _57;
    wire _780;
    wire _779;
    wire _778;
    wire _777;
    wire _776;
    wire _775;
    wire _774;
    wire _773;
    wire _772;
    wire _771;
    wire _770;
    wire _769;
    wire _768;
    wire _767;
    wire _766;
    wire _765;
    wire _764;
    wire _763;
    wire _762;
    wire _761;
    wire _760;
    wire _759;
    wire _758;
    wire _757;
    wire _756;
    wire _755;
    wire _754;
    wire _753;
    wire _752;
    wire _751;
    wire _750;
    wire _749;
    wire [31:0] _781;
    wire [31:0] _748;
    wire _285;
    wire _283;
    wire _281;
    wire _279;
    wire _277;
    wire _275;
    wire _273;
    wire _271;
    wire _269;
    wire _267;
    wire _265;
    wire _263;
    wire _261;
    wire _259;
    wire _257;
    wire _255;
    wire _253;
    wire _251;
    wire _249;
    wire _247;
    wire _245;
    wire _243;
    wire _241;
    wire _239;
    wire _237;
    wire _235;
    wire _233;
    wire _231;
    wire _229;
    wire _227;
    wire _225;
    wire _223;
    wire [31:0] _286;
    wire [31:0] _1485;
    wire [31:0] _58;
    reg [31:0] _221;
    wire [31:0] in_data;
    wire [31:0] _908;
    wire _883;
    wire _882;
    wire _881;
    wire _880;
    wire _879;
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
    wire [31:0] _884;
    wire [15:0] _848;
    wire [31:0] _849;
    wire [23:0] _844;
    wire [31:0] _845;
    wire [27:0] _840;
    wire [31:0] _841;
    wire [29:0] _836;
    wire [31:0] _837;
    wire [30:0] _832;
    wire [31:0] _833;
    wire _828;
    wire _827;
    wire _826;
    wire _825;
    wire _824;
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
    wire [31:0] _829;
    wire [31:0] _796;
    wire [31:0] _830;
    wire _795;
    wire [31:0] _834;
    wire _794;
    wire [31:0] _838;
    wire _793;
    wire [31:0] _842;
    wire _792;
    wire [31:0] _846;
    wire [4:0] _790;
    wire _791;
    wire [31:0] _850;
    wire [5:0] _788;
    wire _789;
    wire [31:0] _851;
    wire _786;
    wire _785;
    wire shift_a_left;
    wire [31:0] osr_shifted;
    wire [31:0] shift_a_out;
    wire [31:0] isr_new_in;
    wire [31:0] _910;
    wire _905;
    wire [31:0] _911;
    wire [31:0] _912;
    wire [31:0] isr_next;
    wire [31:0] _915;
    reg [31:0] isr_q;
    wire [31:0] _59;
    wire [3:0] _61;
    wire _740;
    wire [3:0] _738;
    wire [3:0] _63;
    wire _739;
    wire [31:0] _65;
    wire _737;
    wire status_bit;
    wire [1:0] _742;
    wire [3:0] _743;
    wire [7:0] _744;
    wire [15:0] _745;
    wire [31:0] _746;
    wire [31:0] _1486;
    wire [31:0] _66;
    wire [31:0] _935;
    wire [31:0] _936;
    wire _928;
    wire set_y;
    wire [31:0] _932;
    wire _925;
    wire out_y;
    wire [31:0] _933;
    wire _922;
    wire mov_y;
    wire [31:0] _934;
    wire _919;
    wire y_dec;
    wire [31:0] y_next;
    reg [31:0] y_q;
    wire [31:0] _67;
    wire [31:0] _956;
    wire [31:0] _931;
    wire _950;
    wire set_x;
    wire [31:0] _952;
    wire _947;
    wire out_x;
    wire [31:0] _953;
    wire _944;
    wire mov_x;
    wire [31:0] _954;
    wire [2:0] _576;
    wire _941;
    wire x_dec;
    wire [31:0] x_next;
    reg [31:0] x_q;
    wire [31:0] _68;
    wire [15:0] _217;
    wire [15:0] _216;
    wire [31:0] _218;
    wire [23:0] _213;
    wire [7:0] _212;
    wire [31:0] _214;
    wire [27:0] _209;
    wire [3:0] _208;
    wire [31:0] _210;
    wire [29:0] _205;
    wire [1:0] _204;
    wire [31:0] _206;
    wire [30:0] _201;
    wire _200;
    wire [31:0] _202;
    wire [23:0] _198;
    wire [7:0] _1487;
    wire [7:0] _69;
    wire [31:0] in_sel_0;
    wire _197;
    wire [31:0] _203;
    wire _196;
    wire [31:0] _207;
    wire _195;
    wire [31:0] _211;
    wire _194;
    wire [31:0] _215;
    wire [4:0] _192;
    wire _193;
    wire [31:0] _219;
    wire [2:0] _736;
    reg [31:0] mov_src_val;
    wire [1:0] _735;
    reg [31:0] mov_data;
    wire [31:0] _783;
    wire [31:0] _784;
    wire [31:0] _886;
    wire _704;
    wire [5:0] _698;
    wire [6:0] _695;
    wire [6:0] _693;
    wire [5:0] _1495;
    wire _732;
    wire _727;
    wire _721;
    wire _718;
    wire _719;
    wire _715;
    wire _716;
    wire _713;
    wire _71;
    reg step_q;
    wire _73;
    wire [7:0] _75;
    wire [15:0] _77;
    wire [25:0] _121;
    wire _122;
    wire _79;
    wire tick;
    wire _81;
    wire tick_en;
    wire _712;
    wire _714;
    wire _717;
    wire _720;
    wire _722;
    wire _728;
    wire tx_pop_refill;
    wire _730;
    wire mov_osr;
    wire _451;
    wire _724;
    wire _723;
    wire pull_nb_empty;
    wire _709;
    wire _444;
    wire _443;
    wire _445;
    wire _441;
    wire _442;
    wire _446;
    wire pull_noop;
    wire _448;
    wire _438;
    wire _437;
    wire _439;
    wire pull_try;
    wire pull_data;
    wire pull_clr;
    wire _83;
    wire _706;
    wire _1488;
    wire _84;
    wire _174;
    wire [5:0] _167;
    wire [4:0] _164;
    wire _166;
    wire [5:0] _169;
    wire _170;
    wire _171;
    wire autopull_hit;
    wire _173;
    wire out_hit;
    wire out_refill_stall;
    wire _1489;
    wire _1490;
    wire _1491;
    wire [5:0] _1493;
    wire [5:0] osr_cnt_next;
    wire [5:0] _1498;
    reg [5:0] osr_cnt_q;
    wire [5:0] _85;
    wire [6:0] _692;
    wire [6:0] _694;
    wire _696;
    wire _697;
    wire [5:0] osr_cnt_after;
    wire _701;
    wire _702;
    wire _163;
    wire _413;
    wire [5:0] _397;
    wire [6:0] _392;
    wire vdd;
    wire _906;
    wire in_shift;
    wire [5:0] _1503;
    wire _902;
    wire push_fire;
    wire _434;
    wire _899;
    wire [5:0] _403;
    wire [4:0] _400;
    wire _402;
    wire [5:0] _405;
    wire _430;
    wire _428;
    wire _429;
    wire push_noop;
    wire _432;
    wire _426;
    wire _425;
    wire _427;
    wire push_try;
    wire _900;
    wire push_drop;
    wire push_clr;
    wire _87;
    wire _897;
    wire _896;
    wire in_push;
    wire _1502;
    wire [5:0] _1505;
    wire _894;
    wire out_isr;
    wire [5:0] _1506;
    wire _891;
    wire mov_isr;
    wire [5:0] isr_cnt_next;
    wire [5:0] _1510;
    reg [5:0] isr_cnt_q;
    wire [5:0] _88;
    wire gnd;
    wire [6:0] _391;
    wire [6:0] _393;
    wire _395;
    wire _396;
    wire [5:0] isr_cnt_new;
    wire _406;
    wire _407;
    wire _390;
    wire in_thr_hit;
    wire _388;
    wire in_now;
    wire _409;
    wire in_stall;
    wire _411;
    wire _1514;
    wire _89;
    wire lcu_short;
    wire _386;
    wire [2:0] _191;
    wire _383;
    wire _380;
    wire _381;
    wire in_lcu;
    wire _387;
    wire in_fire;
    wire _379;
    wire [31:0] _91;
    wire [4:0] _178;
    wire _161;
    wire [2:0] _155;
    wire _157;
    wire _158;
    wire out_pins1;
    wire [4:0] _151;
    wire [2:0] _147;
    wire _149;
    wire _145;
    wire _144;
    wire _146;
    wire set_lcu_fire;
    wire [31:0] _93;
    wire [31:0] _95;
    wire [1:0] _97;
    wire _99;
    wire _101;
    wire _103;
    wire [311:0] _415;
    wire _1515;
    wire _104;
    wire _689;
    wire out_shift;
    wire _691;
    wire _703;
    wire out_refill_after;
    wire _708;
    wire _711;
    wire _734;
    wire [31:0] osr_next;
    reg [31:0] osr_q;
    wire [31:0] _105;
    wire [31:0] _321;
    wire _190;
    wire [31:0] _325;
    wire _189;
    wire [31:0] _329;
    wire _188;
    wire [31:0] _333;
    wire _187;
    wire [31:0] _337;
    wire [4:0] _185;
    wire _186;
    wire [31:0] _341;
    wire [5:0] _159;
    wire [5:0] _182;
    wire _184;
    wire [31:0] _342;
    wire _180;
    wire [31:0] shift_b_out;
    wire [31:0] _107;
    wire _179;
    wire [31:0] out_data;
    wire [15:0] _1516;
    wire [2:0] _629;
    wire _670;
    wire _627;
    wire _626;
    wire _628;
    wire mov_exec;
    wire [15:0] exec_lo16;
    wire [15:0] _1519;
    wire [15:0] latch_instr_next;
    reg [15:0] latch_instr_q;
    wire [15:0] _108;
    wire [15:0] _110;
    wire [15:0] word;
    wire [27:0] _142;
    wire ok;
    wire _152;
    wire _154;
    wire out_run;
    wire out_exec;
    wire exec_set;
    wire _1525;
    wire _112;
    wire _1526;
    wire _114;
    wire latch_valid_next;
    reg latch_valid_q;
    wire _115;
    wire forced_act;
    wire attempt_latch;
    wire attempt;
    wire _573;
    wire _575;
    wire jmp_taken;
    wire _625;
    wire pc_write_now;
    wire [4:0] pc_next;
    reg [4:0] pc_q;
    assign _416 = _415[311:307];
    assign _417 = _415[306:290];
    assign _418 = _415[289:269];
    assign _419 = _415[268:237];
    assign _420 = _415[236:205];
    assign _421 = _415[204:173];
    assign _422 = _415[172:141];
    assign _423 = _415[140:109];
    assign _424 = _121[25:1];
    assign _569 = 1'b0;
    assign _11 = exec_stalled_q;
    assign _566 = forced_act ? stall : _11;
    assign _567 = _114 ? gnd : _566;
    assign exec_stalled_next = _112 ? gnd : _567;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            exec_stalled_q <= gnd;
        else
            exec_stalled_q <= exec_stalled_next;
    end
    assign _687 = 2'b00;
    assign _685 = 3'b000;
    assign _663 = 4'b0000;
    assign imem_stall_base = page_chg ? _663 : _13;
    assign _659 = attempt_imem ? stall_reason_now : imem_stall_base;
    assign imem_stall_next = imem_clr ? _663 : _659;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            imem_stall_q <= _663;
        else
            imem_stall_q <= imem_stall_next;
    end
    assign _13 = imem_stall_q;
    assign _656 = 4'b1000;
    assign _654 = 4'b0010;
    assign _652 = 4'b0001;
    assign _650 = 4'b0011;
    assign _647 = 4'b0110;
    assign _645 = 4'b0101;
    assign _644 = 4'b0100;
    always @* begin
        case (_460)
        0:
            _648 <= _644;
        1:
            _648 <= _645;
        2:
            _648 <= _647;
        default:
            _648 <= _647;
        endcase
    end
    assign _642 = 4'b0111;
    assign _643 = irq_stall ? _642 : _663;
    assign _649 = wait_stall ? _648 : _643;
    assign _651 = out_hit ? _650 : _649;
    assign _653 = pull_stall ? _652 : _651;
    assign _640 = push_stall | in_stall;
    assign _655 = _640 ? _654 : _653;
    assign stall_code = lcu_short ? _656 : _655;
    assign stall_reason_now = stall ? stall_code : _663;
    assign _674 = attempt_latch ? stall_reason_now : _14;
    assign latch_stall_next = clr_latch_scope ? _663 : _674;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            latch_stall_q <= _663;
        else
            latch_stall_q <= latch_stall_next;
    end
    assign _14 = latch_stall_q;
    assign _682 = _14 == _663;
    assign _683 = ~ _682;
    assign stall_reason = _683 ? _14 : _13;
    assign dbg_cnt_0 = { _663,
                         stall_reason,
                         _685,
                         _46,
                         _687,
                         _85,
                         _687,
                         _88 };
    assign _960 = ~ ok;
    assign illegal_0 = attempt & _960;
    assign _962 = push_stall | push_drop;
    assign rxstall_0 = _962 | in_stall;
    assign out_empty_stall = out_hit & _83;
    assign txstall_0 = pull_stall | out_empty_stall;
    assign rx_push_data_0 = in_push ? isr_new_in : _59;
    assign rx_push_0 = push_fire | in_push;
    assign _968 = pull_data | out_refill_stall;
    assign _969 = _968 | out_refill_after;
    assign tx_pop_0 = _969 | tx_pop_refill;
    assign _1000 = flag_idx == _685;
    assign _1001 = _977 & _1000;
    assign _996 = 3'b001;
    assign _997 = flag_idx == _996;
    assign _998 = _977 & _997;
    assign _993 = 3'b010;
    assign _994 = flag_idx == _993;
    assign _995 = _977 & _994;
    assign _990 = 3'b011;
    assign _991 = flag_idx == _990;
    assign _992 = _977 & _991;
    assign _987 = 3'b100;
    assign _988 = flag_idx == _987;
    assign _989 = _977 & _988;
    assign _984 = 3'b101;
    assign _985 = flag_idx == _984;
    assign _986 = _977 & _985;
    assign _981 = 3'b110;
    assign _982 = flag_idx == _981;
    assign _983 = _977 & _982;
    assign _978 = 3'b111;
    assign _979 = flag_idx == _978;
    assign _973 = 2'b10;
    assign _974 = _460 == _973;
    assign wait_done = _459 & wait_cond;
    assign _975 = wait_done & _974;
    assign wait_irq_clr = _975 & _545;
    assign irq_clr_now = _552 & _553;
    assign _977 = irq_clr_now | wait_irq_clr;
    assign _980 = _977 & _979;
    assign irq_clr_out = { _980,
                           _983,
                           _986,
                           _989,
                           _992,
                           _995,
                           _998,
                           _1001 };
    assign _1027 = flag_idx == _685;
    assign _1028 = irq_set_now & _1027;
    assign _1024 = flag_idx == _996;
    assign _1025 = irq_set_now & _1024;
    assign _1021 = flag_idx == _993;
    assign _1022 = irq_set_now & _1021;
    assign _1018 = flag_idx == _990;
    assign _1019 = irq_set_now & _1018;
    assign _1015 = flag_idx == _987;
    assign _1016 = irq_set_now & _1015;
    assign _1012 = flag_idx == _984;
    assign _1013 = irq_set_now & _1012;
    assign _1009 = flag_idx == _981;
    assign _1010 = irq_set_now & _1009;
    assign _1006 = flag_idx == _978;
    assign _1003 = ~ irq_state;
    assign irq_set_now = irq_set_form & _1003;
    assign _1007 = irq_set_now & _1006;
    assign irq_set_out = { _1007,
                           _1010,
                           _1013,
                           _1016,
                           _1019,
                           _1022,
                           _1025,
                           _1028 };
    assign _1340 = ~ ss_dir_mask;
    assign _1196 = _1195 & _36;
    assign _1197 = { _1196,
                     _1196 };
    assign _1198 = { _1197,
                     _1197 };
    assign _1199 = { _1198,
                     _1198 };
    assign _1200 = { _1199,
                     _1199 };
    assign _1201 = { _1200,
                     _1200 };
    assign _1202 = _1201 & _32;
    assign dir_eff_val = write_any ? dir_new_val : _1202;
    assign _1341 = dir_eff_val & _1340;
    assign ss_dir_val = ss_val & _1173;
    assign dir_val_out = ss_dir_val | _1341;
    assign _1343 = _1195 & _36;
    assign _1344 = { _1343,
                     _1343 };
    assign _1345 = { _1344,
                     _1344 };
    assign _1346 = { _1345,
                     _1345 };
    assign _1347 = { _1346,
                     _1346 };
    assign _1348 = { _1347,
                     _1347 };
    assign _1349 = _1348 & _35;
    assign dir_eff_mask = write_any ? dir_new_mask : _1349;
    assign ss_dir_mask = ss_mask & _1173;
    assign dir_mask_out = ss_dir_mask | dir_eff_mask;
    assign _1394 = ~ ss_lvl_mask;
    assign _1379 = 32'b00000000000000000000000000000000;
    assign _1203 = { dir_write_now,
                     dir_write_now };
    assign _1204 = { _1203,
                     _1203 };
    assign _1205 = { _1204,
                     _1204 };
    assign _1206 = { _1205,
                     _1205 };
    assign _1207 = { _1206,
                     _1206 };
    assign dir_new_val = _1207 & pin_val;
    assign _1367 = ~ _30;
    assign _1368 = { _1367,
                     _1367 };
    assign _1369 = { _1368,
                     _1368 };
    assign _1370 = { _1369,
                     _1369 };
    assign _1371 = { _1370,
                     _1370 };
    assign _1372 = { _1371,
                     _1371 };
    assign _1373 = _34 & _1372;
    assign _1365 = ~ _34;
    assign _1238 = _1236[31:16];
    assign _1237 = _1236[15:0];
    assign _1239 = { _1237,
                     _1238 };
    assign _1234 = _1232[31:24];
    assign _1233 = _1232[23:0];
    assign _1235 = { _1233,
                     _1234 };
    assign _1230 = _1228[31:28];
    assign _1229 = _1228[27:0];
    assign _1231 = { _1229,
                     _1230 };
    assign _1226 = _1224[31:30];
    assign _1225 = _1224[29:0];
    assign _1227 = { _1225,
                     _1226 };
    assign _1222 = pin_data[31:31];
    assign _1221 = pin_data[30:0];
    assign _1223 = { _1221,
                     _1222 };
    assign _1358 = _415[11:11];
    assign _30 = _1358;
    assign _1218 = 31'b0000000000000000000000000000000;
    assign _1219 = { _1218,
                     _30 };
    assign _1216 = set_write ? _931 : out_data;
    assign _1217 = mov_pins ? mov_data : _1216;
    assign _1359 = _415[10:10];
    assign _31 = _1359;
    assign pin_data = _31 ? _1219 : _1217;
    assign _1215 = _1210[0:0];
    assign _1224 = _1215 ? _1223 : pin_data;
    assign _1214 = _1210[1:1];
    assign _1228 = _1214 ? _1227 : _1224;
    assign _1213 = _1210[2:2];
    assign _1232 = _1213 ? _1231 : _1228;
    assign _1212 = _1210[3:3];
    assign _1236 = _1212 ? _1235 : _1232;
    assign _1211 = _1210[4:4];
    assign _1240 = _1211 ? _1239 : _1236;
    assign pin_val = _1240 & pin_mask;
    assign _1366 = pin_val & _1365;
    assign _1374 = _1366 | _1373;
    assign _1360 = { lvl_write_now,
                     lvl_write_now };
    assign _1361 = { _1360,
                     _1360 };
    assign _1362 = { _1361,
                     _1361 };
    assign _1363 = { _1362,
                     _1362 };
    assign _1364 = { _1363,
                     _1363 };
    assign lvl_new_val = _1364 & _1374;
    assign _1376 = dir_write_now ? dir_new_val : lvl_new_val;
    assign _1377 = write_any ? _1376 : _32;
    assign _1378 = _112 ? _1379 : _1377;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            sticky_val_q <= _1379;
        else
            sticky_val_q <= _1378;
    end
    assign _32 = sticky_val_q;
    assign _1383 = ~ _36;
    assign _1384 = _1195 & _1383;
    assign _1385 = { _1384,
                     _1384 };
    assign _1386 = { _1385,
                     _1385 };
    assign _1387 = { _1386,
                     _1386 };
    assign _1388 = { _1387,
                     _1387 };
    assign _1389 = { _1388,
                     _1388 };
    assign _1390 = _1389 & _32;
    assign lvl_eff_val = write_any ? lvl_new_val : _1390;
    assign _1395 = lvl_eff_val & _1394;
    assign _1381 = ~ _1173;
    assign _1056 = _1054[31:16];
    assign _1055 = _1054[15:0];
    assign _1057 = { _1055,
                     _1056 };
    assign _1052 = _1050[31:24];
    assign _1051 = _1050[23:0];
    assign _1053 = { _1051,
                     _1052 };
    assign _1048 = _1046[31:28];
    assign _1047 = _1046[27:0];
    assign _1049 = { _1047,
                     _1048 };
    assign _1044 = _1042[31:30];
    assign _1043 = _1042[29:0];
    assign _1045 = { _1043,
                     _1044 };
    assign _1040 = _1038[31:31];
    assign _1039 = _1038[30:0];
    assign _1041 = { _1039,
                     _1040 };
    assign _1037 = _142[16:12];
    assign _1036 = 27'b000000000000000000000000000;
    assign _1038 = { _1036,
                     _1037 };
    assign _1035 = _1030[0:0];
    assign _1042 = _1035 ? _1041 : _1038;
    assign _1034 = _1030[1:1];
    assign _1046 = _1034 ? _1045 : _1042;
    assign _1033 = _1030[2:2];
    assign _1050 = _1033 ? _1049 : _1046;
    assign _1032 = _1030[3:3];
    assign _1054 = _1032 ? _1053 : _1050;
    assign _1031 = _1030[4:4];
    assign _1058 = _1031 ? _1057 : _1054;
    assign ss_val = _1058 & ss_mask;
    assign ss_lvl_val = ss_val & _1381;
    assign lvl_val_out = ss_lvl_val | _1395;
    assign _1350 = { dir_write_now,
                     dir_write_now };
    assign _1351 = { _1350,
                     _1350 };
    assign _1352 = { _1351,
                     _1351 };
    assign _1353 = { _1352,
                     _1352 };
    assign _1354 = { _1353,
                     _1353 };
    assign dir_new_mask = _1354 & pin_mask;
    assign _1397 = _415[43:12];
    assign _34 = _1397;
    assign _1333 = _1331[31:16];
    assign _1332 = _1331[15:0];
    assign _1334 = { _1332,
                     _1333 };
    assign _1329 = _1327[31:24];
    assign _1328 = _1327[23:0];
    assign _1330 = { _1328,
                     _1329 };
    assign _1325 = _1323[31:28];
    assign _1324 = _1323[27:0];
    assign _1326 = { _1324,
                     _1325 };
    assign _1321 = _1319[31:30];
    assign _1320 = _1319[29:0];
    assign _1322 = { _1320,
                     _1321 };
    assign _1317 = _1315[31:31];
    assign _1316 = _1315[30:0];
    assign _1318 = { _1316,
                     _1317 };
    assign _1313 = 6'b000000;
    assign _1314 = _1313 < _1251;
    assign _1311 = 6'b000001;
    assign _1312 = _1311 < _1251;
    assign _1309 = 6'b000010;
    assign _1310 = _1309 < _1251;
    assign _1307 = 6'b000011;
    assign _1308 = _1307 < _1251;
    assign _1305 = 6'b000100;
    assign _1306 = _1305 < _1251;
    assign _1303 = 6'b000101;
    assign _1304 = _1303 < _1251;
    assign _1301 = 6'b000110;
    assign _1302 = _1301 < _1251;
    assign _1299 = 6'b000111;
    assign _1300 = _1299 < _1251;
    assign _1297 = 6'b001000;
    assign _1298 = _1297 < _1251;
    assign _1295 = 6'b001001;
    assign _1296 = _1295 < _1251;
    assign _1293 = 6'b001010;
    assign _1294 = _1293 < _1251;
    assign _1291 = 6'b001011;
    assign _1292 = _1291 < _1251;
    assign _1289 = 6'b001100;
    assign _1290 = _1289 < _1251;
    assign _1287 = 6'b001101;
    assign _1288 = _1287 < _1251;
    assign _1285 = 6'b001110;
    assign _1286 = _1285 < _1251;
    assign _1283 = 6'b001111;
    assign _1284 = _1283 < _1251;
    assign _1281 = 6'b010000;
    assign _1282 = _1281 < _1251;
    assign _1279 = 6'b010001;
    assign _1280 = _1279 < _1251;
    assign _1277 = 6'b010010;
    assign _1278 = _1277 < _1251;
    assign _1275 = 6'b010011;
    assign _1276 = _1275 < _1251;
    assign _1273 = 6'b010100;
    assign _1274 = _1273 < _1251;
    assign _1271 = 6'b010101;
    assign _1272 = _1271 < _1251;
    assign _1269 = 6'b010110;
    assign _1270 = _1269 < _1251;
    assign _1267 = 6'b010111;
    assign _1268 = _1267 < _1251;
    assign _1265 = 6'b011000;
    assign _1266 = _1265 < _1251;
    assign _1263 = 6'b011001;
    assign _1264 = _1263 < _1251;
    assign _1261 = 6'b011010;
    assign _1262 = _1261 < _1251;
    assign _1259 = 6'b011011;
    assign _1260 = _1259 < _1251;
    assign _1257 = 6'b011100;
    assign _1258 = _1257 < _1251;
    assign _1255 = 6'b011101;
    assign _1256 = _1255 < _1251;
    assign _1253 = 6'b011110;
    assign _1254 = _1253 < _1251;
    assign _1249 = _91[28:26];
    assign _1250 = { _685,
                     _1249 };
    assign _1247 = _91[25:20];
    assign _1251 = set_write ? _1250 : _1247;
    assign _1246 = 6'b011111;
    assign _1252 = _1246 < _1251;
    assign _1315 = { _1252,
                     _1254,
                     _1256,
                     _1258,
                     _1260,
                     _1262,
                     _1264,
                     _1266,
                     _1268,
                     _1270,
                     _1272,
                     _1274,
                     _1276,
                     _1278,
                     _1280,
                     _1282,
                     _1284,
                     _1286,
                     _1288,
                     _1290,
                     _1292,
                     _1294,
                     _1296,
                     _1298,
                     _1300,
                     _1302,
                     _1304,
                     _1306,
                     _1308,
                     _1310,
                     _1312,
                     _1314 };
    assign _1245 = _1210[0:0];
    assign _1319 = _1245 ? _1318 : _1315;
    assign _1244 = _1210[1:1];
    assign _1323 = _1244 ? _1322 : _1319;
    assign _1243 = _1210[2:2];
    assign _1327 = _1243 ? _1326 : _1323;
    assign _1242 = _1210[3:3];
    assign _1331 = _1242 ? _1330 : _1327;
    assign _1209 = _91[9:5];
    assign set_write = set_pins | set_dirs;
    assign _1210 = set_write ? _1209 : _178;
    assign _1241 = _1210[4:4];
    assign pin_mask = _1241 ? _1334 : _1331;
    assign _1403 = pin_mask | _34;
    assign _1398 = { lvl_write_now,
                     lvl_write_now };
    assign _1399 = { _1398,
                     _1398 };
    assign _1400 = { _1399,
                     _1399 };
    assign _1401 = { _1400,
                     _1400 };
    assign _1402 = { _1401,
                     _1401 };
    assign lvl_new_mask = _1402 & _1403;
    assign _1405 = dir_write_now ? dir_new_mask : lvl_new_mask;
    assign _1406 = write_any ? _1405 : _35;
    assign _1407 = _112 ? _1379 : _1406;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            sticky_mask_q <= _1379;
        else
            sticky_mask_q <= _1407;
    end
    assign _35 = sticky_mask_q;
    assign _1410 = write_any ? dir_write_now : _36;
    assign _1411 = _112 ? gnd : _1410;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            sticky_isdir_q <= gnd;
        else
            sticky_isdir_q <= _1411;
    end
    assign _36 = sticky_isdir_q;
    assign _1422 = ~ _36;
    assign _1194 = _65[17:17];
    assign _1195 = _1194 & _81;
    assign _1423 = _1195 & _1422;
    assign _1424 = { _1423,
                     _1423 };
    assign _1425 = { _1424,
                     _1424 };
    assign _1426 = { _1425,
                     _1425 };
    assign _1427 = { _1426,
                     _1426 };
    assign _1428 = { _1427,
                     _1427 };
    assign _1429 = _1428 & _35;
    assign _1190 = _147 == _987;
    assign set_dirs = _146 & _1190;
    assign _1187 = _155 == _987;
    assign out_dirs = out_run & _1187;
    assign dir_write_now = out_dirs | set_dirs;
    assign _1183 = _147 == _685;
    assign set_pins = _146 & _1183;
    assign _1179 = _629 == _685;
    assign mov_pins = _628 & _1179;
    assign _1176 = _155 == _685;
    assign out_pins = out_run & _1176;
    assign _1181 = out_pins | mov_pins;
    assign lvl_write_now = _1181 | set_pins;
    assign write_any = lvl_write_now | dir_write_now;
    assign lvl_eff_mask = write_any ? lvl_new_mask : _1429;
    assign _1168 = _65[29:29];
    assign _1169 = { _1168,
                     _1168 };
    assign _1170 = { _1169,
                     _1169 };
    assign _1171 = { _1170,
                     _1170 };
    assign _1172 = { _1171,
                     _1171 };
    assign _1173 = { _1172,
                     _1172 };
    assign _1392 = ~ _1173;
    assign _1159 = _142[11:11];
    assign _1414 = attempt_latch ? stall : _37;
    assign latch_ss_next = clr_latch_scope ? gnd : _1414;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            latch_ss_q <= gnd;
        else
            latch_ss_q <= latch_ss_next;
    end
    assign _37 = latch_ss_q;
    assign _1154 = ~ page_chg;
    assign _1418 = attempt_imem ? stall : imem_ss_base;
    assign imem_ss_next = imem_clr ? gnd : _1418;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            imem_ss_q <= gnd;
        else
            imem_ss_q <= imem_ss_next;
    end
    assign _38 = imem_ss_q;
    assign imem_ss_base = _38 & _1154;
    assign ss_flag = _115 ? _37 : imem_ss_base;
    assign _1157 = ~ ss_flag;
    assign _1158 = attempt & _1157;
    assign ss_apply = _1158 & _1159;
    assign _1161 = { ss_apply,
                     ss_apply };
    assign _1162 = { _1161,
                     _1161 };
    assign _1163 = { _1162,
                     _1162 };
    assign _1164 = { _1163,
                     _1163 };
    assign _1165 = { _1164,
                     _1164 };
    assign _1151 = _1149[31:16];
    assign _1150 = _1149[15:0];
    assign _1152 = { _1150,
                     _1151 };
    assign _1147 = _1145[31:24];
    assign _1146 = _1145[23:0];
    assign _1148 = { _1146,
                     _1147 };
    assign _1143 = _1141[31:28];
    assign _1142 = _1141[27:0];
    assign _1144 = { _1142,
                     _1143 };
    assign _1139 = _1137[31:30];
    assign _1138 = _1137[29:0];
    assign _1140 = { _1138,
                     _1139 };
    assign _1135 = _1133[31:31];
    assign _1134 = _1133[30:0];
    assign _1136 = { _1134,
                     _1135 };
    assign _1132 = _1313 < ss_nbits;
    assign _1130 = _1311 < ss_nbits;
    assign _1128 = _1309 < ss_nbits;
    assign _1126 = _1307 < ss_nbits;
    assign _1124 = _1305 < ss_nbits;
    assign _1122 = _1303 < ss_nbits;
    assign _1120 = _1301 < ss_nbits;
    assign _1118 = _1299 < ss_nbits;
    assign _1116 = _1297 < ss_nbits;
    assign _1114 = _1295 < ss_nbits;
    assign _1112 = _1293 < ss_nbits;
    assign _1110 = _1291 < ss_nbits;
    assign _1108 = _1289 < ss_nbits;
    assign _1106 = _1287 < ss_nbits;
    assign _1104 = _1285 < ss_nbits;
    assign _1102 = _1283 < ss_nbits;
    assign _1100 = _1281 < ss_nbits;
    assign _1098 = _1279 < ss_nbits;
    assign _1096 = _1277 < ss_nbits;
    assign _1094 = _1275 < ss_nbits;
    assign _1092 = _1273 < ss_nbits;
    assign _1090 = _1271 < ss_nbits;
    assign _1088 = _1269 < ss_nbits;
    assign _1086 = _1267 < ss_nbits;
    assign _1084 = _1265 < ss_nbits;
    assign _1082 = _1263 < ss_nbits;
    assign _1080 = _1261 < ss_nbits;
    assign _1078 = _1259 < ss_nbits;
    assign _1076 = _1257 < ss_nbits;
    assign _1074 = _1255 < ss_nbits;
    assign _1072 = _1253 < ss_nbits;
    assign _1067 = 5'b00000;
    assign _1068 = { _1067,
                     _140 };
    assign _1066 = { _685,
                     _139 };
    assign ss_nbits = _1066 - _1068;
    assign _1070 = _1246 < ss_nbits;
    assign _1133 = { _1070,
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
                     _1112,
                     _1114,
                     _1116,
                     _1118,
                     _1120,
                     _1122,
                     _1124,
                     _1126,
                     _1128,
                     _1130,
                     _1132 };
    assign _1063 = _1030[0:0];
    assign _1137 = _1063 ? _1136 : _1133;
    assign _1062 = _1030[1:1];
    assign _1141 = _1062 ? _1140 : _1137;
    assign _1061 = _1030[2:2];
    assign _1145 = _1061 ? _1144 : _1141;
    assign _1060 = _1030[3:3];
    assign _1149 = _1060 ? _1148 : _1145;
    assign _1030 = _91[14:10];
    assign _1059 = _1030[4:4];
    assign _1153 = _1059 ? _1152 : _1149;
    assign ss_mask = _1153 & _1165;
    assign ss_lvl_mask = ss_mask & _1392;
    assign lvl_mask_out = ss_lvl_mask | lvl_eff_mask;
    assign _1444 = word[4:0];
    assign _1442 = out_data[4:0];
    assign _1441 = mov_data[4:0];
    assign _1443 = out_pc ? _1442 : _1441;
    assign pc_target = jmp_taken ? _1444 : _1443;
    assign _1438 = _65[11:7];
    assign _1436 = 5'b00001;
    assign _1437 = _40 + _1436;
    assign _1434 = _65[16:12];
    assign _1435 = _40 == _1434;
    assign pc_adv = _1435 ? _1438 : _1437;
    assign _40 = pc_q;
    assign _1432 = ~ stall;
    assign imem_done = attempt_imem & _1432;
    assign _1440 = imem_done ? pc_adv : _40;
    assign _631 = _629 == _984;
    assign mov_pc = _628 & _631;
    assign _623 = _155 == _984;
    assign out_pc = out_run & _623;
    assign _619 = _85 < _169;
    assign _617 = in_sel_0[31:31];
    assign _616 = in_sel_0[30:30];
    assign _615 = in_sel_0[29:29];
    assign _614 = in_sel_0[28:28];
    assign _613 = in_sel_0[27:27];
    assign _612 = in_sel_0[26:26];
    assign _611 = in_sel_0[25:25];
    assign _610 = in_sel_0[24:24];
    assign _609 = in_sel_0[23:23];
    assign _608 = in_sel_0[22:22];
    assign _607 = in_sel_0[21:21];
    assign _606 = in_sel_0[20:20];
    assign _605 = in_sel_0[19:19];
    assign _604 = in_sel_0[18:18];
    assign _603 = in_sel_0[17:17];
    assign _602 = in_sel_0[16:16];
    assign _601 = in_sel_0[15:15];
    assign _600 = in_sel_0[14:14];
    assign _599 = in_sel_0[13:13];
    assign _598 = in_sel_0[12:12];
    assign _597 = in_sel_0[11:11];
    assign _596 = in_sel_0[10:10];
    assign _595 = in_sel_0[9:9];
    assign _594 = in_sel_0[8:8];
    assign _593 = in_sel_0[7:7];
    assign _592 = in_sel_0[6:6];
    assign _591 = in_sel_0[5:5];
    assign _590 = in_sel_0[4:4];
    assign _589 = in_sel_0[3:3];
    assign _588 = in_sel_0[2:2];
    assign _587 = in_sel_0[1:1];
    assign _586 = in_sel_0[0:0];
    assign _585 = _65[28:24];
    always @* begin
        case (_585)
        0:
            _618 <= _586;
        1:
            _618 <= _587;
        2:
            _618 <= _588;
        3:
            _618 <= _589;
        4:
            _618 <= _590;
        5:
            _618 <= _591;
        6:
            _618 <= _592;
        7:
            _618 <= _593;
        8:
            _618 <= _594;
        9:
            _618 <= _595;
        10:
            _618 <= _596;
        11:
            _618 <= _597;
        12:
            _618 <= _598;
        13:
            _618 <= _599;
        14:
            _618 <= _600;
        15:
            _618 <= _601;
        16:
            _618 <= _602;
        17:
            _618 <= _603;
        18:
            _618 <= _604;
        19:
            _618 <= _605;
        20:
            _618 <= _606;
        21:
            _618 <= _607;
        22:
            _618 <= _608;
        23:
            _618 <= _609;
        24:
            _618 <= _610;
        25:
            _618 <= _611;
        26:
            _618 <= _612;
        27:
            _618 <= _613;
        28:
            _618 <= _614;
        29:
            _618 <= _615;
        30:
            _618 <= _616;
        default:
            _618 <= _617;
        endcase
    end
    assign _583 = _68 == _67;
    assign _584 = ~ _583;
    assign _582 = ~ _581;
    assign _581 = _67 == _1379;
    assign _579 = ~ _578;
    assign _578 = _68 == _1379;
    always @* begin
        case (_576)
        0:
            jmp_cond_val <= vdd;
        1:
            jmp_cond_val <= _578;
        2:
            jmp_cond_val <= _579;
        3:
            jmp_cond_val <= _581;
        4:
            jmp_cond_val <= _582;
        5:
            jmp_cond_val <= _584;
        6:
            jmp_cond_val <= _618;
        default:
            jmp_cond_val <= _619;
        endcase
    end
    assign _574 = _142[1:1];
    assign _118 = ~ _41;
    assign _119 = _115 & _118;
    assign _129 = _119 & tick_en;
    assign _132 = _129 & delay_zero;
    assign _1450 = exec_set ? gnd : _41;
    assign latch_forced_next = _114 ? vdd : _1450;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            latch_forced_q <= gnd;
        else
            latch_forced_q <= latch_forced_next;
    end
    assign _41 = latch_forced_q;
    assign _1454 = attempt_latch ? irq_stall : _42;
    assign _665 = _112 | _114;
    assign clr_latch_scope = _665 | exec_set;
    assign latch_irqw_next = clr_latch_scope ? gnd : _1454;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            latch_irqw_q <= gnd;
        else
            latch_irqw_q <= latch_irqw_next;
    end
    assign _42 = latch_irqw_q;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            page_prev_q <= gnd;
        else
            page_prev_q <= _45;
    end
    assign _43 = page_prev_q;
    assign _45 = page;
    assign page_chg = _45 ^ _43;
    assign _559 = ~ page_chg;
    assign _1474 = _46 - _1436;
    assign _1469 = _142[21:17];
    assign exec_form = out_exec | mov_exec;
    assign _1471 = exec_form ? _1067 : _1469;
    assign _1466 = ~ forced_act;
    assign _1464 = ~ stall;
    assign complete = attempt & _1464;
    assign _1467 = complete & _1466;
    assign _1472 = _1467 ? _1471 : _46;
    assign _1462 = ~ delay_zero;
    assign _1460 = ~ forced_act;
    assign _1461 = tick_en & _1460;
    assign dec_now = _1461 & _1462;
    assign delay_next = dec_now ? _1474 : _1472;
    assign _1477 = _112 ? _1067 : delay_next;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            delay_q <= _1067;
        else
            delay_q <= _1477;
    end
    assign _46 = delay_q;
    assign delay_zero = _46 == _1067;
    assign _134 = ~ _115;
    assign _135 = _134 & tick_en;
    assign attempt_imem = _135 & delay_zero;
    assign _1481 = attempt_imem ? irq_stall : imem_irqw_base;
    assign _48 = imem_abandon;
    assign pc_write_latch = latch_done & pc_write_now;
    assign _635 = _112 | pc_write_latch;
    assign imem_clr = _635 | _48;
    assign imem_irqw_next = imem_clr ? gnd : _1481;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            imem_irqw_q <= gnd;
        else
            imem_irqw_q <= imem_irqw_next;
    end
    assign _49 = imem_irqw_q;
    assign imem_irqw_base = _49 & _559;
    assign irq_state = _115 ? _42 : imem_irqw_base;
    assign _562 = ~ irq_state;
    assign _563 = _562 | flag_val;
    assign _556 = word[5:5];
    assign _553 = word[6:6];
    assign _554 = ~ _553;
    assign _551 = _142[8:8];
    assign _550 = attempt & ok;
    assign _552 = _550 & _551;
    assign irq_set_form = _552 & _554;
    assign irqw_form = irq_set_form & _556;
    assign irq_stall = irqw_form & _563;
    assign _545 = word[7:7];
    assign _542 = _51[7:7];
    assign _541 = _51[6:6];
    assign _540 = _51[5:5];
    assign _539 = _51[4:4];
    assign _538 = _51[3:3];
    assign _537 = _51[2:2];
    assign _536 = _51[1:1];
    assign _51 = irq_q;
    assign _535 = _51[0:0];
    assign _53 = sm_num;
    assign _531 = _529[1:0];
    assign _532 = _531 + _53;
    assign _530 = _529[2:2];
    assign _533 = { _530,
                    _532 };
    assign _529 = word[2:0];
    assign _528 = word[4:4];
    assign flag_idx = _528 ? _533 : _529;
    always @* begin
        case (flag_idx)
        0:
            flag_val <= _535;
        1:
            flag_val <= _536;
        2:
            flag_val <= _537;
        3:
            flag_val <= _538;
        4:
            flag_val <= _539;
        5:
            flag_val <= _540;
        6:
            flag_val <= _541;
        default:
            flag_val <= _542;
        endcase
    end
    assign _526 = _219[31:31];
    assign _525 = _219[30:30];
    assign _524 = _219[29:29];
    assign _523 = _219[28:28];
    assign _522 = _219[27:27];
    assign _521 = _219[26:26];
    assign _520 = _219[25:25];
    assign _519 = _219[24:24];
    assign _518 = _219[23:23];
    assign _517 = _219[22:22];
    assign _516 = _219[21:21];
    assign _515 = _219[20:20];
    assign _514 = _219[19:19];
    assign _513 = _219[18:18];
    assign _512 = _219[17:17];
    assign _511 = _219[16:16];
    assign _510 = _219[15:15];
    assign _509 = _219[14:14];
    assign _508 = _219[13:13];
    assign _507 = _219[12:12];
    assign _506 = _219[11:11];
    assign _505 = _219[10:10];
    assign _504 = _219[9:9];
    assign _503 = _219[8:8];
    assign _502 = _219[7:7];
    assign _501 = _219[6:6];
    assign _500 = _219[5:5];
    assign _499 = _219[4:4];
    assign _498 = _219[3:3];
    assign _497 = _219[2:2];
    assign _496 = _219[1:1];
    assign _495 = _219[0:0];
    always @* begin
        case (_461)
        0:
            _527 <= _495;
        1:
            _527 <= _496;
        2:
            _527 <= _497;
        3:
            _527 <= _498;
        4:
            _527 <= _499;
        5:
            _527 <= _500;
        6:
            _527 <= _501;
        7:
            _527 <= _502;
        8:
            _527 <= _503;
        9:
            _527 <= _504;
        10:
            _527 <= _505;
        11:
            _527 <= _506;
        12:
            _527 <= _507;
        13:
            _527 <= _508;
        14:
            _527 <= _509;
        15:
            _527 <= _510;
        16:
            _527 <= _511;
        17:
            _527 <= _512;
        18:
            _527 <= _513;
        19:
            _527 <= _514;
        20:
            _527 <= _515;
        21:
            _527 <= _516;
        22:
            _527 <= _517;
        23:
            _527 <= _518;
        24:
            _527 <= _519;
        25:
            _527 <= _520;
        26:
            _527 <= _521;
        27:
            _527 <= _522;
        28:
            _527 <= _523;
        29:
            _527 <= _524;
        30:
            _527 <= _525;
        default:
            _527 <= _526;
        endcase
    end
    assign _493 = in_sel_0[31:31];
    assign _492 = in_sel_0[30:30];
    assign _491 = in_sel_0[29:29];
    assign _490 = in_sel_0[28:28];
    assign _489 = in_sel_0[27:27];
    assign _488 = in_sel_0[26:26];
    assign _487 = in_sel_0[25:25];
    assign _486 = in_sel_0[24:24];
    assign _485 = in_sel_0[23:23];
    assign _484 = in_sel_0[22:22];
    assign _483 = in_sel_0[21:21];
    assign _482 = in_sel_0[20:20];
    assign _481 = in_sel_0[19:19];
    assign _480 = in_sel_0[18:18];
    assign _479 = in_sel_0[17:17];
    assign _478 = in_sel_0[16:16];
    assign _477 = in_sel_0[15:15];
    assign _476 = in_sel_0[14:14];
    assign _475 = in_sel_0[13:13];
    assign _474 = in_sel_0[12:12];
    assign _473 = in_sel_0[11:11];
    assign _472 = in_sel_0[10:10];
    assign _471 = in_sel_0[9:9];
    assign _470 = in_sel_0[8:8];
    assign _469 = in_sel_0[7:7];
    assign _468 = in_sel_0[6:6];
    assign _467 = in_sel_0[5:5];
    assign _466 = in_sel_0[4:4];
    assign _465 = in_sel_0[3:3];
    assign _464 = in_sel_0[2:2];
    assign _463 = in_sel_0[1:1];
    assign _462 = in_sel_0[0:0];
    assign _461 = word[4:0];
    always @* begin
        case (_461)
        0:
            _494 <= _462;
        1:
            _494 <= _463;
        2:
            _494 <= _464;
        3:
            _494 <= _465;
        4:
            _494 <= _466;
        5:
            _494 <= _467;
        6:
            _494 <= _468;
        7:
            _494 <= _469;
        8:
            _494 <= _470;
        9:
            _494 <= _471;
        10:
            _494 <= _472;
        11:
            _494 <= _473;
        12:
            _494 <= _474;
        13:
            _494 <= _475;
        14:
            _494 <= _476;
        15:
            _494 <= _477;
        16:
            _494 <= _478;
        17:
            _494 <= _479;
        18:
            _494 <= _480;
        19:
            _494 <= _481;
        20:
            _494 <= _482;
        21:
            _494 <= _483;
        22:
            _494 <= _484;
        23:
            _494 <= _485;
        24:
            _494 <= _486;
        25:
            _494 <= _487;
        26:
            _494 <= _488;
        27:
            _494 <= _489;
        28:
            _494 <= _490;
        29:
            _494 <= _491;
        30:
            _494 <= _492;
        default:
            _494 <= _493;
        endcase
    end
    assign _460 = word[6:5];
    always @* begin
        case (_460)
        0:
            wait_bit <= _494;
        1:
            wait_bit <= _527;
        2:
            wait_bit <= flag_val;
        default:
            wait_bit <= vdd;
        endcase
    end
    assign wait_cond = wait_bit == _545;
    assign _547 = ~ wait_cond;
    assign _458 = _142[2:2];
    assign _457 = attempt & ok;
    assign _459 = _457 & _458;
    assign wait_stall = _459 & _547;
    assign _450 = pull_try & _83;
    assign pull_stall = _450 & _451;
    assign _435 = push_try & _434;
    assign push_stall = _435 & _87;
    assign _453 = push_stall | pull_stall;
    assign _454 = _453 | in_stall;
    assign _455 = _454 | lcu_short;
    assign _456 = _455 | out_hit;
    assign _549 = _456 | wait_stall;
    assign stall = _549 | irq_stall;
    assign _571 = ~ stall;
    assign latch_done = attempt_latch & _571;
    assign _1524 = latch_done ? gnd : _115;
    assign _667 = _155 == _978;
    assign _176 = ~ out_hit;
    assign _153 = _142[4:4];
    assign _140 = _65[30:30];
    assign _139 = _91[31:29];
    assign _1522 = 16'b0000000000000000;
    assign _55 = instr_data;
    assign _1517 = mov_data[15:0];
    assign _377 = _105 & _286;
    assign _374 = _342[31:31];
    assign _373 = _342[30:30];
    assign _372 = _342[29:29];
    assign _371 = _342[28:28];
    assign _370 = _342[27:27];
    assign _369 = _342[26:26];
    assign _368 = _342[25:25];
    assign _367 = _342[24:24];
    assign _366 = _342[23:23];
    assign _365 = _342[22:22];
    assign _364 = _342[21:21];
    assign _363 = _342[20:20];
    assign _362 = _342[19:19];
    assign _361 = _342[18:18];
    assign _360 = _342[17:17];
    assign _359 = _342[16:16];
    assign _358 = _342[15:15];
    assign _357 = _342[14:14];
    assign _356 = _342[13:13];
    assign _355 = _342[12:12];
    assign _354 = _342[11:11];
    assign _353 = _342[10:10];
    assign _352 = _342[9:9];
    assign _351 = _342[8:8];
    assign _350 = _342[7:7];
    assign _349 = _342[6:6];
    assign _348 = _342[5:5];
    assign _347 = _342[4:4];
    assign _346 = _342[3:3];
    assign _345 = _342[2:2];
    assign _344 = _342[1:1];
    assign _343 = _342[0:0];
    assign _375 = { _343,
                    _344,
                    _345,
                    _346,
                    _347,
                    _348,
                    _349,
                    _350,
                    _351,
                    _352,
                    _353,
                    _354,
                    _355,
                    _356,
                    _357,
                    _358,
                    _359,
                    _360,
                    _361,
                    _362,
                    _363,
                    _364,
                    _365,
                    _366,
                    _367,
                    _368,
                    _369,
                    _370,
                    _371,
                    _372,
                    _373,
                    _374 };
    assign _339 = _337[31:16];
    assign _340 = { _1522,
                    _339 };
    assign _335 = _333[31:8];
    assign _334 = 8'b00000000;
    assign _336 = { _334,
                    _335 };
    assign _331 = _329[31:4];
    assign _332 = { _663,
                    _331 };
    assign _327 = _325[31:2];
    assign _328 = { _687,
                    _327 };
    assign _323 = _321[31:1];
    assign _324 = { _569,
                    _323 };
    assign _319 = in_data[31:31];
    assign _318 = in_data[30:30];
    assign _317 = in_data[29:29];
    assign _316 = in_data[28:28];
    assign _315 = in_data[27:27];
    assign _314 = in_data[26:26];
    assign _313 = in_data[25:25];
    assign _312 = in_data[24:24];
    assign _311 = in_data[23:23];
    assign _310 = in_data[22:22];
    assign _309 = in_data[21:21];
    assign _308 = in_data[20:20];
    assign _307 = in_data[19:19];
    assign _306 = in_data[18:18];
    assign _305 = in_data[17:17];
    assign _304 = in_data[16:16];
    assign _303 = in_data[15:15];
    assign _302 = in_data[14:14];
    assign _301 = in_data[13:13];
    assign _300 = in_data[12:12];
    assign _299 = in_data[11:11];
    assign _298 = in_data[10:10];
    assign _297 = in_data[9:9];
    assign _296 = in_data[8:8];
    assign _295 = in_data[7:7];
    assign _294 = in_data[6:6];
    assign _293 = in_data[5:5];
    assign _292 = in_data[4:4];
    assign _291 = in_data[3:3];
    assign _290 = in_data[2:2];
    assign _289 = in_data[1:1];
    assign _288 = in_data[0:0];
    assign _320 = { _288,
                    _289,
                    _290,
                    _291,
                    _292,
                    _293,
                    _294,
                    _295,
                    _296,
                    _297,
                    _298,
                    _299,
                    _300,
                    _301,
                    _302,
                    _303,
                    _304,
                    _305,
                    _306,
                    _307,
                    _308,
                    _309,
                    _310,
                    _311,
                    _312,
                    _313,
                    _314,
                    _315,
                    _316,
                    _317,
                    _318,
                    _319 };
    assign _57 = tx_head;
    assign _780 = mov_src_val[31:31];
    assign _779 = mov_src_val[30:30];
    assign _778 = mov_src_val[29:29];
    assign _777 = mov_src_val[28:28];
    assign _776 = mov_src_val[27:27];
    assign _775 = mov_src_val[26:26];
    assign _774 = mov_src_val[25:25];
    assign _773 = mov_src_val[24:24];
    assign _772 = mov_src_val[23:23];
    assign _771 = mov_src_val[22:22];
    assign _770 = mov_src_val[21:21];
    assign _769 = mov_src_val[20:20];
    assign _768 = mov_src_val[19:19];
    assign _767 = mov_src_val[18:18];
    assign _766 = mov_src_val[17:17];
    assign _765 = mov_src_val[16:16];
    assign _764 = mov_src_val[15:15];
    assign _763 = mov_src_val[14:14];
    assign _762 = mov_src_val[13:13];
    assign _761 = mov_src_val[12:12];
    assign _760 = mov_src_val[11:11];
    assign _759 = mov_src_val[10:10];
    assign _758 = mov_src_val[9:9];
    assign _757 = mov_src_val[8:8];
    assign _756 = mov_src_val[7:7];
    assign _755 = mov_src_val[6:6];
    assign _754 = mov_src_val[5:5];
    assign _753 = mov_src_val[4:4];
    assign _752 = mov_src_val[3:3];
    assign _751 = mov_src_val[2:2];
    assign _750 = mov_src_val[1:1];
    assign _749 = mov_src_val[0:0];
    assign _781 = { _749,
                    _750,
                    _751,
                    _752,
                    _753,
                    _754,
                    _755,
                    _756,
                    _757,
                    _758,
                    _759,
                    _760,
                    _761,
                    _762,
                    _763,
                    _764,
                    _765,
                    _766,
                    _767,
                    _768,
                    _769,
                    _770,
                    _771,
                    _772,
                    _773,
                    _774,
                    _775,
                    _776,
                    _777,
                    _778,
                    _779,
                    _780 };
    assign _748 = ~ mov_src_val;
    assign _285 = _1313 < _159;
    assign _283 = _1311 < _159;
    assign _281 = _1309 < _159;
    assign _279 = _1307 < _159;
    assign _277 = _1305 < _159;
    assign _275 = _1303 < _159;
    assign _273 = _1301 < _159;
    assign _271 = _1299 < _159;
    assign _269 = _1297 < _159;
    assign _267 = _1295 < _159;
    assign _265 = _1293 < _159;
    assign _263 = _1291 < _159;
    assign _261 = _1289 < _159;
    assign _259 = _1287 < _159;
    assign _257 = _1285 < _159;
    assign _255 = _1283 < _159;
    assign _253 = _1281 < _159;
    assign _251 = _1279 < _159;
    assign _249 = _1277 < _159;
    assign _247 = _1275 < _159;
    assign _245 = _1273 < _159;
    assign _243 = _1271 < _159;
    assign _241 = _1269 < _159;
    assign _239 = _1267 < _159;
    assign _237 = _1265 < _159;
    assign _235 = _1263 < _159;
    assign _233 = _1261 < _159;
    assign _231 = _1259 < _159;
    assign _229 = _1257 < _159;
    assign _227 = _1255 < _159;
    assign _225 = _1253 < _159;
    assign _223 = _1246 < _159;
    assign _286 = { _223,
                    _225,
                    _227,
                    _229,
                    _231,
                    _233,
                    _235,
                    _237,
                    _239,
                    _241,
                    _243,
                    _245,
                    _247,
                    _249,
                    _251,
                    _253,
                    _255,
                    _257,
                    _259,
                    _261,
                    _263,
                    _265,
                    _267,
                    _269,
                    _271,
                    _273,
                    _275,
                    _277,
                    _279,
                    _281,
                    _283,
                    _285 };
    assign _1485 = _415[75:44];
    assign _58 = _1485;
    always @* begin
        case (_191)
        0:
            _221 <= _219;
        1:
            _221 <= _68;
        2:
            _221 <= _67;
        3:
            _221 <= _1379;
        4:
            _221 <= _58;
        5:
            _221 <= _1379;
        6:
            _221 <= _59;
        default:
            _221 <= _105;
        endcase
    end
    assign in_data = _221 & _286;
    assign _908 = _413 ? shift_b_out : in_data;
    assign _883 = _851[31:31];
    assign _882 = _851[30:30];
    assign _881 = _851[29:29];
    assign _880 = _851[28:28];
    assign _879 = _851[27:27];
    assign _878 = _851[26:26];
    assign _877 = _851[25:25];
    assign _876 = _851[24:24];
    assign _875 = _851[23:23];
    assign _874 = _851[22:22];
    assign _873 = _851[21:21];
    assign _872 = _851[20:20];
    assign _871 = _851[19:19];
    assign _870 = _851[18:18];
    assign _869 = _851[17:17];
    assign _868 = _851[16:16];
    assign _867 = _851[15:15];
    assign _866 = _851[14:14];
    assign _865 = _851[13:13];
    assign _864 = _851[12:12];
    assign _863 = _851[11:11];
    assign _862 = _851[10:10];
    assign _861 = _851[9:9];
    assign _860 = _851[8:8];
    assign _859 = _851[7:7];
    assign _858 = _851[6:6];
    assign _857 = _851[5:5];
    assign _856 = _851[4:4];
    assign _855 = _851[3:3];
    assign _854 = _851[2:2];
    assign _853 = _851[1:1];
    assign _852 = _851[0:0];
    assign _884 = { _852,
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
                    _878,
                    _879,
                    _880,
                    _881,
                    _882,
                    _883 };
    assign _848 = _846[31:16];
    assign _849 = { _1522,
                    _848 };
    assign _844 = _842[31:8];
    assign _845 = { _334,
                    _844 };
    assign _840 = _838[31:4];
    assign _841 = { _663,
                    _840 };
    assign _836 = _834[31:2];
    assign _837 = { _687,
                    _836 };
    assign _832 = _830[31:1];
    assign _833 = { _569,
                    _832 };
    assign _828 = _796[31:31];
    assign _827 = _796[30:30];
    assign _826 = _796[29:29];
    assign _825 = _796[28:28];
    assign _824 = _796[27:27];
    assign _823 = _796[26:26];
    assign _822 = _796[25:25];
    assign _821 = _796[24:24];
    assign _820 = _796[23:23];
    assign _819 = _796[22:22];
    assign _818 = _796[21:21];
    assign _817 = _796[20:20];
    assign _816 = _796[19:19];
    assign _815 = _796[18:18];
    assign _814 = _796[17:17];
    assign _813 = _796[16:16];
    assign _812 = _796[15:15];
    assign _811 = _796[14:14];
    assign _810 = _796[13:13];
    assign _809 = _796[12:12];
    assign _808 = _796[11:11];
    assign _807 = _796[10:10];
    assign _806 = _796[9:9];
    assign _805 = _796[8:8];
    assign _804 = _796[7:7];
    assign _803 = _796[6:6];
    assign _802 = _796[5:5];
    assign _801 = _796[4:4];
    assign _800 = _796[3:3];
    assign _799 = _796[2:2];
    assign _798 = _796[1:1];
    assign _797 = _796[0:0];
    assign _829 = { _797,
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
                    _823,
                    _824,
                    _825,
                    _826,
                    _827,
                    _828 };
    assign _796 = _180 ? _59 : _105;
    assign _830 = shift_a_left ? _829 : _796;
    assign _795 = _790[0:0];
    assign _834 = _795 ? _833 : _830;
    assign _794 = _790[1:1];
    assign _838 = _794 ? _837 : _834;
    assign _793 = _790[2:2];
    assign _842 = _793 ? _841 : _838;
    assign _792 = _790[3:3];
    assign _846 = _792 ? _845 : _842;
    assign _790 = _159[4:0];
    assign _791 = _790[4:4];
    assign _850 = _791 ? _849 : _846;
    assign _788 = 6'b100000;
    assign _789 = _159 == _788;
    assign _851 = _789 ? _1379 : _850;
    assign _786 = ~ _413;
    assign _785 = ~ _179;
    assign shift_a_left = _180 ? _786 : _785;
    assign osr_shifted = shift_a_left ? _884 : _851;
    assign isr_new_in = osr_shifted | _908;
    assign _910 = in_shift ? isr_new_in : _59;
    assign _905 = in_push | push_clr;
    assign _911 = _905 ? _1379 : _910;
    assign _912 = out_isr ? out_data : _911;
    assign isr_next = mov_isr ? mov_data : _912;
    assign _915 = _112 ? _1379 : isr_next;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            isr_q <= _1379;
        else
            isr_q <= _915;
    end
    assign _59 = isr_q;
    assign _61 = rx_level;
    assign _740 = _61 < _738;
    assign _738 = _65[3:0];
    assign _63 = tx_level;
    assign _739 = _63 < _738;
    assign _65 = execctrl;
    assign _737 = _65[4:4];
    assign status_bit = _737 ? _740 : _739;
    assign _742 = { status_bit,
                    status_bit };
    assign _743 = { _742,
                    _742 };
    assign _744 = { _743,
                    _743 };
    assign _745 = { _744,
                    _744 };
    assign _746 = { _745,
                    _745 };
    assign _1486 = _415[108:77];
    assign _66 = _1486;
    assign _935 = 32'b00000000000000000000000000000001;
    assign _936 = _67 - _935;
    assign _928 = _147 == _993;
    assign set_y = _146 & _928;
    assign _932 = set_y ? _931 : _67;
    assign _925 = _155 == _993;
    assign out_y = out_run & _925;
    assign _933 = out_y ? out_data : _932;
    assign _922 = _629 == _993;
    assign mov_y = _628 & _922;
    assign _934 = mov_y ? mov_data : _933;
    assign _919 = _576 == _987;
    assign y_dec = _575 & _919;
    assign y_next = y_dec ? _936 : _934;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            y_q <= _1379;
        else
            y_q <= y_next;
    end
    assign _67 = y_q;
    assign _956 = _68 - _935;
    assign _931 = { _1036,
                    _151 };
    assign _950 = _147 == _996;
    assign set_x = _146 & _950;
    assign _952 = set_x ? _931 : _68;
    assign _947 = _155 == _996;
    assign out_x = out_run & _947;
    assign _953 = out_x ? out_data : _952;
    assign _944 = _629 == _996;
    assign mov_x = _628 & _944;
    assign _954 = mov_x ? mov_data : _953;
    assign _576 = word[7:5];
    assign _941 = _576 == _993;
    assign x_dec = _575 & _941;
    assign x_next = x_dec ? _956 : _954;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            x_q <= _1379;
        else
            x_q <= x_next;
    end
    assign _68 = x_q;
    assign _217 = _215[31:16];
    assign _216 = _215[15:0];
    assign _218 = { _216,
                    _217 };
    assign _213 = _211[31:8];
    assign _212 = _211[7:0];
    assign _214 = { _212,
                    _213 };
    assign _209 = _207[31:4];
    assign _208 = _207[3:0];
    assign _210 = { _208,
                    _209 };
    assign _205 = _203[31:2];
    assign _204 = _203[1:0];
    assign _206 = { _204,
                    _205 };
    assign _201 = in_sel_0[31:1];
    assign _200 = in_sel_0[0:0];
    assign _202 = { _200,
                    _201 };
    assign _198 = _93[23:0];
    assign _1487 = _415[7:0];
    assign _69 = _1487;
    assign in_sel_0 = { _69,
                        _198 };
    assign _197 = _192[0:0];
    assign _203 = _197 ? _202 : in_sel_0;
    assign _196 = _192[1:1];
    assign _207 = _196 ? _206 : _203;
    assign _195 = _192[2:2];
    assign _211 = _195 ? _210 : _207;
    assign _194 = _192[3:3];
    assign _215 = _194 ? _214 : _211;
    assign _192 = _91[19:15];
    assign _193 = _192[4:4];
    assign _219 = _193 ? _218 : _215;
    assign _736 = word[2:0];
    always @* begin
        case (_736)
        0:
            mov_src_val <= _219;
        1:
            mov_src_val <= _68;
        2:
            mov_src_val <= _67;
        3:
            mov_src_val <= _1379;
        4:
            mov_src_val <= _66;
        5:
            mov_src_val <= _746;
        6:
            mov_src_val <= _59;
        default:
            mov_src_val <= _105;
        endcase
    end
    assign _735 = word[4:3];
    always @* begin
        case (_735)
        0:
            mov_data <= mov_src_val;
        1:
            mov_data <= _748;
        2:
            mov_data <= _781;
        default:
            mov_data <= mov_src_val;
        endcase
    end
    assign _783 = mov_osr ? mov_data : _105;
    assign _784 = pull_nb_empty ? _68 : _783;
    assign _886 = out_shift ? osr_shifted : _784;
    assign _704 = ~ _83;
    assign _698 = _694[5:0];
    assign _695 = 7'b0100000;
    assign _693 = { gnd,
                    _159 };
    assign _1495 = out_refill_after ? _1313 : osr_cnt_after;
    assign _732 = ~ mov_osr;
    assign _727 = ~ pull_clr;
    assign _721 = ~ _83;
    assign _718 = _85 < _169;
    assign _719 = ~ _718;
    assign _715 = ~ _154;
    assign _716 = _715 | _84;
    assign _713 = ~ forced_act;
    assign _71 = step;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            step_q <= gnd;
        else
            step_q <= _71;
    end
    assign _73 = clkdiv_restart;
    assign _75 = clkdiv_frac;
    assign _77 = clkdiv_int;
    clkdiv_dbg
        clkdiv_dbg
        ( .clk(_103),
          .rst_n(_101),
          .int_(_77),
          .frac(_75),
          .restart(_73),
          .phase(_121[25:1]),
          .tick(_121[0:0]) );
    assign _122 = _121[0:0];
    assign _79 = halt;
    assign tick = _79 ? step_q : _122;
    assign _81 = enable;
    assign tick_en = _81 & tick;
    assign _712 = _163 & tick_en;
    assign _714 = _712 & _713;
    assign _717 = _714 & _716;
    assign _720 = _717 & _719;
    assign _722 = _720 & _721;
    assign _728 = _722 & _727;
    assign tx_pop_refill = _728 & _732;
    assign _730 = _629 == _978;
    assign mov_osr = _628 & _730;
    assign _451 = word[5:5];
    assign _724 = ~ _451;
    assign _723 = pull_try & _83;
    assign pull_nb_empty = _723 & _724;
    assign _709 = ~ _83;
    assign _444 = _85 < _169;
    assign _443 = word[6:6];
    assign _445 = _443 & _444;
    assign _441 = _85 == _1313;
    assign _442 = _163 & _441;
    assign _446 = _442 | _445;
    assign pull_noop = _439 & _446;
    assign _448 = ~ pull_noop;
    assign _438 = _142[6:6];
    assign _437 = attempt & ok;
    assign _439 = _437 & _438;
    assign pull_try = _439 & _448;
    assign pull_data = pull_try & _709;
    assign pull_clr = pull_data | pull_nb_empty;
    assign _83 = tx_empty;
    assign _706 = ~ _83;
    assign _1488 = _415[8:8];
    assign _84 = _1488;
    assign _174 = ~ _84;
    assign _167 = { gnd,
                    _164 };
    assign _164 = _107[29:25];
    assign _166 = _164 == _1067;
    assign _169 = _166 ? _788 : _167;
    assign _170 = _85 < _169;
    assign _171 = ~ _170;
    assign autopull_hit = _163 & _171;
    assign _173 = _154 & autopull_hit;
    assign out_hit = _173 & _174;
    assign out_refill_stall = out_hit & _706;
    assign _1489 = out_refill_stall | pull_clr;
    assign _1490 = _1489 | mov_osr;
    assign _1491 = _1490 | tx_pop_refill;
    assign _1493 = _1491 ? _1313 : _85;
    assign osr_cnt_next = out_shift ? _1495 : _1493;
    assign _1498 = _112 ? _788 : osr_cnt_next;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            osr_cnt_q <= _788;
        else
            osr_cnt_q <= _1498;
    end
    assign _85 = osr_cnt_q;
    assign _692 = { gnd,
                    _85 };
    assign _694 = _692 + _693;
    assign _696 = _694 < _695;
    assign _697 = ~ _696;
    assign osr_cnt_after = _697 ? _788 : _698;
    assign _701 = osr_cnt_after < _169;
    assign _702 = ~ _701;
    assign _163 = _107[17:17];
    assign _413 = _107[18:18];
    assign _397 = _393[5:0];
    assign _392 = { gnd,
                    _159 };
    assign vdd = 1'b1;
    assign _906 = ~ in_thr_hit;
    assign in_shift = in_now & _906;
    assign _1503 = in_shift ? isr_cnt_new : _88;
    assign _902 = ~ _87;
    assign push_fire = push_try & _902;
    assign _434 = word[5:5];
    assign _899 = ~ _434;
    assign _403 = { gnd,
                    _400 };
    assign _400 = _107[24:20];
    assign _402 = _400 == _1067;
    assign _405 = _402 ? _788 : _403;
    assign _430 = _88 < _405;
    assign _428 = word[6:6];
    assign _429 = _427 & _428;
    assign push_noop = _429 & _430;
    assign _432 = ~ push_noop;
    assign _426 = _142[5:5];
    assign _425 = attempt & ok;
    assign _427 = _425 & _426;
    assign push_try = _427 & _432;
    assign _900 = push_try & _899;
    assign push_drop = _900 & _87;
    assign push_clr = push_drop | push_fire;
    assign _87 = rx_full;
    assign _897 = ~ _87;
    assign _896 = in_now & in_thr_hit;
    assign in_push = _896 & _897;
    assign _1502 = in_push | push_clr;
    assign _1505 = _1502 ? _1313 : _1503;
    assign _894 = _155 == _981;
    assign out_isr = out_run & _894;
    assign _1506 = out_isr ? _159 : _1505;
    assign _891 = _629 == _981;
    assign mov_isr = _628 & _891;
    assign isr_cnt_next = mov_isr ? _1313 : _1506;
    assign _1510 = _112 ? _1313 : isr_cnt_next;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            isr_cnt_q <= _1313;
        else
            isr_cnt_q <= _1510;
    end
    assign _88 = isr_cnt_q;
    assign gnd = 1'b0;
    assign _391 = { gnd,
                    _88 };
    assign _393 = _391 + _392;
    assign _395 = _393 < _695;
    assign _396 = ~ _395;
    assign isr_cnt_new = _396 ? _788 : _397;
    assign _406 = isr_cnt_new < _405;
    assign _407 = ~ _406;
    assign _390 = _107[16:16];
    assign in_thr_hit = _390 & _407;
    assign _388 = ~ lcu_short;
    assign in_now = _381 & _388;
    assign _409 = in_now & in_thr_hit;
    assign in_stall = _409 & _87;
    assign _411 = ~ in_stall;
    assign _1514 = _415[76:76];
    assign _89 = _1514;
    assign lcu_short = in_lcu & _89;
    assign _386 = ~ lcu_short;
    assign _191 = word[7:5];
    assign _383 = _191 == _987;
    assign _380 = attempt & ok;
    assign _381 = _380 & _180;
    assign in_lcu = _381 & _383;
    assign _387 = in_lcu & _386;
    assign in_fire = _387 & _411;
    assign _379 = out_data[0:0];
    assign _91 = pinctrl;
    assign _178 = _91[4:0];
    assign _161 = _159 == _1311;
    assign _155 = word[7:5];
    assign _157 = _155 == _685;
    assign _158 = _154 & _157;
    assign out_pins1 = _158 & _161;
    assign _151 = word[4:0];
    assign _147 = word[7:5];
    assign _149 = _147 == _990;
    assign _145 = _142[9:9];
    assign _144 = attempt & ok;
    assign _146 = _144 & _145;
    assign set_lcu_fire = _146 & _149;
    assign _93 = in_sel;
    assign _95 = lcu_wdata;
    assign _97 = lcu_reg;
    assign _99 = lcu_wr;
    assign _101 = rst_n;
    assign _103 = clk;
    lcu
        lcu
        ( .clk(_103),
          .rst_n(_101),
          .wr(_99),
          .wr_reg(_97),
          .wdata(_95),
          .pins(_93),
          .set_fire(set_lcu_fire),
          .set_imm(_151),
          .out_pins1(out_pins1),
          .out_proc(out_run),
          .out_base(_178),
          .out_data0(_379),
          .in_fire(in_fire),
          .in_n(_159),
          .in_right(_413),
          .dbg_i(_415[311:307]),
          .dbg_t(_415[306:290]),
          .dbg_p(_415[289:269]),
          .dbg_stage(_415[268:237]),
          .dbg_flags(_415[236:205]),
          .rxcfg_rd(_415[204:173]),
          .poly_rd(_415[172:141]),
          .cfg_rd(_415[140:109]),
          .crc(_415[108:77]),
          .in_short(_415[76:76]),
          .in_val(_415[75:44]),
          .dm(_415[43:12]),
          .level(_415[11:11]),
          .coded(_415[10:10]),
          .no_shift(_415[9:9]),
          .stuff_out(_415[8:8]),
          .vpins(_415[7:0]) );
    assign _1515 = _415[9:9];
    assign _104 = _1515;
    assign _689 = ~ _104;
    assign out_shift = out_run & _689;
    assign _691 = out_shift & _163;
    assign _703 = _691 & _702;
    assign out_refill_after = _703 & _704;
    assign _708 = out_refill_after | out_refill_stall;
    assign _711 = _708 | pull_data;
    assign _734 = _711 | tx_pop_refill;
    assign osr_next = _734 ? _57 : _886;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            osr_q <= _1379;
        else
            osr_q <= osr_next;
    end
    assign _105 = osr_q;
    assign _321 = _180 ? _320 : _105;
    assign _190 = _185[0:0];
    assign _325 = _190 ? _324 : _321;
    assign _189 = _185[1:1];
    assign _329 = _189 ? _328 : _325;
    assign _188 = _185[2:2];
    assign _333 = _188 ? _332 : _329;
    assign _187 = _185[3:3];
    assign _337 = _187 ? _336 : _333;
    assign _185 = _182[4:0];
    assign _186 = _185[4:4];
    assign _341 = _186 ? _340 : _337;
    assign _159 = _142[27:22];
    assign _182 = _788 - _159;
    assign _184 = _182 == _788;
    assign _342 = _184 ? _1379 : _341;
    assign _180 = _142[3:3];
    assign shift_b_out = _180 ? _375 : _342;
    assign _107 = shiftctrl;
    assign _179 = _107[19:19];
    assign out_data = _179 ? _377 : shift_b_out;
    assign _1516 = out_data[15:0];
    assign _629 = word[7:5];
    assign _670 = _629 == _987;
    assign _627 = _142[7:7];
    assign _626 = attempt & ok;
    assign _628 = _626 & _627;
    assign mov_exec = _628 & _670;
    assign exec_lo16 = mov_exec ? _1517 : _1516;
    assign _1519 = exec_set ? exec_lo16 : _108;
    assign latch_instr_next = _114 ? _55 : _1519;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            latch_instr_q <= _1522;
        else
            latch_instr_q <= latch_instr_next;
    end
    assign _108 = latch_instr_q;
    assign _110 = imem_word;
    assign word = _115 ? _108 : _110;
    decode
        decode
        ( .instr(word),
          .sideset_count(_139),
          .side_en(_140),
          .bit_count(_142[27:22]),
          .delay(_142[21:17]),
          .side_value(_142[16:12]),
          .side_valid(_142[11:11]),
          .uses_lcu(_142[10:10]),
          .is_set(_142[9:9]),
          .is_irq(_142[8:8]),
          .is_mov(_142[7:7]),
          .is_pull(_142[6:6]),
          .is_push(_142[5:5]),
          .is_out(_142[4:4]),
          .is_in(_142[3:3]),
          .is_wait(_142[2:2]),
          .is_jmp(_142[1:1]),
          .legal(_142[0:0]) );
    assign ok = _142[0:0];
    assign _152 = attempt & ok;
    assign _154 = _152 & _153;
    assign out_run = _154 & _176;
    assign out_exec = out_run & _667;
    assign exec_set = out_exec | mov_exec;
    assign _1525 = exec_set ? vdd : _1524;
    assign _112 = restart;
    assign _1526 = _112 ? gnd : _1525;
    assign _114 = instr_write;
    assign latch_valid_next = _114 ? vdd : _1526;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            latch_valid_q <= gnd;
        else
            latch_valid_q <= latch_valid_next;
    end
    assign _115 = latch_valid_q;
    assign forced_act = _115 & _41;
    assign attempt_latch = forced_act | _132;
    assign attempt = attempt_latch | attempt_imem;
    assign _573 = attempt & ok;
    assign _575 = _573 & _574;
    assign jmp_taken = _575 & jmp_cond_val;
    assign _625 = jmp_taken | out_pc;
    assign pc_write_now = _625 | mov_pc;
    assign pc_next = pc_write_now ? pc_target : _1440;
    always @(posedge _103 or negedge _101) begin
        if (_101 == 0)
            pc_q <= _1067;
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
    assign phase = _424;
    assign lcu_cfg_rd = _423;
    assign lcu_poly_rd = _422;
    assign lcu_rxcfg_rd = _421;
    assign lcu_crc_rd = _66;
    assign lcu_flags = _420;
    assign lcu_stage = _419;
    assign lcu_p = _418;
    assign lcu_t = _417;
    assign lcu_i = _416;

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

    wire [4:0] _208;
    wire [4:0] _207;
    wire [4:0] _209;
    wire [4:0] _364;
    wire [4:0] _380;
    wire [4:0] _396;
    wire [16:0] _398;
    wire [16:0] _397;
    wire [16:0] _399;
    wire [16:0] _400;
    wire [16:0] _401;
    wire [16:0] _402;
    wire [20:0] _404;
    wire [20:0] _403;
    wire [20:0] _405;
    wire [20:0] _406;
    wire [20:0] _407;
    wire [20:0] _408;
    wire [31:0] _409;
    wire [31:0] _410;
    wire [31:0] _411;
    wire [31:0] _412;
    wire [31:0] _413;
    wire [31:0] _414;
    wire [31:0] _415;
    wire [31:0] _416;
    wire [31:0] _417;
    wire [31:0] _430;
    wire [31:0] _429;
    wire [31:0] _428;
    wire [31:0] _427;
    wire [15:0] _425;
    wire [31:0] _426;
    wire [26:0] _422;
    wire [31:0] _424;
    wire [30:0] _420;
    wire [31:0] _421;
    reg [31:0] _436;
    wire [31:0] _449;
    wire [31:0] _448;
    wire [31:0] _447;
    wire [31:0] _446;
    wire [31:0] _445;
    wire [31:0] _443;
    wire [31:0] _440;
    reg [31:0] _455;
    wire [31:0] _468;
    wire [31:0] _467;
    wire [31:0] _466;
    wire [31:0] _465;
    wire [31:0] _464;
    wire [31:0] _462;
    wire [31:0] _459;
    wire [3:0] _25;
    reg [31:0] _474;
    wire [15:0] _476;
    wire [15:0] _475;
    wire [15:0] _477;
    wire [24:0] _479;
    wire [24:0] _478;
    wire [24:0] _480;
    wire [24:0] _481;
    wire [24:0] _482;
    wire [24:0] _483;
    wire _485;
    wire _484;
    wire _486;
    wire _419;
    wire _438;
    wire _457;
    wire [31:0] _487;
    wire [31:0] _435;
    wire [31:0] _454;
    wire [31:0] _473;
    wire [31:0] _488;
    wire [31:0] _434;
    wire [31:0] _453;
    wire [31:0] _472;
    wire [31:0] _489;
    wire [31:0] _433;
    wire [31:0] _452;
    wire [31:0] _471;
    wire [31:0] _490;
    wire [31:0] _432;
    wire [31:0] _451;
    wire [31:0] _470;
    wire [31:0] _491;
    wire [31:0] _431;
    wire [31:0] _450;
    wire [31:0] _469;
    wire [4:0] _493;
    wire [4:0] _492;
    wire [4:0] _494;
    wire _577;
    wire _576;
    wire _575;
    wire [4:0] _574;
    wire _573;
    wire _572;
    wire _571;
    wire _569;
    wire _568;
    wire _567;
    wire _565;
    wire _564;
    wire _563;
    wire _562;
    wire _561;
    wire [31:0] _64;
    wire _560;
    wire [31:0] _578;
    wire _557;
    wire _556;
    wire _555;
    wire _553;
    wire _552;
    wire _551;
    wire _549;
    wire _534;
    wire _519;
    wire _503;
    wire _502;
    wire _501;
    wire _500;
    wire _499;
    wire _498;
    wire gnd;
    wire [31:0] _558;
    wire [31:0] _66;
    wire [31:0] _495;
    wire [31:0] _67;
    wire [31:0] _496;
    wire [31:0] _559;
    wire [31:0] _579;
    reg [31:0] fdebug_q;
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
    wire _588;
    wire _587;
    wire _586;
    wire _585;
    wire [7:0] _583;
    wire [31:0] _614;
    wire _622;
    wire _621;
    wire _620;
    wire [31:0] _631;
    wire [31:0] _638;
    wire _624;
    wire [31:0] _640;
    wire [31:0] _635;
    wire _625;
    wire [31:0] _637;
    wire [31:0] _632;
    wire _626;
    wire [31:0] _634;
    reg [31:0] rxf_data_0;
    wire _204;
    wire [31:0] _205;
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
    wire [31:0] _206;
    wire [31:0] _661;
    wire [7:0] _662;
    wire [7:0] _663;
    wire [31:0] _83;
    wire [31:0] _675;
    wire [31:0] _676;
    wire [31:0] _673;
    wire [31:0] _672;
    wire [31:0] _674;
    wire [31:0] _677;
    wire [31:0] _671;
    wire [31:0] _678;
    wire [31:0] _669;
    wire [31:0] _668;
    wire [31:0] _670;
    wire [31:0] _679;
    wire [31:0] _667;
    wire [31:0] _680;
    wire [31:0] _665;
    wire [31:0] _664;
    wire [31:0] _666;
    wire [31:0] _681;
    reg [31:0] pins_oe_q;
    wire [31:0] _85;
    wire [31:0] _696;
    wire [31:0] _697;
    wire [31:0] _694;
    wire [31:0] _693;
    wire [31:0] _695;
    wire [31:0] _698;
    wire [31:0] _692;
    wire [31:0] _699;
    wire [31:0] _690;
    wire [31:0] _689;
    wire [31:0] _691;
    wire [31:0] _700;
    wire [31:0] _688;
    wire [31:0] _701;
    wire [31:0] _686;
    wire _361;
    wire _360;
    wire _359;
    wire _358;
    wire _708;
    wire _709;
    wire _86;
    wire [7:0] _88;
    wire [7:0] _654;
    wire [7:0] _652;
    wire [7:0] _651;
    wire [7:0] _653;
    wire [7:0] _655;
    wire [7:0] _90;
    wire [7:0] _646;
    wire _377;
    wire _376;
    wire _375;
    wire _374;
    wire _712;
    wire _713;
    wire _91;
    wire [3:0] _594;
    wire [3:0] _92;
    wire _629;
    wire _93;
    wire [3:0] _599;
    wire [3:0] _94;
    wire _617;
    wire _95;
    wire [1:0] _529;
    wire _530;
    wire _531;
    wire [31:0] _528;
    wire _527;
    wire _526;
    wire _524;
    wire _525;
    wire _522;
    wire _521;
    wire _520;
    wire [77:0] _533;
    wire [31:0] _714;
    wire [31:0] _96;
    wire [4:0] _442;
    wire [31:0] _98;
    wire _710;
    wire [5:0] _711;
    reg [15:0] _1099;
    wire [15:0] _99;
    wire _372;
    wire _373;
    wire [31:0] _101;
    wire [31:0] _103;
    wire [31:0] _105;
    wire [7:0] _370;
    wire [31:0] _107;
    wire [15:0] _369;
    wire _368;
    wire _367;
    wire _366;
    wire [606:0] _379;
    wire [7:0] _644;
    wire [31:0] _109;
    wire [1:0] _111;
    wire [3:0] _113;
    wire _393;
    wire [3:0] _115;
    wire _392;
    wire [3:0] _117;
    wire _391;
    wire _390;
    wire _1102;
    wire _1103;
    wire _118;
    wire [3:0] _604;
    wire [3:0] _119;
    wire _630;
    wire _120;
    wire [3:0] _609;
    wire [3:0] _121;
    wire _618;
    wire _122;
    wire [1:0] _544;
    wire _545;
    wire _546;
    wire [31:0] _543;
    wire _542;
    wire _541;
    wire _539;
    wire _540;
    wire _537;
    wire _536;
    wire _535;
    wire [77:0] _548;
    wire [31:0] _1104;
    wire [31:0] _123;
    wire [4:0] _461;
    wire [31:0] _125;
    wire _1100;
    wire [5:0] _1101;
    reg [15:0] _1105;
    wire [15:0] _126;
    wire _388;
    wire _389;
    wire [31:0] _128;
    wire [31:0] _130;
    wire [31:0] _132;
    wire [7:0] _386;
    wire [31:0] _134;
    wire [15:0] _385;
    wire _384;
    wire _383;
    wire _382;
    wire [606:0] _395;
    wire [7:0] _643;
    wire [7:0] _645;
    wire [7:0] _647;
    wire [7:0] _648;
    wire [7:0] _649;
    wire [7:0] _650;
    wire [7:0] _656;
    wire [7:0] _657;
    reg [7:0] irq_q;
    wire [7:0] _135;
    wire [3:0] _584;
    wire [3:0] _136;
    wire _628;
    wire _137;
    wire [3:0] _589;
    wire [3:0] _138;
    wire _616;
    wire _139;
    wire [1:0] _514;
    wire [1:0] _141;
    wire _515;
    wire _143;
    wire _516;
    wire [31:0] _513;
    wire _512;
    wire _511;
    wire [31:0] _145;
    wire [1:0] _147;
    wire _509;
    wire _149;
    wire _510;
    wire [3:0] _151;
    wire _507;
    wire _506;
    wire _505;
    wire [77:0] _518;
    wire [31:0] _1106;
    wire [31:0] _152;
    wire _355;
    wire _354;
    wire _353;
    wire _356;
    wire _351;
    wire _350;
    wire _349;
    wire _352;
    wire _347;
    wire _346;
    wire _345;
    wire _348;
    wire _343;
    wire _342;
    wire _341;
    wire _344;
    wire _339;
    wire _338;
    wire _337;
    wire _340;
    wire _335;
    wire _334;
    wire _333;
    wire _336;
    wire _331;
    wire _330;
    wire _329;
    wire _332;
    wire _327;
    wire _326;
    wire _325;
    wire _328;
    wire _323;
    wire _322;
    wire _321;
    wire _324;
    wire _319;
    wire _318;
    wire _317;
    wire _320;
    wire _315;
    wire _314;
    wire _313;
    wire _316;
    wire _311;
    wire _310;
    wire _309;
    wire _312;
    wire _307;
    wire _306;
    wire _305;
    wire _308;
    wire _303;
    wire _302;
    wire _301;
    wire _304;
    wire _299;
    wire _298;
    wire _297;
    wire _300;
    wire _295;
    wire _294;
    wire _293;
    wire _296;
    wire _291;
    wire _290;
    wire _289;
    wire _292;
    wire _287;
    wire _286;
    wire _285;
    wire _288;
    wire _283;
    wire _282;
    wire _281;
    wire _284;
    wire _279;
    wire _278;
    wire _277;
    wire _280;
    wire _275;
    wire _274;
    wire _273;
    wire _276;
    wire _271;
    wire _270;
    wire _269;
    wire _272;
    wire _267;
    wire _266;
    wire _265;
    wire _268;
    wire _263;
    wire _262;
    wire _261;
    wire _264;
    wire _259;
    wire _258;
    wire _257;
    wire _260;
    wire _255;
    wire _254;
    wire _253;
    wire _256;
    wire _251;
    wire _250;
    wire _249;
    wire _252;
    wire _247;
    wire _246;
    wire _245;
    wire _248;
    wire _243;
    wire _242;
    wire _241;
    wire _244;
    wire _239;
    wire _238;
    wire _237;
    wire _240;
    wire _235;
    wire _234;
    wire _233;
    wire _236;
    wire _231;
    wire vdd;
    wire [31:0] _154;
    reg [31:0] in_r1;
    reg [31:0] in_r2;
    reg [31:0] in_r3;
    wire _230;
    wire [31:0] _156;
    wire _219;
    wire _232;
    wire [31:0] in_sel;
    wire [5:0] _1095;
    wire _1096;
    wire _1097;
    reg [15:0] imem_63;
    wire [5:0] _1089;
    wire _1090;
    wire _1091;
    reg [15:0] imem_62;
    wire [5:0] _1083;
    wire _1084;
    wire _1085;
    reg [15:0] imem_61;
    wire [5:0] _1077;
    wire _1078;
    wire _1079;
    reg [15:0] imem_60;
    wire [5:0] _1071;
    wire _1072;
    wire _1073;
    reg [15:0] imem_59;
    wire [5:0] _1065;
    wire _1066;
    wire _1067;
    reg [15:0] imem_58;
    wire [5:0] _1059;
    wire _1060;
    wire _1061;
    reg [15:0] imem_57;
    wire [5:0] _1053;
    wire _1054;
    wire _1055;
    reg [15:0] imem_56;
    wire [5:0] _1047;
    wire _1048;
    wire _1049;
    reg [15:0] imem_55;
    wire [5:0] _1041;
    wire _1042;
    wire _1043;
    reg [15:0] imem_54;
    wire [5:0] _1035;
    wire _1036;
    wire _1037;
    reg [15:0] imem_53;
    wire [5:0] _1029;
    wire _1030;
    wire _1031;
    reg [15:0] imem_52;
    wire [5:0] _1023;
    wire _1024;
    wire _1025;
    reg [15:0] imem_51;
    wire [5:0] _1017;
    wire _1018;
    wire _1019;
    reg [15:0] imem_50;
    wire [5:0] _1011;
    wire _1012;
    wire _1013;
    reg [15:0] imem_49;
    wire [5:0] _1005;
    wire _1006;
    wire _1007;
    reg [15:0] imem_48;
    wire [5:0] _999;
    wire _1000;
    wire _1001;
    reg [15:0] imem_47;
    wire [5:0] _993;
    wire _994;
    wire _995;
    reg [15:0] imem_46;
    wire [5:0] _987;
    wire _988;
    wire _989;
    reg [15:0] imem_45;
    wire [5:0] _981;
    wire _982;
    wire _983;
    reg [15:0] imem_44;
    wire [5:0] _975;
    wire _976;
    wire _977;
    reg [15:0] imem_43;
    wire [5:0] _969;
    wire _970;
    wire _971;
    reg [15:0] imem_42;
    wire [5:0] _963;
    wire _964;
    wire _965;
    reg [15:0] imem_41;
    wire [5:0] _957;
    wire _958;
    wire _959;
    reg [15:0] imem_40;
    wire [5:0] _951;
    wire _952;
    wire _953;
    reg [15:0] imem_39;
    wire [5:0] _945;
    wire _946;
    wire _947;
    reg [15:0] imem_38;
    wire [5:0] _939;
    wire _940;
    wire _941;
    reg [15:0] imem_37;
    wire [5:0] _933;
    wire _934;
    wire _935;
    reg [15:0] imem_36;
    wire [5:0] _927;
    wire _928;
    wire _929;
    reg [15:0] imem_35;
    wire [5:0] _921;
    wire _922;
    wire _923;
    reg [15:0] imem_34;
    wire [5:0] _915;
    wire _916;
    wire _917;
    reg [15:0] imem_33;
    wire [5:0] _909;
    wire _910;
    wire _911;
    reg [15:0] imem_32;
    wire [5:0] _903;
    wire _904;
    wire _905;
    reg [15:0] imem_31;
    wire [5:0] _897;
    wire _898;
    wire _899;
    reg [15:0] imem_30;
    wire [5:0] _891;
    wire _892;
    wire _893;
    reg [15:0] imem_29;
    wire [5:0] _885;
    wire _886;
    wire _887;
    reg [15:0] imem_28;
    wire [5:0] _879;
    wire _880;
    wire _881;
    reg [15:0] imem_27;
    wire [5:0] _873;
    wire _874;
    wire _875;
    reg [15:0] imem_26;
    wire [5:0] _867;
    wire _868;
    wire _869;
    reg [15:0] imem_25;
    wire [5:0] _861;
    wire _862;
    wire _863;
    reg [15:0] imem_24;
    wire [5:0] _855;
    wire _856;
    wire _857;
    reg [15:0] imem_23;
    wire [5:0] _849;
    wire _850;
    wire _851;
    reg [15:0] imem_22;
    wire [5:0] _843;
    wire _844;
    wire _845;
    reg [15:0] imem_21;
    wire [5:0] _837;
    wire _838;
    wire _839;
    reg [15:0] imem_20;
    wire [5:0] _831;
    wire _832;
    wire _833;
    reg [15:0] imem_19;
    wire [5:0] _825;
    wire _826;
    wire _827;
    reg [15:0] imem_18;
    wire [5:0] _819;
    wire _820;
    wire _821;
    reg [15:0] imem_17;
    wire [5:0] _813;
    wire _814;
    wire _815;
    reg [15:0] imem_16;
    wire [5:0] _807;
    wire _808;
    wire _809;
    reg [15:0] imem_15;
    wire [5:0] _801;
    wire _802;
    wire _803;
    reg [15:0] imem_14;
    wire [5:0] _795;
    wire _796;
    wire _797;
    reg [15:0] imem_13;
    wire [5:0] _789;
    wire _790;
    wire _791;
    reg [15:0] imem_12;
    wire [5:0] _783;
    wire _784;
    wire _785;
    reg [15:0] imem_11;
    wire [5:0] _777;
    wire _778;
    wire _779;
    reg [15:0] imem_10;
    wire [5:0] _771;
    wire _772;
    wire _773;
    reg [15:0] imem_9;
    wire [5:0] _765;
    wire _766;
    wire _767;
    reg [15:0] imem_8;
    wire [5:0] _759;
    wire _760;
    wire _761;
    reg [15:0] imem_7;
    wire [5:0] _753;
    wire _754;
    wire _755;
    reg [15:0] imem_6;
    wire [5:0] _747;
    wire _748;
    wire _749;
    reg [15:0] imem_5;
    wire [5:0] _741;
    wire _742;
    wire _743;
    reg [15:0] imem_4;
    wire [5:0] _735;
    wire _736;
    wire _737;
    reg [15:0] imem_3;
    wire [5:0] _729;
    wire _730;
    wire _731;
    reg [15:0] imem_2;
    wire [5:0] _723;
    wire _724;
    wire _725;
    reg [15:0] imem_1;
    wire [5:0] _717;
    wire [5:0] imem_write_idx;
    wire _718;
    wire _160;
    wire _719;
    wire [15:0] _162;
    reg [15:0] imem_0;
    wire [4:0] _423;
    wire [31:0] _164;
    wire _706;
    wire [5:0] _707;
    reg [15:0] _1107;
    wire [15:0] _165;
    wire [15:0] _167;
    wire [1:0] _169;
    wire _217;
    wire _171;
    wire _218;
    wire [31:0] _173;
    wire [31:0] _175;
    wire [31:0] _177;
    wire [7:0] _215;
    wire [31:0] _179;
    wire [15:0] _214;
    wire [3:0] _181;
    wire _213;
    wire [3:0] _183;
    wire _212;
    wire [3:0] _185;
    wire _211;
    wire _187;
    wire _189;
    wire [606:0] _363;
    wire [31:0] _685;
    wire [31:0] _687;
    wire [31:0] _702;
    reg [31:0] pins_out_q;
    assign _208 = _206[4:0];
    assign _207 = _206[4:0];
    assign _209 = _207 ^ _208;
    assign _364 = _363[606:602];
    assign _380 = _379[606:602];
    assign _396 = _395[606:602];
    assign _398 = _206[16:0];
    assign _397 = _206[16:0];
    assign _399 = _397 ^ _398;
    assign _400 = _363[601:585];
    assign _401 = _379[601:585];
    assign _402 = _395[601:585];
    assign _404 = _206[20:0];
    assign _403 = _206[20:0];
    assign _405 = _403 ^ _404;
    assign _406 = _363[584:564];
    assign _407 = _379[584:564];
    assign _408 = _395[584:564];
    assign _409 = _206 ^ _206;
    assign _410 = _363[563:532];
    assign _411 = _379[563:532];
    assign _412 = _395[563:532];
    assign _413 = _206 ^ _206;
    assign _414 = _363[531:500];
    assign _415 = _379[531:500];
    assign _416 = _395[531:500];
    assign _417 = 32'b00000000000000000000000000000000;
    assign _430 = _363[499:468];
    assign _429 = _363[467:436];
    assign _428 = _363[435:404];
    assign _427 = _363[403:372];
    assign _425 = 16'b0000000000000000;
    assign _426 = { _425,
                    _165 };
    assign _422 = 27'b000000000000000000000000000;
    assign _424 = { _422,
                    _423 };
    assign _420 = 31'b0000000000000000000000000000000;
    assign _421 = { _419,
                    _420 };
    always @* begin
        case (_25)
        0:
            _436 <= _417;
        1:
            _436 <= _421;
        2:
            _436 <= _417;
        3:
            _436 <= _424;
        4:
            _436 <= _426;
        5:
            _436 <= _417;
        6:
            _436 <= _417;
        7:
            _436 <= _427;
        8:
            _436 <= _428;
        9:
            _436 <= _429;
        10:
            _436 <= _430;
        11:
            _436 <= _431;
        12:
            _436 <= _432;
        13:
            _436 <= _433;
        14:
            _436 <= _434;
        default:
            _436 <= _435;
        endcase
    end
    assign _449 = _379[499:468];
    assign _448 = _379[467:436];
    assign _447 = _379[435:404];
    assign _446 = _379[403:372];
    assign _445 = { _425,
                    _99 };
    assign _443 = { _422,
                    _442 };
    assign _440 = { _438,
                    _420 };
    always @* begin
        case (_25)
        0:
            _455 <= _417;
        1:
            _455 <= _440;
        2:
            _455 <= _417;
        3:
            _455 <= _443;
        4:
            _455 <= _445;
        5:
            _455 <= _417;
        6:
            _455 <= _417;
        7:
            _455 <= _446;
        8:
            _455 <= _447;
        9:
            _455 <= _448;
        10:
            _455 <= _449;
        11:
            _455 <= _450;
        12:
            _455 <= _451;
        13:
            _455 <= _452;
        14:
            _455 <= _453;
        default:
            _455 <= _454;
        endcase
    end
    assign _468 = _395[499:468];
    assign _467 = _395[467:436];
    assign _466 = _395[435:404];
    assign _465 = _395[403:372];
    assign _464 = { _425,
                    _126 };
    assign _462 = { _422,
                    _461 };
    assign _459 = { _457,
                    _420 };
    assign _25 = dbg_sel;
    always @* begin
        case (_25)
        0:
            _474 <= _417;
        1:
            _474 <= _459;
        2:
            _474 <= _417;
        3:
            _474 <= _462;
        4:
            _474 <= _464;
        5:
            _474 <= _417;
        6:
            _474 <= _417;
        7:
            _474 <= _465;
        8:
            _474 <= _466;
        9:
            _474 <= _467;
        10:
            _474 <= _468;
        11:
            _474 <= _469;
        12:
            _474 <= _470;
        13:
            _474 <= _471;
        14:
            _474 <= _472;
        default:
            _474 <= _473;
        endcase
    end
    assign _476 = _206[15:0];
    assign _475 = _206[15:0];
    assign _477 = _475 ^ _476;
    assign _479 = _206[24:0];
    assign _478 = _206[24:0];
    assign _480 = _478 ^ _479;
    assign _481 = _363[371:347];
    assign _482 = _379[371:347];
    assign _483 = _395[371:347];
    assign _485 = _206[0:0];
    assign _484 = _206[0:0];
    assign _486 = _484 ^ _485;
    assign _419 = _363[346:346];
    assign _438 = _379[346:346];
    assign _457 = _395[346:346];
    assign _487 = _206 ^ _206;
    assign _435 = _363[345:314];
    assign _454 = _379[345:314];
    assign _473 = _395[345:314];
    assign _488 = _206 ^ _206;
    assign _434 = _363[313:282];
    assign _453 = _379[313:282];
    assign _472 = _395[313:282];
    assign _489 = _206 ^ _206;
    assign _433 = _363[281:250];
    assign _452 = _379[281:250];
    assign _471 = _395[281:250];
    assign _490 = _206 ^ _206;
    assign _432 = _363[249:218];
    assign _451 = _379[249:218];
    assign _470 = _395[249:218];
    assign _491 = _206 ^ _206;
    assign _431 = _363[217:186];
    assign _450 = _379[217:186];
    assign _469 = _395[217:186];
    assign _493 = _206[4:0];
    assign _492 = _206[4:0];
    assign _494 = _492 ^ _493;
    assign _577 = _64[0:0];
    assign _576 = _64[1:1];
    assign _575 = _64[2:2];
    assign _574 = 5'b00000;
    assign _573 = _64[8:8];
    assign _572 = _64[9:9];
    assign _571 = _64[10:10];
    assign _569 = _64[16:16];
    assign _568 = _64[17:17];
    assign _567 = _64[18:18];
    assign _565 = _64[24:24];
    assign _564 = _64[25:25];
    assign _563 = _64[26:26];
    assign _562 = _64[28:28];
    assign _561 = _64[29:29];
    assign _64 = fdebug_set;
    assign _560 = _64[30:30];
    assign _578 = { gnd,
                    _560,
                    _561,
                    _562,
                    gnd,
                    _563,
                    _564,
                    _565,
                    _574,
                    _567,
                    _568,
                    _569,
                    _574,
                    _571,
                    _572,
                    _573,
                    _574,
                    _575,
                    _576,
                    _577 };
    assign _557 = _395[184:184];
    assign _556 = _379[184:184];
    assign _555 = _363[184:184];
    assign _553 = _548[77:77];
    assign _552 = _533[77:77];
    assign _551 = _518[77:77];
    assign _549 = _548[38:38];
    assign _534 = _533[38:38];
    assign _519 = _518[38:38];
    assign _503 = _395[183:183];
    assign _502 = _379[183:183];
    assign _501 = _363[183:183];
    assign _500 = _395[185:185];
    assign _499 = _379[185:185];
    assign _498 = _363[185:185];
    assign gnd = 1'b0;
    assign _558 = { gnd,
                    _498,
                    _499,
                    _500,
                    gnd,
                    _501,
                    _502,
                    _503,
                    _574,
                    _519,
                    _534,
                    _549,
                    _574,
                    _551,
                    _552,
                    _553,
                    _574,
                    _555,
                    _556,
                    _557 };
    assign _66 = fdebug_clear;
    assign _495 = ~ _66;
    assign _67 = fdebug_q;
    assign _496 = _67 & _495;
    assign _559 = _496 | _558;
    assign _579 = _559 | _578;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            fdebug_q <= _417;
        else
            fdebug_q <= _579;
    end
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
    assign _588 = _584[0:0];
    assign _587 = _584[1:1];
    assign _586 = _584[2:2];
    assign _585 = _584[3:3];
    assign _583 = 8'b00000000;
    assign _614 = { _583,
                    _585,
                    _586,
                    _587,
                    _588,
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
                    _613 };
    assign _622 = _548[36:36];
    assign _621 = _533[36:36];
    assign _620 = _518[36:36];
    assign _631 = { _574,
                    _616,
                    _617,
                    _618,
                    _574,
                    _620,
                    _621,
                    _622,
                    _574,
                    _624,
                    _625,
                    _626,
                    _574,
                    _628,
                    _629,
                    _630 };
    assign _638 = _518[70:39];
    assign _624 = _518[76:76];
    assign _640 = _624 ? _417 : _638;
    assign _635 = _533[70:39];
    assign _625 = _533[76:76];
    assign _637 = _625 ? _417 : _635;
    assign _632 = _548[70:39];
    assign _626 = _548[76:76];
    assign _634 = _626 ? _417 : _632;
    always @* begin
        case (_141)
        0:
            rxf_data_0 <= _634;
        1:
            rxf_data_0 <= _637;
        2:
            rxf_data_0 <= _640;
        default:
            rxf_data_0 <= _417;
        endcase
    end
    assign _204 = _113[3:3];
    assign _205 = { _420,
                    _204 };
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
    assign _192 = _417 ^ _81;
    assign _193 = _192 ^ _79;
    assign _194 = _193 ^ _77;
    assign _195 = _194 ^ _75;
    assign _196 = _195 ^ _73;
    assign _202 = _196 ^ _201;
    assign _206 = _202 ^ _205;
    assign _661 = _206 ^ _206;
    assign _662 = _661[7:0];
    assign _663 = irq_q | _662;
    assign _83 = pins_oe_q;
    assign _675 = ~ _672;
    assign _676 = _675 & _83;
    assign _673 = _395[132:101];
    assign _672 = _395[100:69];
    assign _674 = _672 & _673;
    assign _677 = _674 | _676;
    assign _671 = ~ _668;
    assign _678 = _671 & _677;
    assign _669 = _379[132:101];
    assign _668 = _379[100:69];
    assign _670 = _668 & _669;
    assign _679 = _670 | _678;
    assign _667 = ~ _664;
    assign _680 = _667 & _679;
    assign _665 = _363[132:101];
    assign _664 = _363[100:69];
    assign _666 = _664 & _665;
    assign _681 = _666 | _680;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            pins_oe_q <= _417;
        else
            pins_oe_q <= _681;
    end
    assign _85 = pins_out_q;
    assign _696 = ~ _693;
    assign _697 = _696 & _85;
    assign _694 = _395[68:37];
    assign _693 = _395[36:5];
    assign _695 = _693 & _694;
    assign _698 = _695 | _697;
    assign _692 = ~ _689;
    assign _699 = _692 & _698;
    assign _690 = _379[68:37];
    assign _689 = _379[36:5];
    assign _691 = _689 & _690;
    assign _700 = _691 | _699;
    assign _688 = ~ _685;
    assign _701 = _688 & _700;
    assign _686 = _363[68:37];
    assign _361 = _113[2:2];
    assign _360 = _115[2:2];
    assign _359 = _117[2:2];
    assign _358 = _164[0:0];
    assign _708 = imem_write_idx == _707;
    assign _709 = _160 & _708;
    assign _86 = _709;
    assign _88 = irq_force;
    assign _654 = _363[140:133];
    assign _652 = _379[140:133];
    assign _651 = _395[140:133];
    assign _653 = _651 | _652;
    assign _655 = _653 | _654;
    assign _90 = irq_clear;
    assign _646 = _363[148:141];
    assign _377 = _113[1:1];
    assign _376 = _115[1:1];
    assign _375 = _117[1:1];
    assign _374 = _98[0:0];
    assign _712 = imem_write_idx == _711;
    assign _713 = _160 & _712;
    assign _91 = _713;
    assign _594 = _533[74:71];
    assign _92 = _594;
    assign _629 = _533[75:75];
    assign _93 = _629;
    assign _599 = _533[35:32];
    assign _94 = _599;
    assign _617 = _533[37:37];
    assign _95 = _617;
    assign _529 = 2'b01;
    assign _530 = _141 == _529;
    assign _531 = _143 & _530;
    assign _528 = _379[182:151];
    assign _527 = _379[150:150];
    assign _526 = _379[149:149];
    assign _524 = _147 == _529;
    assign _525 = _149 & _524;
    assign _522 = _151[1:1];
    assign _521 = _103[31:31];
    assign _520 = _103[30:30];
    fifo_join
        fifo_join_0
        ( .clk(_189),
          .rst_n(_187),
          .join_tx(_520),
          .join_rx(_521),
          .flush(_522),
          .host_tx_push(_525),
          .host_tx_data(_145),
          .sm_tx_pop(_526),
          .sm_rx_push(_527),
          .sm_rx_data(_528),
          .host_rx_pop(_531),
          .rx_underflow(_533[77:77]),
          .rx_empty(_533[76:76]),
          .rx_full(_533[75:75]),
          .rx_level(_533[74:71]),
          .rx_head(_533[70:39]),
          .tx_dropped(_533[38:38]),
          .tx_empty(_533[37:37]),
          .tx_full(_533[36:36]),
          .tx_level(_533[35:32]),
          .tx_head(_533[31:0]) );
    assign _714 = _533[31:0];
    assign _96 = _714;
    assign _442 = _379[4:0];
    assign _98 = ext1;
    assign _710 = _98[0:0];
    assign _711 = { _710,
                    _442 };
    always @* begin
        case (_711)
        0:
            _1099 <= imem_0;
        1:
            _1099 <= imem_1;
        2:
            _1099 <= imem_2;
        3:
            _1099 <= imem_3;
        4:
            _1099 <= imem_4;
        5:
            _1099 <= imem_5;
        6:
            _1099 <= imem_6;
        7:
            _1099 <= imem_7;
        8:
            _1099 <= imem_8;
        9:
            _1099 <= imem_9;
        10:
            _1099 <= imem_10;
        11:
            _1099 <= imem_11;
        12:
            _1099 <= imem_12;
        13:
            _1099 <= imem_13;
        14:
            _1099 <= imem_14;
        15:
            _1099 <= imem_15;
        16:
            _1099 <= imem_16;
        17:
            _1099 <= imem_17;
        18:
            _1099 <= imem_18;
        19:
            _1099 <= imem_19;
        20:
            _1099 <= imem_20;
        21:
            _1099 <= imem_21;
        22:
            _1099 <= imem_22;
        23:
            _1099 <= imem_23;
        24:
            _1099 <= imem_24;
        25:
            _1099 <= imem_25;
        26:
            _1099 <= imem_26;
        27:
            _1099 <= imem_27;
        28:
            _1099 <= imem_28;
        29:
            _1099 <= imem_29;
        30:
            _1099 <= imem_30;
        31:
            _1099 <= imem_31;
        32:
            _1099 <= imem_32;
        33:
            _1099 <= imem_33;
        34:
            _1099 <= imem_34;
        35:
            _1099 <= imem_35;
        36:
            _1099 <= imem_36;
        37:
            _1099 <= imem_37;
        38:
            _1099 <= imem_38;
        39:
            _1099 <= imem_39;
        40:
            _1099 <= imem_40;
        41:
            _1099 <= imem_41;
        42:
            _1099 <= imem_42;
        43:
            _1099 <= imem_43;
        44:
            _1099 <= imem_44;
        45:
            _1099 <= imem_45;
        46:
            _1099 <= imem_46;
        47:
            _1099 <= imem_47;
        48:
            _1099 <= imem_48;
        49:
            _1099 <= imem_49;
        50:
            _1099 <= imem_50;
        51:
            _1099 <= imem_51;
        52:
            _1099 <= imem_52;
        53:
            _1099 <= imem_53;
        54:
            _1099 <= imem_54;
        55:
            _1099 <= imem_55;
        56:
            _1099 <= imem_56;
        57:
            _1099 <= imem_57;
        58:
            _1099 <= imem_58;
        59:
            _1099 <= imem_59;
        60:
            _1099 <= imem_60;
        61:
            _1099 <= imem_61;
        62:
            _1099 <= imem_62;
        default:
            _1099 <= imem_63;
        endcase
    end
    assign _99 = _1099;
    assign _372 = _169 == _529;
    assign _373 = _171 & _372;
    assign _101 = pinctrl1;
    assign _103 = shiftctrl1;
    assign _105 = execctrl1;
    assign _370 = _107[15:8];
    assign _107 = clkdiv1;
    assign _369 = _107[31:16];
    assign _368 = _181[1:1];
    assign _367 = _183[1:1];
    assign _366 = _185[1:1];
    sm
        sm_0
        ( .clk(_189),
          .rst_n(_187),
          .sm_num(_529),
          .enable(_366),
          .restart(_367),
          .clkdiv_restart(_368),
          .clkdiv_int(_369),
          .clkdiv_frac(_370),
          .execctrl(_105),
          .shiftctrl(_103),
          .pinctrl(_101),
          .instr_write(_373),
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
          .page(_374),
          .halt(_375),
          .step(_376),
          .lcu_wr(_377),
          .lcu_reg(_111),
          .lcu_wdata(_109),
          .lcu_i(_379[606:602]),
          .lcu_t(_379[601:585]),
          .lcu_p(_379[584:564]),
          .lcu_stage(_379[563:532]),
          .lcu_flags(_379[531:500]),
          .lcu_crc_rd(_379[499:468]),
          .lcu_rxcfg_rd(_379[467:436]),
          .lcu_poly_rd(_379[435:404]),
          .lcu_cfg_rd(_379[403:372]),
          .phase(_379[371:347]),
          .exec_stalled(_379[346:346]),
          .dbg_cnt(_379[345:314]),
          .osr(_379[313:282]),
          .isr(_379[281:250]),
          .y(_379[249:218]),
          .x(_379[217:186]),
          .illegal(_379[185:185]),
          .rxstall(_379[184:184]),
          .txstall(_379[183:183]),
          .rx_push_data(_379[182:151]),
          .rx_push(_379[150:150]),
          .tx_pop(_379[149:149]),
          .irq_clr(_379[148:141]),
          .irq_set(_379[140:133]),
          .dir_val(_379[132:101]),
          .dir_mask(_379[100:69]),
          .lvl_val(_379[68:37]),
          .lvl_mask(_379[36:5]),
          .pc(_379[4:0]) );
    assign _644 = _379[148:141];
    assign _109 = lcu_wdata;
    assign _111 = lcu_reg;
    assign _113 = lcu_write;
    assign _393 = _113[0:0];
    assign _115 = step;
    assign _392 = _115[0:0];
    assign _117 = halt;
    assign _391 = _117[0:0];
    assign _390 = _125[0:0];
    assign _1102 = imem_write_idx == _1101;
    assign _1103 = _160 & _1102;
    assign _118 = _1103;
    assign _604 = _548[74:71];
    assign _119 = _604;
    assign _630 = _548[75:75];
    assign _120 = _630;
    assign _609 = _548[35:32];
    assign _121 = _609;
    assign _618 = _548[37:37];
    assign _122 = _618;
    assign _544 = 2'b00;
    assign _545 = _141 == _544;
    assign _546 = _143 & _545;
    assign _543 = _395[182:151];
    assign _542 = _395[150:150];
    assign _541 = _395[149:149];
    assign _539 = _147 == _544;
    assign _540 = _149 & _539;
    assign _537 = _151[0:0];
    assign _536 = _130[31:31];
    assign _535 = _130[30:30];
    fifo_join
        fifo_join
        ( .clk(_189),
          .rst_n(_187),
          .join_tx(_535),
          .join_rx(_536),
          .flush(_537),
          .host_tx_push(_540),
          .host_tx_data(_145),
          .sm_tx_pop(_541),
          .sm_rx_push(_542),
          .sm_rx_data(_543),
          .host_rx_pop(_546),
          .rx_underflow(_548[77:77]),
          .rx_empty(_548[76:76]),
          .rx_full(_548[75:75]),
          .rx_level(_548[74:71]),
          .rx_head(_548[70:39]),
          .tx_dropped(_548[38:38]),
          .tx_empty(_548[37:37]),
          .tx_full(_548[36:36]),
          .tx_level(_548[35:32]),
          .tx_head(_548[31:0]) );
    assign _1104 = _548[31:0];
    assign _123 = _1104;
    assign _461 = _395[4:0];
    assign _125 = ext0;
    assign _1100 = _125[0:0];
    assign _1101 = { _1100,
                     _461 };
    always @* begin
        case (_1101)
        0:
            _1105 <= imem_0;
        1:
            _1105 <= imem_1;
        2:
            _1105 <= imem_2;
        3:
            _1105 <= imem_3;
        4:
            _1105 <= imem_4;
        5:
            _1105 <= imem_5;
        6:
            _1105 <= imem_6;
        7:
            _1105 <= imem_7;
        8:
            _1105 <= imem_8;
        9:
            _1105 <= imem_9;
        10:
            _1105 <= imem_10;
        11:
            _1105 <= imem_11;
        12:
            _1105 <= imem_12;
        13:
            _1105 <= imem_13;
        14:
            _1105 <= imem_14;
        15:
            _1105 <= imem_15;
        16:
            _1105 <= imem_16;
        17:
            _1105 <= imem_17;
        18:
            _1105 <= imem_18;
        19:
            _1105 <= imem_19;
        20:
            _1105 <= imem_20;
        21:
            _1105 <= imem_21;
        22:
            _1105 <= imem_22;
        23:
            _1105 <= imem_23;
        24:
            _1105 <= imem_24;
        25:
            _1105 <= imem_25;
        26:
            _1105 <= imem_26;
        27:
            _1105 <= imem_27;
        28:
            _1105 <= imem_28;
        29:
            _1105 <= imem_29;
        30:
            _1105 <= imem_30;
        31:
            _1105 <= imem_31;
        32:
            _1105 <= imem_32;
        33:
            _1105 <= imem_33;
        34:
            _1105 <= imem_34;
        35:
            _1105 <= imem_35;
        36:
            _1105 <= imem_36;
        37:
            _1105 <= imem_37;
        38:
            _1105 <= imem_38;
        39:
            _1105 <= imem_39;
        40:
            _1105 <= imem_40;
        41:
            _1105 <= imem_41;
        42:
            _1105 <= imem_42;
        43:
            _1105 <= imem_43;
        44:
            _1105 <= imem_44;
        45:
            _1105 <= imem_45;
        46:
            _1105 <= imem_46;
        47:
            _1105 <= imem_47;
        48:
            _1105 <= imem_48;
        49:
            _1105 <= imem_49;
        50:
            _1105 <= imem_50;
        51:
            _1105 <= imem_51;
        52:
            _1105 <= imem_52;
        53:
            _1105 <= imem_53;
        54:
            _1105 <= imem_54;
        55:
            _1105 <= imem_55;
        56:
            _1105 <= imem_56;
        57:
            _1105 <= imem_57;
        58:
            _1105 <= imem_58;
        59:
            _1105 <= imem_59;
        60:
            _1105 <= imem_60;
        61:
            _1105 <= imem_61;
        62:
            _1105 <= imem_62;
        default:
            _1105 <= imem_63;
        endcase
    end
    assign _126 = _1105;
    assign _388 = _169 == _544;
    assign _389 = _171 & _388;
    assign _128 = pinctrl0;
    assign _130 = shiftctrl0;
    assign _132 = execctrl0;
    assign _386 = _134[15:8];
    assign _134 = clkdiv0;
    assign _385 = _134[31:16];
    assign _384 = _181[0:0];
    assign _383 = _183[0:0];
    assign _382 = _185[0:0];
    sm
        sm
        ( .clk(_189),
          .rst_n(_187),
          .sm_num(_544),
          .enable(_382),
          .restart(_383),
          .clkdiv_restart(_384),
          .clkdiv_int(_385),
          .clkdiv_frac(_386),
          .execctrl(_132),
          .shiftctrl(_130),
          .pinctrl(_128),
          .instr_write(_389),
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
          .page(_390),
          .halt(_391),
          .step(_392),
          .lcu_wr(_393),
          .lcu_reg(_111),
          .lcu_wdata(_109),
          .lcu_i(_395[606:602]),
          .lcu_t(_395[601:585]),
          .lcu_p(_395[584:564]),
          .lcu_stage(_395[563:532]),
          .lcu_flags(_395[531:500]),
          .lcu_crc_rd(_395[499:468]),
          .lcu_rxcfg_rd(_395[467:436]),
          .lcu_poly_rd(_395[435:404]),
          .lcu_cfg_rd(_395[403:372]),
          .phase(_395[371:347]),
          .exec_stalled(_395[346:346]),
          .dbg_cnt(_395[345:314]),
          .osr(_395[313:282]),
          .isr(_395[281:250]),
          .y(_395[249:218]),
          .x(_395[217:186]),
          .illegal(_395[185:185]),
          .rxstall(_395[184:184]),
          .txstall(_395[183:183]),
          .rx_push_data(_395[182:151]),
          .rx_push(_395[150:150]),
          .tx_pop(_395[149:149]),
          .irq_clr(_395[148:141]),
          .irq_set(_395[140:133]),
          .dir_val(_395[132:101]),
          .dir_mask(_395[100:69]),
          .lvl_val(_395[68:37]),
          .lvl_mask(_395[36:5]),
          .pc(_395[4:0]) );
    assign _643 = _395[148:141];
    assign _645 = _643 | _644;
    assign _647 = _645 | _646;
    assign _648 = _647 | _90;
    assign _649 = ~ _648;
    assign _650 = _135 & _649;
    assign _656 = _650 | _655;
    assign _657 = _656 | _88;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            irq_q <= _583;
        else
            irq_q <= _657;
    end
    assign _135 = irq_q;
    assign _584 = _518[74:71];
    assign _136 = _584;
    assign _628 = _518[75:75];
    assign _137 = _628;
    assign _589 = _518[35:32];
    assign _138 = _589;
    assign _616 = _518[37:37];
    assign _139 = _616;
    assign _514 = 2'b10;
    assign _141 = rxf_sm;
    assign _515 = _141 == _514;
    assign _143 = rxf_pop;
    assign _516 = _143 & _515;
    assign _513 = _363[182:151];
    assign _512 = _363[150:150];
    assign _511 = _363[149:149];
    assign _145 = txf_data;
    assign _147 = txf_sm;
    assign _509 = _147 == _514;
    assign _149 = txf_push;
    assign _510 = _149 & _509;
    assign _151 = fifo_flush;
    assign _507 = _151[2:2];
    assign _506 = _175[31:31];
    assign _505 = _175[30:30];
    fifo_join
        fifo_join_1
        ( .clk(_189),
          .rst_n(_187),
          .join_tx(_505),
          .join_rx(_506),
          .flush(_507),
          .host_tx_push(_510),
          .host_tx_data(_145),
          .sm_tx_pop(_511),
          .sm_rx_push(_512),
          .sm_rx_data(_513),
          .host_rx_pop(_516),
          .rx_underflow(_518[77:77]),
          .rx_empty(_518[76:76]),
          .rx_full(_518[75:75]),
          .rx_level(_518[74:71]),
          .rx_head(_518[70:39]),
          .tx_dropped(_518[38:38]),
          .tx_empty(_518[37:37]),
          .tx_full(_518[36:36]),
          .tx_level(_518[35:32]),
          .tx_head(_518[31:0]) );
    assign _1106 = _518[31:0];
    assign _152 = _1106;
    assign _355 = in_r1[0:0];
    assign _354 = in_r3[0:0];
    assign _353 = _156[0:0];
    assign _356 = _353 ? _355 : _354;
    assign _351 = in_r1[1:1];
    assign _350 = in_r3[1:1];
    assign _349 = _156[1:1];
    assign _352 = _349 ? _351 : _350;
    assign _347 = in_r1[2:2];
    assign _346 = in_r3[2:2];
    assign _345 = _156[2:2];
    assign _348 = _345 ? _347 : _346;
    assign _343 = in_r1[3:3];
    assign _342 = in_r3[3:3];
    assign _341 = _156[3:3];
    assign _344 = _341 ? _343 : _342;
    assign _339 = in_r1[4:4];
    assign _338 = in_r3[4:4];
    assign _337 = _156[4:4];
    assign _340 = _337 ? _339 : _338;
    assign _335 = in_r1[5:5];
    assign _334 = in_r3[5:5];
    assign _333 = _156[5:5];
    assign _336 = _333 ? _335 : _334;
    assign _331 = in_r1[6:6];
    assign _330 = in_r3[6:6];
    assign _329 = _156[6:6];
    assign _332 = _329 ? _331 : _330;
    assign _327 = in_r1[7:7];
    assign _326 = in_r3[7:7];
    assign _325 = _156[7:7];
    assign _328 = _325 ? _327 : _326;
    assign _323 = in_r1[8:8];
    assign _322 = in_r3[8:8];
    assign _321 = _156[8:8];
    assign _324 = _321 ? _323 : _322;
    assign _319 = in_r1[9:9];
    assign _318 = in_r3[9:9];
    assign _317 = _156[9:9];
    assign _320 = _317 ? _319 : _318;
    assign _315 = in_r1[10:10];
    assign _314 = in_r3[10:10];
    assign _313 = _156[10:10];
    assign _316 = _313 ? _315 : _314;
    assign _311 = in_r1[11:11];
    assign _310 = in_r3[11:11];
    assign _309 = _156[11:11];
    assign _312 = _309 ? _311 : _310;
    assign _307 = in_r1[12:12];
    assign _306 = in_r3[12:12];
    assign _305 = _156[12:12];
    assign _308 = _305 ? _307 : _306;
    assign _303 = in_r1[13:13];
    assign _302 = in_r3[13:13];
    assign _301 = _156[13:13];
    assign _304 = _301 ? _303 : _302;
    assign _299 = in_r1[14:14];
    assign _298 = in_r3[14:14];
    assign _297 = _156[14:14];
    assign _300 = _297 ? _299 : _298;
    assign _295 = in_r1[15:15];
    assign _294 = in_r3[15:15];
    assign _293 = _156[15:15];
    assign _296 = _293 ? _295 : _294;
    assign _291 = in_r1[16:16];
    assign _290 = in_r3[16:16];
    assign _289 = _156[16:16];
    assign _292 = _289 ? _291 : _290;
    assign _287 = in_r1[17:17];
    assign _286 = in_r3[17:17];
    assign _285 = _156[17:17];
    assign _288 = _285 ? _287 : _286;
    assign _283 = in_r1[18:18];
    assign _282 = in_r3[18:18];
    assign _281 = _156[18:18];
    assign _284 = _281 ? _283 : _282;
    assign _279 = in_r1[19:19];
    assign _278 = in_r3[19:19];
    assign _277 = _156[19:19];
    assign _280 = _277 ? _279 : _278;
    assign _275 = in_r1[20:20];
    assign _274 = in_r3[20:20];
    assign _273 = _156[20:20];
    assign _276 = _273 ? _275 : _274;
    assign _271 = in_r1[21:21];
    assign _270 = in_r3[21:21];
    assign _269 = _156[21:21];
    assign _272 = _269 ? _271 : _270;
    assign _267 = in_r1[22:22];
    assign _266 = in_r3[22:22];
    assign _265 = _156[22:22];
    assign _268 = _265 ? _267 : _266;
    assign _263 = in_r1[23:23];
    assign _262 = in_r3[23:23];
    assign _261 = _156[23:23];
    assign _264 = _261 ? _263 : _262;
    assign _259 = in_r1[24:24];
    assign _258 = in_r3[24:24];
    assign _257 = _156[24:24];
    assign _260 = _257 ? _259 : _258;
    assign _255 = in_r1[25:25];
    assign _254 = in_r3[25:25];
    assign _253 = _156[25:25];
    assign _256 = _253 ? _255 : _254;
    assign _251 = in_r1[26:26];
    assign _250 = in_r3[26:26];
    assign _249 = _156[26:26];
    assign _252 = _249 ? _251 : _250;
    assign _247 = in_r1[27:27];
    assign _246 = in_r3[27:27];
    assign _245 = _156[27:27];
    assign _248 = _245 ? _247 : _246;
    assign _243 = in_r1[28:28];
    assign _242 = in_r3[28:28];
    assign _241 = _156[28:28];
    assign _244 = _241 ? _243 : _242;
    assign _239 = in_r1[29:29];
    assign _238 = in_r3[29:29];
    assign _237 = _156[29:29];
    assign _240 = _237 ? _239 : _238;
    assign _235 = in_r1[30:30];
    assign _234 = in_r3[30:30];
    assign _233 = _156[30:30];
    assign _236 = _233 ? _235 : _234;
    assign _231 = in_r1[31:31];
    assign vdd = 1'b1;
    assign _154 = pins_in;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            in_r1 <= _417;
        else
            in_r1 <= _154;
    end
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            in_r2 <= _417;
        else
            in_r2 <= in_r1;
    end
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            in_r3 <= _417;
        else
            in_r3 <= in_r2;
    end
    assign _230 = in_r3[31:31];
    assign _156 = sync_bypass;
    assign _219 = _156[31:31];
    assign _232 = _219 ? _231 : _230;
    assign in_sel = { _232,
                      _236,
                      _240,
                      _244,
                      _248,
                      _252,
                      _256,
                      _260,
                      _264,
                      _268,
                      _272,
                      _276,
                      _280,
                      _284,
                      _288,
                      _292,
                      _296,
                      _300,
                      _304,
                      _308,
                      _312,
                      _316,
                      _320,
                      _324,
                      _328,
                      _332,
                      _336,
                      _340,
                      _344,
                      _348,
                      _352,
                      _356 };
    assign _1095 = 6'b111111;
    assign _1096 = imem_write_idx == _1095;
    assign _1097 = _160 & _1096;
    always @(posedge _189) begin
        if (_1097)
            imem_63 <= _162;
    end
    assign _1089 = 6'b111110;
    assign _1090 = imem_write_idx == _1089;
    assign _1091 = _160 & _1090;
    always @(posedge _189) begin
        if (_1091)
            imem_62 <= _162;
    end
    assign _1083 = 6'b111101;
    assign _1084 = imem_write_idx == _1083;
    assign _1085 = _160 & _1084;
    always @(posedge _189) begin
        if (_1085)
            imem_61 <= _162;
    end
    assign _1077 = 6'b111100;
    assign _1078 = imem_write_idx == _1077;
    assign _1079 = _160 & _1078;
    always @(posedge _189) begin
        if (_1079)
            imem_60 <= _162;
    end
    assign _1071 = 6'b111011;
    assign _1072 = imem_write_idx == _1071;
    assign _1073 = _160 & _1072;
    always @(posedge _189) begin
        if (_1073)
            imem_59 <= _162;
    end
    assign _1065 = 6'b111010;
    assign _1066 = imem_write_idx == _1065;
    assign _1067 = _160 & _1066;
    always @(posedge _189) begin
        if (_1067)
            imem_58 <= _162;
    end
    assign _1059 = 6'b111001;
    assign _1060 = imem_write_idx == _1059;
    assign _1061 = _160 & _1060;
    always @(posedge _189) begin
        if (_1061)
            imem_57 <= _162;
    end
    assign _1053 = 6'b111000;
    assign _1054 = imem_write_idx == _1053;
    assign _1055 = _160 & _1054;
    always @(posedge _189) begin
        if (_1055)
            imem_56 <= _162;
    end
    assign _1047 = 6'b110111;
    assign _1048 = imem_write_idx == _1047;
    assign _1049 = _160 & _1048;
    always @(posedge _189) begin
        if (_1049)
            imem_55 <= _162;
    end
    assign _1041 = 6'b110110;
    assign _1042 = imem_write_idx == _1041;
    assign _1043 = _160 & _1042;
    always @(posedge _189) begin
        if (_1043)
            imem_54 <= _162;
    end
    assign _1035 = 6'b110101;
    assign _1036 = imem_write_idx == _1035;
    assign _1037 = _160 & _1036;
    always @(posedge _189) begin
        if (_1037)
            imem_53 <= _162;
    end
    assign _1029 = 6'b110100;
    assign _1030 = imem_write_idx == _1029;
    assign _1031 = _160 & _1030;
    always @(posedge _189) begin
        if (_1031)
            imem_52 <= _162;
    end
    assign _1023 = 6'b110011;
    assign _1024 = imem_write_idx == _1023;
    assign _1025 = _160 & _1024;
    always @(posedge _189) begin
        if (_1025)
            imem_51 <= _162;
    end
    assign _1017 = 6'b110010;
    assign _1018 = imem_write_idx == _1017;
    assign _1019 = _160 & _1018;
    always @(posedge _189) begin
        if (_1019)
            imem_50 <= _162;
    end
    assign _1011 = 6'b110001;
    assign _1012 = imem_write_idx == _1011;
    assign _1013 = _160 & _1012;
    always @(posedge _189) begin
        if (_1013)
            imem_49 <= _162;
    end
    assign _1005 = 6'b110000;
    assign _1006 = imem_write_idx == _1005;
    assign _1007 = _160 & _1006;
    always @(posedge _189) begin
        if (_1007)
            imem_48 <= _162;
    end
    assign _999 = 6'b101111;
    assign _1000 = imem_write_idx == _999;
    assign _1001 = _160 & _1000;
    always @(posedge _189) begin
        if (_1001)
            imem_47 <= _162;
    end
    assign _993 = 6'b101110;
    assign _994 = imem_write_idx == _993;
    assign _995 = _160 & _994;
    always @(posedge _189) begin
        if (_995)
            imem_46 <= _162;
    end
    assign _987 = 6'b101101;
    assign _988 = imem_write_idx == _987;
    assign _989 = _160 & _988;
    always @(posedge _189) begin
        if (_989)
            imem_45 <= _162;
    end
    assign _981 = 6'b101100;
    assign _982 = imem_write_idx == _981;
    assign _983 = _160 & _982;
    always @(posedge _189) begin
        if (_983)
            imem_44 <= _162;
    end
    assign _975 = 6'b101011;
    assign _976 = imem_write_idx == _975;
    assign _977 = _160 & _976;
    always @(posedge _189) begin
        if (_977)
            imem_43 <= _162;
    end
    assign _969 = 6'b101010;
    assign _970 = imem_write_idx == _969;
    assign _971 = _160 & _970;
    always @(posedge _189) begin
        if (_971)
            imem_42 <= _162;
    end
    assign _963 = 6'b101001;
    assign _964 = imem_write_idx == _963;
    assign _965 = _160 & _964;
    always @(posedge _189) begin
        if (_965)
            imem_41 <= _162;
    end
    assign _957 = 6'b101000;
    assign _958 = imem_write_idx == _957;
    assign _959 = _160 & _958;
    always @(posedge _189) begin
        if (_959)
            imem_40 <= _162;
    end
    assign _951 = 6'b100111;
    assign _952 = imem_write_idx == _951;
    assign _953 = _160 & _952;
    always @(posedge _189) begin
        if (_953)
            imem_39 <= _162;
    end
    assign _945 = 6'b100110;
    assign _946 = imem_write_idx == _945;
    assign _947 = _160 & _946;
    always @(posedge _189) begin
        if (_947)
            imem_38 <= _162;
    end
    assign _939 = 6'b100101;
    assign _940 = imem_write_idx == _939;
    assign _941 = _160 & _940;
    always @(posedge _189) begin
        if (_941)
            imem_37 <= _162;
    end
    assign _933 = 6'b100100;
    assign _934 = imem_write_idx == _933;
    assign _935 = _160 & _934;
    always @(posedge _189) begin
        if (_935)
            imem_36 <= _162;
    end
    assign _927 = 6'b100011;
    assign _928 = imem_write_idx == _927;
    assign _929 = _160 & _928;
    always @(posedge _189) begin
        if (_929)
            imem_35 <= _162;
    end
    assign _921 = 6'b100010;
    assign _922 = imem_write_idx == _921;
    assign _923 = _160 & _922;
    always @(posedge _189) begin
        if (_923)
            imem_34 <= _162;
    end
    assign _915 = 6'b100001;
    assign _916 = imem_write_idx == _915;
    assign _917 = _160 & _916;
    always @(posedge _189) begin
        if (_917)
            imem_33 <= _162;
    end
    assign _909 = 6'b100000;
    assign _910 = imem_write_idx == _909;
    assign _911 = _160 & _910;
    always @(posedge _189) begin
        if (_911)
            imem_32 <= _162;
    end
    assign _903 = 6'b011111;
    assign _904 = imem_write_idx == _903;
    assign _905 = _160 & _904;
    always @(posedge _189) begin
        if (_905)
            imem_31 <= _162;
    end
    assign _897 = 6'b011110;
    assign _898 = imem_write_idx == _897;
    assign _899 = _160 & _898;
    always @(posedge _189) begin
        if (_899)
            imem_30 <= _162;
    end
    assign _891 = 6'b011101;
    assign _892 = imem_write_idx == _891;
    assign _893 = _160 & _892;
    always @(posedge _189) begin
        if (_893)
            imem_29 <= _162;
    end
    assign _885 = 6'b011100;
    assign _886 = imem_write_idx == _885;
    assign _887 = _160 & _886;
    always @(posedge _189) begin
        if (_887)
            imem_28 <= _162;
    end
    assign _879 = 6'b011011;
    assign _880 = imem_write_idx == _879;
    assign _881 = _160 & _880;
    always @(posedge _189) begin
        if (_881)
            imem_27 <= _162;
    end
    assign _873 = 6'b011010;
    assign _874 = imem_write_idx == _873;
    assign _875 = _160 & _874;
    always @(posedge _189) begin
        if (_875)
            imem_26 <= _162;
    end
    assign _867 = 6'b011001;
    assign _868 = imem_write_idx == _867;
    assign _869 = _160 & _868;
    always @(posedge _189) begin
        if (_869)
            imem_25 <= _162;
    end
    assign _861 = 6'b011000;
    assign _862 = imem_write_idx == _861;
    assign _863 = _160 & _862;
    always @(posedge _189) begin
        if (_863)
            imem_24 <= _162;
    end
    assign _855 = 6'b010111;
    assign _856 = imem_write_idx == _855;
    assign _857 = _160 & _856;
    always @(posedge _189) begin
        if (_857)
            imem_23 <= _162;
    end
    assign _849 = 6'b010110;
    assign _850 = imem_write_idx == _849;
    assign _851 = _160 & _850;
    always @(posedge _189) begin
        if (_851)
            imem_22 <= _162;
    end
    assign _843 = 6'b010101;
    assign _844 = imem_write_idx == _843;
    assign _845 = _160 & _844;
    always @(posedge _189) begin
        if (_845)
            imem_21 <= _162;
    end
    assign _837 = 6'b010100;
    assign _838 = imem_write_idx == _837;
    assign _839 = _160 & _838;
    always @(posedge _189) begin
        if (_839)
            imem_20 <= _162;
    end
    assign _831 = 6'b010011;
    assign _832 = imem_write_idx == _831;
    assign _833 = _160 & _832;
    always @(posedge _189) begin
        if (_833)
            imem_19 <= _162;
    end
    assign _825 = 6'b010010;
    assign _826 = imem_write_idx == _825;
    assign _827 = _160 & _826;
    always @(posedge _189) begin
        if (_827)
            imem_18 <= _162;
    end
    assign _819 = 6'b010001;
    assign _820 = imem_write_idx == _819;
    assign _821 = _160 & _820;
    always @(posedge _189) begin
        if (_821)
            imem_17 <= _162;
    end
    assign _813 = 6'b010000;
    assign _814 = imem_write_idx == _813;
    assign _815 = _160 & _814;
    always @(posedge _189) begin
        if (_815)
            imem_16 <= _162;
    end
    assign _807 = 6'b001111;
    assign _808 = imem_write_idx == _807;
    assign _809 = _160 & _808;
    always @(posedge _189) begin
        if (_809)
            imem_15 <= _162;
    end
    assign _801 = 6'b001110;
    assign _802 = imem_write_idx == _801;
    assign _803 = _160 & _802;
    always @(posedge _189) begin
        if (_803)
            imem_14 <= _162;
    end
    assign _795 = 6'b001101;
    assign _796 = imem_write_idx == _795;
    assign _797 = _160 & _796;
    always @(posedge _189) begin
        if (_797)
            imem_13 <= _162;
    end
    assign _789 = 6'b001100;
    assign _790 = imem_write_idx == _789;
    assign _791 = _160 & _790;
    always @(posedge _189) begin
        if (_791)
            imem_12 <= _162;
    end
    assign _783 = 6'b001011;
    assign _784 = imem_write_idx == _783;
    assign _785 = _160 & _784;
    always @(posedge _189) begin
        if (_785)
            imem_11 <= _162;
    end
    assign _777 = 6'b001010;
    assign _778 = imem_write_idx == _777;
    assign _779 = _160 & _778;
    always @(posedge _189) begin
        if (_779)
            imem_10 <= _162;
    end
    assign _771 = 6'b001001;
    assign _772 = imem_write_idx == _771;
    assign _773 = _160 & _772;
    always @(posedge _189) begin
        if (_773)
            imem_9 <= _162;
    end
    assign _765 = 6'b001000;
    assign _766 = imem_write_idx == _765;
    assign _767 = _160 & _766;
    always @(posedge _189) begin
        if (_767)
            imem_8 <= _162;
    end
    assign _759 = 6'b000111;
    assign _760 = imem_write_idx == _759;
    assign _761 = _160 & _760;
    always @(posedge _189) begin
        if (_761)
            imem_7 <= _162;
    end
    assign _753 = 6'b000110;
    assign _754 = imem_write_idx == _753;
    assign _755 = _160 & _754;
    always @(posedge _189) begin
        if (_755)
            imem_6 <= _162;
    end
    assign _747 = 6'b000101;
    assign _748 = imem_write_idx == _747;
    assign _749 = _160 & _748;
    always @(posedge _189) begin
        if (_749)
            imem_5 <= _162;
    end
    assign _741 = 6'b000100;
    assign _742 = imem_write_idx == _741;
    assign _743 = _160 & _742;
    always @(posedge _189) begin
        if (_743)
            imem_4 <= _162;
    end
    assign _735 = 6'b000011;
    assign _736 = imem_write_idx == _735;
    assign _737 = _160 & _736;
    always @(posedge _189) begin
        if (_737)
            imem_3 <= _162;
    end
    assign _729 = 6'b000010;
    assign _730 = imem_write_idx == _729;
    assign _731 = _160 & _730;
    always @(posedge _189) begin
        if (_731)
            imem_2 <= _162;
    end
    assign _723 = 6'b000001;
    assign _724 = imem_write_idx == _723;
    assign _725 = _160 & _724;
    always @(posedge _189) begin
        if (_725)
            imem_1 <= _162;
    end
    assign _717 = 6'b000000;
    assign imem_write_idx = imem_addr;
    assign _718 = imem_write_idx == _717;
    assign _160 = imem_write;
    assign _719 = _160 & _718;
    assign _162 = imem_data;
    always @(posedge _189) begin
        if (_719)
            imem_0 <= _162;
    end
    assign _423 = _363[4:0];
    assign _164 = ext2;
    assign _706 = _164[0:0];
    assign _707 = { _706,
                    _423 };
    always @* begin
        case (_707)
        0:
            _1107 <= imem_0;
        1:
            _1107 <= imem_1;
        2:
            _1107 <= imem_2;
        3:
            _1107 <= imem_3;
        4:
            _1107 <= imem_4;
        5:
            _1107 <= imem_5;
        6:
            _1107 <= imem_6;
        7:
            _1107 <= imem_7;
        8:
            _1107 <= imem_8;
        9:
            _1107 <= imem_9;
        10:
            _1107 <= imem_10;
        11:
            _1107 <= imem_11;
        12:
            _1107 <= imem_12;
        13:
            _1107 <= imem_13;
        14:
            _1107 <= imem_14;
        15:
            _1107 <= imem_15;
        16:
            _1107 <= imem_16;
        17:
            _1107 <= imem_17;
        18:
            _1107 <= imem_18;
        19:
            _1107 <= imem_19;
        20:
            _1107 <= imem_20;
        21:
            _1107 <= imem_21;
        22:
            _1107 <= imem_22;
        23:
            _1107 <= imem_23;
        24:
            _1107 <= imem_24;
        25:
            _1107 <= imem_25;
        26:
            _1107 <= imem_26;
        27:
            _1107 <= imem_27;
        28:
            _1107 <= imem_28;
        29:
            _1107 <= imem_29;
        30:
            _1107 <= imem_30;
        31:
            _1107 <= imem_31;
        32:
            _1107 <= imem_32;
        33:
            _1107 <= imem_33;
        34:
            _1107 <= imem_34;
        35:
            _1107 <= imem_35;
        36:
            _1107 <= imem_36;
        37:
            _1107 <= imem_37;
        38:
            _1107 <= imem_38;
        39:
            _1107 <= imem_39;
        40:
            _1107 <= imem_40;
        41:
            _1107 <= imem_41;
        42:
            _1107 <= imem_42;
        43:
            _1107 <= imem_43;
        44:
            _1107 <= imem_44;
        45:
            _1107 <= imem_45;
        46:
            _1107 <= imem_46;
        47:
            _1107 <= imem_47;
        48:
            _1107 <= imem_48;
        49:
            _1107 <= imem_49;
        50:
            _1107 <= imem_50;
        51:
            _1107 <= imem_51;
        52:
            _1107 <= imem_52;
        53:
            _1107 <= imem_53;
        54:
            _1107 <= imem_54;
        55:
            _1107 <= imem_55;
        56:
            _1107 <= imem_56;
        57:
            _1107 <= imem_57;
        58:
            _1107 <= imem_58;
        59:
            _1107 <= imem_59;
        60:
            _1107 <= imem_60;
        61:
            _1107 <= imem_61;
        62:
            _1107 <= imem_62;
        default:
            _1107 <= imem_63;
        endcase
    end
    assign _165 = _1107;
    assign _167 = instr_data;
    assign _169 = instr_sm;
    assign _217 = _169 == _514;
    assign _171 = instr_write;
    assign _218 = _171 & _217;
    assign _173 = pinctrl2;
    assign _175 = shiftctrl2;
    assign _177 = execctrl2;
    assign _215 = _179[15:8];
    assign _179 = clkdiv2;
    assign _214 = _179[31:16];
    assign _181 = clkdiv_restart;
    assign _213 = _181[2:2];
    assign _183 = sm_restart;
    assign _212 = _183[2:2];
    assign _185 = sm_enable;
    assign _211 = _185[2:2];
    assign _187 = rst_n;
    assign _189 = clock;
    sm_0
        sm_1
        ( .clk(_189),
          .rst_n(_187),
          .sm_num(_514),
          .enable(_211),
          .restart(_212),
          .clkdiv_restart(_213),
          .clkdiv_int(_214),
          .clkdiv_frac(_215),
          .execctrl(_177),
          .shiftctrl(_175),
          .pinctrl(_173),
          .instr_write(_218),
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
          .page(_358),
          .halt(_359),
          .step(_360),
          .lcu_wr(_361),
          .lcu_reg(_111),
          .lcu_wdata(_109),
          .lcu_i(_363[606:602]),
          .lcu_t(_363[601:585]),
          .lcu_p(_363[584:564]),
          .lcu_stage(_363[563:532]),
          .lcu_flags(_363[531:500]),
          .lcu_crc_rd(_363[499:468]),
          .lcu_rxcfg_rd(_363[467:436]),
          .lcu_poly_rd(_363[435:404]),
          .lcu_cfg_rd(_363[403:372]),
          .phase(_363[371:347]),
          .exec_stalled(_363[346:346]),
          .dbg_cnt(_363[345:314]),
          .osr(_363[313:282]),
          .isr(_363[281:250]),
          .y(_363[249:218]),
          .x(_363[217:186]),
          .illegal(_363[185:185]),
          .rxstall(_363[184:184]),
          .txstall(_363[183:183]),
          .rx_push_data(_363[182:151]),
          .rx_push(_363[150:150]),
          .tx_pop(_363[149:149]),
          .irq_clr(_363[148:141]),
          .irq_set(_363[140:133]),
          .dir_val(_363[132:101]),
          .dir_mask(_363[100:69]),
          .lvl_val(_363[68:37]),
          .lvl_mask(_363[36:5]),
          .pc(_363[4:0]) );
    assign _685 = _363[36:5];
    assign _687 = _685 & _686;
    assign _702 = _687 | _701;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            pins_out_q <= _417;
        else
            pins_out_q <= _702;
    end
    assign pins_out = pins_out_q;
    assign pins_oe = pins_oe_q;
    assign irq = _663;
    assign rxf_data = rxf_data_0;
    assign fstat = _631;
    assign flevel = _614;
    assign fdebug = fdebug_q;
    assign dbg_pc0 = _461;
    assign dbg_pc1 = _442;
    assign dbg_pc2 = _423;
    assign dbg_pc3 = _494;
    assign dbg_x0 = _469;
    assign dbg_x1 = _450;
    assign dbg_x2 = _431;
    assign dbg_x3 = _491;
    assign dbg_y0 = _470;
    assign dbg_y1 = _451;
    assign dbg_y2 = _432;
    assign dbg_y3 = _490;
    assign dbg_isr0 = _471;
    assign dbg_isr1 = _452;
    assign dbg_isr2 = _433;
    assign dbg_isr3 = _489;
    assign dbg_osr0 = _472;
    assign dbg_osr1 = _453;
    assign dbg_osr2 = _434;
    assign dbg_osr3 = _488;
    assign dbg_cnt0 = _473;
    assign dbg_cnt1 = _454;
    assign dbg_cnt2 = _435;
    assign dbg_cnt3 = _487;
    assign dbg_exec_stalled0 = _457;
    assign dbg_exec_stalled1 = _438;
    assign dbg_exec_stalled2 = _419;
    assign dbg_exec_stalled3 = _486;
    assign dbg_phase0 = _483;
    assign dbg_phase1 = _482;
    assign dbg_phase2 = _481;
    assign dbg_phase3 = _480;
    assign dbg_instr0 = _126;
    assign dbg_instr1 = _99;
    assign dbg_instr2 = _165;
    assign dbg_instr3 = _477;
    assign dbg_word0 = _474;
    assign dbg_word1 = _455;
    assign dbg_word2 = _436;
    assign dbg_word3 = _417;
    assign dbg_lcu_flags0 = _416;
    assign dbg_lcu_flags1 = _415;
    assign dbg_lcu_flags2 = _414;
    assign dbg_lcu_flags3 = _413;
    assign dbg_lcu_stage0 = _412;
    assign dbg_lcu_stage1 = _411;
    assign dbg_lcu_stage2 = _410;
    assign dbg_lcu_stage3 = _409;
    assign dbg_lcu_p0 = _408;
    assign dbg_lcu_p1 = _407;
    assign dbg_lcu_p2 = _406;
    assign dbg_lcu_p3 = _405;
    assign dbg_lcu_t0 = _402;
    assign dbg_lcu_t1 = _401;
    assign dbg_lcu_t2 = _400;
    assign dbg_lcu_t3 = _399;
    assign dbg_lcu_i0 = _396;
    assign dbg_lcu_i1 = _380;
    assign dbg_lcu_i2 = _364;
    assign dbg_lcu_i3 = _209;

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
    wire [27:0] _690;
    wire [31:0] _691;
    wire [31:0] _632;
    wire [31:0] _4;
    wire [5:0] _143;
    wire _144;
    wire _141;
    wire _145;
    wire [23:0] _44;
    wire [23:0] _43;
    wire [23:0] _45;
    reg [23:0] _146;
    wire [7:0] _688;
    wire [31:0] _689;
    wire [5:0] _684;
    wire _685;
    wire _683;
    wire _686;
    reg [31:0] _687;
    wire [31:0] _633;
    wire [31:0] _5;
    wire [31:0] _634;
    wire [31:0] _6;
    wire [31:0] _7;
    wire [31:0] _680;
    wire [5:0] _153;
    wire _154;
    wire _152;
    wire _155;
    wire [7:0] _149;
    reg [7:0] _156;
    wire [31:0] _678;
    wire [5:0] _371;
    wire _372;
    wire _370;
    wire _373;
    wire [11:0] _367;
    reg [11:0] _374;
    wire [19:0] _675;
    wire [31:0] _676;
    wire [7:0] _635;
    wire [7:0] _8;
    wire [31:0] _674;
    wire [31:0] _636;
    wire [31:0] _9;
    wire [31:0] _637;
    wire [31:0] _10;
    wire [31:0] _672;
    wire [31:0] _670;
    wire [31:0] _669;
    reg [31:0] _692;
    wire [31:0] _638;
    wire [31:0] _11;
    wire [30:0] _663;
    wire [31:0] _664;
    wire [30:0] _661;
    wire _660;
    wire [31:0] _662;
    reg [31:0] _665;
    wire [31:0] _666;
    wire [31:0] _639;
    wire [31:0] _12;
    wire [31:0] _657;
    wire [30:0] _654;
    wire [31:0] _655;
    reg [31:0] _658;
    wire [31:0] _659;
    wire [3:0] _627;
    wire [3:0] _628;
    wire [1:0] _629;
    wire [1:0] _623;
    wire _624;
    wire _622;
    wire _625;
    wire [1:0] _619;
    wire _620;
    wire _618;
    wire _621;
    wire [1:0] _615;
    wire _616;
    wire [3:0] _610;
    wire _611;
    wire _612;
    wire [3:0] _606;
    wire _607;
    wire _608;
    wire _609;
    wire _613;
    wire _614;
    wire _617;
    wire [3:0] _626;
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
    wire [3:0] _580;
    wire [3:0] _576;
    wire [3:0] _578;
    reg [3:0] _585;
    wire _572;
    wire _569;
    wire _570;
    wire _573;
    wire _567;
    wire _564;
    wire _565;
    wire _568;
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
    wire [31:0] _640;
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
    wire [1583:0] _631;
    wire [31:0] _641;
    wire [31:0] _16;
    wire _522;
    wire _519;
    wire _517;
    wire _520;
    wire _523;
    wire _514;
    reg _524;
    wire [31:0] _650;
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
    wire [30:0] _647;
    wire [31:0] _648;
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
    reg [31:0] _651;
    wire [31:0] _652;
    wire [1:0] _199;
    reg [31:0] _667;
    wire _195;
    wire _196;
    wire _193;
    wire _194;
    wire _197;
    wire [31:0] _668;
    wire _138;
    wire _139;
    wire _135;
    wire _136;
    wire [5:0] _133;
    wire [15:0] _130;
    wire [30:0] _642;
    reg [30:0] _645;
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
    wire [31:0] _693;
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
    assign _690 = 28'b0000000000000000000000000000;
    assign _691 = { _690,
                    _585 };
    assign _632 = _631[103:72];
    assign _4 = _632;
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
    assign _688 = 8'b00000000;
    assign _689 = { _688,
                    _146 };
    assign _684 = 6'b001110;
    assign _685 = _142 == _684;
    assign _683 = _104 & _140;
    assign _686 = _683 & _685;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _687 <= _364;
        else
            if (_686)
                _687 <= _42;
    end
    assign _633 = _631[63:32];
    assign _5 = _633;
    assign _634 = _631[31:0];
    assign _6 = _634;
    assign _7 = _391;
    assign _680 = { _688,
                    _343 };
    assign _153 = 6'b001001;
    assign _154 = _142 == _153;
    assign _152 = _104 & _140;
    assign _155 = _152 & _154;
    assign _149 = _42[7:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _156 <= _688;
        else
            if (_155)
                _156 <= _149;
    end
    assign _678 = { _360,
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
    assign _675 = 20'b00000000000000000000;
    assign _676 = { _675,
                    _374 };
    assign _635 = _631[71:64];
    assign _8 = _635;
    assign _674 = { _360,
                    _8 };
    assign _636 = _631[167:136];
    assign _9 = _636;
    assign _637 = _631[199:168];
    assign _10 = _637;
    assign _672 = { _690,
                    _188 };
    assign _670 = 32'b00110001010000000000001100000100;
    assign _669 = 32'b01010000010011000100011101010100;
    always @* begin
        case (_142)
        0:
            _692 <= _669;
        1:
            _692 <= _670;
        2:
            _692 <= _672;
        3:
            _692 <= _13;
        4:
            _692 <= _10;
        5:
            _692 <= _9;
        6:
            _692 <= _674;
        7:
            _692 <= _364;
        8:
            _692 <= _676;
        9:
            _692 <= _678;
        10:
            _692 <= _680;
        11:
            _692 <= _7;
        12:
            _692 <= _6;
        13:
            _692 <= _5;
        14:
            _692 <= _687;
        15:
            _692 <= _689;
        16:
            _692 <= _364;
        17:
            _692 <= _364;
        18:
            _692 <= _364;
        19:
            _692 <= _364;
        20:
            _692 <= _4;
        21:
            _692 <= _4;
        22:
            _692 <= _4;
        23:
            _692 <= _364;
        24:
            _692 <= _691;
        25:
            _692 <= _364;
        26:
            _692 <= _364;
        27:
            _692 <= _364;
        28:
            _692 <= _364;
        29:
            _692 <= _364;
        30:
            _692 <= _364;
        31:
            _692 <= _364;
        32:
            _692 <= _364;
        33:
            _692 <= _364;
        34:
            _692 <= _364;
        35:
            _692 <= _364;
        36:
            _692 <= _364;
        37:
            _692 <= _364;
        38:
            _692 <= _364;
        39:
            _692 <= _364;
        40:
            _692 <= _364;
        41:
            _692 <= _364;
        42:
            _692 <= _364;
        43:
            _692 <= _364;
        44:
            _692 <= _364;
        45:
            _692 <= _364;
        46:
            _692 <= _364;
        47:
            _692 <= _364;
        48:
            _692 <= _364;
        49:
            _692 <= _364;
        50:
            _692 <= _364;
        51:
            _692 <= _364;
        52:
            _692 <= _364;
        53:
            _692 <= _364;
        54:
            _692 <= _364;
        55:
            _692 <= _364;
        56:
            _692 <= _364;
        57:
            _692 <= _364;
        58:
            _692 <= _364;
        59:
            _692 <= _364;
        60:
            _692 <= _364;
        61:
            _692 <= _364;
        62:
            _692 <= _364;
        default:
            _692 <= _364;
        endcase
    end
    assign _638 = _631[1123:1092];
    assign _11 = _638;
    assign _663 = 31'b0000000000000000000000000000000;
    assign _664 = { _663,
                    _550 };
    assign _661 = _268[30:0];
    assign _660 = 1'b0;
    assign _662 = { _660,
                    _661 };
    always @* begin
        case (_203)
        0:
            _665 <= _231;
        1:
            _665 <= _662;
        2:
            _665 <= _304;
        3:
            _665 <= _364;
        4:
            _665 <= _364;
        5:
            _665 <= _334;
        6:
            _665 <= _664;
        7:
            _665 <= _364;
        8:
            _665 <= _364;
        9:
            _665 <= _364;
        10:
            _665 <= _364;
        11:
            _665 <= _364;
        12:
            _665 <= _364;
        13:
            _665 <= _364;
        14:
            _665 <= _364;
        default:
            _665 <= _364;
        endcase
    end
    assign _666 = _665 | _11;
    assign _639 = _631[1091:1060];
    assign _12 = _639;
    assign _657 = { _663,
                    _537 };
    assign _654 = _256[30:0];
    assign _655 = { _660,
                    _654 };
    always @* begin
        case (_203)
        0:
            _658 <= _219;
        1:
            _658 <= _655;
        2:
            _658 <= _292;
        3:
            _658 <= _364;
        4:
            _658 <= _364;
        5:
            _658 <= _324;
        6:
            _658 <= _657;
        7:
            _658 <= _364;
        8:
            _658 <= _364;
        9:
            _658 <= _364;
        10:
            _658 <= _364;
        11:
            _658 <= _364;
        12:
            _658 <= _364;
        13:
            _658 <= _364;
        14:
            _658 <= _364;
        default:
            _658 <= _364;
        endcase
    end
    assign _659 = _658 | _12;
    assign _627 = 4'b0001;
    assign _628 = _203 + _627;
    assign _629 = _628[1:0];
    assign _623 = 2'b00;
    assign _624 = _199 == _623;
    assign _622 = _104 & _613;
    assign _625 = _622 & _624;
    assign _619 = 2'b01;
    assign _620 = _199 == _619;
    assign _618 = _104 & _613;
    assign _621 = _618 & _620;
    assign _615 = 2'b10;
    assign _616 = _199 == _615;
    assign _610 = 4'b1010;
    assign _611 = _610 < _203;
    assign _612 = ~ _611;
    assign _606 = 4'b0111;
    assign _607 = _203 < _606;
    assign _608 = ~ _607;
    assign _609 = _197 & _608;
    assign _613 = _609 & _612;
    assign _614 = _104 & _613;
    assign _617 = _614 & _616;
    assign _626 = { gnd,
                    _617,
                    _621,
                    _625 };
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
    assign _580 = 4'b0000;
    assign _576 = _42[3:0];
    assign _578 = _576 & _606;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _585 <= _580;
        else
            if (_584)
                _585 <= _578;
    end
    assign _572 = _471 == _623;
    assign _569 = _479 & _486;
    assign _570 = _569 & _495;
    assign _573 = _570 & _572;
    assign _567 = _471 == _619;
    assign _564 = _479 & _486;
    assign _565 = _564 & _495;
    assign _568 = _565 & _567;
    assign _562 = _471 == _615;
    assign _559 = _479 & _486;
    assign _560 = _559 & _495;
    assign _563 = _560 & _562;
    assign _556 = 2'b11;
    assign _557 = _471 == _556;
    assign _554 = _479 & _486;
    assign _555 = _554 & _495;
    assign _558 = _555 & _557;
    assign _575 = { _675,
                    _558,
                    _563,
                    _568,
                    _573,
                    _688 };
    assign _547 = 4'b0110;
    assign _548 = _203 == _547;
    assign _545 = _199 == _615;
    assign _543 = _104 & _197;
    assign _546 = _543 & _545;
    assign _549 = _546 & _548;
    assign _540 = _42[0:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _550 <= _660;
        else
            if (_549)
                _550 <= _540;
    end
    assign _551 = { _663,
                    _550 };
    assign _535 = _203 == _547;
    assign _532 = _199 == _619;
    assign _530 = _104 & _197;
    assign _533 = _530 & _532;
    assign _536 = _533 & _535;
    assign _527 = _42[0:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _537 <= _660;
        else
            if (_536)
                _537 <= _527;
    end
    assign _538 = { _663,
                    _537 };
    assign _525 = { _663,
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
    assign _640 = _631[135:104];
    assign _13 = _640;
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
    assign _460 = _457 ? _459 : _688;
    assign _452 = _42[7:0];
    assign _448 = 6'b000110;
    assign _449 = _142 == _448;
    assign _447 = _104 & _140;
    assign _450 = _447 & _449;
    assign _453 = _450 ? _452 : _688;
    assign _442 = _280[31:30];
    assign _441 = _42[31:30];
    assign _443 = _441 == _442;
    assign _444 = ~ _443;
    assign _438 = 4'b0010;
    assign _439 = _203 == _438;
    assign _436 = _199 == _623;
    assign _434 = _104 & _197;
    assign _437 = _434 & _436;
    assign _440 = _437 & _439;
    assign _445 = _440 & _444;
    assign _430 = _292[31:30];
    assign _429 = _42[31:30];
    assign _431 = _429 == _430;
    assign _432 = ~ _431;
    assign _427 = _203 == _438;
    assign _424 = _199 == _619;
    assign _422 = _104 & _197;
    assign _425 = _422 & _424;
    assign _428 = _425 & _427;
    assign _433 = _428 & _432;
    assign _418 = _304[31:30];
    assign _417 = _42[31:30];
    assign _419 = _417 == _418;
    assign _420 = ~ _419;
    assign _415 = _203 == _438;
    assign _412 = _199 == _615;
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
    assign _391 = { _688,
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
    assign _344 = { _688,
                    _343 };
    assign _332 = _203 == _481;
    assign _329 = _199 == _615;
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
    assign _319 = _199 == _619;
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
    assign _299 = _199 == _615;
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
    assign _287 = _199 == _619;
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
    assign _266 = _203 == _627;
    assign _263 = _199 == _615;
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
    assign _254 = _203 == _627;
    assign _251 = _199 == _619;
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
    assign _229 = _203 == _580;
    assign _226 = _199 == _615;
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
    assign _217 = _203 == _580;
    assign _214 = _199 == _619;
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
    assign _181 = _179 & _606;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _188 <= _580;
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
          .lcu_write(_626),
          .lcu_reg(_629),
          .lcu_wdata(_42),
          .dbg_lcu_i3(_631[1583:1579]),
          .dbg_lcu_i2(_631[1578:1574]),
          .dbg_lcu_i1(_631[1573:1569]),
          .dbg_lcu_i0(_631[1568:1564]),
          .dbg_lcu_t3(_631[1563:1547]),
          .dbg_lcu_t2(_631[1546:1530]),
          .dbg_lcu_t1(_631[1529:1513]),
          .dbg_lcu_t0(_631[1512:1496]),
          .dbg_lcu_p3(_631[1495:1475]),
          .dbg_lcu_p2(_631[1474:1454]),
          .dbg_lcu_p1(_631[1453:1433]),
          .dbg_lcu_p0(_631[1432:1412]),
          .dbg_lcu_stage3(_631[1411:1380]),
          .dbg_lcu_stage2(_631[1379:1348]),
          .dbg_lcu_stage1(_631[1347:1316]),
          .dbg_lcu_stage0(_631[1315:1284]),
          .dbg_lcu_flags3(_631[1283:1252]),
          .dbg_lcu_flags2(_631[1251:1220]),
          .dbg_lcu_flags1(_631[1219:1188]),
          .dbg_lcu_flags0(_631[1187:1156]),
          .dbg_word3(_631[1155:1124]),
          .dbg_word2(_631[1123:1092]),
          .dbg_word1(_631[1091:1060]),
          .dbg_word0(_631[1059:1028]),
          .dbg_instr3(_631[1027:1012]),
          .dbg_instr2(_631[1011:996]),
          .dbg_instr1(_631[995:980]),
          .dbg_instr0(_631[979:964]),
          .dbg_phase3(_631[963:939]),
          .dbg_phase2(_631[938:914]),
          .dbg_phase1(_631[913:889]),
          .dbg_phase0(_631[888:864]),
          .dbg_exec_stalled3(_631[863:863]),
          .dbg_exec_stalled2(_631[862:862]),
          .dbg_exec_stalled1(_631[861:861]),
          .dbg_exec_stalled0(_631[860:860]),
          .dbg_cnt3(_631[859:828]),
          .dbg_cnt2(_631[827:796]),
          .dbg_cnt1(_631[795:764]),
          .dbg_cnt0(_631[763:732]),
          .dbg_osr3(_631[731:700]),
          .dbg_osr2(_631[699:668]),
          .dbg_osr1(_631[667:636]),
          .dbg_osr0(_631[635:604]),
          .dbg_isr3(_631[603:572]),
          .dbg_isr2(_631[571:540]),
          .dbg_isr1(_631[539:508]),
          .dbg_isr0(_631[507:476]),
          .dbg_y3(_631[475:444]),
          .dbg_y2(_631[443:412]),
          .dbg_y1(_631[411:380]),
          .dbg_y0(_631[379:348]),
          .dbg_x3(_631[347:316]),
          .dbg_x2(_631[315:284]),
          .dbg_x1(_631[283:252]),
          .dbg_x0(_631[251:220]),
          .dbg_pc3(_631[219:215]),
          .dbg_pc2(_631[214:210]),
          .dbg_pc1(_631[209:205]),
          .dbg_pc0(_631[204:200]),
          .fdebug(_631[199:168]),
          .flevel(_631[167:136]),
          .fstat(_631[135:104]),
          .rxf_data(_631[103:72]),
          .irq(_631[71:64]),
          .pins_oe(_631[63:32]),
          .pins_out(_631[31:0]) );
    assign _641 = _631[1059:1028];
    assign _16 = _641;
    assign _522 = _203 == _547;
    assign _519 = _199 == _623;
    assign _517 = _104 & _197;
    assign _520 = _517 & _519;
    assign _523 = _520 & _522;
    assign _514 = _42[0:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _524 <= _660;
        else
            if (_523)
                _524 <= _514;
    end
    assign _650 = { _663,
                    _524 };
    assign _312 = _203 == _481;
    assign _309 = _199 == _623;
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
    assign _275 = _199 == _623;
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
    assign _242 = _203 == _627;
    assign _239 = _199 == _623;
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
    assign _647 = _244[30:0];
    assign _648 = { _660,
                    _647 };
    assign _205 = _203 == _580;
    assign _201 = _199 == _623;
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
            _651 <= _207;
        1:
            _651 <= _648;
        2:
            _651 <= _280;
        3:
            _651 <= _364;
        4:
            _651 <= _364;
        5:
            _651 <= _314;
        6:
            _651 <= _650;
        7:
            _651 <= _364;
        8:
            _651 <= _364;
        9:
            _651 <= _364;
        10:
            _651 <= _364;
        11:
            _651 <= _364;
        12:
            _651 <= _364;
        13:
            _651 <= _364;
        14:
            _651 <= _364;
        default:
            _651 <= _364;
        endcase
    end
    assign _652 = _651 | _16;
    assign _199 = _131[7:6];
    always @* begin
        case (_199)
        0:
            _667 <= _652;
        1:
            _667 <= _659;
        2:
            _667 <= _666;
        default:
            _667 <= _364;
        endcase
    end
    assign _195 = _131[8:8];
    assign _196 = ~ _195;
    assign _193 = _131[9:9];
    assign _194 = _134 & _193;
    assign _197 = _194 & _196;
    assign _668 = _197 ? _667 : _364;
    assign _138 = _131[8:8];
    assign _139 = ~ _138;
    assign _135 = _131[9:9];
    assign _136 = ~ _135;
    assign _133 = 6'b000000;
    assign _130 = 16'b0000000000000000;
    assign _642 = _42[30:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _645 <= _663;
        else
            if (_67)
                _645 <= _642;
    end
    assign _17 = _645;
    assign _42 = { _17,
                   _41 };
    assign _125 = _42[15:2];
    assign _127 = { _125,
                    _623 };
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
    assign _693 = _140 ? _692 : _668;
    assign _19 = _693;
    assign _353 = _22[30:0];
    assign _355 = { _353,
                    _660 };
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
