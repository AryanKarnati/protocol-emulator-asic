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
    phase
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

    wire [24:0] _95;
    wire _332;
    wire _2;
    wire _329;
    wire _330;
    wire exec_stalled_next;
    reg exec_stalled_q;
    wire [1:0] _451;
    wire [2:0] _449;
    wire [3:0] _427;
    wire [3:0] imem_stall_base;
    wire [3:0] _423;
    wire [3:0] imem_stall_next;
    reg [3:0] imem_stall_q;
    wire [3:0] _4;
    wire [3:0] _420;
    wire [3:0] _418;
    wire [3:0] _416;
    wire [3:0] _413;
    wire [3:0] _411;
    wire [3:0] _410;
    reg [3:0] _414;
    wire [3:0] _408;
    wire [3:0] _409;
    wire [3:0] _415;
    wire [3:0] _417;
    wire [3:0] _419;
    wire _406;
    wire [3:0] stall_code;
    wire [3:0] stall_reason_now;
    wire [3:0] _438;
    wire [3:0] latch_stall_next;
    reg [3:0] latch_stall_q;
    wire [3:0] _5;
    wire _446;
    wire _447;
    wire [3:0] stall_reason;
    wire [31:0] dbg_cnt_0;
    wire _963;
    wire illegal_0;
    wire _965;
    wire rxstall_0;
    wire out_empty_stall;
    wire txstall_0;
    wire [31:0] rx_push_data_0;
    wire rx_push_0;
    wire _971;
    wire _972;
    wire tx_pop_0;
    wire _1003;
    wire _1004;
    wire [2:0] _999;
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
    wire [1:0] _976;
    wire _977;
    wire wait_done;
    wire _978;
    wire wait_irq_clr;
    wire irq_clr_now;
    wire _980;
    wire _983;
    wire [7:0] irq_clr_out;
    wire _1030;
    wire _1031;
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
    wire _1006;
    wire irq_set_now;
    wire _1010;
    wire [7:0] irq_set_out;
    wire [31:0] _1341;
    wire _1199;
    wire [1:0] _1200;
    wire [3:0] _1201;
    wire [7:0] _1202;
    wire [15:0] _1203;
    wire [31:0] _1204;
    wire [31:0] _1205;
    wire [31:0] dir_eff_val;
    wire [31:0] _1342;
    wire [31:0] ss_dir_val;
    wire [31:0] dir_val_out;
    wire _1344;
    wire [1:0] _1345;
    wire [3:0] _1346;
    wire [7:0] _1347;
    wire [15:0] _1348;
    wire [31:0] _1349;
    wire [31:0] _1350;
    wire [31:0] dir_eff_mask;
    wire [31:0] ss_dir_mask;
    wire [31:0] dir_mask_out;
    wire [31:0] _1383;
    wire [31:0] _1368;
    wire [1:0] _1206;
    wire [3:0] _1207;
    wire [7:0] _1208;
    wire [15:0] _1209;
    wire [31:0] _1210;
    wire [31:0] dir_new_val;
    wire [15:0] _1239;
    wire [15:0] _1238;
    wire [31:0] _1240;
    wire [7:0] _1235;
    wire [23:0] _1234;
    wire [31:0] _1236;
    wire [3:0] _1231;
    wire [27:0] _1230;
    wire [31:0] _1232;
    wire [1:0] _1227;
    wire [29:0] _1226;
    wire [31:0] _1228;
    wire _1223;
    wire [30:0] _1222;
    wire [31:0] _1224;
    wire [31:0] _1220;
    wire [31:0] _1221;
    wire _1219;
    wire [31:0] _1225;
    wire _1218;
    wire [31:0] _1229;
    wire _1217;
    wire [31:0] _1233;
    wire _1216;
    wire [31:0] _1237;
    wire _1215;
    wire [31:0] _1241;
    wire [31:0] pin_val;
    wire [1:0] _1359;
    wire [3:0] _1360;
    wire [7:0] _1361;
    wire [15:0] _1362;
    wire [31:0] _1363;
    wire [31:0] lvl_new_val;
    wire [31:0] _1365;
    wire [31:0] _1366;
    wire [31:0] _1367;
    reg [31:0] sticky_val_q;
    wire [31:0] _21;
    wire _1372;
    wire _1373;
    wire [1:0] _1374;
    wire [3:0] _1375;
    wire [7:0] _1376;
    wire [15:0] _1377;
    wire [31:0] _1378;
    wire [31:0] _1379;
    wire [31:0] lvl_eff_val;
    wire [31:0] _1384;
    wire [31:0] _1370;
    wire [15:0] _1059;
    wire [15:0] _1058;
    wire [31:0] _1060;
    wire [7:0] _1055;
    wire [23:0] _1054;
    wire [31:0] _1056;
    wire [3:0] _1051;
    wire [27:0] _1050;
    wire [31:0] _1052;
    wire [1:0] _1047;
    wire [29:0] _1046;
    wire [31:0] _1048;
    wire _1043;
    wire [30:0] _1042;
    wire [31:0] _1044;
    wire [4:0] _1040;
    wire [26:0] _1039;
    wire [31:0] _1041;
    wire _1038;
    wire [31:0] _1045;
    wire _1037;
    wire [31:0] _1049;
    wire _1036;
    wire [31:0] _1053;
    wire _1035;
    wire [31:0] _1057;
    wire _1034;
    wire [31:0] _1061;
    wire [31:0] ss_val;
    wire [31:0] ss_lvl_val;
    wire [31:0] lvl_val_out;
    wire [1:0] _1351;
    wire [3:0] _1352;
    wire [7:0] _1353;
    wire [15:0] _1354;
    wire [31:0] _1355;
    wire [31:0] dir_new_mask;
    wire [15:0] _1334;
    wire [15:0] _1333;
    wire [31:0] _1335;
    wire [7:0] _1330;
    wire [23:0] _1329;
    wire [31:0] _1331;
    wire [3:0] _1326;
    wire [27:0] _1325;
    wire [31:0] _1327;
    wire [1:0] _1322;
    wire [29:0] _1321;
    wire [31:0] _1323;
    wire _1318;
    wire [30:0] _1317;
    wire [31:0] _1319;
    wire [5:0] _1314;
    wire _1315;
    wire [5:0] _1312;
    wire _1313;
    wire [5:0] _1310;
    wire _1311;
    wire [5:0] _1308;
    wire _1309;
    wire [5:0] _1306;
    wire _1307;
    wire [5:0] _1304;
    wire _1305;
    wire [5:0] _1302;
    wire _1303;
    wire [5:0] _1300;
    wire _1301;
    wire [5:0] _1298;
    wire _1299;
    wire [5:0] _1296;
    wire _1297;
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
    wire [2:0] _1250;
    wire [5:0] _1251;
    wire [5:0] _1248;
    wire [5:0] _1252;
    wire [5:0] _1247;
    wire _1253;
    wire [31:0] _1316;
    wire _1246;
    wire [31:0] _1320;
    wire _1245;
    wire [31:0] _1324;
    wire _1244;
    wire [31:0] _1328;
    wire _1243;
    wire [31:0] _1332;
    wire [4:0] _1213;
    wire [4:0] _1212;
    wire set_write;
    wire [4:0] _1214;
    wire _1242;
    wire [31:0] pin_mask;
    wire [1:0] _1386;
    wire [3:0] _1387;
    wire [7:0] _1388;
    wire [15:0] _1389;
    wire [31:0] _1390;
    wire [31:0] lvl_new_mask;
    wire [31:0] _1392;
    wire [31:0] _1393;
    wire [31:0] _1394;
    reg [31:0] sticky_mask_q;
    wire [31:0] _23;
    wire _1397;
    wire _1398;
    reg sticky_isdir_q;
    wire _24;
    wire _1409;
    wire _1197;
    wire _1198;
    wire _1410;
    wire [1:0] _1411;
    wire [3:0] _1412;
    wire [7:0] _1413;
    wire [15:0] _1414;
    wire [31:0] _1415;
    wire [31:0] _1416;
    wire _1193;
    wire set_dirs;
    wire _1190;
    wire out_dirs;
    wire dir_write_now;
    wire _1186;
    wire set_pins;
    wire _1182;
    wire mov_pins;
    wire _1179;
    wire out_pins;
    wire _1184;
    wire lvl_write_now;
    wire write_any;
    wire [31:0] lvl_eff_mask;
    wire _1171;
    wire [1:0] _1172;
    wire [3:0] _1173;
    wire [7:0] _1174;
    wire [15:0] _1175;
    wire [31:0] _1176;
    wire [31:0] _1381;
    wire _1162;
    wire _1401;
    wire latch_ss_next;
    reg latch_ss_q;
    wire _25;
    wire _1157;
    wire _1405;
    wire imem_ss_next;
    reg imem_ss_q;
    wire _26;
    wire imem_ss_base;
    wire ss_flag;
    wire _1160;
    wire _1161;
    wire ss_apply;
    wire [1:0] _1164;
    wire [3:0] _1165;
    wire [7:0] _1166;
    wire [15:0] _1167;
    wire [31:0] _1168;
    wire [15:0] _1154;
    wire [15:0] _1153;
    wire [31:0] _1155;
    wire [7:0] _1150;
    wire [23:0] _1149;
    wire [31:0] _1151;
    wire [3:0] _1146;
    wire [27:0] _1145;
    wire [31:0] _1147;
    wire [1:0] _1142;
    wire [29:0] _1141;
    wire [31:0] _1143;
    wire _1138;
    wire [30:0] _1137;
    wire [31:0] _1139;
    wire _1135;
    wire _1133;
    wire _1131;
    wire _1129;
    wire _1127;
    wire _1125;
    wire _1123;
    wire _1121;
    wire _1119;
    wire _1117;
    wire _1115;
    wire _1113;
    wire _1111;
    wire _1109;
    wire _1107;
    wire _1105;
    wire _1103;
    wire _1101;
    wire _1099;
    wire _1097;
    wire _1095;
    wire _1093;
    wire _1091;
    wire _1089;
    wire _1087;
    wire _1085;
    wire _1083;
    wire _1081;
    wire _1079;
    wire _1077;
    wire _1075;
    wire [4:0] _1070;
    wire [5:0] _1071;
    wire [5:0] _1069;
    wire [5:0] ss_nbits;
    wire _1073;
    wire [31:0] _1136;
    wire _1066;
    wire [31:0] _1140;
    wire _1065;
    wire [31:0] _1144;
    wire _1064;
    wire [31:0] _1148;
    wire _1063;
    wire [31:0] _1152;
    wire [4:0] _1033;
    wire _1062;
    wire [31:0] _1156;
    wire [31:0] ss_mask;
    wire [31:0] ss_lvl_mask;
    wire [31:0] lvl_mask_out;
    wire [4:0] _1431;
    wire [4:0] _1429;
    wire [4:0] _1428;
    wire [4:0] _1430;
    wire [4:0] pc_target;
    wire [4:0] _1425;
    wire [4:0] _1423;
    wire [4:0] _1424;
    wire [4:0] _1421;
    wire _1422;
    wire [4:0] pc_adv;
    wire [4:0] _28;
    wire _1419;
    wire imem_done;
    wire [4:0] _1427;
    wire _397;
    wire mov_pc;
    wire _389;
    wire out_pc;
    wire _382;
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
    wire _351;
    wire _350;
    wire _349;
    wire [4:0] _348;
    reg _381;
    wire _346;
    wire _347;
    wire _345;
    wire _344;
    wire _342;
    wire _341;
    reg jmp_cond_val;
    wire _337;
    wire _97;
    wire _98;
    wire _106;
    wire _109;
    wire _1437;
    wire latch_forced_next;
    reg latch_forced_q;
    wire _29;
    wire _1441;
    wire _429;
    wire clr_latch_scope;
    wire latch_irqw_next;
    reg latch_irqw_q;
    wire _30;
    reg page_prev_q;
    wire _31;
    wire _33;
    wire page_chg;
    wire _322;
    wire [4:0] _1461;
    wire [4:0] _1456;
    wire exec_form;
    wire [4:0] _1458;
    wire _1453;
    wire _1451;
    wire complete;
    wire _1454;
    wire [4:0] _1459;
    wire _1449;
    wire _1447;
    wire _1448;
    wire dec_now;
    wire [4:0] delay_next;
    wire [4:0] _1464;
    reg [4:0] delay_q;
    wire [4:0] _34;
    wire delay_zero;
    wire _111;
    wire _112;
    wire attempt_imem;
    wire _1468;
    wire _36;
    wire pc_write_latch;
    wire _401;
    wire imem_clr;
    wire imem_irqw_next;
    reg imem_irqw_q;
    wire _37;
    wire imem_irqw_base;
    wire irq_state;
    wire _325;
    wire _326;
    wire _319;
    wire _316;
    wire _317;
    wire _314;
    wire _313;
    wire _315;
    wire irq_set_form;
    wire irqw_form;
    wire irq_stall;
    wire _308;
    wire _305;
    wire _304;
    wire _303;
    wire _302;
    wire _301;
    wire _300;
    wire _299;
    wire [7:0] _39;
    wire _298;
    wire [1:0] _41;
    wire [1:0] _294;
    wire [1:0] _295;
    wire _293;
    wire [2:0] _296;
    wire [2:0] _292;
    wire _291;
    wire [2:0] flag_idx;
    reg flag_val;
    wire _289;
    wire _288;
    wire _287;
    wire _286;
    wire _285;
    wire _284;
    wire _283;
    wire _282;
    wire _281;
    wire _280;
    wire _279;
    wire _278;
    wire _277;
    wire _276;
    wire _275;
    wire _274;
    wire _273;
    wire _272;
    wire _271;
    wire _270;
    wire _269;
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
    reg _290;
    wire _230;
    wire _229;
    wire _228;
    wire _227;
    wire _226;
    wire _225;
    wire _224;
    wire _223;
    wire _222;
    wire _221;
    wire _220;
    wire _219;
    wire _218;
    wire _217;
    wire _216;
    wire _215;
    wire _214;
    wire _213;
    wire _212;
    wire _211;
    wire _210;
    wire _209;
    wire _208;
    wire _207;
    wire _206;
    wire _205;
    wire _204;
    wire _203;
    wire _202;
    wire _201;
    wire _200;
    wire _199;
    wire [4:0] _198;
    reg _231;
    wire [1:0] _197;
    reg wait_bit;
    wire wait_cond;
    wire _310;
    wire _195;
    wire _194;
    wire _196;
    wire wait_stall;
    wire _183;
    wire in_stall;
    wire _162;
    wire pull_stall;
    wire _140;
    wire push_stall;
    wire _165;
    wire _185;
    wire _193;
    wire _312;
    wire stall;
    wire _334;
    wire latch_done;
    wire _1505;
    wire _431;
    wire _385;
    wire _187;
    wire _121;
    wire _122;
    wire _117;
    wire [2:0] _116;
    wire [15:0] _1503;
    wire [15:0] _43;
    wire [15:0] _1498;
    wire _906;
    wire _904;
    wire _902;
    wire _900;
    wire _898;
    wire _896;
    wire _894;
    wire _892;
    wire _890;
    wire _888;
    wire _886;
    wire _884;
    wire _882;
    wire _880;
    wire _878;
    wire _876;
    wire _874;
    wire _872;
    wire _870;
    wire _868;
    wire _866;
    wire _864;
    wire _862;
    wire _860;
    wire _858;
    wire _856;
    wire _854;
    wire _852;
    wire _850;
    wire _848;
    wire _846;
    wire _844;
    wire [31:0] _907;
    wire [31:0] _908;
    wire _836;
    wire _835;
    wire _834;
    wire _833;
    wire _832;
    wire _831;
    wire _830;
    wire _829;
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
    wire [31:0] _837;
    wire [15:0] _801;
    wire [31:0] _802;
    wire [23:0] _797;
    wire [7:0] _796;
    wire [31:0] _798;
    wire [27:0] _793;
    wire [31:0] _794;
    wire [29:0] _789;
    wire [31:0] _790;
    wire [30:0] _785;
    wire [31:0] _786;
    wire _781;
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
    wire [31:0] _782;
    wire [31:0] _45;
    wire _542;
    wire _541;
    wire _540;
    wire _539;
    wire _538;
    wire _537;
    wire _536;
    wire _535;
    wire _534;
    wire _533;
    wire _532;
    wire _531;
    wire _530;
    wire _529;
    wire _528;
    wire _527;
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
    wire [31:0] _543;
    wire [31:0] _510;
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
    wire [31:0] _738;
    wire [2:0] _672;
    reg [31:0] _673;
    wire [31:0] in_data;
    wire [31:0] _839;
    wire _647;
    wire _646;
    wire _645;
    wire _644;
    wire _643;
    wire _642;
    wire _641;
    wire _640;
    wire _639;
    wire _638;
    wire _637;
    wire _636;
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
    wire [31:0] _648;
    wire [15:0] _612;
    wire [31:0] _613;
    wire [23:0] _608;
    wire [31:0] _609;
    wire [27:0] _604;
    wire [31:0] _605;
    wire [29:0] _600;
    wire [31:0] _601;
    wire [30:0] _596;
    wire [31:0] _597;
    wire _592;
    wire _591;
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
    wire [31:0] _593;
    wire [31:0] _560;
    wire [31:0] _594;
    wire _559;
    wire [31:0] _598;
    wire _558;
    wire [31:0] _602;
    wire _557;
    wire [31:0] _606;
    wire _556;
    wire [31:0] _610;
    wire [4:0] _554;
    wire _555;
    wire [31:0] _614;
    wire [5:0] _552;
    wire _553;
    wire [31:0] _615;
    wire _549;
    wire _550;
    wire _548;
    wire shift_a_left;
    wire [31:0] osr_shifted;
    wire [31:0] shift_a_out;
    wire [31:0] isr_new_in;
    wire [31:0] _841;
    wire _661;
    wire [5:0] _177;
    wire [6:0] _174;
    wire [6:0] _172;
    wire _670;
    wire in_shift;
    wire [5:0] _1473;
    wire _666;
    wire push_fire;
    wire _47;
    wire _139;
    wire _663;
    wire [5:0] _132;
    wire [4:0] _129;
    wire _131;
    wire [5:0] _134;
    wire _135;
    wire _127;
    wire _128;
    wire push_noop;
    wire _137;
    wire _125;
    wire _124;
    wire _126;
    wire push_try;
    wire _664;
    wire push_drop;
    wire push_clr;
    wire _1472;
    wire [5:0] _1475;
    wire [5:0] _1476;
    wire [5:0] isr_cnt_next;
    wire [5:0] _1480;
    reg [5:0] isr_cnt_q;
    wire [5:0] _48;
    wire [6:0] _170;
    wire [6:0] _173;
    wire _175;
    wire _176;
    wire [5:0] isr_cnt_new;
    wire _180;
    wire _181;
    wire _169;
    wire in_thr_hit;
    wire _166;
    wire _168;
    wire _660;
    wire in_push;
    wire _669;
    wire [31:0] _842;
    wire _658;
    wire out_isr;
    wire [31:0] _910;
    wire _655;
    wire mov_isr;
    wire [31:0] isr_next;
    wire [31:0] _913;
    reg [31:0] isr_q;
    wire [31:0] _49;
    wire [3:0] _51;
    wire _502;
    wire [3:0] _500;
    wire [3:0] _53;
    wire _501;
    wire [31:0] _55;
    wire _499;
    wire status_bit;
    wire [1:0] _504;
    wire [3:0] _505;
    wire [7:0] _506;
    wire [15:0] _507;
    wire [31:0] _508;
    wire [31:0] _938;
    wire [31:0] _939;
    wire _930;
    wire set_y;
    wire [31:0] _935;
    wire _923;
    wire out_y;
    wire [31:0] _936;
    wire _920;
    wire mov_y;
    wire [31:0] _937;
    wire _917;
    wire y_dec;
    wire [31:0] y_next;
    reg [31:0] y_q;
    wire [31:0] _56;
    wire [31:0] _959;
    wire [4:0] _933;
    wire [31:0] _934;
    wire [2:0] _928;
    wire _953;
    wire _926;
    wire _925;
    wire _927;
    wire set_x;
    wire [31:0] _955;
    wire [2:0] _387;
    wire _950;
    wire out_x;
    wire [31:0] _956;
    wire _947;
    wire mov_x;
    wire [31:0] _957;
    wire [2:0] _339;
    wire _944;
    wire x_dec;
    wire [31:0] x_next;
    reg [31:0] x_q;
    wire [31:0] _57;
    wire [15:0] _255;
    wire [15:0] _254;
    wire [31:0] _256;
    wire [23:0] _251;
    wire [7:0] _250;
    wire [31:0] _252;
    wire [27:0] _247;
    wire [3:0] _246;
    wire [31:0] _248;
    wire [29:0] _243;
    wire [1:0] _242;
    wire [31:0] _244;
    wire [30:0] _239;
    wire _238;
    wire [31:0] _240;
    wire [31:0] _59;
    wire _237;
    wire [31:0] _241;
    wire _236;
    wire [31:0] _245;
    wire _235;
    wire [31:0] _249;
    wire _234;
    wire [31:0] _253;
    wire [31:0] _61;
    wire [4:0] _232;
    wire _233;
    wire [31:0] _257;
    wire [2:0] _497;
    reg [31:0] mov_src_val;
    wire [1:0] _496;
    reg [31:0] mov_data;
    wire [31:0] _545;
    wire [31:0] _546;
    wire [31:0] _650;
    wire _466;
    wire [5:0] _460;
    wire [6:0] _455;
    wire [5:0] _1490;
    wire _493;
    wire _488;
    wire _482;
    wire _479;
    wire _480;
    wire _477;
    wire _475;
    wire vdd;
    wire _63;
    reg step_q;
    wire _65;
    wire [7:0] _67;
    wire [15:0] _69;
    wire _71;
    wire _73;
    wire [25:0] _94;
    wire _99;
    wire _75;
    wire tick;
    wire _77;
    wire tick_en;
    wire _474;
    wire _476;
    wire _478;
    wire _481;
    wire _483;
    wire _489;
    wire tx_pop_refill;
    wire _491;
    wire mov_osr;
    wire _163;
    wire _485;
    wire _484;
    wire pull_nb_empty;
    wire _471;
    wire _156;
    wire _149;
    wire _157;
    wire _147;
    wire _148;
    wire _158;
    wire pull_noop;
    wire _160;
    wire _143;
    wire _142;
    wire _144;
    wire pull_try;
    wire pull_data;
    wire pull_clr;
    wire _79;
    wire _468;
    wire [5:0] _153;
    wire [4:0] _150;
    wire _152;
    wire [5:0] _155;
    wire _189;
    wire _190;
    wire autopull_hit;
    wire out_hit;
    wire out_refill_stall;
    wire _1484;
    wire _1485;
    wire _1486;
    wire [5:0] _1488;
    wire [5:0] osr_cnt_next;
    wire [5:0] _1493;
    reg [5:0] osr_cnt_q;
    wire [5:0] _80;
    wire gnd;
    wire [6:0] _454;
    wire [6:0] _456;
    wire _458;
    wire _459;
    wire [5:0] osr_cnt_after;
    wire _463;
    wire _464;
    wire _145;
    wire _453;
    wire _465;
    wire out_refill_after;
    wire _470;
    wire _473;
    wire _495;
    wire [31:0] osr_next;
    reg [31:0] osr_q;
    wire [31:0] _81;
    wire [31:0] _783;
    wire _749;
    wire [31:0] _787;
    wire _748;
    wire [31:0] _791;
    wire _747;
    wire [31:0] _795;
    wire _746;
    wire [31:0] _799;
    wire [4:0] _744;
    wire _745;
    wire [31:0] _803;
    wire [5:0] _171;
    wire [5:0] _741;
    wire _743;
    wire [31:0] _804;
    wire _167;
    wire [31:0] shift_b_out;
    wire [31:0] _83;
    wire _547;
    wire [31:0] out_data;
    wire [15:0] _1497;
    wire [2:0] _395;
    wire _434;
    wire _393;
    wire _392;
    wire _394;
    wire mov_exec;
    wire [15:0] exec_lo16;
    wire [15:0] _1500;
    wire [15:0] latch_instr_next;
    reg [15:0] latch_instr_q;
    wire [15:0] _84;
    wire [15:0] _86;
    wire [15:0] word;
    wire [27:0] _119;
    wire _120;
    wire ok;
    wire _186;
    wire _188;
    wire out_run;
    wire out_exec;
    wire exec_set;
    wire _1506;
    wire _88;
    wire _1507;
    wire _90;
    wire latch_valid_next;
    reg latch_valid_q;
    wire _91;
    wire forced_act;
    wire attempt_latch;
    wire attempt;
    wire _336;
    wire _338;
    wire jmp_taken;
    wire _391;
    wire pc_write_now;
    wire [4:0] pc_next;
    reg [4:0] pc_q;
    assign _95 = _94[25:1];
    assign _332 = 1'b0;
    assign _2 = exec_stalled_q;
    assign _329 = forced_act ? stall : _2;
    assign _330 = _90 ? gnd : _329;
    assign exec_stalled_next = _88 ? gnd : _330;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            exec_stalled_q <= gnd;
        else
            exec_stalled_q <= exec_stalled_next;
    end
    assign _451 = 2'b00;
    assign _449 = 3'b000;
    assign _427 = 4'b0000;
    assign imem_stall_base = page_chg ? _427 : _4;
    assign _423 = attempt_imem ? stall_reason_now : imem_stall_base;
    assign imem_stall_next = imem_clr ? _427 : _423;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            imem_stall_q <= _427;
        else
            imem_stall_q <= imem_stall_next;
    end
    assign _4 = imem_stall_q;
    assign _420 = 4'b0010;
    assign _418 = 4'b0001;
    assign _416 = 4'b0011;
    assign _413 = 4'b0110;
    assign _411 = 4'b0101;
    assign _410 = 4'b0100;
    always @* begin
        case (_197)
        0:
            _414 <= _410;
        1:
            _414 <= _411;
        2:
            _414 <= _413;
        default:
            _414 <= _413;
        endcase
    end
    assign _408 = 4'b0111;
    assign _409 = irq_stall ? _408 : _427;
    assign _415 = wait_stall ? _414 : _409;
    assign _417 = out_hit ? _416 : _415;
    assign _419 = pull_stall ? _418 : _417;
    assign _406 = push_stall | in_stall;
    assign stall_code = _406 ? _420 : _419;
    assign stall_reason_now = stall ? stall_code : _427;
    assign _438 = attempt_latch ? stall_reason_now : _5;
    assign latch_stall_next = clr_latch_scope ? _427 : _438;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            latch_stall_q <= _427;
        else
            latch_stall_q <= latch_stall_next;
    end
    assign _5 = latch_stall_q;
    assign _446 = _5 == _427;
    assign _447 = ~ _446;
    assign stall_reason = _447 ? _5 : _4;
    assign dbg_cnt_0 = { _427,
                         stall_reason,
                         _449,
                         _34,
                         _451,
                         _80,
                         _451,
                         _48 };
    assign _963 = ~ ok;
    assign illegal_0 = attempt & _963;
    assign _965 = push_stall | push_drop;
    assign rxstall_0 = _965 | in_stall;
    assign out_empty_stall = out_hit & _79;
    assign txstall_0 = pull_stall | out_empty_stall;
    assign rx_push_data_0 = in_push ? isr_new_in : _49;
    assign rx_push_0 = push_fire | in_push;
    assign _971 = pull_data | out_refill_stall;
    assign _972 = _971 | out_refill_after;
    assign tx_pop_0 = _972 | tx_pop_refill;
    assign _1003 = flag_idx == _449;
    assign _1004 = _980 & _1003;
    assign _999 = 3'b001;
    assign _1000 = flag_idx == _999;
    assign _1001 = _980 & _1000;
    assign _996 = 3'b010;
    assign _997 = flag_idx == _996;
    assign _998 = _980 & _997;
    assign _993 = 3'b011;
    assign _994 = flag_idx == _993;
    assign _995 = _980 & _994;
    assign _990 = 3'b100;
    assign _991 = flag_idx == _990;
    assign _992 = _980 & _991;
    assign _987 = 3'b101;
    assign _988 = flag_idx == _987;
    assign _989 = _980 & _988;
    assign _984 = 3'b110;
    assign _985 = flag_idx == _984;
    assign _986 = _980 & _985;
    assign _981 = 3'b111;
    assign _982 = flag_idx == _981;
    assign _976 = 2'b10;
    assign _977 = _197 == _976;
    assign wait_done = _196 & wait_cond;
    assign _978 = wait_done & _977;
    assign wait_irq_clr = _978 & _308;
    assign irq_clr_now = _315 & _316;
    assign _980 = irq_clr_now | wait_irq_clr;
    assign _983 = _980 & _982;
    assign irq_clr_out = { _983,
                           _986,
                           _989,
                           _992,
                           _995,
                           _998,
                           _1001,
                           _1004 };
    assign _1030 = flag_idx == _449;
    assign _1031 = irq_set_now & _1030;
    assign _1027 = flag_idx == _999;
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
    assign _1006 = ~ irq_state;
    assign irq_set_now = irq_set_form & _1006;
    assign _1010 = irq_set_now & _1009;
    assign irq_set_out = { _1010,
                           _1013,
                           _1016,
                           _1019,
                           _1022,
                           _1025,
                           _1028,
                           _1031 };
    assign _1341 = ~ ss_dir_mask;
    assign _1199 = _1198 & _24;
    assign _1200 = { _1199,
                     _1199 };
    assign _1201 = { _1200,
                     _1200 };
    assign _1202 = { _1201,
                     _1201 };
    assign _1203 = { _1202,
                     _1202 };
    assign _1204 = { _1203,
                     _1203 };
    assign _1205 = _1204 & _21;
    assign dir_eff_val = write_any ? dir_new_val : _1205;
    assign _1342 = dir_eff_val & _1341;
    assign ss_dir_val = ss_val & _1176;
    assign dir_val_out = ss_dir_val | _1342;
    assign _1344 = _1198 & _24;
    assign _1345 = { _1344,
                     _1344 };
    assign _1346 = { _1345,
                     _1345 };
    assign _1347 = { _1346,
                     _1346 };
    assign _1348 = { _1347,
                     _1347 };
    assign _1349 = { _1348,
                     _1348 };
    assign _1350 = _1349 & _23;
    assign dir_eff_mask = write_any ? dir_new_mask : _1350;
    assign ss_dir_mask = ss_mask & _1176;
    assign dir_mask_out = ss_dir_mask | dir_eff_mask;
    assign _1383 = ~ ss_lvl_mask;
    assign _1368 = 32'b00000000000000000000000000000000;
    assign _1206 = { dir_write_now,
                     dir_write_now };
    assign _1207 = { _1206,
                     _1206 };
    assign _1208 = { _1207,
                     _1207 };
    assign _1209 = { _1208,
                     _1208 };
    assign _1210 = { _1209,
                     _1209 };
    assign dir_new_val = _1210 & pin_val;
    assign _1239 = _1237[31:16];
    assign _1238 = _1237[15:0];
    assign _1240 = { _1238,
                     _1239 };
    assign _1235 = _1233[31:24];
    assign _1234 = _1233[23:0];
    assign _1236 = { _1234,
                     _1235 };
    assign _1231 = _1229[31:28];
    assign _1230 = _1229[27:0];
    assign _1232 = { _1230,
                     _1231 };
    assign _1227 = _1225[31:30];
    assign _1226 = _1225[29:0];
    assign _1228 = { _1226,
                     _1227 };
    assign _1223 = _1221[31:31];
    assign _1222 = _1221[30:0];
    assign _1224 = { _1222,
                     _1223 };
    assign _1220 = set_write ? _934 : out_data;
    assign _1221 = mov_pins ? mov_data : _1220;
    assign _1219 = _1214[0:0];
    assign _1225 = _1219 ? _1224 : _1221;
    assign _1218 = _1214[1:1];
    assign _1229 = _1218 ? _1228 : _1225;
    assign _1217 = _1214[2:2];
    assign _1233 = _1217 ? _1232 : _1229;
    assign _1216 = _1214[3:3];
    assign _1237 = _1216 ? _1236 : _1233;
    assign _1215 = _1214[4:4];
    assign _1241 = _1215 ? _1240 : _1237;
    assign pin_val = _1241 & pin_mask;
    assign _1359 = { lvl_write_now,
                     lvl_write_now };
    assign _1360 = { _1359,
                     _1359 };
    assign _1361 = { _1360,
                     _1360 };
    assign _1362 = { _1361,
                     _1361 };
    assign _1363 = { _1362,
                     _1362 };
    assign lvl_new_val = _1363 & pin_val;
    assign _1365 = dir_write_now ? dir_new_val : lvl_new_val;
    assign _1366 = write_any ? _1365 : _21;
    assign _1367 = _88 ? _1368 : _1366;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            sticky_val_q <= _1368;
        else
            sticky_val_q <= _1367;
    end
    assign _21 = sticky_val_q;
    assign _1372 = ~ _24;
    assign _1373 = _1198 & _1372;
    assign _1374 = { _1373,
                     _1373 };
    assign _1375 = { _1374,
                     _1374 };
    assign _1376 = { _1375,
                     _1375 };
    assign _1377 = { _1376,
                     _1376 };
    assign _1378 = { _1377,
                     _1377 };
    assign _1379 = _1378 & _21;
    assign lvl_eff_val = write_any ? lvl_new_val : _1379;
    assign _1384 = lvl_eff_val & _1383;
    assign _1370 = ~ _1176;
    assign _1059 = _1057[31:16];
    assign _1058 = _1057[15:0];
    assign _1060 = { _1058,
                     _1059 };
    assign _1055 = _1053[31:24];
    assign _1054 = _1053[23:0];
    assign _1056 = { _1054,
                     _1055 };
    assign _1051 = _1049[31:28];
    assign _1050 = _1049[27:0];
    assign _1052 = { _1050,
                     _1051 };
    assign _1047 = _1045[31:30];
    assign _1046 = _1045[29:0];
    assign _1048 = { _1046,
                     _1047 };
    assign _1043 = _1041[31:31];
    assign _1042 = _1041[30:0];
    assign _1044 = { _1042,
                     _1043 };
    assign _1040 = _119[16:12];
    assign _1039 = 27'b000000000000000000000000000;
    assign _1041 = { _1039,
                     _1040 };
    assign _1038 = _1033[0:0];
    assign _1045 = _1038 ? _1044 : _1041;
    assign _1037 = _1033[1:1];
    assign _1049 = _1037 ? _1048 : _1045;
    assign _1036 = _1033[2:2];
    assign _1053 = _1036 ? _1052 : _1049;
    assign _1035 = _1033[3:3];
    assign _1057 = _1035 ? _1056 : _1053;
    assign _1034 = _1033[4:4];
    assign _1061 = _1034 ? _1060 : _1057;
    assign ss_val = _1061 & ss_mask;
    assign ss_lvl_val = ss_val & _1370;
    assign lvl_val_out = ss_lvl_val | _1384;
    assign _1351 = { dir_write_now,
                     dir_write_now };
    assign _1352 = { _1351,
                     _1351 };
    assign _1353 = { _1352,
                     _1352 };
    assign _1354 = { _1353,
                     _1353 };
    assign _1355 = { _1354,
                     _1354 };
    assign dir_new_mask = _1355 & pin_mask;
    assign _1334 = _1332[31:16];
    assign _1333 = _1332[15:0];
    assign _1335 = { _1333,
                     _1334 };
    assign _1330 = _1328[31:24];
    assign _1329 = _1328[23:0];
    assign _1331 = { _1329,
                     _1330 };
    assign _1326 = _1324[31:28];
    assign _1325 = _1324[27:0];
    assign _1327 = { _1325,
                     _1326 };
    assign _1322 = _1320[31:30];
    assign _1321 = _1320[29:0];
    assign _1323 = { _1321,
                     _1322 };
    assign _1318 = _1316[31:31];
    assign _1317 = _1316[30:0];
    assign _1319 = { _1317,
                     _1318 };
    assign _1314 = 6'b000000;
    assign _1315 = _1314 < _1252;
    assign _1312 = 6'b000001;
    assign _1313 = _1312 < _1252;
    assign _1310 = 6'b000010;
    assign _1311 = _1310 < _1252;
    assign _1308 = 6'b000011;
    assign _1309 = _1308 < _1252;
    assign _1306 = 6'b000100;
    assign _1307 = _1306 < _1252;
    assign _1304 = 6'b000101;
    assign _1305 = _1304 < _1252;
    assign _1302 = 6'b000110;
    assign _1303 = _1302 < _1252;
    assign _1300 = 6'b000111;
    assign _1301 = _1300 < _1252;
    assign _1298 = 6'b001000;
    assign _1299 = _1298 < _1252;
    assign _1296 = 6'b001001;
    assign _1297 = _1296 < _1252;
    assign _1294 = 6'b001010;
    assign _1295 = _1294 < _1252;
    assign _1292 = 6'b001011;
    assign _1293 = _1292 < _1252;
    assign _1290 = 6'b001100;
    assign _1291 = _1290 < _1252;
    assign _1288 = 6'b001101;
    assign _1289 = _1288 < _1252;
    assign _1286 = 6'b001110;
    assign _1287 = _1286 < _1252;
    assign _1284 = 6'b001111;
    assign _1285 = _1284 < _1252;
    assign _1282 = 6'b010000;
    assign _1283 = _1282 < _1252;
    assign _1280 = 6'b010001;
    assign _1281 = _1280 < _1252;
    assign _1278 = 6'b010010;
    assign _1279 = _1278 < _1252;
    assign _1276 = 6'b010011;
    assign _1277 = _1276 < _1252;
    assign _1274 = 6'b010100;
    assign _1275 = _1274 < _1252;
    assign _1272 = 6'b010101;
    assign _1273 = _1272 < _1252;
    assign _1270 = 6'b010110;
    assign _1271 = _1270 < _1252;
    assign _1268 = 6'b010111;
    assign _1269 = _1268 < _1252;
    assign _1266 = 6'b011000;
    assign _1267 = _1266 < _1252;
    assign _1264 = 6'b011001;
    assign _1265 = _1264 < _1252;
    assign _1262 = 6'b011010;
    assign _1263 = _1262 < _1252;
    assign _1260 = 6'b011011;
    assign _1261 = _1260 < _1252;
    assign _1258 = 6'b011100;
    assign _1259 = _1258 < _1252;
    assign _1256 = 6'b011101;
    assign _1257 = _1256 < _1252;
    assign _1254 = 6'b011110;
    assign _1255 = _1254 < _1252;
    assign _1250 = _61[28:26];
    assign _1251 = { _449,
                     _1250 };
    assign _1248 = _61[25:20];
    assign _1252 = set_write ? _1251 : _1248;
    assign _1247 = 6'b011111;
    assign _1253 = _1247 < _1252;
    assign _1316 = { _1253,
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
                     _1295,
                     _1297,
                     _1299,
                     _1301,
                     _1303,
                     _1305,
                     _1307,
                     _1309,
                     _1311,
                     _1313,
                     _1315 };
    assign _1246 = _1214[0:0];
    assign _1320 = _1246 ? _1319 : _1316;
    assign _1245 = _1214[1:1];
    assign _1324 = _1245 ? _1323 : _1320;
    assign _1244 = _1214[2:2];
    assign _1328 = _1244 ? _1327 : _1324;
    assign _1243 = _1214[3:3];
    assign _1332 = _1243 ? _1331 : _1328;
    assign _1213 = _61[9:5];
    assign _1212 = _61[4:0];
    assign set_write = set_pins | set_dirs;
    assign _1214 = set_write ? _1213 : _1212;
    assign _1242 = _1214[4:4];
    assign pin_mask = _1242 ? _1335 : _1332;
    assign _1386 = { lvl_write_now,
                     lvl_write_now };
    assign _1387 = { _1386,
                     _1386 };
    assign _1388 = { _1387,
                     _1387 };
    assign _1389 = { _1388,
                     _1388 };
    assign _1390 = { _1389,
                     _1389 };
    assign lvl_new_mask = _1390 & pin_mask;
    assign _1392 = dir_write_now ? dir_new_mask : lvl_new_mask;
    assign _1393 = write_any ? _1392 : _23;
    assign _1394 = _88 ? _1368 : _1393;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            sticky_mask_q <= _1368;
        else
            sticky_mask_q <= _1394;
    end
    assign _23 = sticky_mask_q;
    assign _1397 = write_any ? dir_write_now : _24;
    assign _1398 = _88 ? gnd : _1397;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            sticky_isdir_q <= gnd;
        else
            sticky_isdir_q <= _1398;
    end
    assign _24 = sticky_isdir_q;
    assign _1409 = ~ _24;
    assign _1197 = _55[17:17];
    assign _1198 = _1197 & _77;
    assign _1410 = _1198 & _1409;
    assign _1411 = { _1410,
                     _1410 };
    assign _1412 = { _1411,
                     _1411 };
    assign _1413 = { _1412,
                     _1412 };
    assign _1414 = { _1413,
                     _1413 };
    assign _1415 = { _1414,
                     _1414 };
    assign _1416 = _1415 & _23;
    assign _1193 = _928 == _990;
    assign set_dirs = _927 & _1193;
    assign _1190 = _387 == _990;
    assign out_dirs = out_run & _1190;
    assign dir_write_now = out_dirs | set_dirs;
    assign _1186 = _928 == _449;
    assign set_pins = _927 & _1186;
    assign _1182 = _395 == _449;
    assign mov_pins = _394 & _1182;
    assign _1179 = _387 == _449;
    assign out_pins = out_run & _1179;
    assign _1184 = out_pins | mov_pins;
    assign lvl_write_now = _1184 | set_pins;
    assign write_any = lvl_write_now | dir_write_now;
    assign lvl_eff_mask = write_any ? lvl_new_mask : _1416;
    assign _1171 = _55[29:29];
    assign _1172 = { _1171,
                     _1171 };
    assign _1173 = { _1172,
                     _1172 };
    assign _1174 = { _1173,
                     _1173 };
    assign _1175 = { _1174,
                     _1174 };
    assign _1176 = { _1175,
                     _1175 };
    assign _1381 = ~ _1176;
    assign _1162 = _119[11:11];
    assign _1401 = attempt_latch ? stall : _25;
    assign latch_ss_next = clr_latch_scope ? gnd : _1401;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            latch_ss_q <= gnd;
        else
            latch_ss_q <= latch_ss_next;
    end
    assign _25 = latch_ss_q;
    assign _1157 = ~ page_chg;
    assign _1405 = attempt_imem ? stall : imem_ss_base;
    assign imem_ss_next = imem_clr ? gnd : _1405;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            imem_ss_q <= gnd;
        else
            imem_ss_q <= imem_ss_next;
    end
    assign _26 = imem_ss_q;
    assign imem_ss_base = _26 & _1157;
    assign ss_flag = _91 ? _25 : imem_ss_base;
    assign _1160 = ~ ss_flag;
    assign _1161 = attempt & _1160;
    assign ss_apply = _1161 & _1162;
    assign _1164 = { ss_apply,
                     ss_apply };
    assign _1165 = { _1164,
                     _1164 };
    assign _1166 = { _1165,
                     _1165 };
    assign _1167 = { _1166,
                     _1166 };
    assign _1168 = { _1167,
                     _1167 };
    assign _1154 = _1152[31:16];
    assign _1153 = _1152[15:0];
    assign _1155 = { _1153,
                     _1154 };
    assign _1150 = _1148[31:24];
    assign _1149 = _1148[23:0];
    assign _1151 = { _1149,
                     _1150 };
    assign _1146 = _1144[31:28];
    assign _1145 = _1144[27:0];
    assign _1147 = { _1145,
                     _1146 };
    assign _1142 = _1140[31:30];
    assign _1141 = _1140[29:0];
    assign _1143 = { _1141,
                     _1142 };
    assign _1138 = _1136[31:31];
    assign _1137 = _1136[30:0];
    assign _1139 = { _1137,
                     _1138 };
    assign _1135 = _1314 < ss_nbits;
    assign _1133 = _1312 < ss_nbits;
    assign _1131 = _1310 < ss_nbits;
    assign _1129 = _1308 < ss_nbits;
    assign _1127 = _1306 < ss_nbits;
    assign _1125 = _1304 < ss_nbits;
    assign _1123 = _1302 < ss_nbits;
    assign _1121 = _1300 < ss_nbits;
    assign _1119 = _1298 < ss_nbits;
    assign _1117 = _1296 < ss_nbits;
    assign _1115 = _1294 < ss_nbits;
    assign _1113 = _1292 < ss_nbits;
    assign _1111 = _1290 < ss_nbits;
    assign _1109 = _1288 < ss_nbits;
    assign _1107 = _1286 < ss_nbits;
    assign _1105 = _1284 < ss_nbits;
    assign _1103 = _1282 < ss_nbits;
    assign _1101 = _1280 < ss_nbits;
    assign _1099 = _1278 < ss_nbits;
    assign _1097 = _1276 < ss_nbits;
    assign _1095 = _1274 < ss_nbits;
    assign _1093 = _1272 < ss_nbits;
    assign _1091 = _1270 < ss_nbits;
    assign _1089 = _1268 < ss_nbits;
    assign _1087 = _1266 < ss_nbits;
    assign _1085 = _1264 < ss_nbits;
    assign _1083 = _1262 < ss_nbits;
    assign _1081 = _1260 < ss_nbits;
    assign _1079 = _1258 < ss_nbits;
    assign _1077 = _1256 < ss_nbits;
    assign _1075 = _1254 < ss_nbits;
    assign _1070 = 5'b00000;
    assign _1071 = { _1070,
                     _117 };
    assign _1069 = { _449,
                     _116 };
    assign ss_nbits = _1069 - _1071;
    assign _1073 = _1247 < ss_nbits;
    assign _1136 = { _1073,
                     _1075,
                     _1077,
                     _1079,
                     _1081,
                     _1083,
                     _1085,
                     _1087,
                     _1089,
                     _1091,
                     _1093,
                     _1095,
                     _1097,
                     _1099,
                     _1101,
                     _1103,
                     _1105,
                     _1107,
                     _1109,
                     _1111,
                     _1113,
                     _1115,
                     _1117,
                     _1119,
                     _1121,
                     _1123,
                     _1125,
                     _1127,
                     _1129,
                     _1131,
                     _1133,
                     _1135 };
    assign _1066 = _1033[0:0];
    assign _1140 = _1066 ? _1139 : _1136;
    assign _1065 = _1033[1:1];
    assign _1144 = _1065 ? _1143 : _1140;
    assign _1064 = _1033[2:2];
    assign _1148 = _1064 ? _1147 : _1144;
    assign _1063 = _1033[3:3];
    assign _1152 = _1063 ? _1151 : _1148;
    assign _1033 = _61[14:10];
    assign _1062 = _1033[4:4];
    assign _1156 = _1062 ? _1155 : _1152;
    assign ss_mask = _1156 & _1168;
    assign ss_lvl_mask = ss_mask & _1381;
    assign lvl_mask_out = ss_lvl_mask | lvl_eff_mask;
    assign _1431 = word[4:0];
    assign _1429 = out_data[4:0];
    assign _1428 = mov_data[4:0];
    assign _1430 = out_pc ? _1429 : _1428;
    assign pc_target = jmp_taken ? _1431 : _1430;
    assign _1425 = _55[11:7];
    assign _1423 = 5'b00001;
    assign _1424 = _28 + _1423;
    assign _1421 = _55[16:12];
    assign _1422 = _28 == _1421;
    assign pc_adv = _1422 ? _1425 : _1424;
    assign _28 = pc_q;
    assign _1419 = ~ stall;
    assign imem_done = attempt_imem & _1419;
    assign _1427 = imem_done ? pc_adv : _28;
    assign _397 = _395 == _987;
    assign mov_pc = _394 & _397;
    assign _389 = _387 == _987;
    assign out_pc = out_run & _389;
    assign _382 = _80 < _155;
    assign _380 = _59[31:31];
    assign _379 = _59[30:30];
    assign _378 = _59[29:29];
    assign _377 = _59[28:28];
    assign _376 = _59[27:27];
    assign _375 = _59[26:26];
    assign _374 = _59[25:25];
    assign _373 = _59[24:24];
    assign _372 = _59[23:23];
    assign _371 = _59[22:22];
    assign _370 = _59[21:21];
    assign _369 = _59[20:20];
    assign _368 = _59[19:19];
    assign _367 = _59[18:18];
    assign _366 = _59[17:17];
    assign _365 = _59[16:16];
    assign _364 = _59[15:15];
    assign _363 = _59[14:14];
    assign _362 = _59[13:13];
    assign _361 = _59[12:12];
    assign _360 = _59[11:11];
    assign _359 = _59[10:10];
    assign _358 = _59[9:9];
    assign _357 = _59[8:8];
    assign _356 = _59[7:7];
    assign _355 = _59[6:6];
    assign _354 = _59[5:5];
    assign _353 = _59[4:4];
    assign _352 = _59[3:3];
    assign _351 = _59[2:2];
    assign _350 = _59[1:1];
    assign _349 = _59[0:0];
    assign _348 = _55[28:24];
    always @* begin
        case (_348)
        0:
            _381 <= _349;
        1:
            _381 <= _350;
        2:
            _381 <= _351;
        3:
            _381 <= _352;
        4:
            _381 <= _353;
        5:
            _381 <= _354;
        6:
            _381 <= _355;
        7:
            _381 <= _356;
        8:
            _381 <= _357;
        9:
            _381 <= _358;
        10:
            _381 <= _359;
        11:
            _381 <= _360;
        12:
            _381 <= _361;
        13:
            _381 <= _362;
        14:
            _381 <= _363;
        15:
            _381 <= _364;
        16:
            _381 <= _365;
        17:
            _381 <= _366;
        18:
            _381 <= _367;
        19:
            _381 <= _368;
        20:
            _381 <= _369;
        21:
            _381 <= _370;
        22:
            _381 <= _371;
        23:
            _381 <= _372;
        24:
            _381 <= _373;
        25:
            _381 <= _374;
        26:
            _381 <= _375;
        27:
            _381 <= _376;
        28:
            _381 <= _377;
        29:
            _381 <= _378;
        30:
            _381 <= _379;
        default:
            _381 <= _380;
        endcase
    end
    assign _346 = _57 == _56;
    assign _347 = ~ _346;
    assign _345 = ~ _344;
    assign _344 = _56 == _1368;
    assign _342 = ~ _341;
    assign _341 = _57 == _1368;
    always @* begin
        case (_339)
        0:
            jmp_cond_val <= vdd;
        1:
            jmp_cond_val <= _341;
        2:
            jmp_cond_val <= _342;
        3:
            jmp_cond_val <= _344;
        4:
            jmp_cond_val <= _345;
        5:
            jmp_cond_val <= _347;
        6:
            jmp_cond_val <= _381;
        default:
            jmp_cond_val <= _382;
        endcase
    end
    assign _337 = _119[1:1];
    assign _97 = ~ _29;
    assign _98 = _91 & _97;
    assign _106 = _98 & tick_en;
    assign _109 = _106 & delay_zero;
    assign _1437 = exec_set ? gnd : _29;
    assign latch_forced_next = _90 ? vdd : _1437;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            latch_forced_q <= gnd;
        else
            latch_forced_q <= latch_forced_next;
    end
    assign _29 = latch_forced_q;
    assign _1441 = attempt_latch ? irq_stall : _30;
    assign _429 = _88 | _90;
    assign clr_latch_scope = _429 | exec_set;
    assign latch_irqw_next = clr_latch_scope ? gnd : _1441;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            latch_irqw_q <= gnd;
        else
            latch_irqw_q <= latch_irqw_next;
    end
    assign _30 = latch_irqw_q;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            page_prev_q <= gnd;
        else
            page_prev_q <= _33;
    end
    assign _31 = page_prev_q;
    assign _33 = page;
    assign page_chg = _33 ^ _31;
    assign _322 = ~ page_chg;
    assign _1461 = _34 - _1423;
    assign _1456 = _119[21:17];
    assign exec_form = out_exec | mov_exec;
    assign _1458 = exec_form ? _1070 : _1456;
    assign _1453 = ~ forced_act;
    assign _1451 = ~ stall;
    assign complete = attempt & _1451;
    assign _1454 = complete & _1453;
    assign _1459 = _1454 ? _1458 : _34;
    assign _1449 = ~ delay_zero;
    assign _1447 = ~ forced_act;
    assign _1448 = tick_en & _1447;
    assign dec_now = _1448 & _1449;
    assign delay_next = dec_now ? _1461 : _1459;
    assign _1464 = _88 ? _1070 : delay_next;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            delay_q <= _1070;
        else
            delay_q <= _1464;
    end
    assign _34 = delay_q;
    assign delay_zero = _34 == _1070;
    assign _111 = ~ _91;
    assign _112 = _111 & tick_en;
    assign attempt_imem = _112 & delay_zero;
    assign _1468 = attempt_imem ? irq_stall : imem_irqw_base;
    assign _36 = imem_abandon;
    assign pc_write_latch = latch_done & pc_write_now;
    assign _401 = _88 | pc_write_latch;
    assign imem_clr = _401 | _36;
    assign imem_irqw_next = imem_clr ? gnd : _1468;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            imem_irqw_q <= gnd;
        else
            imem_irqw_q <= imem_irqw_next;
    end
    assign _37 = imem_irqw_q;
    assign imem_irqw_base = _37 & _322;
    assign irq_state = _91 ? _30 : imem_irqw_base;
    assign _325 = ~ irq_state;
    assign _326 = _325 | flag_val;
    assign _319 = word[5:5];
    assign _316 = word[6:6];
    assign _317 = ~ _316;
    assign _314 = _119[8:8];
    assign _313 = attempt & ok;
    assign _315 = _313 & _314;
    assign irq_set_form = _315 & _317;
    assign irqw_form = irq_set_form & _319;
    assign irq_stall = irqw_form & _326;
    assign _308 = word[7:7];
    assign _305 = _39[7:7];
    assign _304 = _39[6:6];
    assign _303 = _39[5:5];
    assign _302 = _39[4:4];
    assign _301 = _39[3:3];
    assign _300 = _39[2:2];
    assign _299 = _39[1:1];
    assign _39 = irq_q;
    assign _298 = _39[0:0];
    assign _41 = sm_num;
    assign _294 = _292[1:0];
    assign _295 = _294 + _41;
    assign _293 = _292[2:2];
    assign _296 = { _293,
                    _295 };
    assign _292 = word[2:0];
    assign _291 = word[4:4];
    assign flag_idx = _291 ? _296 : _292;
    always @* begin
        case (flag_idx)
        0:
            flag_val <= _298;
        1:
            flag_val <= _299;
        2:
            flag_val <= _300;
        3:
            flag_val <= _301;
        4:
            flag_val <= _302;
        5:
            flag_val <= _303;
        6:
            flag_val <= _304;
        default:
            flag_val <= _305;
        endcase
    end
    assign _289 = _257[31:31];
    assign _288 = _257[30:30];
    assign _287 = _257[29:29];
    assign _286 = _257[28:28];
    assign _285 = _257[27:27];
    assign _284 = _257[26:26];
    assign _283 = _257[25:25];
    assign _282 = _257[24:24];
    assign _281 = _257[23:23];
    assign _280 = _257[22:22];
    assign _279 = _257[21:21];
    assign _278 = _257[20:20];
    assign _277 = _257[19:19];
    assign _276 = _257[18:18];
    assign _275 = _257[17:17];
    assign _274 = _257[16:16];
    assign _273 = _257[15:15];
    assign _272 = _257[14:14];
    assign _271 = _257[13:13];
    assign _270 = _257[12:12];
    assign _269 = _257[11:11];
    assign _268 = _257[10:10];
    assign _267 = _257[9:9];
    assign _266 = _257[8:8];
    assign _265 = _257[7:7];
    assign _264 = _257[6:6];
    assign _263 = _257[5:5];
    assign _262 = _257[4:4];
    assign _261 = _257[3:3];
    assign _260 = _257[2:2];
    assign _259 = _257[1:1];
    assign _258 = _257[0:0];
    always @* begin
        case (_198)
        0:
            _290 <= _258;
        1:
            _290 <= _259;
        2:
            _290 <= _260;
        3:
            _290 <= _261;
        4:
            _290 <= _262;
        5:
            _290 <= _263;
        6:
            _290 <= _264;
        7:
            _290 <= _265;
        8:
            _290 <= _266;
        9:
            _290 <= _267;
        10:
            _290 <= _268;
        11:
            _290 <= _269;
        12:
            _290 <= _270;
        13:
            _290 <= _271;
        14:
            _290 <= _272;
        15:
            _290 <= _273;
        16:
            _290 <= _274;
        17:
            _290 <= _275;
        18:
            _290 <= _276;
        19:
            _290 <= _277;
        20:
            _290 <= _278;
        21:
            _290 <= _279;
        22:
            _290 <= _280;
        23:
            _290 <= _281;
        24:
            _290 <= _282;
        25:
            _290 <= _283;
        26:
            _290 <= _284;
        27:
            _290 <= _285;
        28:
            _290 <= _286;
        29:
            _290 <= _287;
        30:
            _290 <= _288;
        default:
            _290 <= _289;
        endcase
    end
    assign _230 = _59[31:31];
    assign _229 = _59[30:30];
    assign _228 = _59[29:29];
    assign _227 = _59[28:28];
    assign _226 = _59[27:27];
    assign _225 = _59[26:26];
    assign _224 = _59[25:25];
    assign _223 = _59[24:24];
    assign _222 = _59[23:23];
    assign _221 = _59[22:22];
    assign _220 = _59[21:21];
    assign _219 = _59[20:20];
    assign _218 = _59[19:19];
    assign _217 = _59[18:18];
    assign _216 = _59[17:17];
    assign _215 = _59[16:16];
    assign _214 = _59[15:15];
    assign _213 = _59[14:14];
    assign _212 = _59[13:13];
    assign _211 = _59[12:12];
    assign _210 = _59[11:11];
    assign _209 = _59[10:10];
    assign _208 = _59[9:9];
    assign _207 = _59[8:8];
    assign _206 = _59[7:7];
    assign _205 = _59[6:6];
    assign _204 = _59[5:5];
    assign _203 = _59[4:4];
    assign _202 = _59[3:3];
    assign _201 = _59[2:2];
    assign _200 = _59[1:1];
    assign _199 = _59[0:0];
    assign _198 = word[4:0];
    always @* begin
        case (_198)
        0:
            _231 <= _199;
        1:
            _231 <= _200;
        2:
            _231 <= _201;
        3:
            _231 <= _202;
        4:
            _231 <= _203;
        5:
            _231 <= _204;
        6:
            _231 <= _205;
        7:
            _231 <= _206;
        8:
            _231 <= _207;
        9:
            _231 <= _208;
        10:
            _231 <= _209;
        11:
            _231 <= _210;
        12:
            _231 <= _211;
        13:
            _231 <= _212;
        14:
            _231 <= _213;
        15:
            _231 <= _214;
        16:
            _231 <= _215;
        17:
            _231 <= _216;
        18:
            _231 <= _217;
        19:
            _231 <= _218;
        20:
            _231 <= _219;
        21:
            _231 <= _220;
        22:
            _231 <= _221;
        23:
            _231 <= _222;
        24:
            _231 <= _223;
        25:
            _231 <= _224;
        26:
            _231 <= _225;
        27:
            _231 <= _226;
        28:
            _231 <= _227;
        29:
            _231 <= _228;
        30:
            _231 <= _229;
        default:
            _231 <= _230;
        endcase
    end
    assign _197 = word[6:5];
    always @* begin
        case (_197)
        0:
            wait_bit <= _231;
        1:
            wait_bit <= _290;
        2:
            wait_bit <= flag_val;
        default:
            wait_bit <= vdd;
        endcase
    end
    assign wait_cond = wait_bit == _308;
    assign _310 = ~ wait_cond;
    assign _195 = _119[2:2];
    assign _194 = attempt & ok;
    assign _196 = _194 & _195;
    assign wait_stall = _196 & _310;
    assign _183 = _168 & in_thr_hit;
    assign in_stall = _183 & _47;
    assign _162 = pull_try & _79;
    assign pull_stall = _162 & _163;
    assign _140 = push_try & _139;
    assign push_stall = _140 & _47;
    assign _165 = push_stall | pull_stall;
    assign _185 = _165 | in_stall;
    assign _193 = _185 | out_hit;
    assign _312 = _193 | wait_stall;
    assign stall = _312 | irq_stall;
    assign _334 = ~ stall;
    assign latch_done = attempt_latch & _334;
    assign _1505 = latch_done ? gnd : _91;
    assign _431 = _387 == _981;
    assign _385 = ~ autopull_hit;
    assign _187 = _119[4:4];
    assign _121 = _119[10:10];
    assign _122 = ~ _121;
    assign _117 = _55[30:30];
    assign _116 = _61[31:29];
    assign _1503 = 16'b0000000000000000;
    assign _43 = instr_data;
    assign _1498 = mov_data[15:0];
    assign _906 = _1314 < _171;
    assign _904 = _1312 < _171;
    assign _902 = _1310 < _171;
    assign _900 = _1308 < _171;
    assign _898 = _1306 < _171;
    assign _896 = _1304 < _171;
    assign _894 = _1302 < _171;
    assign _892 = _1300 < _171;
    assign _890 = _1298 < _171;
    assign _888 = _1296 < _171;
    assign _886 = _1294 < _171;
    assign _884 = _1292 < _171;
    assign _882 = _1290 < _171;
    assign _880 = _1288 < _171;
    assign _878 = _1286 < _171;
    assign _876 = _1284 < _171;
    assign _874 = _1282 < _171;
    assign _872 = _1280 < _171;
    assign _870 = _1278 < _171;
    assign _868 = _1276 < _171;
    assign _866 = _1274 < _171;
    assign _864 = _1272 < _171;
    assign _862 = _1270 < _171;
    assign _860 = _1268 < _171;
    assign _858 = _1266 < _171;
    assign _856 = _1264 < _171;
    assign _854 = _1262 < _171;
    assign _852 = _1260 < _171;
    assign _850 = _1258 < _171;
    assign _848 = _1256 < _171;
    assign _846 = _1254 < _171;
    assign _844 = _1247 < _171;
    assign _907 = { _844,
                    _846,
                    _848,
                    _850,
                    _852,
                    _854,
                    _856,
                    _858,
                    _860,
                    _862,
                    _864,
                    _866,
                    _868,
                    _870,
                    _872,
                    _874,
                    _876,
                    _878,
                    _880,
                    _882,
                    _884,
                    _886,
                    _888,
                    _890,
                    _892,
                    _894,
                    _896,
                    _898,
                    _900,
                    _902,
                    _904,
                    _906 };
    assign _908 = _81 & _907;
    assign _836 = _804[31:31];
    assign _835 = _804[30:30];
    assign _834 = _804[29:29];
    assign _833 = _804[28:28];
    assign _832 = _804[27:27];
    assign _831 = _804[26:26];
    assign _830 = _804[25:25];
    assign _829 = _804[24:24];
    assign _828 = _804[23:23];
    assign _827 = _804[22:22];
    assign _826 = _804[21:21];
    assign _825 = _804[20:20];
    assign _824 = _804[19:19];
    assign _823 = _804[18:18];
    assign _822 = _804[17:17];
    assign _821 = _804[16:16];
    assign _820 = _804[15:15];
    assign _819 = _804[14:14];
    assign _818 = _804[13:13];
    assign _817 = _804[12:12];
    assign _816 = _804[11:11];
    assign _815 = _804[10:10];
    assign _814 = _804[9:9];
    assign _813 = _804[8:8];
    assign _812 = _804[7:7];
    assign _811 = _804[6:6];
    assign _810 = _804[5:5];
    assign _809 = _804[4:4];
    assign _808 = _804[3:3];
    assign _807 = _804[2:2];
    assign _806 = _804[1:1];
    assign _805 = _804[0:0];
    assign _837 = { _805,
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
                    _828,
                    _829,
                    _830,
                    _831,
                    _832,
                    _833,
                    _834,
                    _835,
                    _836 };
    assign _801 = _799[31:16];
    assign _802 = { _1503,
                    _801 };
    assign _797 = _795[31:8];
    assign _796 = 8'b00000000;
    assign _798 = { _796,
                    _797 };
    assign _793 = _791[31:4];
    assign _794 = { _427,
                    _793 };
    assign _789 = _787[31:2];
    assign _790 = { _451,
                    _789 };
    assign _785 = _783[31:1];
    assign _786 = { _332,
                    _785 };
    assign _781 = in_data[31:31];
    assign _780 = in_data[30:30];
    assign _779 = in_data[29:29];
    assign _778 = in_data[28:28];
    assign _777 = in_data[27:27];
    assign _776 = in_data[26:26];
    assign _775 = in_data[25:25];
    assign _774 = in_data[24:24];
    assign _773 = in_data[23:23];
    assign _772 = in_data[22:22];
    assign _771 = in_data[21:21];
    assign _770 = in_data[20:20];
    assign _769 = in_data[19:19];
    assign _768 = in_data[18:18];
    assign _767 = in_data[17:17];
    assign _766 = in_data[16:16];
    assign _765 = in_data[15:15];
    assign _764 = in_data[14:14];
    assign _763 = in_data[13:13];
    assign _762 = in_data[12:12];
    assign _761 = in_data[11:11];
    assign _760 = in_data[10:10];
    assign _759 = in_data[9:9];
    assign _758 = in_data[8:8];
    assign _757 = in_data[7:7];
    assign _756 = in_data[6:6];
    assign _755 = in_data[5:5];
    assign _754 = in_data[4:4];
    assign _753 = in_data[3:3];
    assign _752 = in_data[2:2];
    assign _751 = in_data[1:1];
    assign _750 = in_data[0:0];
    assign _782 = { _750,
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
                    _780,
                    _781 };
    assign _45 = tx_head;
    assign _542 = mov_src_val[31:31];
    assign _541 = mov_src_val[30:30];
    assign _540 = mov_src_val[29:29];
    assign _539 = mov_src_val[28:28];
    assign _538 = mov_src_val[27:27];
    assign _537 = mov_src_val[26:26];
    assign _536 = mov_src_val[25:25];
    assign _535 = mov_src_val[24:24];
    assign _534 = mov_src_val[23:23];
    assign _533 = mov_src_val[22:22];
    assign _532 = mov_src_val[21:21];
    assign _531 = mov_src_val[20:20];
    assign _530 = mov_src_val[19:19];
    assign _529 = mov_src_val[18:18];
    assign _528 = mov_src_val[17:17];
    assign _527 = mov_src_val[16:16];
    assign _526 = mov_src_val[15:15];
    assign _525 = mov_src_val[14:14];
    assign _524 = mov_src_val[13:13];
    assign _523 = mov_src_val[12:12];
    assign _522 = mov_src_val[11:11];
    assign _521 = mov_src_val[10:10];
    assign _520 = mov_src_val[9:9];
    assign _519 = mov_src_val[8:8];
    assign _518 = mov_src_val[7:7];
    assign _517 = mov_src_val[6:6];
    assign _516 = mov_src_val[5:5];
    assign _515 = mov_src_val[4:4];
    assign _514 = mov_src_val[3:3];
    assign _513 = mov_src_val[2:2];
    assign _512 = mov_src_val[1:1];
    assign _511 = mov_src_val[0:0];
    assign _543 = { _511,
                    _512,
                    _513,
                    _514,
                    _515,
                    _516,
                    _517,
                    _518,
                    _519,
                    _520,
                    _521,
                    _522,
                    _523,
                    _524,
                    _525,
                    _526,
                    _527,
                    _528,
                    _529,
                    _530,
                    _531,
                    _532,
                    _533,
                    _534,
                    _535,
                    _536,
                    _537,
                    _538,
                    _539,
                    _540,
                    _541,
                    _542 };
    assign _510 = ~ mov_src_val;
    assign _737 = _1314 < _171;
    assign _735 = _1312 < _171;
    assign _733 = _1310 < _171;
    assign _731 = _1308 < _171;
    assign _729 = _1306 < _171;
    assign _727 = _1304 < _171;
    assign _725 = _1302 < _171;
    assign _723 = _1300 < _171;
    assign _721 = _1298 < _171;
    assign _719 = _1296 < _171;
    assign _717 = _1294 < _171;
    assign _715 = _1292 < _171;
    assign _713 = _1290 < _171;
    assign _711 = _1288 < _171;
    assign _709 = _1286 < _171;
    assign _707 = _1284 < _171;
    assign _705 = _1282 < _171;
    assign _703 = _1280 < _171;
    assign _701 = _1278 < _171;
    assign _699 = _1276 < _171;
    assign _697 = _1274 < _171;
    assign _695 = _1272 < _171;
    assign _693 = _1270 < _171;
    assign _691 = _1268 < _171;
    assign _689 = _1266 < _171;
    assign _687 = _1264 < _171;
    assign _685 = _1262 < _171;
    assign _683 = _1260 < _171;
    assign _681 = _1258 < _171;
    assign _679 = _1256 < _171;
    assign _677 = _1254 < _171;
    assign _675 = _1247 < _171;
    assign _738 = { _675,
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
                    _721,
                    _723,
                    _725,
                    _727,
                    _729,
                    _731,
                    _733,
                    _735,
                    _737 };
    assign _672 = word[7:5];
    always @* begin
        case (_672)
        0:
            _673 <= _257;
        1:
            _673 <= _57;
        2:
            _673 <= _56;
        3:
            _673 <= _1368;
        4:
            _673 <= _1368;
        5:
            _673 <= _1368;
        6:
            _673 <= _49;
        default:
            _673 <= _81;
        endcase
    end
    assign in_data = _673 & _738;
    assign _839 = _549 ? shift_b_out : in_data;
    assign _647 = _615[31:31];
    assign _646 = _615[30:30];
    assign _645 = _615[29:29];
    assign _644 = _615[28:28];
    assign _643 = _615[27:27];
    assign _642 = _615[26:26];
    assign _641 = _615[25:25];
    assign _640 = _615[24:24];
    assign _639 = _615[23:23];
    assign _638 = _615[22:22];
    assign _637 = _615[21:21];
    assign _636 = _615[20:20];
    assign _635 = _615[19:19];
    assign _634 = _615[18:18];
    assign _633 = _615[17:17];
    assign _632 = _615[16:16];
    assign _631 = _615[15:15];
    assign _630 = _615[14:14];
    assign _629 = _615[13:13];
    assign _628 = _615[12:12];
    assign _627 = _615[11:11];
    assign _626 = _615[10:10];
    assign _625 = _615[9:9];
    assign _624 = _615[8:8];
    assign _623 = _615[7:7];
    assign _622 = _615[6:6];
    assign _621 = _615[5:5];
    assign _620 = _615[4:4];
    assign _619 = _615[3:3];
    assign _618 = _615[2:2];
    assign _617 = _615[1:1];
    assign _616 = _615[0:0];
    assign _648 = { _616,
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
                    _635,
                    _636,
                    _637,
                    _638,
                    _639,
                    _640,
                    _641,
                    _642,
                    _643,
                    _644,
                    _645,
                    _646,
                    _647 };
    assign _612 = _610[31:16];
    assign _613 = { _1503,
                    _612 };
    assign _608 = _606[31:8];
    assign _609 = { _796,
                    _608 };
    assign _604 = _602[31:4];
    assign _605 = { _427,
                    _604 };
    assign _600 = _598[31:2];
    assign _601 = { _451,
                    _600 };
    assign _596 = _594[31:1];
    assign _597 = { _332,
                    _596 };
    assign _592 = _560[31:31];
    assign _591 = _560[30:30];
    assign _590 = _560[29:29];
    assign _589 = _560[28:28];
    assign _588 = _560[27:27];
    assign _587 = _560[26:26];
    assign _586 = _560[25:25];
    assign _585 = _560[24:24];
    assign _584 = _560[23:23];
    assign _583 = _560[22:22];
    assign _582 = _560[21:21];
    assign _581 = _560[20:20];
    assign _580 = _560[19:19];
    assign _579 = _560[18:18];
    assign _578 = _560[17:17];
    assign _577 = _560[16:16];
    assign _576 = _560[15:15];
    assign _575 = _560[14:14];
    assign _574 = _560[13:13];
    assign _573 = _560[12:12];
    assign _572 = _560[11:11];
    assign _571 = _560[10:10];
    assign _570 = _560[9:9];
    assign _569 = _560[8:8];
    assign _568 = _560[7:7];
    assign _567 = _560[6:6];
    assign _566 = _560[5:5];
    assign _565 = _560[4:4];
    assign _564 = _560[3:3];
    assign _563 = _560[2:2];
    assign _562 = _560[1:1];
    assign _561 = _560[0:0];
    assign _593 = { _561,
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
                    _590,
                    _591,
                    _592 };
    assign _560 = _167 ? _49 : _81;
    assign _594 = shift_a_left ? _593 : _560;
    assign _559 = _554[0:0];
    assign _598 = _559 ? _597 : _594;
    assign _558 = _554[1:1];
    assign _602 = _558 ? _601 : _598;
    assign _557 = _554[2:2];
    assign _606 = _557 ? _605 : _602;
    assign _556 = _554[3:3];
    assign _610 = _556 ? _609 : _606;
    assign _554 = _171[4:0];
    assign _555 = _554[4:4];
    assign _614 = _555 ? _613 : _610;
    assign _552 = 6'b100000;
    assign _553 = _171 == _552;
    assign _615 = _553 ? _1368 : _614;
    assign _549 = _83[18:18];
    assign _550 = ~ _549;
    assign _548 = ~ _547;
    assign shift_a_left = _167 ? _550 : _548;
    assign osr_shifted = shift_a_left ? _648 : _615;
    assign isr_new_in = osr_shifted | _839;
    assign _841 = in_shift ? isr_new_in : _49;
    assign _661 = ~ _47;
    assign _177 = _173[5:0];
    assign _174 = 7'b0100000;
    assign _172 = { gnd,
                    _171 };
    assign _670 = ~ in_thr_hit;
    assign in_shift = _168 & _670;
    assign _1473 = in_shift ? isr_cnt_new : _48;
    assign _666 = ~ _47;
    assign push_fire = push_try & _666;
    assign _47 = rx_full;
    assign _139 = word[5:5];
    assign _663 = ~ _139;
    assign _132 = { gnd,
                    _129 };
    assign _129 = _83[24:20];
    assign _131 = _129 == _1070;
    assign _134 = _131 ? _552 : _132;
    assign _135 = _48 < _134;
    assign _127 = word[6:6];
    assign _128 = _126 & _127;
    assign push_noop = _128 & _135;
    assign _137 = ~ push_noop;
    assign _125 = _119[5:5];
    assign _124 = attempt & ok;
    assign _126 = _124 & _125;
    assign push_try = _126 & _137;
    assign _664 = push_try & _663;
    assign push_drop = _664 & _47;
    assign push_clr = push_drop | push_fire;
    assign _1472 = in_push | push_clr;
    assign _1475 = _1472 ? _1314 : _1473;
    assign _1476 = out_isr ? _171 : _1475;
    assign isr_cnt_next = mov_isr ? _1314 : _1476;
    assign _1480 = _88 ? _1314 : isr_cnt_next;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            isr_cnt_q <= _1314;
        else
            isr_cnt_q <= _1480;
    end
    assign _48 = isr_cnt_q;
    assign _170 = { gnd,
                    _48 };
    assign _173 = _170 + _172;
    assign _175 = _173 < _174;
    assign _176 = ~ _175;
    assign isr_cnt_new = _176 ? _552 : _177;
    assign _180 = isr_cnt_new < _134;
    assign _181 = ~ _180;
    assign _169 = _83[16:16];
    assign in_thr_hit = _169 & _181;
    assign _166 = attempt & ok;
    assign _168 = _166 & _167;
    assign _660 = _168 & in_thr_hit;
    assign in_push = _660 & _661;
    assign _669 = in_push | push_clr;
    assign _842 = _669 ? _1368 : _841;
    assign _658 = _387 == _984;
    assign out_isr = out_run & _658;
    assign _910 = out_isr ? out_data : _842;
    assign _655 = _395 == _984;
    assign mov_isr = _394 & _655;
    assign isr_next = mov_isr ? mov_data : _910;
    assign _913 = _88 ? _1368 : isr_next;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            isr_q <= _1368;
        else
            isr_q <= _913;
    end
    assign _49 = isr_q;
    assign _51 = rx_level;
    assign _502 = _51 < _500;
    assign _500 = _55[3:0];
    assign _53 = tx_level;
    assign _501 = _53 < _500;
    assign _55 = execctrl;
    assign _499 = _55[4:4];
    assign status_bit = _499 ? _502 : _501;
    assign _504 = { status_bit,
                    status_bit };
    assign _505 = { _504,
                    _504 };
    assign _506 = { _505,
                    _505 };
    assign _507 = { _506,
                    _506 };
    assign _508 = { _507,
                    _507 };
    assign _938 = 32'b00000000000000000000000000000001;
    assign _939 = _56 - _938;
    assign _930 = _928 == _996;
    assign set_y = _927 & _930;
    assign _935 = set_y ? _934 : _56;
    assign _923 = _387 == _996;
    assign out_y = out_run & _923;
    assign _936 = out_y ? out_data : _935;
    assign _920 = _395 == _996;
    assign mov_y = _394 & _920;
    assign _937 = mov_y ? mov_data : _936;
    assign _917 = _339 == _990;
    assign y_dec = _338 & _917;
    assign y_next = y_dec ? _939 : _937;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            y_q <= _1368;
        else
            y_q <= y_next;
    end
    assign _56 = y_q;
    assign _959 = _57 - _938;
    assign _933 = word[4:0];
    assign _934 = { _1039,
                    _933 };
    assign _928 = word[7:5];
    assign _953 = _928 == _999;
    assign _926 = _119[9:9];
    assign _925 = attempt & ok;
    assign _927 = _925 & _926;
    assign set_x = _927 & _953;
    assign _955 = set_x ? _934 : _57;
    assign _387 = word[7:5];
    assign _950 = _387 == _999;
    assign out_x = out_run & _950;
    assign _956 = out_x ? out_data : _955;
    assign _947 = _395 == _999;
    assign mov_x = _394 & _947;
    assign _957 = mov_x ? mov_data : _956;
    assign _339 = word[7:5];
    assign _944 = _339 == _996;
    assign x_dec = _338 & _944;
    assign x_next = x_dec ? _959 : _957;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            x_q <= _1368;
        else
            x_q <= x_next;
    end
    assign _57 = x_q;
    assign _255 = _253[31:16];
    assign _254 = _253[15:0];
    assign _256 = { _254,
                    _255 };
    assign _251 = _249[31:8];
    assign _250 = _249[7:0];
    assign _252 = { _250,
                    _251 };
    assign _247 = _245[31:4];
    assign _246 = _245[3:0];
    assign _248 = { _246,
                    _247 };
    assign _243 = _241[31:2];
    assign _242 = _241[1:0];
    assign _244 = { _242,
                    _243 };
    assign _239 = _59[31:1];
    assign _238 = _59[0:0];
    assign _240 = { _238,
                    _239 };
    assign _59 = in_sel;
    assign _237 = _232[0:0];
    assign _241 = _237 ? _240 : _59;
    assign _236 = _232[1:1];
    assign _245 = _236 ? _244 : _241;
    assign _235 = _232[2:2];
    assign _249 = _235 ? _248 : _245;
    assign _234 = _232[3:3];
    assign _253 = _234 ? _252 : _249;
    assign _61 = pinctrl;
    assign _232 = _61[19:15];
    assign _233 = _232[4:4];
    assign _257 = _233 ? _256 : _253;
    assign _497 = word[2:0];
    always @* begin
        case (_497)
        0:
            mov_src_val <= _257;
        1:
            mov_src_val <= _57;
        2:
            mov_src_val <= _56;
        3:
            mov_src_val <= _1368;
        4:
            mov_src_val <= _1368;
        5:
            mov_src_val <= _508;
        6:
            mov_src_val <= _49;
        default:
            mov_src_val <= _81;
        endcase
    end
    assign _496 = word[4:3];
    always @* begin
        case (_496)
        0:
            mov_data <= mov_src_val;
        1:
            mov_data <= _510;
        2:
            mov_data <= _543;
        default:
            mov_data <= mov_src_val;
        endcase
    end
    assign _545 = mov_osr ? mov_data : _81;
    assign _546 = pull_nb_empty ? _57 : _545;
    assign _650 = out_run ? osr_shifted : _546;
    assign _466 = ~ _79;
    assign _460 = _456[5:0];
    assign _455 = { gnd,
                    _171 };
    assign _1490 = out_refill_after ? _1314 : osr_cnt_after;
    assign _493 = ~ mov_osr;
    assign _488 = ~ pull_clr;
    assign _482 = ~ _79;
    assign _479 = _80 < _155;
    assign _480 = ~ _479;
    assign _477 = ~ _188;
    assign _475 = ~ forced_act;
    assign vdd = 1'b1;
    assign _63 = step;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            step_q <= gnd;
        else
            step_q <= _63;
    end
    assign _65 = clkdiv_restart;
    assign _67 = clkdiv_frac;
    assign _69 = clkdiv_int;
    assign _71 = rst_n;
    assign _73 = clk;
    clkdiv_dbg
        clkdiv_dbg
        ( .clk(_73),
          .rst_n(_71),
          .int_(_69),
          .frac(_67),
          .restart(_65),
          .phase(_94[25:1]),
          .tick(_94[0:0]) );
    assign _99 = _94[0:0];
    assign _75 = halt;
    assign tick = _75 ? step_q : _99;
    assign _77 = enable;
    assign tick_en = _77 & tick;
    assign _474 = _145 & tick_en;
    assign _476 = _474 & _475;
    assign _478 = _476 & _477;
    assign _481 = _478 & _480;
    assign _483 = _481 & _482;
    assign _489 = _483 & _488;
    assign tx_pop_refill = _489 & _493;
    assign _491 = _395 == _981;
    assign mov_osr = _394 & _491;
    assign _163 = word[5:5];
    assign _485 = ~ _163;
    assign _484 = pull_try & _79;
    assign pull_nb_empty = _484 & _485;
    assign _471 = ~ _79;
    assign _156 = _80 < _155;
    assign _149 = word[6:6];
    assign _157 = _149 & _156;
    assign _147 = _80 == _1314;
    assign _148 = _145 & _147;
    assign _158 = _148 | _157;
    assign pull_noop = _144 & _158;
    assign _160 = ~ pull_noop;
    assign _143 = _119[6:6];
    assign _142 = attempt & ok;
    assign _144 = _142 & _143;
    assign pull_try = _144 & _160;
    assign pull_data = pull_try & _471;
    assign pull_clr = pull_data | pull_nb_empty;
    assign _79 = tx_empty;
    assign _468 = ~ _79;
    assign _153 = { gnd,
                    _150 };
    assign _150 = _83[29:25];
    assign _152 = _150 == _1070;
    assign _155 = _152 ? _552 : _153;
    assign _189 = _80 < _155;
    assign _190 = ~ _189;
    assign autopull_hit = _145 & _190;
    assign out_hit = _188 & autopull_hit;
    assign out_refill_stall = out_hit & _468;
    assign _1484 = out_refill_stall | pull_clr;
    assign _1485 = _1484 | mov_osr;
    assign _1486 = _1485 | tx_pop_refill;
    assign _1488 = _1486 ? _1314 : _80;
    assign osr_cnt_next = out_run ? _1490 : _1488;
    assign _1493 = _88 ? _552 : osr_cnt_next;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            osr_cnt_q <= _552;
        else
            osr_cnt_q <= _1493;
    end
    assign _80 = osr_cnt_q;
    assign gnd = 1'b0;
    assign _454 = { gnd,
                    _80 };
    assign _456 = _454 + _455;
    assign _458 = _456 < _174;
    assign _459 = ~ _458;
    assign osr_cnt_after = _459 ? _552 : _460;
    assign _463 = osr_cnt_after < _155;
    assign _464 = ~ _463;
    assign _145 = _83[17:17];
    assign _453 = out_run & _145;
    assign _465 = _453 & _464;
    assign out_refill_after = _465 & _466;
    assign _470 = out_refill_after | out_refill_stall;
    assign _473 = _470 | pull_data;
    assign _495 = _473 | tx_pop_refill;
    assign osr_next = _495 ? _45 : _650;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            osr_q <= _1368;
        else
            osr_q <= osr_next;
    end
    assign _81 = osr_q;
    assign _783 = _167 ? _782 : _81;
    assign _749 = _744[0:0];
    assign _787 = _749 ? _786 : _783;
    assign _748 = _744[1:1];
    assign _791 = _748 ? _790 : _787;
    assign _747 = _744[2:2];
    assign _795 = _747 ? _794 : _791;
    assign _746 = _744[3:3];
    assign _799 = _746 ? _798 : _795;
    assign _744 = _741[4:0];
    assign _745 = _744[4:4];
    assign _803 = _745 ? _802 : _799;
    assign _171 = _119[27:22];
    assign _741 = _552 - _171;
    assign _743 = _741 == _552;
    assign _804 = _743 ? _1368 : _803;
    assign _167 = _119[3:3];
    assign shift_b_out = _167 ? _837 : _804;
    assign _83 = shiftctrl;
    assign _547 = _83[19:19];
    assign out_data = _547 ? _908 : shift_b_out;
    assign _1497 = out_data[15:0];
    assign _395 = word[7:5];
    assign _434 = _395 == _990;
    assign _393 = _119[7:7];
    assign _392 = attempt & ok;
    assign _394 = _392 & _393;
    assign mov_exec = _394 & _434;
    assign exec_lo16 = mov_exec ? _1498 : _1497;
    assign _1500 = exec_set ? exec_lo16 : _84;
    assign latch_instr_next = _90 ? _43 : _1500;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            latch_instr_q <= _1503;
        else
            latch_instr_q <= latch_instr_next;
    end
    assign _84 = latch_instr_q;
    assign _86 = imem_word;
    assign word = _91 ? _84 : _86;
    decode
        decode
        ( .instr(word),
          .sideset_count(_116),
          .side_en(_117),
          .bit_count(_119[27:22]),
          .delay(_119[21:17]),
          .side_value(_119[16:12]),
          .side_valid(_119[11:11]),
          .uses_lcu(_119[10:10]),
          .is_set(_119[9:9]),
          .is_irq(_119[8:8]),
          .is_mov(_119[7:7]),
          .is_pull(_119[6:6]),
          .is_push(_119[5:5]),
          .is_out(_119[4:4]),
          .is_in(_119[3:3]),
          .is_wait(_119[2:2]),
          .is_jmp(_119[1:1]),
          .legal(_119[0:0]) );
    assign _120 = _119[0:0];
    assign ok = _120 & _122;
    assign _186 = attempt & ok;
    assign _188 = _186 & _187;
    assign out_run = _188 & _385;
    assign out_exec = out_run & _431;
    assign exec_set = out_exec | mov_exec;
    assign _1506 = exec_set ? vdd : _1505;
    assign _88 = restart;
    assign _1507 = _88 ? gnd : _1506;
    assign _90 = instr_write;
    assign latch_valid_next = _90 ? vdd : _1507;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            latch_valid_q <= gnd;
        else
            latch_valid_q <= latch_valid_next;
    end
    assign _91 = latch_valid_q;
    assign forced_act = _91 & _29;
    assign attempt_latch = forced_act | _109;
    assign attempt = attempt_latch | attempt_imem;
    assign _336 = attempt & ok;
    assign _338 = _336 & _337;
    assign jmp_taken = _338 & jmp_cond_val;
    assign _391 = jmp_taken | out_pc;
    assign pc_write_now = _391 | mov_pc;
    assign pc_next = pc_write_now ? pc_target : _1427;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            pc_q <= _1070;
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
    assign phase = _95;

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
    fdebug_set,
    fdebug_clear,
    ext3,
    pinctrl3,
    shiftctrl3,
    execctrl3,
    clkdiv3,
    ext2,
    ext1,
    ext0,
    irq_force,
    irq_clear,
    pinctrl1,
    shiftctrl1,
    execctrl1,
    clkdiv1,
    step,
    halt,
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
    dbg_instr3
);

    input [31:0] fdebug_set;
    input [31:0] fdebug_clear;
    input [31:0] ext3;
    input [31:0] pinctrl3;
    input [31:0] shiftctrl3;
    input [31:0] execctrl3;
    input [31:0] clkdiv3;
    input [31:0] ext2;
    input [31:0] ext1;
    input [31:0] ext0;
    input [7:0] irq_force;
    input [7:0] irq_clear;
    input [31:0] pinctrl1;
    input [31:0] shiftctrl1;
    input [31:0] execctrl1;
    input [31:0] clkdiv1;
    input [3:0] step;
    input [3:0] halt;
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

    wire [15:0] _175;
    wire [15:0] _174;
    wire [15:0] _176;
    wire [24:0] _178;
    wire [24:0] _177;
    wire [24:0] _179;
    wire [24:0] _333;
    wire [24:0] _347;
    wire [24:0] _361;
    wire _363;
    wire _362;
    wire _364;
    wire _365;
    wire _366;
    wire _367;
    wire [31:0] _368;
    wire [31:0] _369;
    wire [31:0] _370;
    wire [31:0] _371;
    wire [31:0] _372;
    wire [31:0] _373;
    wire [31:0] _374;
    wire [31:0] _375;
    wire [31:0] _376;
    wire [31:0] _377;
    wire [31:0] _378;
    wire [31:0] _379;
    wire [31:0] _380;
    wire [31:0] _381;
    wire [31:0] _382;
    wire [31:0] _383;
    wire [31:0] _384;
    wire [31:0] _385;
    wire [31:0] _386;
    wire [31:0] _387;
    wire [4:0] _389;
    wire [4:0] _388;
    wire [4:0] _390;
    wire [31:0] _479;
    wire _475;
    wire _474;
    wire _473;
    wire [4:0] _472;
    wire _471;
    wire _470;
    wire _469;
    wire _467;
    wire _466;
    wire _465;
    wire _463;
    wire _462;
    wire _461;
    wire _460;
    wire _459;
    wire [31:0] _38;
    wire _458;
    wire [31:0] _476;
    wire _455;
    wire _454;
    wire _453;
    wire _451;
    wire _450;
    wire _449;
    wire _447;
    wire _432;
    wire _417;
    wire _401;
    wire _400;
    wire _399;
    wire _398;
    wire _397;
    wire _396;
    wire [31:0] _456;
    wire [31:0] _40;
    wire [31:0] _394;
    wire [31:0] _41;
    wire [31:0] _395;
    wire [31:0] _457;
    wire [31:0] _477;
    reg [31:0] fdebug_q;
    wire _511;
    wire _510;
    wire _509;
    wire _508;
    wire _506;
    wire _505;
    wire _504;
    wire _503;
    wire _501;
    wire _500;
    wire _499;
    wire _498;
    wire _496;
    wire _495;
    wire _494;
    wire _493;
    wire _491;
    wire _490;
    wire _489;
    wire _488;
    wire _486;
    wire _485;
    wire _484;
    wire _483;
    wire [7:0] _481;
    wire [31:0] _512;
    wire _520;
    wire _519;
    wire _518;
    wire [31:0] _529;
    wire [31:0] _536;
    wire _522;
    wire [31:0] _538;
    wire [31:0] _533;
    wire _523;
    wire [31:0] _535;
    wire [31:0] _530;
    wire _524;
    wire [31:0] _532;
    reg [31:0] rxf_data_0;
    wire _170;
    wire _169;
    wire [1:0] _171;
    wire [29:0] _168;
    wire [31:0] _172;
    wire [31:0] _47;
    wire [31:0] _49;
    wire [31:0] _51;
    wire [31:0] _53;
    wire [31:0] _55;
    wire [31:0] _57;
    wire [31:0] _59;
    wire [31:0] _61;
    wire [31:0] _160;
    wire [31:0] _161;
    wire [31:0] _162;
    wire [31:0] _163;
    wire [31:0] _164;
    wire [31:0] _165;
    wire [31:0] _166;
    wire [31:0] _167;
    wire [31:0] _173;
    wire [31:0] _559;
    wire [7:0] _560;
    wire [7:0] _561;
    wire [31:0] _63;
    wire [31:0] _573;
    wire [31:0] _574;
    wire [31:0] _571;
    wire [31:0] _570;
    wire [31:0] _572;
    wire [31:0] _575;
    wire [31:0] _569;
    wire [31:0] _576;
    wire [31:0] _567;
    wire [31:0] _566;
    wire [31:0] _568;
    wire [31:0] _577;
    wire [31:0] _565;
    wire [31:0] _578;
    wire [31:0] _563;
    wire [31:0] _562;
    wire [31:0] _564;
    wire [31:0] _579;
    reg [31:0] pins_oe_q;
    wire [31:0] _65;
    wire [31:0] _594;
    wire [31:0] _595;
    wire [31:0] _592;
    wire [31:0] _591;
    wire [31:0] _593;
    wire [31:0] _596;
    wire [31:0] _590;
    wire [31:0] _597;
    wire [31:0] _588;
    wire [31:0] _587;
    wire [31:0] _589;
    wire [31:0] _598;
    wire [31:0] _586;
    wire [31:0] _599;
    wire [31:0] _584;
    wire _330;
    wire _329;
    wire _605;
    wire _606;
    wire _66;
    wire [7:0] _68;
    wire [7:0] _552;
    wire [7:0] _550;
    wire [7:0] _549;
    wire [7:0] _551;
    wire [7:0] _553;
    wire [7:0] _70;
    wire [7:0] _544;
    wire _344;
    wire _343;
    wire _607;
    wire _608;
    wire _71;
    wire [3:0] _492;
    wire [3:0] _72;
    wire _527;
    wire _73;
    wire [3:0] _497;
    wire [3:0] _74;
    wire _515;
    wire _75;
    wire [1:0] _427;
    wire _428;
    wire _429;
    wire [31:0] _426;
    wire _425;
    wire _424;
    wire _422;
    wire _423;
    wire _420;
    wire _419;
    wire _418;
    wire [77:0] _431;
    wire [31:0] _609;
    wire [31:0] _76;
    wire [4:0] _392;
    reg [15:0] _802;
    wire [15:0] _77;
    wire _341;
    wire _342;
    wire [31:0] _79;
    wire [31:0] _81;
    wire [31:0] _83;
    wire [7:0] _339;
    wire [31:0] _85;
    wire [15:0] _338;
    wire _337;
    wire _336;
    wire _335;
    wire [371:0] _346;
    wire [7:0] _542;
    wire [3:0] _87;
    wire _358;
    wire [3:0] _89;
    wire _357;
    wire gnd;
    wire _803;
    wire _804;
    wire _90;
    wire [3:0] _502;
    wire [3:0] _91;
    wire _528;
    wire _92;
    wire [3:0] _507;
    wire [3:0] _93;
    wire _516;
    wire _94;
    wire [1:0] _442;
    wire _443;
    wire _444;
    wire [31:0] _441;
    wire _440;
    wire _439;
    wire _437;
    wire _438;
    wire _435;
    wire _434;
    wire _433;
    wire [77:0] _446;
    wire [31:0] _805;
    wire [31:0] _95;
    wire [4:0] _393;
    reg [15:0] _806;
    wire [15:0] _96;
    wire _355;
    wire _356;
    wire [31:0] _98;
    wire [31:0] _100;
    wire [31:0] _102;
    wire [7:0] _353;
    wire [31:0] _104;
    wire [15:0] _352;
    wire _351;
    wire _350;
    wire _349;
    wire [371:0] _360;
    wire [7:0] _541;
    wire [7:0] _543;
    wire [7:0] _545;
    wire [7:0] _546;
    wire [7:0] _547;
    wire [7:0] _548;
    wire [7:0] _554;
    wire [7:0] _555;
    reg [7:0] irq_q;
    wire [7:0] _105;
    wire [3:0] _482;
    wire [3:0] _106;
    wire _526;
    wire _107;
    wire [3:0] _487;
    wire [3:0] _108;
    wire _514;
    wire _109;
    wire [1:0] _412;
    wire [1:0] _111;
    wire _413;
    wire _113;
    wire _414;
    wire [31:0] _411;
    wire _410;
    wire _409;
    wire [31:0] _115;
    wire [1:0] _117;
    wire _407;
    wire _119;
    wire _408;
    wire [3:0] _121;
    wire _405;
    wire _404;
    wire _403;
    wire [77:0] _416;
    wire [31:0] _807;
    wire [31:0] _122;
    wire _325;
    wire _324;
    wire _323;
    wire _326;
    wire _321;
    wire _320;
    wire _319;
    wire _322;
    wire _317;
    wire _316;
    wire _315;
    wire _318;
    wire _313;
    wire _312;
    wire _311;
    wire _314;
    wire _309;
    wire _308;
    wire _307;
    wire _310;
    wire _305;
    wire _304;
    wire _303;
    wire _306;
    wire _301;
    wire _300;
    wire _299;
    wire _302;
    wire _297;
    wire _296;
    wire _295;
    wire _298;
    wire _293;
    wire _292;
    wire _291;
    wire _294;
    wire _289;
    wire _288;
    wire _287;
    wire _290;
    wire _285;
    wire _284;
    wire _283;
    wire _286;
    wire _281;
    wire _280;
    wire _279;
    wire _282;
    wire _277;
    wire _276;
    wire _275;
    wire _278;
    wire _273;
    wire _272;
    wire _271;
    wire _274;
    wire _269;
    wire _268;
    wire _267;
    wire _270;
    wire _265;
    wire _264;
    wire _263;
    wire _266;
    wire _261;
    wire _260;
    wire _259;
    wire _262;
    wire _257;
    wire _256;
    wire _255;
    wire _258;
    wire _253;
    wire _252;
    wire _251;
    wire _254;
    wire _249;
    wire _248;
    wire _247;
    wire _250;
    wire _245;
    wire _244;
    wire _243;
    wire _246;
    wire _241;
    wire _240;
    wire _239;
    wire _242;
    wire _237;
    wire _236;
    wire _235;
    wire _238;
    wire _233;
    wire _232;
    wire _231;
    wire _234;
    wire _229;
    wire _228;
    wire _227;
    wire _230;
    wire _225;
    wire _224;
    wire _223;
    wire _226;
    wire _221;
    wire _220;
    wire _219;
    wire _222;
    wire _217;
    wire _216;
    wire _215;
    wire _218;
    wire _213;
    wire _212;
    wire _211;
    wire _214;
    wire _209;
    wire _208;
    wire _207;
    wire _210;
    wire _205;
    wire _204;
    wire _203;
    wire _206;
    wire _201;
    wire vdd;
    wire [31:0] _124;
    reg [31:0] in_r1;
    reg [31:0] in_r2;
    reg [31:0] in_r3;
    wire _200;
    wire [31:0] _126;
    wire _189;
    wire _202;
    wire [31:0] in_sel;
    wire [4:0] _798;
    wire _799;
    wire _800;
    wire [15:0] _797;
    reg [15:0] imem_31;
    wire [4:0] _792;
    wire _793;
    wire _794;
    reg [15:0] imem_30;
    wire [4:0] _786;
    wire _787;
    wire _788;
    reg [15:0] imem_29;
    wire [4:0] _780;
    wire _781;
    wire _782;
    reg [15:0] imem_28;
    wire [4:0] _774;
    wire _775;
    wire _776;
    reg [15:0] imem_27;
    wire [4:0] _768;
    wire _769;
    wire _770;
    reg [15:0] imem_26;
    wire [4:0] _762;
    wire _763;
    wire _764;
    reg [15:0] imem_25;
    wire [4:0] _756;
    wire _757;
    wire _758;
    reg [15:0] imem_24;
    wire [4:0] _750;
    wire _751;
    wire _752;
    reg [15:0] imem_23;
    wire [4:0] _744;
    wire _745;
    wire _746;
    reg [15:0] imem_22;
    wire [4:0] _738;
    wire _739;
    wire _740;
    reg [15:0] imem_21;
    wire [4:0] _732;
    wire _733;
    wire _734;
    reg [15:0] imem_20;
    wire [4:0] _726;
    wire _727;
    wire _728;
    reg [15:0] imem_19;
    wire [4:0] _720;
    wire _721;
    wire _722;
    reg [15:0] imem_18;
    wire [4:0] _714;
    wire _715;
    wire _716;
    reg [15:0] imem_17;
    wire [4:0] _708;
    wire _709;
    wire _710;
    reg [15:0] imem_16;
    wire [4:0] _702;
    wire _703;
    wire _704;
    reg [15:0] imem_15;
    wire [4:0] _696;
    wire _697;
    wire _698;
    reg [15:0] imem_14;
    wire [4:0] _690;
    wire _691;
    wire _692;
    reg [15:0] imem_13;
    wire [4:0] _684;
    wire _685;
    wire _686;
    reg [15:0] imem_12;
    wire [4:0] _678;
    wire _679;
    wire _680;
    reg [15:0] imem_11;
    wire [4:0] _672;
    wire _673;
    wire _674;
    reg [15:0] imem_10;
    wire [4:0] _666;
    wire _667;
    wire _668;
    reg [15:0] imem_9;
    wire [4:0] _660;
    wire _661;
    wire _662;
    reg [15:0] imem_8;
    wire [4:0] _654;
    wire _655;
    wire _656;
    reg [15:0] imem_7;
    wire [4:0] _648;
    wire _649;
    wire _650;
    reg [15:0] imem_6;
    wire [4:0] _642;
    wire _643;
    wire _644;
    reg [15:0] imem_5;
    wire [4:0] _636;
    wire _637;
    wire _638;
    reg [15:0] imem_4;
    wire [4:0] _630;
    wire _631;
    wire _632;
    reg [15:0] imem_3;
    wire [4:0] _624;
    wire _625;
    wire _626;
    reg [15:0] imem_2;
    wire [4:0] _618;
    wire _619;
    wire _620;
    reg [15:0] imem_1;
    wire [5:0] _128;
    wire [4:0] imem_write_idx;
    wire _613;
    wire _130;
    wire _614;
    wire [15:0] _132;
    reg [15:0] imem_0;
    wire [4:0] _391;
    reg [15:0] _808;
    wire [15:0] _133;
    wire [15:0] _135;
    wire [1:0] _137;
    wire _187;
    wire _139;
    wire _188;
    wire [31:0] _141;
    wire [31:0] _143;
    wire [31:0] _145;
    wire [7:0] _185;
    wire [31:0] _147;
    wire [15:0] _184;
    wire [3:0] _149;
    wire _183;
    wire [3:0] _151;
    wire _182;
    wire [3:0] _153;
    wire _181;
    wire _155;
    wire _157;
    wire [371:0] _332;
    wire [31:0] _583;
    wire [31:0] _585;
    wire [31:0] _600;
    reg [31:0] pins_out_q;
    assign _175 = _173[15:0];
    assign _174 = _173[15:0];
    assign _176 = _174 ^ _175;
    assign _178 = _173[24:0];
    assign _177 = _173[24:0];
    assign _179 = _177 ^ _178;
    assign _333 = _332[371:347];
    assign _347 = _346[371:347];
    assign _361 = _360[371:347];
    assign _363 = _173[0:0];
    assign _362 = _173[0:0];
    assign _364 = _362 ^ _363;
    assign _365 = _332[346:346];
    assign _366 = _346[346:346];
    assign _367 = _360[346:346];
    assign _368 = _173 ^ _173;
    assign _369 = _332[345:314];
    assign _370 = _346[345:314];
    assign _371 = _360[345:314];
    assign _372 = _173 ^ _173;
    assign _373 = _332[313:282];
    assign _374 = _346[313:282];
    assign _375 = _360[313:282];
    assign _376 = _173 ^ _173;
    assign _377 = _332[281:250];
    assign _378 = _346[281:250];
    assign _379 = _360[281:250];
    assign _380 = _173 ^ _173;
    assign _381 = _332[249:218];
    assign _382 = _346[249:218];
    assign _383 = _360[249:218];
    assign _384 = _173 ^ _173;
    assign _385 = _332[217:186];
    assign _386 = _346[217:186];
    assign _387 = _360[217:186];
    assign _389 = _173[4:0];
    assign _388 = _173[4:0];
    assign _390 = _388 ^ _389;
    assign _479 = 32'b00000000000000000000000000000000;
    assign _475 = _38[0:0];
    assign _474 = _38[1:1];
    assign _473 = _38[2:2];
    assign _472 = 5'b00000;
    assign _471 = _38[8:8];
    assign _470 = _38[9:9];
    assign _469 = _38[10:10];
    assign _467 = _38[16:16];
    assign _466 = _38[17:17];
    assign _465 = _38[18:18];
    assign _463 = _38[24:24];
    assign _462 = _38[25:25];
    assign _461 = _38[26:26];
    assign _460 = _38[28:28];
    assign _459 = _38[29:29];
    assign _38 = fdebug_set;
    assign _458 = _38[30:30];
    assign _476 = { gnd,
                    _458,
                    _459,
                    _460,
                    gnd,
                    _461,
                    _462,
                    _463,
                    _472,
                    _465,
                    _466,
                    _467,
                    _472,
                    _469,
                    _470,
                    _471,
                    _472,
                    _473,
                    _474,
                    _475 };
    assign _455 = _360[184:184];
    assign _454 = _346[184:184];
    assign _453 = _332[184:184];
    assign _451 = _446[77:77];
    assign _450 = _431[77:77];
    assign _449 = _416[77:77];
    assign _447 = _446[38:38];
    assign _432 = _431[38:38];
    assign _417 = _416[38:38];
    assign _401 = _360[183:183];
    assign _400 = _346[183:183];
    assign _399 = _332[183:183];
    assign _398 = _360[185:185];
    assign _397 = _346[185:185];
    assign _396 = _332[185:185];
    assign _456 = { gnd,
                    _396,
                    _397,
                    _398,
                    gnd,
                    _399,
                    _400,
                    _401,
                    _472,
                    _417,
                    _432,
                    _447,
                    _472,
                    _449,
                    _450,
                    _451,
                    _472,
                    _453,
                    _454,
                    _455 };
    assign _40 = fdebug_clear;
    assign _394 = ~ _40;
    assign _41 = fdebug_q;
    assign _395 = _41 & _394;
    assign _457 = _395 | _456;
    assign _477 = _457 | _476;
    always @(posedge _157 or negedge _155) begin
        if (_155 == 0)
            fdebug_q <= _479;
        else
            fdebug_q <= _477;
    end
    assign _511 = _507[0:0];
    assign _510 = _507[1:1];
    assign _509 = _507[2:2];
    assign _508 = _507[3:3];
    assign _506 = _502[0:0];
    assign _505 = _502[1:1];
    assign _504 = _502[2:2];
    assign _503 = _502[3:3];
    assign _501 = _497[0:0];
    assign _500 = _497[1:1];
    assign _499 = _497[2:2];
    assign _498 = _497[3:3];
    assign _496 = _492[0:0];
    assign _495 = _492[1:1];
    assign _494 = _492[2:2];
    assign _493 = _492[3:3];
    assign _491 = _487[0:0];
    assign _490 = _487[1:1];
    assign _489 = _487[2:2];
    assign _488 = _487[3:3];
    assign _486 = _482[0:0];
    assign _485 = _482[1:1];
    assign _484 = _482[2:2];
    assign _483 = _482[3:3];
    assign _481 = 8'b00000000;
    assign _512 = { _481,
                    _483,
                    _484,
                    _485,
                    _486,
                    _488,
                    _489,
                    _490,
                    _491,
                    _493,
                    _494,
                    _495,
                    _496,
                    _498,
                    _499,
                    _500,
                    _501,
                    _503,
                    _504,
                    _505,
                    _506,
                    _508,
                    _509,
                    _510,
                    _511 };
    assign _520 = _446[36:36];
    assign _519 = _431[36:36];
    assign _518 = _416[36:36];
    assign _529 = { _472,
                    _514,
                    _515,
                    _516,
                    _472,
                    _518,
                    _519,
                    _520,
                    _472,
                    _522,
                    _523,
                    _524,
                    _472,
                    _526,
                    _527,
                    _528 };
    assign _536 = _416[70:39];
    assign _522 = _416[76:76];
    assign _538 = _522 ? _479 : _536;
    assign _533 = _431[70:39];
    assign _523 = _431[76:76];
    assign _535 = _523 ? _479 : _533;
    assign _530 = _446[70:39];
    assign _524 = _446[76:76];
    assign _532 = _524 ? _479 : _530;
    always @* begin
        case (_111)
        0:
            rxf_data_0 <= _532;
        1:
            rxf_data_0 <= _535;
        2:
            rxf_data_0 <= _538;
        default:
            rxf_data_0 <= _479;
        endcase
    end
    assign _170 = _87[3:3];
    assign _169 = _89[3:3];
    assign _171 = { _169,
                    _170 };
    assign _168 = 30'b000000000000000000000000000000;
    assign _172 = { _168,
                    _171 };
    assign _47 = ext3;
    assign _49 = pinctrl3;
    assign _51 = shiftctrl3;
    assign _53 = execctrl3;
    assign _55 = clkdiv3;
    assign _57 = ext2;
    assign _59 = ext1;
    assign _61 = ext0;
    assign _160 = _479 ^ _61;
    assign _161 = _160 ^ _59;
    assign _162 = _161 ^ _57;
    assign _163 = _162 ^ _55;
    assign _164 = _163 ^ _53;
    assign _165 = _164 ^ _51;
    assign _166 = _165 ^ _49;
    assign _167 = _166 ^ _47;
    assign _173 = _167 ^ _172;
    assign _559 = _173 ^ _173;
    assign _560 = _559[7:0];
    assign _561 = irq_q | _560;
    assign _63 = pins_oe_q;
    assign _573 = ~ _570;
    assign _574 = _573 & _63;
    assign _571 = _360[132:101];
    assign _570 = _360[100:69];
    assign _572 = _570 & _571;
    assign _575 = _572 | _574;
    assign _569 = ~ _566;
    assign _576 = _569 & _575;
    assign _567 = _346[132:101];
    assign _566 = _346[100:69];
    assign _568 = _566 & _567;
    assign _577 = _568 | _576;
    assign _565 = ~ _562;
    assign _578 = _565 & _577;
    assign _563 = _332[132:101];
    assign _562 = _332[100:69];
    assign _564 = _562 & _563;
    assign _579 = _564 | _578;
    always @(posedge _157 or negedge _155) begin
        if (_155 == 0)
            pins_oe_q <= _479;
        else
            pins_oe_q <= _579;
    end
    assign _65 = pins_out_q;
    assign _594 = ~ _591;
    assign _595 = _594 & _65;
    assign _592 = _360[68:37];
    assign _591 = _360[36:5];
    assign _593 = _591 & _592;
    assign _596 = _593 | _595;
    assign _590 = ~ _587;
    assign _597 = _590 & _596;
    assign _588 = _346[68:37];
    assign _587 = _346[36:5];
    assign _589 = _587 & _588;
    assign _598 = _589 | _597;
    assign _586 = ~ _583;
    assign _599 = _586 & _598;
    assign _584 = _332[68:37];
    assign _330 = _87[2:2];
    assign _329 = _89[2:2];
    assign _605 = imem_write_idx == _391;
    assign _606 = _130 & _605;
    assign _66 = _606;
    assign _68 = irq_force;
    assign _552 = _332[140:133];
    assign _550 = _346[140:133];
    assign _549 = _360[140:133];
    assign _551 = _549 | _550;
    assign _553 = _551 | _552;
    assign _70 = irq_clear;
    assign _544 = _332[148:141];
    assign _344 = _87[1:1];
    assign _343 = _89[1:1];
    assign _607 = imem_write_idx == _392;
    assign _608 = _130 & _607;
    assign _71 = _608;
    assign _492 = _431[74:71];
    assign _72 = _492;
    assign _527 = _431[75:75];
    assign _73 = _527;
    assign _497 = _431[35:32];
    assign _74 = _497;
    assign _515 = _431[37:37];
    assign _75 = _515;
    assign _427 = 2'b01;
    assign _428 = _111 == _427;
    assign _429 = _113 & _428;
    assign _426 = _346[182:151];
    assign _425 = _346[150:150];
    assign _424 = _346[149:149];
    assign _422 = _117 == _427;
    assign _423 = _119 & _422;
    assign _420 = _121[1:1];
    assign _419 = _81[31:31];
    assign _418 = _81[30:30];
    fifo_join
        fifo_join_0
        ( .clk(_157),
          .rst_n(_155),
          .join_tx(_418),
          .join_rx(_419),
          .flush(_420),
          .host_tx_push(_423),
          .host_tx_data(_115),
          .sm_tx_pop(_424),
          .sm_rx_push(_425),
          .sm_rx_data(_426),
          .host_rx_pop(_429),
          .rx_underflow(_431[77:77]),
          .rx_empty(_431[76:76]),
          .rx_full(_431[75:75]),
          .rx_level(_431[74:71]),
          .rx_head(_431[70:39]),
          .tx_dropped(_431[38:38]),
          .tx_empty(_431[37:37]),
          .tx_full(_431[36:36]),
          .tx_level(_431[35:32]),
          .tx_head(_431[31:0]) );
    assign _609 = _431[31:0];
    assign _76 = _609;
    assign _392 = _346[4:0];
    always @* begin
        case (_392)
        0:
            _802 <= imem_0;
        1:
            _802 <= imem_1;
        2:
            _802 <= imem_2;
        3:
            _802 <= imem_3;
        4:
            _802 <= imem_4;
        5:
            _802 <= imem_5;
        6:
            _802 <= imem_6;
        7:
            _802 <= imem_7;
        8:
            _802 <= imem_8;
        9:
            _802 <= imem_9;
        10:
            _802 <= imem_10;
        11:
            _802 <= imem_11;
        12:
            _802 <= imem_12;
        13:
            _802 <= imem_13;
        14:
            _802 <= imem_14;
        15:
            _802 <= imem_15;
        16:
            _802 <= imem_16;
        17:
            _802 <= imem_17;
        18:
            _802 <= imem_18;
        19:
            _802 <= imem_19;
        20:
            _802 <= imem_20;
        21:
            _802 <= imem_21;
        22:
            _802 <= imem_22;
        23:
            _802 <= imem_23;
        24:
            _802 <= imem_24;
        25:
            _802 <= imem_25;
        26:
            _802 <= imem_26;
        27:
            _802 <= imem_27;
        28:
            _802 <= imem_28;
        29:
            _802 <= imem_29;
        30:
            _802 <= imem_30;
        default:
            _802 <= imem_31;
        endcase
    end
    assign _77 = _802;
    assign _341 = _137 == _427;
    assign _342 = _139 & _341;
    assign _79 = pinctrl1;
    assign _81 = shiftctrl1;
    assign _83 = execctrl1;
    assign _339 = _85[15:8];
    assign _85 = clkdiv1;
    assign _338 = _85[31:16];
    assign _337 = _149[1:1];
    assign _336 = _151[1:1];
    assign _335 = _153[1:1];
    sm
        sm_0
        ( .clk(_157),
          .rst_n(_155),
          .sm_num(_427),
          .enable(_335),
          .restart(_336),
          .clkdiv_restart(_337),
          .clkdiv_int(_338),
          .clkdiv_frac(_339),
          .execctrl(_83),
          .shiftctrl(_81),
          .pinctrl(_79),
          .instr_write(_342),
          .instr_data(_135),
          .imem_word(_77),
          .in_sel(in_sel),
          .tx_head(_76),
          .tx_empty(_75),
          .tx_level(_74),
          .rx_full(_73),
          .rx_level(_72),
          .irq_q(_105),
          .imem_abandon(_71),
          .page(gnd),
          .halt(_343),
          .step(_344),
          .phase(_346[371:347]),
          .exec_stalled(_346[346:346]),
          .dbg_cnt(_346[345:314]),
          .osr(_346[313:282]),
          .isr(_346[281:250]),
          .y(_346[249:218]),
          .x(_346[217:186]),
          .illegal(_346[185:185]),
          .rxstall(_346[184:184]),
          .txstall(_346[183:183]),
          .rx_push_data(_346[182:151]),
          .rx_push(_346[150:150]),
          .tx_pop(_346[149:149]),
          .irq_clr(_346[148:141]),
          .irq_set(_346[140:133]),
          .dir_val(_346[132:101]),
          .dir_mask(_346[100:69]),
          .lvl_val(_346[68:37]),
          .lvl_mask(_346[36:5]),
          .pc(_346[4:0]) );
    assign _542 = _346[148:141];
    assign _87 = step;
    assign _358 = _87[0:0];
    assign _89 = halt;
    assign _357 = _89[0:0];
    assign gnd = 1'b0;
    assign _803 = imem_write_idx == _393;
    assign _804 = _130 & _803;
    assign _90 = _804;
    assign _502 = _446[74:71];
    assign _91 = _502;
    assign _528 = _446[75:75];
    assign _92 = _528;
    assign _507 = _446[35:32];
    assign _93 = _507;
    assign _516 = _446[37:37];
    assign _94 = _516;
    assign _442 = 2'b00;
    assign _443 = _111 == _442;
    assign _444 = _113 & _443;
    assign _441 = _360[182:151];
    assign _440 = _360[150:150];
    assign _439 = _360[149:149];
    assign _437 = _117 == _442;
    assign _438 = _119 & _437;
    assign _435 = _121[0:0];
    assign _434 = _100[31:31];
    assign _433 = _100[30:30];
    fifo_join
        fifo_join
        ( .clk(_157),
          .rst_n(_155),
          .join_tx(_433),
          .join_rx(_434),
          .flush(_435),
          .host_tx_push(_438),
          .host_tx_data(_115),
          .sm_tx_pop(_439),
          .sm_rx_push(_440),
          .sm_rx_data(_441),
          .host_rx_pop(_444),
          .rx_underflow(_446[77:77]),
          .rx_empty(_446[76:76]),
          .rx_full(_446[75:75]),
          .rx_level(_446[74:71]),
          .rx_head(_446[70:39]),
          .tx_dropped(_446[38:38]),
          .tx_empty(_446[37:37]),
          .tx_full(_446[36:36]),
          .tx_level(_446[35:32]),
          .tx_head(_446[31:0]) );
    assign _805 = _446[31:0];
    assign _95 = _805;
    assign _393 = _360[4:0];
    always @* begin
        case (_393)
        0:
            _806 <= imem_0;
        1:
            _806 <= imem_1;
        2:
            _806 <= imem_2;
        3:
            _806 <= imem_3;
        4:
            _806 <= imem_4;
        5:
            _806 <= imem_5;
        6:
            _806 <= imem_6;
        7:
            _806 <= imem_7;
        8:
            _806 <= imem_8;
        9:
            _806 <= imem_9;
        10:
            _806 <= imem_10;
        11:
            _806 <= imem_11;
        12:
            _806 <= imem_12;
        13:
            _806 <= imem_13;
        14:
            _806 <= imem_14;
        15:
            _806 <= imem_15;
        16:
            _806 <= imem_16;
        17:
            _806 <= imem_17;
        18:
            _806 <= imem_18;
        19:
            _806 <= imem_19;
        20:
            _806 <= imem_20;
        21:
            _806 <= imem_21;
        22:
            _806 <= imem_22;
        23:
            _806 <= imem_23;
        24:
            _806 <= imem_24;
        25:
            _806 <= imem_25;
        26:
            _806 <= imem_26;
        27:
            _806 <= imem_27;
        28:
            _806 <= imem_28;
        29:
            _806 <= imem_29;
        30:
            _806 <= imem_30;
        default:
            _806 <= imem_31;
        endcase
    end
    assign _96 = _806;
    assign _355 = _137 == _442;
    assign _356 = _139 & _355;
    assign _98 = pinctrl0;
    assign _100 = shiftctrl0;
    assign _102 = execctrl0;
    assign _353 = _104[15:8];
    assign _104 = clkdiv0;
    assign _352 = _104[31:16];
    assign _351 = _149[0:0];
    assign _350 = _151[0:0];
    assign _349 = _153[0:0];
    sm
        sm
        ( .clk(_157),
          .rst_n(_155),
          .sm_num(_442),
          .enable(_349),
          .restart(_350),
          .clkdiv_restart(_351),
          .clkdiv_int(_352),
          .clkdiv_frac(_353),
          .execctrl(_102),
          .shiftctrl(_100),
          .pinctrl(_98),
          .instr_write(_356),
          .instr_data(_135),
          .imem_word(_96),
          .in_sel(in_sel),
          .tx_head(_95),
          .tx_empty(_94),
          .tx_level(_93),
          .rx_full(_92),
          .rx_level(_91),
          .irq_q(_105),
          .imem_abandon(_90),
          .page(gnd),
          .halt(_357),
          .step(_358),
          .phase(_360[371:347]),
          .exec_stalled(_360[346:346]),
          .dbg_cnt(_360[345:314]),
          .osr(_360[313:282]),
          .isr(_360[281:250]),
          .y(_360[249:218]),
          .x(_360[217:186]),
          .illegal(_360[185:185]),
          .rxstall(_360[184:184]),
          .txstall(_360[183:183]),
          .rx_push_data(_360[182:151]),
          .rx_push(_360[150:150]),
          .tx_pop(_360[149:149]),
          .irq_clr(_360[148:141]),
          .irq_set(_360[140:133]),
          .dir_val(_360[132:101]),
          .dir_mask(_360[100:69]),
          .lvl_val(_360[68:37]),
          .lvl_mask(_360[36:5]),
          .pc(_360[4:0]) );
    assign _541 = _360[148:141];
    assign _543 = _541 | _542;
    assign _545 = _543 | _544;
    assign _546 = _545 | _70;
    assign _547 = ~ _546;
    assign _548 = _105 & _547;
    assign _554 = _548 | _553;
    assign _555 = _554 | _68;
    always @(posedge _157 or negedge _155) begin
        if (_155 == 0)
            irq_q <= _481;
        else
            irq_q <= _555;
    end
    assign _105 = irq_q;
    assign _482 = _416[74:71];
    assign _106 = _482;
    assign _526 = _416[75:75];
    assign _107 = _526;
    assign _487 = _416[35:32];
    assign _108 = _487;
    assign _514 = _416[37:37];
    assign _109 = _514;
    assign _412 = 2'b10;
    assign _111 = rxf_sm;
    assign _413 = _111 == _412;
    assign _113 = rxf_pop;
    assign _414 = _113 & _413;
    assign _411 = _332[182:151];
    assign _410 = _332[150:150];
    assign _409 = _332[149:149];
    assign _115 = txf_data;
    assign _117 = txf_sm;
    assign _407 = _117 == _412;
    assign _119 = txf_push;
    assign _408 = _119 & _407;
    assign _121 = fifo_flush;
    assign _405 = _121[2:2];
    assign _404 = _143[31:31];
    assign _403 = _143[30:30];
    fifo_join
        fifo_join_1
        ( .clk(_157),
          .rst_n(_155),
          .join_tx(_403),
          .join_rx(_404),
          .flush(_405),
          .host_tx_push(_408),
          .host_tx_data(_115),
          .sm_tx_pop(_409),
          .sm_rx_push(_410),
          .sm_rx_data(_411),
          .host_rx_pop(_414),
          .rx_underflow(_416[77:77]),
          .rx_empty(_416[76:76]),
          .rx_full(_416[75:75]),
          .rx_level(_416[74:71]),
          .rx_head(_416[70:39]),
          .tx_dropped(_416[38:38]),
          .tx_empty(_416[37:37]),
          .tx_full(_416[36:36]),
          .tx_level(_416[35:32]),
          .tx_head(_416[31:0]) );
    assign _807 = _416[31:0];
    assign _122 = _807;
    assign _325 = in_r1[0:0];
    assign _324 = in_r3[0:0];
    assign _323 = _126[0:0];
    assign _326 = _323 ? _325 : _324;
    assign _321 = in_r1[1:1];
    assign _320 = in_r3[1:1];
    assign _319 = _126[1:1];
    assign _322 = _319 ? _321 : _320;
    assign _317 = in_r1[2:2];
    assign _316 = in_r3[2:2];
    assign _315 = _126[2:2];
    assign _318 = _315 ? _317 : _316;
    assign _313 = in_r1[3:3];
    assign _312 = in_r3[3:3];
    assign _311 = _126[3:3];
    assign _314 = _311 ? _313 : _312;
    assign _309 = in_r1[4:4];
    assign _308 = in_r3[4:4];
    assign _307 = _126[4:4];
    assign _310 = _307 ? _309 : _308;
    assign _305 = in_r1[5:5];
    assign _304 = in_r3[5:5];
    assign _303 = _126[5:5];
    assign _306 = _303 ? _305 : _304;
    assign _301 = in_r1[6:6];
    assign _300 = in_r3[6:6];
    assign _299 = _126[6:6];
    assign _302 = _299 ? _301 : _300;
    assign _297 = in_r1[7:7];
    assign _296 = in_r3[7:7];
    assign _295 = _126[7:7];
    assign _298 = _295 ? _297 : _296;
    assign _293 = in_r1[8:8];
    assign _292 = in_r3[8:8];
    assign _291 = _126[8:8];
    assign _294 = _291 ? _293 : _292;
    assign _289 = in_r1[9:9];
    assign _288 = in_r3[9:9];
    assign _287 = _126[9:9];
    assign _290 = _287 ? _289 : _288;
    assign _285 = in_r1[10:10];
    assign _284 = in_r3[10:10];
    assign _283 = _126[10:10];
    assign _286 = _283 ? _285 : _284;
    assign _281 = in_r1[11:11];
    assign _280 = in_r3[11:11];
    assign _279 = _126[11:11];
    assign _282 = _279 ? _281 : _280;
    assign _277 = in_r1[12:12];
    assign _276 = in_r3[12:12];
    assign _275 = _126[12:12];
    assign _278 = _275 ? _277 : _276;
    assign _273 = in_r1[13:13];
    assign _272 = in_r3[13:13];
    assign _271 = _126[13:13];
    assign _274 = _271 ? _273 : _272;
    assign _269 = in_r1[14:14];
    assign _268 = in_r3[14:14];
    assign _267 = _126[14:14];
    assign _270 = _267 ? _269 : _268;
    assign _265 = in_r1[15:15];
    assign _264 = in_r3[15:15];
    assign _263 = _126[15:15];
    assign _266 = _263 ? _265 : _264;
    assign _261 = in_r1[16:16];
    assign _260 = in_r3[16:16];
    assign _259 = _126[16:16];
    assign _262 = _259 ? _261 : _260;
    assign _257 = in_r1[17:17];
    assign _256 = in_r3[17:17];
    assign _255 = _126[17:17];
    assign _258 = _255 ? _257 : _256;
    assign _253 = in_r1[18:18];
    assign _252 = in_r3[18:18];
    assign _251 = _126[18:18];
    assign _254 = _251 ? _253 : _252;
    assign _249 = in_r1[19:19];
    assign _248 = in_r3[19:19];
    assign _247 = _126[19:19];
    assign _250 = _247 ? _249 : _248;
    assign _245 = in_r1[20:20];
    assign _244 = in_r3[20:20];
    assign _243 = _126[20:20];
    assign _246 = _243 ? _245 : _244;
    assign _241 = in_r1[21:21];
    assign _240 = in_r3[21:21];
    assign _239 = _126[21:21];
    assign _242 = _239 ? _241 : _240;
    assign _237 = in_r1[22:22];
    assign _236 = in_r3[22:22];
    assign _235 = _126[22:22];
    assign _238 = _235 ? _237 : _236;
    assign _233 = in_r1[23:23];
    assign _232 = in_r3[23:23];
    assign _231 = _126[23:23];
    assign _234 = _231 ? _233 : _232;
    assign _229 = in_r1[24:24];
    assign _228 = in_r3[24:24];
    assign _227 = _126[24:24];
    assign _230 = _227 ? _229 : _228;
    assign _225 = in_r1[25:25];
    assign _224 = in_r3[25:25];
    assign _223 = _126[25:25];
    assign _226 = _223 ? _225 : _224;
    assign _221 = in_r1[26:26];
    assign _220 = in_r3[26:26];
    assign _219 = _126[26:26];
    assign _222 = _219 ? _221 : _220;
    assign _217 = in_r1[27:27];
    assign _216 = in_r3[27:27];
    assign _215 = _126[27:27];
    assign _218 = _215 ? _217 : _216;
    assign _213 = in_r1[28:28];
    assign _212 = in_r3[28:28];
    assign _211 = _126[28:28];
    assign _214 = _211 ? _213 : _212;
    assign _209 = in_r1[29:29];
    assign _208 = in_r3[29:29];
    assign _207 = _126[29:29];
    assign _210 = _207 ? _209 : _208;
    assign _205 = in_r1[30:30];
    assign _204 = in_r3[30:30];
    assign _203 = _126[30:30];
    assign _206 = _203 ? _205 : _204;
    assign _201 = in_r1[31:31];
    assign vdd = 1'b1;
    assign _124 = pins_in;
    always @(posedge _157 or negedge _155) begin
        if (_155 == 0)
            in_r1 <= _479;
        else
            in_r1 <= _124;
    end
    always @(posedge _157 or negedge _155) begin
        if (_155 == 0)
            in_r2 <= _479;
        else
            in_r2 <= in_r1;
    end
    always @(posedge _157 or negedge _155) begin
        if (_155 == 0)
            in_r3 <= _479;
        else
            in_r3 <= in_r2;
    end
    assign _200 = in_r3[31:31];
    assign _126 = sync_bypass;
    assign _189 = _126[31:31];
    assign _202 = _189 ? _201 : _200;
    assign in_sel = { _202,
                      _206,
                      _210,
                      _214,
                      _218,
                      _222,
                      _226,
                      _230,
                      _234,
                      _238,
                      _242,
                      _246,
                      _250,
                      _254,
                      _258,
                      _262,
                      _266,
                      _270,
                      _274,
                      _278,
                      _282,
                      _286,
                      _290,
                      _294,
                      _298,
                      _302,
                      _306,
                      _310,
                      _314,
                      _318,
                      _322,
                      _326 };
    assign _798 = 5'b11111;
    assign _799 = imem_write_idx == _798;
    assign _800 = _130 & _799;
    assign _797 = 16'b0000000000000000;
    always @(posedge _157) begin
        if (_800)
            imem_31 <= _132;
    end
    assign _792 = 5'b11110;
    assign _793 = imem_write_idx == _792;
    assign _794 = _130 & _793;
    always @(posedge _157) begin
        if (_794)
            imem_30 <= _132;
    end
    assign _786 = 5'b11101;
    assign _787 = imem_write_idx == _786;
    assign _788 = _130 & _787;
    always @(posedge _157) begin
        if (_788)
            imem_29 <= _132;
    end
    assign _780 = 5'b11100;
    assign _781 = imem_write_idx == _780;
    assign _782 = _130 & _781;
    always @(posedge _157) begin
        if (_782)
            imem_28 <= _132;
    end
    assign _774 = 5'b11011;
    assign _775 = imem_write_idx == _774;
    assign _776 = _130 & _775;
    always @(posedge _157) begin
        if (_776)
            imem_27 <= _132;
    end
    assign _768 = 5'b11010;
    assign _769 = imem_write_idx == _768;
    assign _770 = _130 & _769;
    always @(posedge _157) begin
        if (_770)
            imem_26 <= _132;
    end
    assign _762 = 5'b11001;
    assign _763 = imem_write_idx == _762;
    assign _764 = _130 & _763;
    always @(posedge _157) begin
        if (_764)
            imem_25 <= _132;
    end
    assign _756 = 5'b11000;
    assign _757 = imem_write_idx == _756;
    assign _758 = _130 & _757;
    always @(posedge _157) begin
        if (_758)
            imem_24 <= _132;
    end
    assign _750 = 5'b10111;
    assign _751 = imem_write_idx == _750;
    assign _752 = _130 & _751;
    always @(posedge _157) begin
        if (_752)
            imem_23 <= _132;
    end
    assign _744 = 5'b10110;
    assign _745 = imem_write_idx == _744;
    assign _746 = _130 & _745;
    always @(posedge _157) begin
        if (_746)
            imem_22 <= _132;
    end
    assign _738 = 5'b10101;
    assign _739 = imem_write_idx == _738;
    assign _740 = _130 & _739;
    always @(posedge _157) begin
        if (_740)
            imem_21 <= _132;
    end
    assign _732 = 5'b10100;
    assign _733 = imem_write_idx == _732;
    assign _734 = _130 & _733;
    always @(posedge _157) begin
        if (_734)
            imem_20 <= _132;
    end
    assign _726 = 5'b10011;
    assign _727 = imem_write_idx == _726;
    assign _728 = _130 & _727;
    always @(posedge _157) begin
        if (_728)
            imem_19 <= _132;
    end
    assign _720 = 5'b10010;
    assign _721 = imem_write_idx == _720;
    assign _722 = _130 & _721;
    always @(posedge _157) begin
        if (_722)
            imem_18 <= _132;
    end
    assign _714 = 5'b10001;
    assign _715 = imem_write_idx == _714;
    assign _716 = _130 & _715;
    always @(posedge _157) begin
        if (_716)
            imem_17 <= _132;
    end
    assign _708 = 5'b10000;
    assign _709 = imem_write_idx == _708;
    assign _710 = _130 & _709;
    always @(posedge _157) begin
        if (_710)
            imem_16 <= _132;
    end
    assign _702 = 5'b01111;
    assign _703 = imem_write_idx == _702;
    assign _704 = _130 & _703;
    always @(posedge _157) begin
        if (_704)
            imem_15 <= _132;
    end
    assign _696 = 5'b01110;
    assign _697 = imem_write_idx == _696;
    assign _698 = _130 & _697;
    always @(posedge _157) begin
        if (_698)
            imem_14 <= _132;
    end
    assign _690 = 5'b01101;
    assign _691 = imem_write_idx == _690;
    assign _692 = _130 & _691;
    always @(posedge _157) begin
        if (_692)
            imem_13 <= _132;
    end
    assign _684 = 5'b01100;
    assign _685 = imem_write_idx == _684;
    assign _686 = _130 & _685;
    always @(posedge _157) begin
        if (_686)
            imem_12 <= _132;
    end
    assign _678 = 5'b01011;
    assign _679 = imem_write_idx == _678;
    assign _680 = _130 & _679;
    always @(posedge _157) begin
        if (_680)
            imem_11 <= _132;
    end
    assign _672 = 5'b01010;
    assign _673 = imem_write_idx == _672;
    assign _674 = _130 & _673;
    always @(posedge _157) begin
        if (_674)
            imem_10 <= _132;
    end
    assign _666 = 5'b01001;
    assign _667 = imem_write_idx == _666;
    assign _668 = _130 & _667;
    always @(posedge _157) begin
        if (_668)
            imem_9 <= _132;
    end
    assign _660 = 5'b01000;
    assign _661 = imem_write_idx == _660;
    assign _662 = _130 & _661;
    always @(posedge _157) begin
        if (_662)
            imem_8 <= _132;
    end
    assign _654 = 5'b00111;
    assign _655 = imem_write_idx == _654;
    assign _656 = _130 & _655;
    always @(posedge _157) begin
        if (_656)
            imem_7 <= _132;
    end
    assign _648 = 5'b00110;
    assign _649 = imem_write_idx == _648;
    assign _650 = _130 & _649;
    always @(posedge _157) begin
        if (_650)
            imem_6 <= _132;
    end
    assign _642 = 5'b00101;
    assign _643 = imem_write_idx == _642;
    assign _644 = _130 & _643;
    always @(posedge _157) begin
        if (_644)
            imem_5 <= _132;
    end
    assign _636 = 5'b00100;
    assign _637 = imem_write_idx == _636;
    assign _638 = _130 & _637;
    always @(posedge _157) begin
        if (_638)
            imem_4 <= _132;
    end
    assign _630 = 5'b00011;
    assign _631 = imem_write_idx == _630;
    assign _632 = _130 & _631;
    always @(posedge _157) begin
        if (_632)
            imem_3 <= _132;
    end
    assign _624 = 5'b00010;
    assign _625 = imem_write_idx == _624;
    assign _626 = _130 & _625;
    always @(posedge _157) begin
        if (_626)
            imem_2 <= _132;
    end
    assign _618 = 5'b00001;
    assign _619 = imem_write_idx == _618;
    assign _620 = _130 & _619;
    always @(posedge _157) begin
        if (_620)
            imem_1 <= _132;
    end
    assign _128 = imem_addr;
    assign imem_write_idx = _128[4:0];
    assign _613 = imem_write_idx == _472;
    assign _130 = imem_write;
    assign _614 = _130 & _613;
    assign _132 = imem_data;
    always @(posedge _157) begin
        if (_614)
            imem_0 <= _132;
    end
    assign _391 = _332[4:0];
    always @* begin
        case (_391)
        0:
            _808 <= imem_0;
        1:
            _808 <= imem_1;
        2:
            _808 <= imem_2;
        3:
            _808 <= imem_3;
        4:
            _808 <= imem_4;
        5:
            _808 <= imem_5;
        6:
            _808 <= imem_6;
        7:
            _808 <= imem_7;
        8:
            _808 <= imem_8;
        9:
            _808 <= imem_9;
        10:
            _808 <= imem_10;
        11:
            _808 <= imem_11;
        12:
            _808 <= imem_12;
        13:
            _808 <= imem_13;
        14:
            _808 <= imem_14;
        15:
            _808 <= imem_15;
        16:
            _808 <= imem_16;
        17:
            _808 <= imem_17;
        18:
            _808 <= imem_18;
        19:
            _808 <= imem_19;
        20:
            _808 <= imem_20;
        21:
            _808 <= imem_21;
        22:
            _808 <= imem_22;
        23:
            _808 <= imem_23;
        24:
            _808 <= imem_24;
        25:
            _808 <= imem_25;
        26:
            _808 <= imem_26;
        27:
            _808 <= imem_27;
        28:
            _808 <= imem_28;
        29:
            _808 <= imem_29;
        30:
            _808 <= imem_30;
        default:
            _808 <= imem_31;
        endcase
    end
    assign _133 = _808;
    assign _135 = instr_data;
    assign _137 = instr_sm;
    assign _187 = _137 == _412;
    assign _139 = instr_write;
    assign _188 = _139 & _187;
    assign _141 = pinctrl2;
    assign _143 = shiftctrl2;
    assign _145 = execctrl2;
    assign _185 = _147[15:8];
    assign _147 = clkdiv2;
    assign _184 = _147[31:16];
    assign _149 = clkdiv_restart;
    assign _183 = _149[2:2];
    assign _151 = sm_restart;
    assign _182 = _151[2:2];
    assign _153 = sm_enable;
    assign _181 = _153[2:2];
    assign _155 = rst_n;
    assign _157 = clock;
    sm
        sm_1
        ( .clk(_157),
          .rst_n(_155),
          .sm_num(_412),
          .enable(_181),
          .restart(_182),
          .clkdiv_restart(_183),
          .clkdiv_int(_184),
          .clkdiv_frac(_185),
          .execctrl(_145),
          .shiftctrl(_143),
          .pinctrl(_141),
          .instr_write(_188),
          .instr_data(_135),
          .imem_word(_133),
          .in_sel(in_sel),
          .tx_head(_122),
          .tx_empty(_109),
          .tx_level(_108),
          .rx_full(_107),
          .rx_level(_106),
          .irq_q(_105),
          .imem_abandon(_66),
          .page(gnd),
          .halt(_329),
          .step(_330),
          .phase(_332[371:347]),
          .exec_stalled(_332[346:346]),
          .dbg_cnt(_332[345:314]),
          .osr(_332[313:282]),
          .isr(_332[281:250]),
          .y(_332[249:218]),
          .x(_332[217:186]),
          .illegal(_332[185:185]),
          .rxstall(_332[184:184]),
          .txstall(_332[183:183]),
          .rx_push_data(_332[182:151]),
          .rx_push(_332[150:150]),
          .tx_pop(_332[149:149]),
          .irq_clr(_332[148:141]),
          .irq_set(_332[140:133]),
          .dir_val(_332[132:101]),
          .dir_mask(_332[100:69]),
          .lvl_val(_332[68:37]),
          .lvl_mask(_332[36:5]),
          .pc(_332[4:0]) );
    assign _583 = _332[36:5];
    assign _585 = _583 & _584;
    assign _600 = _585 | _599;
    always @(posedge _157 or negedge _155) begin
        if (_155 == 0)
            pins_out_q <= _479;
        else
            pins_out_q <= _600;
    end
    assign pins_out = pins_out_q;
    assign pins_oe = pins_oe_q;
    assign irq = _561;
    assign rxf_data = rxf_data_0;
    assign fstat = _529;
    assign flevel = _512;
    assign fdebug = fdebug_q;
    assign dbg_pc0 = _393;
    assign dbg_pc1 = _392;
    assign dbg_pc2 = _391;
    assign dbg_pc3 = _390;
    assign dbg_x0 = _387;
    assign dbg_x1 = _386;
    assign dbg_x2 = _385;
    assign dbg_x3 = _384;
    assign dbg_y0 = _383;
    assign dbg_y1 = _382;
    assign dbg_y2 = _381;
    assign dbg_y3 = _380;
    assign dbg_isr0 = _379;
    assign dbg_isr1 = _378;
    assign dbg_isr2 = _377;
    assign dbg_isr3 = _376;
    assign dbg_osr0 = _375;
    assign dbg_osr1 = _374;
    assign dbg_osr2 = _373;
    assign dbg_osr3 = _372;
    assign dbg_cnt0 = _371;
    assign dbg_cnt1 = _370;
    assign dbg_cnt2 = _369;
    assign dbg_cnt3 = _368;
    assign dbg_exec_stalled0 = _367;
    assign dbg_exec_stalled1 = _366;
    assign dbg_exec_stalled2 = _365;
    assign dbg_exec_stalled3 = _364;
    assign dbg_phase0 = _361;
    assign dbg_phase1 = _347;
    assign dbg_phase2 = _333;
    assign dbg_phase3 = _179;
    assign dbg_instr0 = _96;
    assign dbg_instr1 = _77;
    assign dbg_instr2 = _133;
    assign dbg_instr3 = _176;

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

    wire [7:0] _182;
    wire [7:0] _183;
    wire [7:0] _168;
    wire [7:0] _51;
    wire [7:0] _169;
    wire [7:0] _184;
    wire [7:0] _185;
    wire [7:0] _181;
    wire [7:0] _186;
    wire [5:0] _410;
    wire [11:0] _406;
    wire _403;
    wire _402;
    wire _401;
    wire _400;
    wire [11:0] _404;
    wire [11:0] _405;
    wire _407;
    wire _408;
    wire [14:0] _179;
    wire [14:0] _178;
    wire [14:0] _180;
    wire _399;
    wire _397;
    wire _398;
    wire _409;
    wire [31:0] _385;
    wire [23:0] _381;
    wire _197;
    wire _198;
    wire _195;
    wire _196;
    wire _193;
    wire _194;
    wire _191;
    wire _192;
    wire _189;
    wire _190;
    wire _187;
    wire _188;
    wire [7:0] _199;
    wire [7:0] _3;
    wire [31:0] _382;
    wire [27:0] _713;
    wire [31:0] _714;
    wire [31:0] _628;
    wire [31:0] _4;
    wire [5:0] _164;
    wire _165;
    wire _162;
    wire _166;
    wire [23:0] _65;
    wire [23:0] _64;
    wire [23:0] _66;
    reg [23:0] _167;
    wire [7:0] _711;
    wire [31:0] _712;
    wire [5:0] _707;
    wire _708;
    wire _706;
    wire _709;
    reg [31:0] _710;
    wire [31:0] _629;
    wire [31:0] _5;
    wire [31:0] _630;
    wire [31:0] _6;
    wire [31:0] _7;
    wire [31:0] _703;
    wire [5:0] _174;
    wire _175;
    wire _173;
    wire _176;
    wire [7:0] _170;
    reg [7:0] _177;
    wire [31:0] _701;
    wire [5:0] _392;
    wire _393;
    wire _391;
    wire _394;
    wire [11:0] _388;
    reg [11:0] _395;
    wire [19:0] _698;
    wire [31:0] _699;
    wire [7:0] _631;
    wire [7:0] _8;
    wire [31:0] _697;
    wire [31:0] _632;
    wire [31:0] _9;
    wire [31:0] _633;
    wire [31:0] _10;
    wire [31:0] _695;
    wire [31:0] _693;
    wire [31:0] _692;
    reg [31:0] _715;
    wire [31:0] _634;
    wire [31:0] _11;
    wire [31:0] _635;
    wire [31:0] _12;
    wire [31:0] _636;
    wire [31:0] _13;
    wire [31:0] _637;
    wire [31:0] _14;
    wire [31:0] _638;
    wire [31:0] _15;
    wire [30:0] _687;
    wire [31:0] _688;
    wire [15:0] _639;
    wire [15:0] _16;
    wire [15:0] _685;
    wire [31:0] _686;
    wire [4:0] _640;
    wire [4:0] _17;
    wire [26:0] _683;
    wire [31:0] _684;
    wire [30:0] _681;
    wire _641;
    wire _18;
    wire [31:0] _682;
    reg [31:0] _689;
    wire [31:0] _642;
    wire [31:0] _19;
    wire [31:0] _643;
    wire [31:0] _20;
    wire [31:0] _644;
    wire [31:0] _21;
    wire [31:0] _645;
    wire [31:0] _22;
    wire [31:0] _646;
    wire [31:0] _23;
    wire [31:0] _679;
    wire [15:0] _647;
    wire [15:0] _24;
    wire [31:0] _677;
    wire [4:0] _648;
    wire [4:0] _25;
    wire [31:0] _675;
    wire [30:0] _672;
    wire _649;
    wire _26;
    wire [31:0] _673;
    reg [31:0] _680;
    wire [31:0] _650;
    wire [31:0] _27;
    wire [31:0] _651;
    wire [31:0] _28;
    wire [31:0] _652;
    wire [31:0] _29;
    wire [31:0] _653;
    wire [31:0] _30;
    wire [31:0] _654;
    wire [31:0] _31;
    wire [31:0] _670;
    wire [15:0] _655;
    wire [15:0] _32;
    wire [31:0] _668;
    wire [4:0] _656;
    wire [4:0] _33;
    wire [31:0] _666;
    wire [30:0] _663;
    wire _623;
    wire [5:0] _620;
    wire _621;
    wire _619;
    wire _622;
    wire _624;
    wire _617;
    wire _615;
    wire _613;
    wire _616;
    wire _618;
    wire _611;
    wire _609;
    wire _607;
    wire _610;
    wire _612;
    wire [3:0] _625;
    wire _604;
    wire _602;
    wire _605;
    wire [3:0] _601;
    wire [3:0] _598;
    wire [3:0] _597;
    wire [3:0] _599;
    reg [3:0] _606;
    wire [1:0] _592;
    wire _593;
    wire _590;
    wire _591;
    wire _594;
    wire [1:0] _587;
    wire _588;
    wire _585;
    wire _586;
    wire _589;
    wire [1:0] _582;
    wire _583;
    wire _580;
    wire _581;
    wire _584;
    wire [1:0] _577;
    wire _578;
    wire _575;
    wire _576;
    wire _579;
    wire [31:0] _596;
    wire [3:0] _568;
    wire _569;
    wire _566;
    wire _564;
    wire _567;
    wire _570;
    wire _563;
    reg _571;
    wire [31:0] _572;
    wire _557;
    wire _554;
    wire _552;
    wire _555;
    wire _558;
    reg _559;
    wire [31:0] _560;
    wire _545;
    wire _542;
    wire _540;
    wire _543;
    wire _546;
    reg _547;
    wire [31:0] _548;
    wire [15:0] _536;
    wire _533;
    wire _534;
    wire _530;
    wire _527;
    wire _528;
    wire _529;
    wire _531;
    wire _532;
    wire _535;
    wire [15:0] _526;
    wire _524;
    wire [3:0] _520;
    wire _521;
    wire _519;
    wire _522;
    wire _525;
    wire _512;
    wire _511;
    wire _510;
    wire [31:0] _657;
    wire [31:0] _34;
    wire _509;
    reg _513;
    reg _516;
    wire _517;
    wire _506;
    wire [3:0] _502;
    wire [3:0] _501;
    wire _503;
    wire _504;
    wire _507;
    wire [4:0] _498;
    wire _499;
    wire _496;
    wire _497;
    wire _500;
    wire _508;
    wire _518;
    wire [1:0] _492;
    wire _494;
    wire [3:0] _488;
    wire _490;
    wire _487;
    wire _491;
    wire _495;
    wire [5:0] _483;
    wire _484;
    wire _482;
    wire _485;
    wire [31:0] _486;
    wire [7:0] _480;
    wire [5:0] _476;
    wire _477;
    wire _475;
    wire _478;
    wire [7:0] _481;
    wire [7:0] _473;
    wire [5:0] _469;
    wire _470;
    wire _468;
    wire _471;
    wire [7:0] _474;
    wire [1:0] _463;
    wire [1:0] _462;
    wire _464;
    wire _465;
    wire [3:0] _459;
    wire _460;
    wire _457;
    wire _455;
    wire _458;
    wire _461;
    wire _466;
    wire [1:0] _451;
    wire [1:0] _450;
    wire _452;
    wire _453;
    wire _448;
    wire _445;
    wire _443;
    wire _446;
    wire _449;
    wire _454;
    wire [1:0] _439;
    wire [1:0] _438;
    wire _440;
    wire _441;
    wire _436;
    wire _433;
    wire _431;
    wire _434;
    wire _437;
    wire _442;
    wire [3:0] _467;
    wire _428;
    wire _429;
    wire _426;
    wire _427;
    wire _424;
    wire _425;
    wire [3:0] _430;
    wire _421;
    wire _422;
    wire _419;
    wire _420;
    wire _417;
    wire [5:0] _414;
    wire _415;
    wire _413;
    wire _416;
    wire _418;
    wire [3:0] _423;
    wire [7:0] _36;
    wire [31:0] _412;
    wire [5:0] _361;
    wire _362;
    wire _360;
    wire _363;
    wire [23:0] _357;
    reg [23:0] _364;
    wire [31:0] _365;
    wire _353;
    wire _350;
    wire _348;
    wire _351;
    wire _354;
    wire [31:0] _346;
    reg [31:0] _355;
    wire _343;
    wire _340;
    wire _338;
    wire _341;
    wire _344;
    reg [31:0] _345;
    wire _333;
    wire _330;
    wire _328;
    wire _331;
    wire _334;
    reg [31:0] _335;
    wire _323;
    wire _320;
    wire _318;
    wire _321;
    wire _324;
    wire [31:0] _316;
    wire [31:0] _314;
    wire [31:0] _315;
    reg [31:0] _325;
    wire _311;
    wire _308;
    wire _306;
    wire _309;
    wire _312;
    wire [31:0] _303;
    reg [31:0] _313;
    wire _299;
    wire _296;
    wire _294;
    wire _297;
    wire _300;
    wire [31:0] _291;
    reg [31:0] _301;
    wire [3:0] _286;
    wire _287;
    wire _284;
    wire _282;
    wire _285;
    wire _288;
    wire [31:0] _280;
    wire [31:0] _278;
    wire [31:0] _279;
    reg [31:0] _289;
    wire _275;
    wire _272;
    wire _270;
    wire _273;
    wire _276;
    wire [31:0] _267;
    reg [31:0] _277;
    wire _263;
    wire _260;
    wire _258;
    wire _261;
    wire _264;
    wire [31:0] _255;
    reg [31:0] _265;
    wire _250;
    wire _247;
    wire _245;
    wire _248;
    wire _251;
    wire [31:0] _243;
    wire [31:0] _241;
    wire [31:0] _242;
    reg [31:0] _252;
    wire _238;
    wire _235;
    wire _233;
    wire _236;
    wire _239;
    wire [31:0] _230;
    reg [31:0] _240;
    wire [5:0] _163;
    wire _207;
    wire _205;
    wire _208;
    wire [3:0] _200;
    wire [3:0] _202;
    reg [3:0] _209;
    wire [1027:0] _627;
    wire _658;
    wire _37;
    wire [31:0] _664;
    wire _226;
    wire _222;
    wire [4:0] _123;
    wire _124;
    wire _121;
    wire _99;
    wire _122;
    wire _125;
    wire _219;
    wire _223;
    wire _227;
    wire [31:0] _211;
    reg [31:0] _228;
    wire [3:0] _224;
    reg [31:0] _671;
    wire [1:0] _220;
    reg [31:0] _690;
    wire _216;
    wire _217;
    wire _214;
    wire _215;
    wire _218;
    wire [31:0] _691;
    wire _159;
    wire _160;
    wire _156;
    wire _157;
    wire [5:0] _154;
    wire [30:0] _659;
    reg [30:0] _662;
    wire [30:0] _38;
    wire [31:0] _63;
    wire [13:0] _146;
    wire [15:0] _148;
    wire [15:0] _143;
    wire [15:0] _144;
    wire [15:0] _39;
    wire [4:0] _137;
    wire _138;
    wire _135;
    wire _136;
    wire _139;
    reg _140;
    wire _141;
    wire _131;
    wire _129;
    wire _132;
    wire _127;
    wire _133;
    wire _142;
    wire [15:0] _145;
    wire _126;
    wire [15:0] _149;
    reg [15:0] _152;
    wire [5:0] _153;
    wire _155;
    wire _158;
    wire _161;
    wire [31:0] _716;
    wire [31:0] _40;
    wire [30:0] _374;
    wire [31:0] _376;
    wire [4:0] _371;
    wire _372;
    wire [4:0] _117;
    wire _118;
    wire _101;
    wire _102;
    wire _119;
    wire _52;
    reg _60;
    reg _62;
    reg _120;
    wire [4:0] _92;
    wire [4:0] _108;
    wire _105;
    wire _103;
    wire _106;
    wire [4:0] _110;
    wire [4:0] _111;
    wire [4:0] _113;
    reg [4:0] _116;
    wire [4:0] _41;
    wire _93;
    wire _94;
    wire _42;
    wire _95;
    wire _91;
    wire _96;
    reg _98;
    wire _369;
    wire _370;
    wire _373;
    wire [31:0] _377;
    wire [31:0] _43;
    wire _87;
    wire _83;
    reg _75;
    wire _76;
    wire _69;
    reg _71;
    reg _73;
    wire _77;
    wire _84;
    wire _88;
    wire [31:0] _378;
    wire _367;
    wire _368;
    wire [31:0] _380;
    reg _86;
    wire gnd;
    wire _45;
    wire vdd;
    reg rst_sync1;
    reg core_rst_n;
    wire _47;
    wire [7:0] _49;
    wire _78;
    reg _80;
    reg _82;
    wire _89;
    wire _90;
    wire [31:0] _383;
    reg [31:0] _386;
    wire _387;
    wire [7:0] _411;
    assign _182 = _177 & _181;
    assign _183 = ~ _182;
    assign _168 = _167[23:16];
    assign _51 = _5[7:0];
    assign _169 = _51 ^ _168;
    assign _184 = _169 & _183;
    assign _185 = ~ _177;
    assign _181 = _180[7:0];
    assign _186 = _181 & _185;
    assign _410 = _180[13:8];
    assign _406 = 12'b000000000000;
    assign _403 = _8[0:0];
    assign _402 = _8[1:1];
    assign _401 = _8[2:2];
    assign _400 = _8[3:3];
    assign _404 = { gnd,
                    _188,
                    _190,
                    _192,
                    gnd,
                    _194,
                    _196,
                    _198,
                    _400,
                    _401,
                    _402,
                    _403 };
    assign _405 = _395 & _404;
    assign _407 = _405 == _406;
    assign _408 = ~ _407;
    assign _179 = _167[14:0];
    assign _178 = _6[14:0];
    assign _180 = _178 ^ _179;
    assign _399 = _180[14:14];
    assign _397 = _395 == _406;
    assign _398 = ~ _397;
    assign _409 = _398 ? _408 : _399;
    assign _385 = 32'b00000000000000000000000000000000;
    assign _381 = 24'b000000000000000000000000;
    assign _197 = _34[8:8];
    assign _198 = ~ _197;
    assign _195 = _34[9:9];
    assign _196 = ~ _195;
    assign _193 = _34[10:10];
    assign _194 = ~ _193;
    assign _191 = _34[16:16];
    assign _192 = ~ _191;
    assign _189 = _34[17:17];
    assign _190 = ~ _189;
    assign _187 = _34[18:18];
    assign _188 = ~ _187;
    assign _199 = { gnd,
                    _188,
                    _190,
                    _192,
                    gnd,
                    _194,
                    _196,
                    _198 };
    assign _3 = _199;
    assign _382 = { _3,
                    _381 };
    assign _713 = 28'b0000000000000000000000000000;
    assign _714 = { _713,
                    _606 };
    assign _628 = _627[103:72];
    assign _4 = _628;
    assign _164 = 6'b001111;
    assign _165 = _163 == _164;
    assign _162 = _125 & _161;
    assign _166 = _162 & _165;
    assign _65 = 24'b111111110111111111111111;
    assign _64 = _63[23:0];
    assign _66 = _64 & _65;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _167 <= _381;
        else
            if (_166)
                _167 <= _66;
    end
    assign _711 = 8'b00000000;
    assign _712 = { _711,
                    _167 };
    assign _707 = 6'b001110;
    assign _708 = _163 == _707;
    assign _706 = _125 & _161;
    assign _709 = _706 & _708;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _710 <= _385;
        else
            if (_709)
                _710 <= _63;
    end
    assign _629 = _627[63:32];
    assign _5 = _629;
    assign _630 = _627[31:0];
    assign _6 = _630;
    assign _7 = _412;
    assign _703 = { _711,
                    _364 };
    assign _174 = 6'b001001;
    assign _175 = _163 == _174;
    assign _173 = _125 & _161;
    assign _176 = _173 & _175;
    assign _170 = _63[7:0];
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _177 <= _711;
        else
            if (_176)
                _177 <= _170;
    end
    assign _701 = { _381,
                    _177 };
    assign _392 = 6'b001000;
    assign _393 = _163 == _392;
    assign _391 = _125 & _161;
    assign _394 = _391 & _393;
    assign _388 = _63[11:0];
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _395 <= _406;
        else
            if (_394)
                _395 <= _388;
    end
    assign _698 = 20'b00000000000000000000;
    assign _699 = { _698,
                    _395 };
    assign _631 = _627[71:64];
    assign _8 = _631;
    assign _697 = { _381,
                    _8 };
    assign _632 = _627[167:136];
    assign _9 = _632;
    assign _633 = _627[199:168];
    assign _10 = _633;
    assign _695 = { _713,
                    _209 };
    assign _693 = 32'b00100000001000000000001100000100;
    assign _692 = 32'b01010000010011000100011101010100;
    always @* begin
        case (_163)
        0:
            _715 <= _692;
        1:
            _715 <= _693;
        2:
            _715 <= _695;
        3:
            _715 <= _34;
        4:
            _715 <= _10;
        5:
            _715 <= _9;
        6:
            _715 <= _697;
        7:
            _715 <= _385;
        8:
            _715 <= _699;
        9:
            _715 <= _701;
        10:
            _715 <= _703;
        11:
            _715 <= _7;
        12:
            _715 <= _6;
        13:
            _715 <= _5;
        14:
            _715 <= _710;
        15:
            _715 <= _712;
        16:
            _715 <= _385;
        17:
            _715 <= _385;
        18:
            _715 <= _385;
        19:
            _715 <= _385;
        20:
            _715 <= _4;
        21:
            _715 <= _4;
        22:
            _715 <= _4;
        23:
            _715 <= _385;
        24:
            _715 <= _714;
        25:
            _715 <= _385;
        26:
            _715 <= _385;
        27:
            _715 <= _385;
        28:
            _715 <= _385;
        29:
            _715 <= _385;
        30:
            _715 <= _385;
        31:
            _715 <= _385;
        32:
            _715 <= _385;
        33:
            _715 <= _385;
        34:
            _715 <= _385;
        35:
            _715 <= _385;
        36:
            _715 <= _385;
        37:
            _715 <= _385;
        38:
            _715 <= _385;
        39:
            _715 <= _385;
        40:
            _715 <= _385;
        41:
            _715 <= _385;
        42:
            _715 <= _385;
        43:
            _715 <= _385;
        44:
            _715 <= _385;
        45:
            _715 <= _385;
        46:
            _715 <= _385;
        47:
            _715 <= _385;
        48:
            _715 <= _385;
        49:
            _715 <= _385;
        50:
            _715 <= _385;
        51:
            _715 <= _385;
        52:
            _715 <= _385;
        53:
            _715 <= _385;
        54:
            _715 <= _385;
        55:
            _715 <= _385;
        56:
            _715 <= _385;
        57:
            _715 <= _385;
        58:
            _715 <= _385;
        59:
            _715 <= _385;
        60:
            _715 <= _385;
        61:
            _715 <= _385;
        62:
            _715 <= _385;
        default:
            _715 <= _385;
        endcase
    end
    assign _634 = _627[827:796];
    assign _11 = _634;
    assign _635 = _627[699:668];
    assign _12 = _635;
    assign _636 = _627[571:540];
    assign _13 = _636;
    assign _637 = _627[443:412];
    assign _14 = _637;
    assign _638 = _627[315:284];
    assign _15 = _638;
    assign _687 = 31'b0000000000000000000000000000000;
    assign _688 = { _687,
                    _571 };
    assign _639 = _627[1011:996];
    assign _16 = _639;
    assign _685 = 16'b0000000000000000;
    assign _686 = { _685,
                    _16 };
    assign _640 = _627[214:210];
    assign _17 = _640;
    assign _683 = 27'b000000000000000000000000000;
    assign _684 = { _683,
                    _17 };
    assign _681 = _289[30:0];
    assign _641 = _627[862:862];
    assign _18 = _641;
    assign _682 = { _18,
                    _681 };
    always @* begin
        case (_224)
        0:
            _689 <= _252;
        1:
            _689 <= _682;
        2:
            _689 <= _325;
        3:
            _689 <= _684;
        4:
            _689 <= _686;
        5:
            _689 <= _355;
        6:
            _689 <= _688;
        7:
            _689 <= _385;
        8:
            _689 <= _385;
        9:
            _689 <= _385;
        10:
            _689 <= _385;
        11:
            _689 <= _15;
        12:
            _689 <= _14;
        13:
            _689 <= _13;
        14:
            _689 <= _12;
        default:
            _689 <= _11;
        endcase
    end
    assign _642 = _627[795:764];
    assign _19 = _642;
    assign _643 = _627[667:636];
    assign _20 = _643;
    assign _644 = _627[539:508];
    assign _21 = _644;
    assign _645 = _627[411:380];
    assign _22 = _645;
    assign _646 = _627[283:252];
    assign _23 = _646;
    assign _679 = { _687,
                    _559 };
    assign _647 = _627[995:980];
    assign _24 = _647;
    assign _677 = { _685,
                    _24 };
    assign _648 = _627[209:205];
    assign _25 = _648;
    assign _675 = { _683,
                    _25 };
    assign _672 = _277[30:0];
    assign _649 = _627[861:861];
    assign _26 = _649;
    assign _673 = { _26,
                    _672 };
    always @* begin
        case (_224)
        0:
            _680 <= _240;
        1:
            _680 <= _673;
        2:
            _680 <= _313;
        3:
            _680 <= _675;
        4:
            _680 <= _677;
        5:
            _680 <= _345;
        6:
            _680 <= _679;
        7:
            _680 <= _385;
        8:
            _680 <= _385;
        9:
            _680 <= _385;
        10:
            _680 <= _385;
        11:
            _680 <= _23;
        12:
            _680 <= _22;
        13:
            _680 <= _21;
        14:
            _680 <= _20;
        default:
            _680 <= _19;
        endcase
    end
    assign _650 = _627[763:732];
    assign _27 = _650;
    assign _651 = _627[635:604];
    assign _28 = _651;
    assign _652 = _627[507:476];
    assign _29 = _652;
    assign _653 = _627[379:348];
    assign _30 = _653;
    assign _654 = _627[251:220];
    assign _31 = _654;
    assign _670 = { _687,
                    _547 };
    assign _655 = _627[979:964];
    assign _32 = _655;
    assign _668 = { _685,
                    _32 };
    assign _656 = _627[204:200];
    assign _33 = _656;
    assign _666 = { _683,
                    _33 };
    assign _663 = _265[30:0];
    assign _623 = _63[4:4];
    assign _620 = 6'b011000;
    assign _621 = _163 == _620;
    assign _619 = _125 & _161;
    assign _622 = _619 & _621;
    assign _624 = _622 & _623;
    assign _617 = _63[5:5];
    assign _615 = _163 == _620;
    assign _613 = _125 & _161;
    assign _616 = _613 & _615;
    assign _618 = _616 & _617;
    assign _611 = _63[6:6];
    assign _609 = _163 == _620;
    assign _607 = _125 & _161;
    assign _610 = _607 & _609;
    assign _612 = _610 & _611;
    assign _625 = { gnd,
                    _612,
                    _618,
                    _624 };
    assign _604 = _163 == _620;
    assign _602 = _125 & _161;
    assign _605 = _602 & _604;
    assign _601 = 4'b0000;
    assign _598 = 4'b0111;
    assign _597 = _63[3:0];
    assign _599 = _597 & _598;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _606 <= _601;
        else
            if (_605)
                _606 <= _599;
    end
    assign _592 = 2'b00;
    assign _593 = _492 == _592;
    assign _590 = _500 & _507;
    assign _591 = _590 & _516;
    assign _594 = _591 & _593;
    assign _587 = 2'b01;
    assign _588 = _492 == _587;
    assign _585 = _500 & _507;
    assign _586 = _585 & _516;
    assign _589 = _586 & _588;
    assign _582 = 2'b10;
    assign _583 = _492 == _582;
    assign _580 = _500 & _507;
    assign _581 = _580 & _516;
    assign _584 = _581 & _583;
    assign _577 = 2'b11;
    assign _578 = _492 == _577;
    assign _575 = _500 & _507;
    assign _576 = _575 & _516;
    assign _579 = _576 & _578;
    assign _596 = { _698,
                    _579,
                    _584,
                    _589,
                    _594,
                    _711 };
    assign _568 = 4'b0110;
    assign _569 = _224 == _568;
    assign _566 = _220 == _582;
    assign _564 = _125 & _218;
    assign _567 = _564 & _566;
    assign _570 = _567 & _569;
    assign _563 = 1'b0;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _571 <= _563;
        else
            if (_570)
                _571 <= gnd;
    end
    assign _572 = { _687,
                    _571 };
    assign _557 = _224 == _568;
    assign _554 = _220 == _587;
    assign _552 = _125 & _218;
    assign _555 = _552 & _554;
    assign _558 = _555 & _557;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _559 <= _563;
        else
            if (_558)
                _559 <= gnd;
    end
    assign _560 = { _687,
                    _559 };
    assign _545 = _224 == _568;
    assign _542 = _220 == _592;
    assign _540 = _125 & _218;
    assign _543 = _540 & _542;
    assign _546 = _543 & _545;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _547 <= _563;
        else
            if (_546)
                _547 <= gnd;
    end
    assign _548 = { _687,
                    _547 };
    assign _536 = _63[15:0];
    assign _533 = _163[5:5];
    assign _534 = ~ _533;
    assign _530 = _152[8:8];
    assign _527 = _152[9:9];
    assign _528 = ~ _527;
    assign _529 = _155 & _528;
    assign _531 = _529 & _530;
    assign _532 = _531 & _125;
    assign _535 = _532 & _534;
    assign _526 = _63[15:0];
    assign _524 = _220 < _577;
    assign _520 = 4'b0100;
    assign _521 = _224 == _520;
    assign _519 = _125 & _218;
    assign _522 = _519 & _521;
    assign _525 = _522 & _524;
    assign _512 = _34[11:11];
    assign _511 = _34[10:10];
    assign _510 = _34[9:9];
    assign _657 = _627[135:104];
    assign _34 = _657;
    assign _509 = _34[8:8];
    always @* begin
        case (_492)
        0:
            _513 <= _509;
        1:
            _513 <= _510;
        2:
            _513 <= _511;
        default:
            _513 <= _512;
        endcase
    end
    always @(posedge _47) begin
        if (_373)
            _516 <= _513;
    end
    assign _517 = ~ _516;
    assign _506 = _492 < _577;
    assign _502 = 4'b0101;
    assign _501 = _163[5:2];
    assign _503 = _501 == _502;
    assign _504 = _161 & _503;
    assign _507 = _504 & _506;
    assign _498 = 5'b01000;
    assign _499 = _116 == _498;
    assign _496 = _88 & _98;
    assign _497 = _496 & _120;
    assign _500 = _497 & _499;
    assign _508 = _500 & _507;
    assign _518 = _508 & _517;
    assign _492 = _163[1:0];
    assign _494 = _492 < _577;
    assign _488 = _163[5:2];
    assign _490 = _488 == _520;
    assign _487 = _125 & _161;
    assign _491 = _487 & _490;
    assign _495 = _491 & _494;
    assign _483 = 6'b000100;
    assign _484 = _163 == _483;
    assign _482 = _125 & _161;
    assign _485 = _482 & _484;
    assign _486 = _485 ? _63 : _385;
    assign _480 = _63[7:0];
    assign _476 = 6'b000111;
    assign _477 = _163 == _476;
    assign _475 = _125 & _161;
    assign _478 = _475 & _477;
    assign _481 = _478 ? _480 : _711;
    assign _473 = _63[7:0];
    assign _469 = 6'b000110;
    assign _470 = _163 == _469;
    assign _468 = _125 & _161;
    assign _471 = _468 & _470;
    assign _474 = _471 ? _473 : _711;
    assign _463 = _301[31:30];
    assign _462 = _63[31:30];
    assign _464 = _462 == _463;
    assign _465 = ~ _464;
    assign _459 = 4'b0010;
    assign _460 = _224 == _459;
    assign _457 = _220 == _592;
    assign _455 = _125 & _218;
    assign _458 = _455 & _457;
    assign _461 = _458 & _460;
    assign _466 = _461 & _465;
    assign _451 = _313[31:30];
    assign _450 = _63[31:30];
    assign _452 = _450 == _451;
    assign _453 = ~ _452;
    assign _448 = _224 == _459;
    assign _445 = _220 == _587;
    assign _443 = _125 & _218;
    assign _446 = _443 & _445;
    assign _449 = _446 & _448;
    assign _454 = _449 & _453;
    assign _439 = _325[31:30];
    assign _438 = _63[31:30];
    assign _440 = _438 == _439;
    assign _441 = ~ _440;
    assign _436 = _224 == _459;
    assign _433 = _220 == _582;
    assign _431 = _125 & _218;
    assign _434 = _431 & _433;
    assign _437 = _434 & _436;
    assign _442 = _437 & _441;
    assign _467 = { gnd,
                    _442,
                    _454,
                    _466 };
    assign _428 = _63[8:8];
    assign _429 = _416 & _428;
    assign _426 = _63[9:9];
    assign _427 = _416 & _426;
    assign _424 = _63[10:10];
    assign _425 = _416 & _424;
    assign _430 = { gnd,
                    _425,
                    _427,
                    _429 };
    assign _421 = _63[4:4];
    assign _422 = _416 & _421;
    assign _419 = _63[5:5];
    assign _420 = _416 & _419;
    assign _417 = _63[6:6];
    assign _414 = 6'b000010;
    assign _415 = _163 == _414;
    assign _413 = _125 & _161;
    assign _416 = _413 & _415;
    assign _418 = _416 & _417;
    assign _423 = { gnd,
                    _418,
                    _420,
                    _422 };
    assign _36 = uio_in;
    assign _412 = { _711,
                    _49,
                    _411,
                    _36 };
    assign _361 = 6'b001010;
    assign _362 = _163 == _361;
    assign _360 = _125 & _161;
    assign _363 = _360 & _362;
    assign _357 = _63[23:0];
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _364 <= _381;
        else
            if (_363)
                _364 <= _357;
    end
    assign _365 = { _711,
                    _364 };
    assign _353 = _224 == _502;
    assign _350 = _220 == _582;
    assign _348 = _125 & _218;
    assign _351 = _348 & _350;
    assign _354 = _351 & _353;
    assign _346 = 32'b00010100000000000000000000000000;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _355 <= _346;
        else
            if (_354)
                _355 <= _63;
    end
    assign _343 = _224 == _502;
    assign _340 = _220 == _587;
    assign _338 = _125 & _218;
    assign _341 = _338 & _340;
    assign _344 = _341 & _343;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _345 <= _346;
        else
            if (_344)
                _345 <= _63;
    end
    assign _333 = _224 == _502;
    assign _330 = _220 == _592;
    assign _328 = _125 & _218;
    assign _331 = _328 & _330;
    assign _334 = _331 & _333;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _335 <= _346;
        else
            if (_334)
                _335 <= _63;
    end
    assign _323 = _224 == _459;
    assign _320 = _220 == _582;
    assign _318 = _125 & _218;
    assign _321 = _318 & _320;
    assign _324 = _321 & _323;
    assign _316 = 32'b00000000000011000000000000000000;
    assign _314 = 32'b11111111111111110000000000000000;
    assign _315 = _63 & _314;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _325 <= _316;
        else
            if (_324)
                _325 <= _315;
    end
    assign _311 = _224 == _459;
    assign _308 = _220 == _587;
    assign _306 = _125 & _218;
    assign _309 = _306 & _308;
    assign _312 = _309 & _311;
    assign _303 = _63 & _314;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _313 <= _316;
        else
            if (_312)
                _313 <= _303;
    end
    assign _299 = _224 == _459;
    assign _296 = _220 == _592;
    assign _294 = _125 & _218;
    assign _297 = _294 & _296;
    assign _300 = _297 & _299;
    assign _291 = _63 & _314;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _301 <= _316;
        else
            if (_300)
                _301 <= _291;
    end
    assign _286 = 4'b0001;
    assign _287 = _224 == _286;
    assign _284 = _220 == _582;
    assign _282 = _125 & _218;
    assign _285 = _282 & _284;
    assign _288 = _285 & _287;
    assign _280 = 32'b00000000000000011111000000000000;
    assign _278 = 32'b01111111111111111111111110011111;
    assign _279 = _63 & _278;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _289 <= _280;
        else
            if (_288)
                _289 <= _279;
    end
    assign _275 = _224 == _286;
    assign _272 = _220 == _587;
    assign _270 = _125 & _218;
    assign _273 = _270 & _272;
    assign _276 = _273 & _275;
    assign _267 = _63 & _278;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _277 <= _280;
        else
            if (_276)
                _277 <= _267;
    end
    assign _263 = _224 == _286;
    assign _260 = _220 == _592;
    assign _258 = _125 & _218;
    assign _261 = _258 & _260;
    assign _264 = _261 & _263;
    assign _255 = _63 & _278;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _265 <= _280;
        else
            if (_264)
                _265 <= _255;
    end
    assign _250 = _224 == _601;
    assign _247 = _220 == _582;
    assign _245 = _125 & _218;
    assign _248 = _245 & _247;
    assign _251 = _248 & _250;
    assign _243 = 32'b00000000000000010000000000000000;
    assign _241 = 32'b11111111111111111111111100000000;
    assign _242 = _63 & _241;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _252 <= _243;
        else
            if (_251)
                _252 <= _242;
    end
    assign _238 = _224 == _601;
    assign _235 = _220 == _587;
    assign _233 = _125 & _218;
    assign _236 = _233 & _235;
    assign _239 = _236 & _238;
    assign _230 = _63 & _241;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _240 <= _243;
        else
            if (_239)
                _240 <= _230;
    end
    assign _163 = _152[7:2];
    assign _207 = _163 == _414;
    assign _205 = _125 & _161;
    assign _208 = _205 & _207;
    assign _200 = _63[3:0];
    assign _202 = _200 & _598;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _209 <= _601;
        else
            if (_208)
                _209 <= _202;
    end
    pio_block
        pio_block
        ( .clock(_47),
          .rst_n(core_rst_n),
          .sm_enable(_209),
          .clkdiv0(_228),
          .clkdiv1(_240),
          .clkdiv2(_252),
          .clkdiv3(_385),
          .execctrl0(_265),
          .execctrl1(_277),
          .execctrl2(_289),
          .execctrl3(_385),
          .shiftctrl0(_301),
          .shiftctrl1(_313),
          .shiftctrl2(_325),
          .shiftctrl3(_385),
          .pinctrl0(_335),
          .pinctrl1(_345),
          .pinctrl2(_355),
          .pinctrl3(_385),
          .sync_bypass(_365),
          .pins_in(_412),
          .sm_restart(_423),
          .clkdiv_restart(_430),
          .fifo_flush(_467),
          .irq_clear(_474),
          .irq_force(_481),
          .fdebug_clear(_486),
          .txf_push(_495),
          .txf_sm(_492),
          .txf_data(_63),
          .rxf_pop(_518),
          .rxf_sm(_492),
          .instr_write(_525),
          .instr_sm(_220),
          .instr_data(_526),
          .imem_write(_535),
          .imem_addr(_163),
          .imem_data(_536),
          .ext0(_548),
          .ext1(_560),
          .ext2(_572),
          .ext3(_385),
          .fdebug_set(_596),
          .halt(_606),
          .step(_625),
          .dbg_instr3(_627[1027:1012]),
          .dbg_instr2(_627[1011:996]),
          .dbg_instr1(_627[995:980]),
          .dbg_instr0(_627[979:964]),
          .dbg_phase3(_627[963:939]),
          .dbg_phase2(_627[938:914]),
          .dbg_phase1(_627[913:889]),
          .dbg_phase0(_627[888:864]),
          .dbg_exec_stalled3(_627[863:863]),
          .dbg_exec_stalled2(_627[862:862]),
          .dbg_exec_stalled1(_627[861:861]),
          .dbg_exec_stalled0(_627[860:860]),
          .dbg_cnt3(_627[859:828]),
          .dbg_cnt2(_627[827:796]),
          .dbg_cnt1(_627[795:764]),
          .dbg_cnt0(_627[763:732]),
          .dbg_osr3(_627[731:700]),
          .dbg_osr2(_627[699:668]),
          .dbg_osr1(_627[667:636]),
          .dbg_osr0(_627[635:604]),
          .dbg_isr3(_627[603:572]),
          .dbg_isr2(_627[571:540]),
          .dbg_isr1(_627[539:508]),
          .dbg_isr0(_627[507:476]),
          .dbg_y3(_627[475:444]),
          .dbg_y2(_627[443:412]),
          .dbg_y1(_627[411:380]),
          .dbg_y0(_627[379:348]),
          .dbg_x3(_627[347:316]),
          .dbg_x2(_627[315:284]),
          .dbg_x1(_627[283:252]),
          .dbg_x0(_627[251:220]),
          .dbg_pc3(_627[219:215]),
          .dbg_pc2(_627[214:210]),
          .dbg_pc1(_627[209:205]),
          .dbg_pc0(_627[204:200]),
          .fdebug(_627[199:168]),
          .flevel(_627[167:136]),
          .fstat(_627[135:104]),
          .rxf_data(_627[103:72]),
          .irq(_627[71:64]),
          .pins_oe(_627[63:32]),
          .pins_out(_627[31:0]) );
    assign _658 = _627[860:860];
    assign _37 = _658;
    assign _664 = { _37,
                    _663 };
    assign _226 = _224 == _601;
    assign _222 = _220 == _592;
    assign _123 = 5'b11111;
    assign _124 = _116 == _123;
    assign _121 = ~ _120;
    assign _99 = _88 & _98;
    assign _122 = _99 & _121;
    assign _125 = _122 & _124;
    assign _219 = _125 & _218;
    assign _223 = _219 & _222;
    assign _227 = _223 & _226;
    assign _211 = _63 & _241;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _228 <= _243;
        else
            if (_227)
                _228 <= _211;
    end
    assign _224 = _152[5:2];
    always @* begin
        case (_224)
        0:
            _671 <= _228;
        1:
            _671 <= _664;
        2:
            _671 <= _301;
        3:
            _671 <= _666;
        4:
            _671 <= _668;
        5:
            _671 <= _335;
        6:
            _671 <= _670;
        7:
            _671 <= _385;
        8:
            _671 <= _385;
        9:
            _671 <= _385;
        10:
            _671 <= _385;
        11:
            _671 <= _31;
        12:
            _671 <= _30;
        13:
            _671 <= _29;
        14:
            _671 <= _28;
        default:
            _671 <= _27;
        endcase
    end
    assign _220 = _152[7:6];
    always @* begin
        case (_220)
        0:
            _690 <= _671;
        1:
            _690 <= _680;
        2:
            _690 <= _689;
        default:
            _690 <= _385;
        endcase
    end
    assign _216 = _152[8:8];
    assign _217 = ~ _216;
    assign _214 = _152[9:9];
    assign _215 = _155 & _214;
    assign _218 = _215 & _217;
    assign _691 = _218 ? _690 : _385;
    assign _159 = _152[8:8];
    assign _160 = ~ _159;
    assign _156 = _152[9:9];
    assign _157 = ~ _156;
    assign _154 = 6'b000000;
    assign _659 = _63[30:0];
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _662 <= _687;
        else
            if (_88)
                _662 <= _659;
    end
    assign _38 = _662;
    assign _63 = { _38,
                   _62 };
    assign _146 = _63[15:2];
    assign _148 = { _146,
                    _592 };
    assign _143 = 16'b0000000000000100;
    assign _144 = _39 + _143;
    assign _39 = _152;
    assign _137 = 5'b00001;
    assign _138 = _116 == _137;
    assign _135 = ~ _98;
    assign _136 = _88 & _135;
    assign _139 = _136 & _138;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _140 <= gnd;
        else
            if (_139)
                _140 <= _62;
    end
    assign _141 = ~ _140;
    assign _131 = _116 == _498;
    assign _129 = _116 == _123;
    assign _132 = _120 ? _131 : _129;
    assign _127 = _88 & _98;
    assign _133 = _127 & _132;
    assign _142 = _133 & _141;
    assign _145 = _142 ? _144 : _39;
    assign _126 = _88 & _106;
    assign _149 = _126 ? _148 : _145;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _152 <= _685;
        else
            _152 <= _149;
    end
    assign _153 = _152[15:10];
    assign _155 = _153 == _154;
    assign _158 = _155 & _157;
    assign _161 = _158 & _160;
    assign _716 = _161 ? _715 : _691;
    assign _40 = _716;
    assign _374 = _43[30:0];
    assign _376 = { _374,
                    _563 };
    assign _371 = 5'b00111;
    assign _372 = _116 == _371;
    assign _117 = 5'b00000;
    assign _118 = _116 == _117;
    assign _101 = ~ _98;
    assign _102 = _88 & _101;
    assign _119 = _102 & _118;
    assign _52 = _49[6:6];
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _60 <= gnd;
        else
            _60 <= _52;
    end
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _62 <= gnd;
        else
            _62 <= _60;
    end
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _120 <= gnd;
        else
            if (_119)
                _120 <= _62;
    end
    assign _92 = 5'b10111;
    assign _108 = _41 + _137;
    assign _105 = _41 == _92;
    assign _103 = ~ _42;
    assign _106 = _103 & _105;
    assign _110 = _106 ? _117 : _108;
    assign _111 = _88 ? _110 : _41;
    assign _113 = _90 ? _117 : _111;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _116 <= _117;
        else
            _116 <= _113;
    end
    assign _41 = _116;
    assign _93 = _41 == _92;
    assign _94 = _88 & _93;
    assign _42 = _98;
    assign _95 = _42 | _94;
    assign _91 = ~ _90;
    assign _96 = _91 & _95;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _98 <= gnd;
        else
            _98 <= _96;
    end
    assign _369 = _88 & _98;
    assign _370 = _369 & _120;
    assign _373 = _370 & _372;
    assign _377 = _373 ? _40 : _376;
    assign _43 = _386;
    assign _87 = ~ _86;
    assign _83 = ~ _82;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _75 <= gnd;
        else
            _75 <= _73;
    end
    assign _76 = ~ _75;
    assign _69 = _49[5:5];
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _71 <= gnd;
        else
            _71 <= _69;
    end
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _73 <= gnd;
        else
            _73 <= _71;
    end
    assign _77 = _73 & _76;
    assign _84 = _77 & _83;
    assign _88 = _84 & _87;
    assign _378 = _88 ? _377 : _43;
    assign _367 = ~ _86;
    assign _368 = _82 & _367;
    assign _380 = _368 ? _385 : _378;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _86 <= vdd;
        else
            _86 <= _82;
    end
    assign gnd = 1'b0;
    assign _45 = rst_n;
    assign vdd = 1'b1;
    always @(posedge _47 or negedge _45) begin
        if (_45 == 0)
            rst_sync1 <= gnd;
        else
            rst_sync1 <= vdd;
    end
    always @(posedge _47 or negedge _45) begin
        if (_45 == 0)
            core_rst_n <= gnd;
        else
            core_rst_n <= rst_sync1;
    end
    assign _47 = clk;
    assign _49 = ui_in;
    assign _78 = _49[7:7];
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _80 <= vdd;
        else
            _80 <= _78;
    end
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _82 <= vdd;
        else
            _82 <= _80;
    end
    assign _89 = ~ _82;
    assign _90 = _89 & _86;
    assign _383 = _90 ? _382 : _380;
    always @(posedge _47 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _386 <= _385;
        else
            _386 <= _383;
    end
    assign _387 = _386[31:31];
    assign _411 = { _387,
                    _409,
                    _410 };
    assign uo_out = _411;
    assign uio_out = _186;
    assign uio_oe = _184;

endmodule
