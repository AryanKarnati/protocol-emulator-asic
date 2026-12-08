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
    dbg_sel,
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
    dbg_instr3,
    dbg_word0,
    dbg_word1,
    dbg_word2,
    dbg_word3
);

    input [3:0] dbg_sel;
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
    output [31:0] dbg_word0;
    output [31:0] dbg_word1;
    output [31:0] dbg_word2;
    output [31:0] dbg_word3;

    wire [31:0] _165;
    wire _328;
    wire [30:0] _327;
    wire [31:0] _329;
    wire [15:0] _325;
    wire [31:0] _326;
    wire [26:0] _322;
    wire [31:0] _324;
    wire [30:0] _320;
    wire [31:0] _321;
    reg [31:0] _336;
    wire _359;
    wire [31:0] _360;
    wire [31:0] _357;
    wire [31:0] _355;
    wire [30:0] _351;
    wire [31:0] _352;
    reg [31:0] _367;
    wire _390;
    wire [31:0] _391;
    wire [31:0] _388;
    wire [31:0] _386;
    wire [30:0] _382;
    wire [31:0] _383;
    wire [3:0] _5;
    reg [31:0] _398;
    wire [15:0] _415;
    wire [15:0] _414;
    wire [15:0] _416;
    wire [24:0] _418;
    wire [24:0] _417;
    wire [24:0] _419;
    wire [24:0] _420;
    wire [24:0] _421;
    wire [24:0] _422;
    wire _424;
    wire _423;
    wire _425;
    wire _319;
    wire _350;
    wire _381;
    wire [31:0] _426;
    wire [31:0] _335;
    wire [31:0] _366;
    wire [31:0] _397;
    wire [31:0] _427;
    wire [31:0] _334;
    wire [31:0] _365;
    wire [31:0] _396;
    wire [31:0] _428;
    wire [31:0] _333;
    wire [31:0] _364;
    wire [31:0] _395;
    wire [31:0] _429;
    wire [31:0] _332;
    wire [31:0] _363;
    wire [31:0] _394;
    wire [31:0] _430;
    wire [31:0] _331;
    wire [31:0] _362;
    wire [31:0] _393;
    wire [4:0] _432;
    wire [4:0] _431;
    wire [4:0] _433;
    wire _515;
    wire _514;
    wire _513;
    wire [4:0] _512;
    wire _511;
    wire _510;
    wire _509;
    wire _507;
    wire _506;
    wire _505;
    wire _503;
    wire _502;
    wire _501;
    wire _500;
    wire _499;
    wire [31:0] _44;
    wire _498;
    wire [31:0] _516;
    wire _495;
    wire _494;
    wire _493;
    wire _491;
    wire _490;
    wire _489;
    wire _487;
    wire _472;
    wire _457;
    wire _441;
    wire _440;
    wire _439;
    wire _438;
    wire _437;
    wire _436;
    wire [31:0] _496;
    wire [31:0] _46;
    wire [31:0] _434;
    wire [31:0] _47;
    wire [31:0] _435;
    wire [31:0] _497;
    wire [31:0] _517;
    reg [31:0] fdebug_q;
    wire _551;
    wire _550;
    wire _549;
    wire _548;
    wire _546;
    wire _545;
    wire _544;
    wire _543;
    wire _541;
    wire _540;
    wire _539;
    wire _538;
    wire _536;
    wire _535;
    wire _534;
    wire _533;
    wire _531;
    wire _530;
    wire _529;
    wire _528;
    wire _526;
    wire _525;
    wire _524;
    wire _523;
    wire [7:0] _521;
    wire [31:0] _552;
    wire _560;
    wire _559;
    wire _558;
    wire [31:0] _569;
    wire [31:0] _576;
    wire _562;
    wire [31:0] _578;
    wire [31:0] _573;
    wire _563;
    wire [31:0] _575;
    wire [31:0] _570;
    wire _564;
    wire [31:0] _572;
    reg [31:0] rxf_data_0;
    wire _410;
    wire _409;
    wire [1:0] _411;
    wire [29:0] _408;
    wire [31:0] _412;
    wire [31:0] _53;
    wire [31:0] _55;
    wire [31:0] _57;
    wire [31:0] _59;
    wire [31:0] _61;
    wire [31:0] _63;
    wire [31:0] _65;
    wire [31:0] _67;
    wire [31:0] _400;
    wire [31:0] _401;
    wire [31:0] _402;
    wire [31:0] _403;
    wire [31:0] _404;
    wire [31:0] _405;
    wire [31:0] _406;
    wire [31:0] _407;
    wire [31:0] _413;
    wire [31:0] _599;
    wire [7:0] _600;
    wire [7:0] _601;
    wire [31:0] _69;
    wire [31:0] _613;
    wire [31:0] _614;
    wire [31:0] _611;
    wire [31:0] _610;
    wire [31:0] _612;
    wire [31:0] _615;
    wire [31:0] _609;
    wire [31:0] _616;
    wire [31:0] _607;
    wire [31:0] _606;
    wire [31:0] _608;
    wire [31:0] _617;
    wire [31:0] _605;
    wire [31:0] _618;
    wire [31:0] _603;
    wire [31:0] _602;
    wire [31:0] _604;
    wire [31:0] _619;
    reg [31:0] pins_oe_q;
    wire [31:0] _71;
    wire [31:0] _634;
    wire [31:0] _635;
    wire [31:0] _632;
    wire [31:0] _631;
    wire [31:0] _633;
    wire [31:0] _636;
    wire [31:0] _630;
    wire [31:0] _637;
    wire [31:0] _628;
    wire [31:0] _627;
    wire [31:0] _629;
    wire [31:0] _638;
    wire [31:0] _626;
    wire [31:0] _639;
    wire [31:0] _624;
    wire _316;
    wire _315;
    wire _645;
    wire _646;
    wire _72;
    wire [7:0] _74;
    wire [7:0] _592;
    wire [7:0] _590;
    wire [7:0] _589;
    wire [7:0] _591;
    wire [7:0] _593;
    wire [7:0] _76;
    wire [7:0] _584;
    wire _347;
    wire _346;
    wire _647;
    wire _648;
    wire _77;
    wire [3:0] _532;
    wire [3:0] _78;
    wire _567;
    wire _79;
    wire [3:0] _537;
    wire [3:0] _80;
    wire _555;
    wire _81;
    wire [1:0] _467;
    wire _468;
    wire _469;
    wire [31:0] _466;
    wire _465;
    wire _464;
    wire _462;
    wire _463;
    wire _460;
    wire _459;
    wire _458;
    wire [77:0] _471;
    wire [31:0] _649;
    wire [31:0] _82;
    wire [4:0] _354;
    reg [15:0] _842;
    wire [15:0] _83;
    wire _344;
    wire _345;
    wire [31:0] _85;
    wire [31:0] _87;
    wire [31:0] _89;
    wire [7:0] _342;
    wire [31:0] _91;
    wire [15:0] _341;
    wire _340;
    wire _339;
    wire _338;
    wire [371:0] _349;
    wire [7:0] _582;
    wire [3:0] _93;
    wire _378;
    wire [3:0] _95;
    wire _377;
    wire gnd;
    wire _843;
    wire _844;
    wire _96;
    wire [3:0] _542;
    wire [3:0] _97;
    wire _568;
    wire _98;
    wire [3:0] _547;
    wire [3:0] _99;
    wire _556;
    wire _100;
    wire [1:0] _482;
    wire _483;
    wire _484;
    wire [31:0] _481;
    wire _480;
    wire _479;
    wire _477;
    wire _478;
    wire _475;
    wire _474;
    wire _473;
    wire [77:0] _486;
    wire [31:0] _845;
    wire [31:0] _101;
    wire [4:0] _385;
    reg [15:0] _846;
    wire [15:0] _102;
    wire _375;
    wire _376;
    wire [31:0] _104;
    wire [31:0] _106;
    wire [31:0] _108;
    wire [7:0] _373;
    wire [31:0] _110;
    wire [15:0] _372;
    wire _371;
    wire _370;
    wire _369;
    wire [371:0] _380;
    wire [7:0] _581;
    wire [7:0] _583;
    wire [7:0] _585;
    wire [7:0] _586;
    wire [7:0] _587;
    wire [7:0] _588;
    wire [7:0] _594;
    wire [7:0] _595;
    reg [7:0] irq_q;
    wire [7:0] _111;
    wire [3:0] _522;
    wire [3:0] _112;
    wire _566;
    wire _113;
    wire [3:0] _527;
    wire [3:0] _114;
    wire _554;
    wire _115;
    wire [1:0] _452;
    wire [1:0] _117;
    wire _453;
    wire _119;
    wire _454;
    wire [31:0] _451;
    wire _450;
    wire _449;
    wire [31:0] _121;
    wire [1:0] _123;
    wire _447;
    wire _125;
    wire _448;
    wire [3:0] _127;
    wire _445;
    wire _444;
    wire _443;
    wire [77:0] _456;
    wire [31:0] _847;
    wire [31:0] _128;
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
    wire _230;
    wire _229;
    wire _232;
    wire _227;
    wire _226;
    wire _225;
    wire _228;
    wire _223;
    wire _222;
    wire _221;
    wire _224;
    wire _219;
    wire _218;
    wire _217;
    wire _220;
    wire _215;
    wire _214;
    wire _213;
    wire _216;
    wire _211;
    wire _210;
    wire _209;
    wire _212;
    wire _207;
    wire _206;
    wire _205;
    wire _208;
    wire _203;
    wire _202;
    wire _201;
    wire _204;
    wire _199;
    wire _198;
    wire _197;
    wire _200;
    wire _195;
    wire _194;
    wire _193;
    wire _196;
    wire _191;
    wire _190;
    wire _189;
    wire _192;
    wire _187;
    wire vdd;
    wire [31:0] _130;
    reg [31:0] in_r1;
    reg [31:0] in_r2;
    reg [31:0] in_r3;
    wire _186;
    wire [31:0] _132;
    wire _175;
    wire _188;
    wire [31:0] in_sel;
    wire [4:0] _838;
    wire _839;
    wire _840;
    reg [15:0] imem_31;
    wire [4:0] _832;
    wire _833;
    wire _834;
    reg [15:0] imem_30;
    wire [4:0] _826;
    wire _827;
    wire _828;
    reg [15:0] imem_29;
    wire [4:0] _820;
    wire _821;
    wire _822;
    reg [15:0] imem_28;
    wire [4:0] _814;
    wire _815;
    wire _816;
    reg [15:0] imem_27;
    wire [4:0] _808;
    wire _809;
    wire _810;
    reg [15:0] imem_26;
    wire [4:0] _802;
    wire _803;
    wire _804;
    reg [15:0] imem_25;
    wire [4:0] _796;
    wire _797;
    wire _798;
    reg [15:0] imem_24;
    wire [4:0] _790;
    wire _791;
    wire _792;
    reg [15:0] imem_23;
    wire [4:0] _784;
    wire _785;
    wire _786;
    reg [15:0] imem_22;
    wire [4:0] _778;
    wire _779;
    wire _780;
    reg [15:0] imem_21;
    wire [4:0] _772;
    wire _773;
    wire _774;
    reg [15:0] imem_20;
    wire [4:0] _766;
    wire _767;
    wire _768;
    reg [15:0] imem_19;
    wire [4:0] _760;
    wire _761;
    wire _762;
    reg [15:0] imem_18;
    wire [4:0] _754;
    wire _755;
    wire _756;
    reg [15:0] imem_17;
    wire [4:0] _748;
    wire _749;
    wire _750;
    reg [15:0] imem_16;
    wire [4:0] _742;
    wire _743;
    wire _744;
    reg [15:0] imem_15;
    wire [4:0] _736;
    wire _737;
    wire _738;
    reg [15:0] imem_14;
    wire [4:0] _730;
    wire _731;
    wire _732;
    reg [15:0] imem_13;
    wire [4:0] _724;
    wire _725;
    wire _726;
    reg [15:0] imem_12;
    wire [4:0] _718;
    wire _719;
    wire _720;
    reg [15:0] imem_11;
    wire [4:0] _712;
    wire _713;
    wire _714;
    reg [15:0] imem_10;
    wire [4:0] _706;
    wire _707;
    wire _708;
    reg [15:0] imem_9;
    wire [4:0] _700;
    wire _701;
    wire _702;
    reg [15:0] imem_8;
    wire [4:0] _694;
    wire _695;
    wire _696;
    reg [15:0] imem_7;
    wire [4:0] _688;
    wire _689;
    wire _690;
    reg [15:0] imem_6;
    wire [4:0] _682;
    wire _683;
    wire _684;
    reg [15:0] imem_5;
    wire [4:0] _676;
    wire _677;
    wire _678;
    reg [15:0] imem_4;
    wire [4:0] _670;
    wire _671;
    wire _672;
    reg [15:0] imem_3;
    wire [4:0] _664;
    wire _665;
    wire _666;
    reg [15:0] imem_2;
    wire [4:0] _658;
    wire _659;
    wire _660;
    reg [15:0] imem_1;
    wire [5:0] _134;
    wire [4:0] imem_write_idx;
    wire _653;
    wire _136;
    wire _654;
    wire [15:0] _138;
    reg [15:0] imem_0;
    wire [4:0] _323;
    reg [15:0] _848;
    wire [15:0] _139;
    wire [15:0] _141;
    wire [1:0] _143;
    wire _173;
    wire _145;
    wire _174;
    wire [31:0] _147;
    wire [31:0] _149;
    wire [31:0] _151;
    wire [7:0] _171;
    wire [31:0] _153;
    wire [15:0] _170;
    wire [3:0] _155;
    wire _169;
    wire [3:0] _157;
    wire _168;
    wire [3:0] _159;
    wire _167;
    wire _161;
    wire _163;
    wire [371:0] _318;
    wire [31:0] _623;
    wire [31:0] _625;
    wire [31:0] _640;
    reg [31:0] pins_out_q;
    assign _165 = 32'b00000000000000000000000000000000;
    assign _328 = _63[0:0];
    assign _327 = 31'b0000000000000000000000000000000;
    assign _329 = { _327,
                    _328 };
    assign _325 = 16'b0000000000000000;
    assign _326 = { _325,
                    _139 };
    assign _322 = 27'b000000000000000000000000000;
    assign _324 = { _322,
                    _323 };
    assign _320 = _151[30:0];
    assign _321 = { _319,
                    _320 };
    always @* begin
        case (_5)
        0:
            _336 <= _153;
        1:
            _336 <= _321;
        2:
            _336 <= _149;
        3:
            _336 <= _324;
        4:
            _336 <= _326;
        5:
            _336 <= _147;
        6:
            _336 <= _329;
        7:
            _336 <= _165;
        8:
            _336 <= _165;
        9:
            _336 <= _165;
        10:
            _336 <= _165;
        11:
            _336 <= _331;
        12:
            _336 <= _332;
        13:
            _336 <= _333;
        14:
            _336 <= _334;
        default:
            _336 <= _335;
        endcase
    end
    assign _359 = _65[0:0];
    assign _360 = { _327,
                    _359 };
    assign _357 = { _325,
                    _83 };
    assign _355 = { _322,
                    _354 };
    assign _351 = _89[30:0];
    assign _352 = { _350,
                    _351 };
    always @* begin
        case (_5)
        0:
            _367 <= _91;
        1:
            _367 <= _352;
        2:
            _367 <= _87;
        3:
            _367 <= _355;
        4:
            _367 <= _357;
        5:
            _367 <= _85;
        6:
            _367 <= _360;
        7:
            _367 <= _165;
        8:
            _367 <= _165;
        9:
            _367 <= _165;
        10:
            _367 <= _165;
        11:
            _367 <= _362;
        12:
            _367 <= _363;
        13:
            _367 <= _364;
        14:
            _367 <= _365;
        default:
            _367 <= _366;
        endcase
    end
    assign _390 = _67[0:0];
    assign _391 = { _327,
                    _390 };
    assign _388 = { _325,
                    _102 };
    assign _386 = { _322,
                    _385 };
    assign _382 = _108[30:0];
    assign _383 = { _381,
                    _382 };
    assign _5 = dbg_sel;
    always @* begin
        case (_5)
        0:
            _398 <= _110;
        1:
            _398 <= _383;
        2:
            _398 <= _106;
        3:
            _398 <= _386;
        4:
            _398 <= _388;
        5:
            _398 <= _104;
        6:
            _398 <= _391;
        7:
            _398 <= _165;
        8:
            _398 <= _165;
        9:
            _398 <= _165;
        10:
            _398 <= _165;
        11:
            _398 <= _393;
        12:
            _398 <= _394;
        13:
            _398 <= _395;
        14:
            _398 <= _396;
        default:
            _398 <= _397;
        endcase
    end
    assign _415 = _413[15:0];
    assign _414 = _413[15:0];
    assign _416 = _414 ^ _415;
    assign _418 = _413[24:0];
    assign _417 = _413[24:0];
    assign _419 = _417 ^ _418;
    assign _420 = _318[371:347];
    assign _421 = _349[371:347];
    assign _422 = _380[371:347];
    assign _424 = _413[0:0];
    assign _423 = _413[0:0];
    assign _425 = _423 ^ _424;
    assign _319 = _318[346:346];
    assign _350 = _349[346:346];
    assign _381 = _380[346:346];
    assign _426 = _413 ^ _413;
    assign _335 = _318[345:314];
    assign _366 = _349[345:314];
    assign _397 = _380[345:314];
    assign _427 = _413 ^ _413;
    assign _334 = _318[313:282];
    assign _365 = _349[313:282];
    assign _396 = _380[313:282];
    assign _428 = _413 ^ _413;
    assign _333 = _318[281:250];
    assign _364 = _349[281:250];
    assign _395 = _380[281:250];
    assign _429 = _413 ^ _413;
    assign _332 = _318[249:218];
    assign _363 = _349[249:218];
    assign _394 = _380[249:218];
    assign _430 = _413 ^ _413;
    assign _331 = _318[217:186];
    assign _362 = _349[217:186];
    assign _393 = _380[217:186];
    assign _432 = _413[4:0];
    assign _431 = _413[4:0];
    assign _433 = _431 ^ _432;
    assign _515 = _44[0:0];
    assign _514 = _44[1:1];
    assign _513 = _44[2:2];
    assign _512 = 5'b00000;
    assign _511 = _44[8:8];
    assign _510 = _44[9:9];
    assign _509 = _44[10:10];
    assign _507 = _44[16:16];
    assign _506 = _44[17:17];
    assign _505 = _44[18:18];
    assign _503 = _44[24:24];
    assign _502 = _44[25:25];
    assign _501 = _44[26:26];
    assign _500 = _44[28:28];
    assign _499 = _44[29:29];
    assign _44 = fdebug_set;
    assign _498 = _44[30:30];
    assign _516 = { gnd,
                    _498,
                    _499,
                    _500,
                    gnd,
                    _501,
                    _502,
                    _503,
                    _512,
                    _505,
                    _506,
                    _507,
                    _512,
                    _509,
                    _510,
                    _511,
                    _512,
                    _513,
                    _514,
                    _515 };
    assign _495 = _380[184:184];
    assign _494 = _349[184:184];
    assign _493 = _318[184:184];
    assign _491 = _486[77:77];
    assign _490 = _471[77:77];
    assign _489 = _456[77:77];
    assign _487 = _486[38:38];
    assign _472 = _471[38:38];
    assign _457 = _456[38:38];
    assign _441 = _380[183:183];
    assign _440 = _349[183:183];
    assign _439 = _318[183:183];
    assign _438 = _380[185:185];
    assign _437 = _349[185:185];
    assign _436 = _318[185:185];
    assign _496 = { gnd,
                    _436,
                    _437,
                    _438,
                    gnd,
                    _439,
                    _440,
                    _441,
                    _512,
                    _457,
                    _472,
                    _487,
                    _512,
                    _489,
                    _490,
                    _491,
                    _512,
                    _493,
                    _494,
                    _495 };
    assign _46 = fdebug_clear;
    assign _434 = ~ _46;
    assign _47 = fdebug_q;
    assign _435 = _47 & _434;
    assign _497 = _435 | _496;
    assign _517 = _497 | _516;
    always @(posedge _163 or negedge _161) begin
        if (_161 == 0)
            fdebug_q <= _165;
        else
            fdebug_q <= _517;
    end
    assign _551 = _547[0:0];
    assign _550 = _547[1:1];
    assign _549 = _547[2:2];
    assign _548 = _547[3:3];
    assign _546 = _542[0:0];
    assign _545 = _542[1:1];
    assign _544 = _542[2:2];
    assign _543 = _542[3:3];
    assign _541 = _537[0:0];
    assign _540 = _537[1:1];
    assign _539 = _537[2:2];
    assign _538 = _537[3:3];
    assign _536 = _532[0:0];
    assign _535 = _532[1:1];
    assign _534 = _532[2:2];
    assign _533 = _532[3:3];
    assign _531 = _527[0:0];
    assign _530 = _527[1:1];
    assign _529 = _527[2:2];
    assign _528 = _527[3:3];
    assign _526 = _522[0:0];
    assign _525 = _522[1:1];
    assign _524 = _522[2:2];
    assign _523 = _522[3:3];
    assign _521 = 8'b00000000;
    assign _552 = { _521,
                    _523,
                    _524,
                    _525,
                    _526,
                    _528,
                    _529,
                    _530,
                    _531,
                    _533,
                    _534,
                    _535,
                    _536,
                    _538,
                    _539,
                    _540,
                    _541,
                    _543,
                    _544,
                    _545,
                    _546,
                    _548,
                    _549,
                    _550,
                    _551 };
    assign _560 = _486[36:36];
    assign _559 = _471[36:36];
    assign _558 = _456[36:36];
    assign _569 = { _512,
                    _554,
                    _555,
                    _556,
                    _512,
                    _558,
                    _559,
                    _560,
                    _512,
                    _562,
                    _563,
                    _564,
                    _512,
                    _566,
                    _567,
                    _568 };
    assign _576 = _456[70:39];
    assign _562 = _456[76:76];
    assign _578 = _562 ? _165 : _576;
    assign _573 = _471[70:39];
    assign _563 = _471[76:76];
    assign _575 = _563 ? _165 : _573;
    assign _570 = _486[70:39];
    assign _564 = _486[76:76];
    assign _572 = _564 ? _165 : _570;
    always @* begin
        case (_117)
        0:
            rxf_data_0 <= _572;
        1:
            rxf_data_0 <= _575;
        2:
            rxf_data_0 <= _578;
        default:
            rxf_data_0 <= _165;
        endcase
    end
    assign _410 = _93[3:3];
    assign _409 = _95[3:3];
    assign _411 = { _409,
                    _410 };
    assign _408 = 30'b000000000000000000000000000000;
    assign _412 = { _408,
                    _411 };
    assign _53 = ext3;
    assign _55 = pinctrl3;
    assign _57 = shiftctrl3;
    assign _59 = execctrl3;
    assign _61 = clkdiv3;
    assign _63 = ext2;
    assign _65 = ext1;
    assign _67 = ext0;
    assign _400 = _165 ^ _67;
    assign _401 = _400 ^ _65;
    assign _402 = _401 ^ _63;
    assign _403 = _402 ^ _61;
    assign _404 = _403 ^ _59;
    assign _405 = _404 ^ _57;
    assign _406 = _405 ^ _55;
    assign _407 = _406 ^ _53;
    assign _413 = _407 ^ _412;
    assign _599 = _413 ^ _413;
    assign _600 = _599[7:0];
    assign _601 = irq_q | _600;
    assign _69 = pins_oe_q;
    assign _613 = ~ _610;
    assign _614 = _613 & _69;
    assign _611 = _380[132:101];
    assign _610 = _380[100:69];
    assign _612 = _610 & _611;
    assign _615 = _612 | _614;
    assign _609 = ~ _606;
    assign _616 = _609 & _615;
    assign _607 = _349[132:101];
    assign _606 = _349[100:69];
    assign _608 = _606 & _607;
    assign _617 = _608 | _616;
    assign _605 = ~ _602;
    assign _618 = _605 & _617;
    assign _603 = _318[132:101];
    assign _602 = _318[100:69];
    assign _604 = _602 & _603;
    assign _619 = _604 | _618;
    always @(posedge _163 or negedge _161) begin
        if (_161 == 0)
            pins_oe_q <= _165;
        else
            pins_oe_q <= _619;
    end
    assign _71 = pins_out_q;
    assign _634 = ~ _631;
    assign _635 = _634 & _71;
    assign _632 = _380[68:37];
    assign _631 = _380[36:5];
    assign _633 = _631 & _632;
    assign _636 = _633 | _635;
    assign _630 = ~ _627;
    assign _637 = _630 & _636;
    assign _628 = _349[68:37];
    assign _627 = _349[36:5];
    assign _629 = _627 & _628;
    assign _638 = _629 | _637;
    assign _626 = ~ _623;
    assign _639 = _626 & _638;
    assign _624 = _318[68:37];
    assign _316 = _93[2:2];
    assign _315 = _95[2:2];
    assign _645 = imem_write_idx == _323;
    assign _646 = _136 & _645;
    assign _72 = _646;
    assign _74 = irq_force;
    assign _592 = _318[140:133];
    assign _590 = _349[140:133];
    assign _589 = _380[140:133];
    assign _591 = _589 | _590;
    assign _593 = _591 | _592;
    assign _76 = irq_clear;
    assign _584 = _318[148:141];
    assign _347 = _93[1:1];
    assign _346 = _95[1:1];
    assign _647 = imem_write_idx == _354;
    assign _648 = _136 & _647;
    assign _77 = _648;
    assign _532 = _471[74:71];
    assign _78 = _532;
    assign _567 = _471[75:75];
    assign _79 = _567;
    assign _537 = _471[35:32];
    assign _80 = _537;
    assign _555 = _471[37:37];
    assign _81 = _555;
    assign _467 = 2'b01;
    assign _468 = _117 == _467;
    assign _469 = _119 & _468;
    assign _466 = _349[182:151];
    assign _465 = _349[150:150];
    assign _464 = _349[149:149];
    assign _462 = _123 == _467;
    assign _463 = _125 & _462;
    assign _460 = _127[1:1];
    assign _459 = _87[31:31];
    assign _458 = _87[30:30];
    fifo_join
        fifo_join_0
        ( .clk(_163),
          .rst_n(_161),
          .join_tx(_458),
          .join_rx(_459),
          .flush(_460),
          .host_tx_push(_463),
          .host_tx_data(_121),
          .sm_tx_pop(_464),
          .sm_rx_push(_465),
          .sm_rx_data(_466),
          .host_rx_pop(_469),
          .rx_underflow(_471[77:77]),
          .rx_empty(_471[76:76]),
          .rx_full(_471[75:75]),
          .rx_level(_471[74:71]),
          .rx_head(_471[70:39]),
          .tx_dropped(_471[38:38]),
          .tx_empty(_471[37:37]),
          .tx_full(_471[36:36]),
          .tx_level(_471[35:32]),
          .tx_head(_471[31:0]) );
    assign _649 = _471[31:0];
    assign _82 = _649;
    assign _354 = _349[4:0];
    always @* begin
        case (_354)
        0:
            _842 <= imem_0;
        1:
            _842 <= imem_1;
        2:
            _842 <= imem_2;
        3:
            _842 <= imem_3;
        4:
            _842 <= imem_4;
        5:
            _842 <= imem_5;
        6:
            _842 <= imem_6;
        7:
            _842 <= imem_7;
        8:
            _842 <= imem_8;
        9:
            _842 <= imem_9;
        10:
            _842 <= imem_10;
        11:
            _842 <= imem_11;
        12:
            _842 <= imem_12;
        13:
            _842 <= imem_13;
        14:
            _842 <= imem_14;
        15:
            _842 <= imem_15;
        16:
            _842 <= imem_16;
        17:
            _842 <= imem_17;
        18:
            _842 <= imem_18;
        19:
            _842 <= imem_19;
        20:
            _842 <= imem_20;
        21:
            _842 <= imem_21;
        22:
            _842 <= imem_22;
        23:
            _842 <= imem_23;
        24:
            _842 <= imem_24;
        25:
            _842 <= imem_25;
        26:
            _842 <= imem_26;
        27:
            _842 <= imem_27;
        28:
            _842 <= imem_28;
        29:
            _842 <= imem_29;
        30:
            _842 <= imem_30;
        default:
            _842 <= imem_31;
        endcase
    end
    assign _83 = _842;
    assign _344 = _143 == _467;
    assign _345 = _145 & _344;
    assign _85 = pinctrl1;
    assign _87 = shiftctrl1;
    assign _89 = execctrl1;
    assign _342 = _91[15:8];
    assign _91 = clkdiv1;
    assign _341 = _91[31:16];
    assign _340 = _155[1:1];
    assign _339 = _157[1:1];
    assign _338 = _159[1:1];
    sm
        sm_0
        ( .clk(_163),
          .rst_n(_161),
          .sm_num(_467),
          .enable(_338),
          .restart(_339),
          .clkdiv_restart(_340),
          .clkdiv_int(_341),
          .clkdiv_frac(_342),
          .execctrl(_89),
          .shiftctrl(_87),
          .pinctrl(_85),
          .instr_write(_345),
          .instr_data(_141),
          .imem_word(_83),
          .in_sel(in_sel),
          .tx_head(_82),
          .tx_empty(_81),
          .tx_level(_80),
          .rx_full(_79),
          .rx_level(_78),
          .irq_q(_111),
          .imem_abandon(_77),
          .page(gnd),
          .halt(_346),
          .step(_347),
          .phase(_349[371:347]),
          .exec_stalled(_349[346:346]),
          .dbg_cnt(_349[345:314]),
          .osr(_349[313:282]),
          .isr(_349[281:250]),
          .y(_349[249:218]),
          .x(_349[217:186]),
          .illegal(_349[185:185]),
          .rxstall(_349[184:184]),
          .txstall(_349[183:183]),
          .rx_push_data(_349[182:151]),
          .rx_push(_349[150:150]),
          .tx_pop(_349[149:149]),
          .irq_clr(_349[148:141]),
          .irq_set(_349[140:133]),
          .dir_val(_349[132:101]),
          .dir_mask(_349[100:69]),
          .lvl_val(_349[68:37]),
          .lvl_mask(_349[36:5]),
          .pc(_349[4:0]) );
    assign _582 = _349[148:141];
    assign _93 = step;
    assign _378 = _93[0:0];
    assign _95 = halt;
    assign _377 = _95[0:0];
    assign gnd = 1'b0;
    assign _843 = imem_write_idx == _385;
    assign _844 = _136 & _843;
    assign _96 = _844;
    assign _542 = _486[74:71];
    assign _97 = _542;
    assign _568 = _486[75:75];
    assign _98 = _568;
    assign _547 = _486[35:32];
    assign _99 = _547;
    assign _556 = _486[37:37];
    assign _100 = _556;
    assign _482 = 2'b00;
    assign _483 = _117 == _482;
    assign _484 = _119 & _483;
    assign _481 = _380[182:151];
    assign _480 = _380[150:150];
    assign _479 = _380[149:149];
    assign _477 = _123 == _482;
    assign _478 = _125 & _477;
    assign _475 = _127[0:0];
    assign _474 = _106[31:31];
    assign _473 = _106[30:30];
    fifo_join
        fifo_join
        ( .clk(_163),
          .rst_n(_161),
          .join_tx(_473),
          .join_rx(_474),
          .flush(_475),
          .host_tx_push(_478),
          .host_tx_data(_121),
          .sm_tx_pop(_479),
          .sm_rx_push(_480),
          .sm_rx_data(_481),
          .host_rx_pop(_484),
          .rx_underflow(_486[77:77]),
          .rx_empty(_486[76:76]),
          .rx_full(_486[75:75]),
          .rx_level(_486[74:71]),
          .rx_head(_486[70:39]),
          .tx_dropped(_486[38:38]),
          .tx_empty(_486[37:37]),
          .tx_full(_486[36:36]),
          .tx_level(_486[35:32]),
          .tx_head(_486[31:0]) );
    assign _845 = _486[31:0];
    assign _101 = _845;
    assign _385 = _380[4:0];
    always @* begin
        case (_385)
        0:
            _846 <= imem_0;
        1:
            _846 <= imem_1;
        2:
            _846 <= imem_2;
        3:
            _846 <= imem_3;
        4:
            _846 <= imem_4;
        5:
            _846 <= imem_5;
        6:
            _846 <= imem_6;
        7:
            _846 <= imem_7;
        8:
            _846 <= imem_8;
        9:
            _846 <= imem_9;
        10:
            _846 <= imem_10;
        11:
            _846 <= imem_11;
        12:
            _846 <= imem_12;
        13:
            _846 <= imem_13;
        14:
            _846 <= imem_14;
        15:
            _846 <= imem_15;
        16:
            _846 <= imem_16;
        17:
            _846 <= imem_17;
        18:
            _846 <= imem_18;
        19:
            _846 <= imem_19;
        20:
            _846 <= imem_20;
        21:
            _846 <= imem_21;
        22:
            _846 <= imem_22;
        23:
            _846 <= imem_23;
        24:
            _846 <= imem_24;
        25:
            _846 <= imem_25;
        26:
            _846 <= imem_26;
        27:
            _846 <= imem_27;
        28:
            _846 <= imem_28;
        29:
            _846 <= imem_29;
        30:
            _846 <= imem_30;
        default:
            _846 <= imem_31;
        endcase
    end
    assign _102 = _846;
    assign _375 = _143 == _482;
    assign _376 = _145 & _375;
    assign _104 = pinctrl0;
    assign _106 = shiftctrl0;
    assign _108 = execctrl0;
    assign _373 = _110[15:8];
    assign _110 = clkdiv0;
    assign _372 = _110[31:16];
    assign _371 = _155[0:0];
    assign _370 = _157[0:0];
    assign _369 = _159[0:0];
    sm
        sm
        ( .clk(_163),
          .rst_n(_161),
          .sm_num(_482),
          .enable(_369),
          .restart(_370),
          .clkdiv_restart(_371),
          .clkdiv_int(_372),
          .clkdiv_frac(_373),
          .execctrl(_108),
          .shiftctrl(_106),
          .pinctrl(_104),
          .instr_write(_376),
          .instr_data(_141),
          .imem_word(_102),
          .in_sel(in_sel),
          .tx_head(_101),
          .tx_empty(_100),
          .tx_level(_99),
          .rx_full(_98),
          .rx_level(_97),
          .irq_q(_111),
          .imem_abandon(_96),
          .page(gnd),
          .halt(_377),
          .step(_378),
          .phase(_380[371:347]),
          .exec_stalled(_380[346:346]),
          .dbg_cnt(_380[345:314]),
          .osr(_380[313:282]),
          .isr(_380[281:250]),
          .y(_380[249:218]),
          .x(_380[217:186]),
          .illegal(_380[185:185]),
          .rxstall(_380[184:184]),
          .txstall(_380[183:183]),
          .rx_push_data(_380[182:151]),
          .rx_push(_380[150:150]),
          .tx_pop(_380[149:149]),
          .irq_clr(_380[148:141]),
          .irq_set(_380[140:133]),
          .dir_val(_380[132:101]),
          .dir_mask(_380[100:69]),
          .lvl_val(_380[68:37]),
          .lvl_mask(_380[36:5]),
          .pc(_380[4:0]) );
    assign _581 = _380[148:141];
    assign _583 = _581 | _582;
    assign _585 = _583 | _584;
    assign _586 = _585 | _76;
    assign _587 = ~ _586;
    assign _588 = _111 & _587;
    assign _594 = _588 | _593;
    assign _595 = _594 | _74;
    always @(posedge _163 or negedge _161) begin
        if (_161 == 0)
            irq_q <= _521;
        else
            irq_q <= _595;
    end
    assign _111 = irq_q;
    assign _522 = _456[74:71];
    assign _112 = _522;
    assign _566 = _456[75:75];
    assign _113 = _566;
    assign _527 = _456[35:32];
    assign _114 = _527;
    assign _554 = _456[37:37];
    assign _115 = _554;
    assign _452 = 2'b10;
    assign _117 = rxf_sm;
    assign _453 = _117 == _452;
    assign _119 = rxf_pop;
    assign _454 = _119 & _453;
    assign _451 = _318[182:151];
    assign _450 = _318[150:150];
    assign _449 = _318[149:149];
    assign _121 = txf_data;
    assign _123 = txf_sm;
    assign _447 = _123 == _452;
    assign _125 = txf_push;
    assign _448 = _125 & _447;
    assign _127 = fifo_flush;
    assign _445 = _127[2:2];
    assign _444 = _149[31:31];
    assign _443 = _149[30:30];
    fifo_join
        fifo_join_1
        ( .clk(_163),
          .rst_n(_161),
          .join_tx(_443),
          .join_rx(_444),
          .flush(_445),
          .host_tx_push(_448),
          .host_tx_data(_121),
          .sm_tx_pop(_449),
          .sm_rx_push(_450),
          .sm_rx_data(_451),
          .host_rx_pop(_454),
          .rx_underflow(_456[77:77]),
          .rx_empty(_456[76:76]),
          .rx_full(_456[75:75]),
          .rx_level(_456[74:71]),
          .rx_head(_456[70:39]),
          .tx_dropped(_456[38:38]),
          .tx_empty(_456[37:37]),
          .tx_full(_456[36:36]),
          .tx_level(_456[35:32]),
          .tx_head(_456[31:0]) );
    assign _847 = _456[31:0];
    assign _128 = _847;
    assign _311 = in_r1[0:0];
    assign _310 = in_r3[0:0];
    assign _309 = _132[0:0];
    assign _312 = _309 ? _311 : _310;
    assign _307 = in_r1[1:1];
    assign _306 = in_r3[1:1];
    assign _305 = _132[1:1];
    assign _308 = _305 ? _307 : _306;
    assign _303 = in_r1[2:2];
    assign _302 = in_r3[2:2];
    assign _301 = _132[2:2];
    assign _304 = _301 ? _303 : _302;
    assign _299 = in_r1[3:3];
    assign _298 = in_r3[3:3];
    assign _297 = _132[3:3];
    assign _300 = _297 ? _299 : _298;
    assign _295 = in_r1[4:4];
    assign _294 = in_r3[4:4];
    assign _293 = _132[4:4];
    assign _296 = _293 ? _295 : _294;
    assign _291 = in_r1[5:5];
    assign _290 = in_r3[5:5];
    assign _289 = _132[5:5];
    assign _292 = _289 ? _291 : _290;
    assign _287 = in_r1[6:6];
    assign _286 = in_r3[6:6];
    assign _285 = _132[6:6];
    assign _288 = _285 ? _287 : _286;
    assign _283 = in_r1[7:7];
    assign _282 = in_r3[7:7];
    assign _281 = _132[7:7];
    assign _284 = _281 ? _283 : _282;
    assign _279 = in_r1[8:8];
    assign _278 = in_r3[8:8];
    assign _277 = _132[8:8];
    assign _280 = _277 ? _279 : _278;
    assign _275 = in_r1[9:9];
    assign _274 = in_r3[9:9];
    assign _273 = _132[9:9];
    assign _276 = _273 ? _275 : _274;
    assign _271 = in_r1[10:10];
    assign _270 = in_r3[10:10];
    assign _269 = _132[10:10];
    assign _272 = _269 ? _271 : _270;
    assign _267 = in_r1[11:11];
    assign _266 = in_r3[11:11];
    assign _265 = _132[11:11];
    assign _268 = _265 ? _267 : _266;
    assign _263 = in_r1[12:12];
    assign _262 = in_r3[12:12];
    assign _261 = _132[12:12];
    assign _264 = _261 ? _263 : _262;
    assign _259 = in_r1[13:13];
    assign _258 = in_r3[13:13];
    assign _257 = _132[13:13];
    assign _260 = _257 ? _259 : _258;
    assign _255 = in_r1[14:14];
    assign _254 = in_r3[14:14];
    assign _253 = _132[14:14];
    assign _256 = _253 ? _255 : _254;
    assign _251 = in_r1[15:15];
    assign _250 = in_r3[15:15];
    assign _249 = _132[15:15];
    assign _252 = _249 ? _251 : _250;
    assign _247 = in_r1[16:16];
    assign _246 = in_r3[16:16];
    assign _245 = _132[16:16];
    assign _248 = _245 ? _247 : _246;
    assign _243 = in_r1[17:17];
    assign _242 = in_r3[17:17];
    assign _241 = _132[17:17];
    assign _244 = _241 ? _243 : _242;
    assign _239 = in_r1[18:18];
    assign _238 = in_r3[18:18];
    assign _237 = _132[18:18];
    assign _240 = _237 ? _239 : _238;
    assign _235 = in_r1[19:19];
    assign _234 = in_r3[19:19];
    assign _233 = _132[19:19];
    assign _236 = _233 ? _235 : _234;
    assign _231 = in_r1[20:20];
    assign _230 = in_r3[20:20];
    assign _229 = _132[20:20];
    assign _232 = _229 ? _231 : _230;
    assign _227 = in_r1[21:21];
    assign _226 = in_r3[21:21];
    assign _225 = _132[21:21];
    assign _228 = _225 ? _227 : _226;
    assign _223 = in_r1[22:22];
    assign _222 = in_r3[22:22];
    assign _221 = _132[22:22];
    assign _224 = _221 ? _223 : _222;
    assign _219 = in_r1[23:23];
    assign _218 = in_r3[23:23];
    assign _217 = _132[23:23];
    assign _220 = _217 ? _219 : _218;
    assign _215 = in_r1[24:24];
    assign _214 = in_r3[24:24];
    assign _213 = _132[24:24];
    assign _216 = _213 ? _215 : _214;
    assign _211 = in_r1[25:25];
    assign _210 = in_r3[25:25];
    assign _209 = _132[25:25];
    assign _212 = _209 ? _211 : _210;
    assign _207 = in_r1[26:26];
    assign _206 = in_r3[26:26];
    assign _205 = _132[26:26];
    assign _208 = _205 ? _207 : _206;
    assign _203 = in_r1[27:27];
    assign _202 = in_r3[27:27];
    assign _201 = _132[27:27];
    assign _204 = _201 ? _203 : _202;
    assign _199 = in_r1[28:28];
    assign _198 = in_r3[28:28];
    assign _197 = _132[28:28];
    assign _200 = _197 ? _199 : _198;
    assign _195 = in_r1[29:29];
    assign _194 = in_r3[29:29];
    assign _193 = _132[29:29];
    assign _196 = _193 ? _195 : _194;
    assign _191 = in_r1[30:30];
    assign _190 = in_r3[30:30];
    assign _189 = _132[30:30];
    assign _192 = _189 ? _191 : _190;
    assign _187 = in_r1[31:31];
    assign vdd = 1'b1;
    assign _130 = pins_in;
    always @(posedge _163 or negedge _161) begin
        if (_161 == 0)
            in_r1 <= _165;
        else
            in_r1 <= _130;
    end
    always @(posedge _163 or negedge _161) begin
        if (_161 == 0)
            in_r2 <= _165;
        else
            in_r2 <= in_r1;
    end
    always @(posedge _163 or negedge _161) begin
        if (_161 == 0)
            in_r3 <= _165;
        else
            in_r3 <= in_r2;
    end
    assign _186 = in_r3[31:31];
    assign _132 = sync_bypass;
    assign _175 = _132[31:31];
    assign _188 = _175 ? _187 : _186;
    assign in_sel = { _188,
                      _192,
                      _196,
                      _200,
                      _204,
                      _208,
                      _212,
                      _216,
                      _220,
                      _224,
                      _228,
                      _232,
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
                      _312 };
    assign _838 = 5'b11111;
    assign _839 = imem_write_idx == _838;
    assign _840 = _136 & _839;
    always @(posedge _163) begin
        if (_840)
            imem_31 <= _138;
    end
    assign _832 = 5'b11110;
    assign _833 = imem_write_idx == _832;
    assign _834 = _136 & _833;
    always @(posedge _163) begin
        if (_834)
            imem_30 <= _138;
    end
    assign _826 = 5'b11101;
    assign _827 = imem_write_idx == _826;
    assign _828 = _136 & _827;
    always @(posedge _163) begin
        if (_828)
            imem_29 <= _138;
    end
    assign _820 = 5'b11100;
    assign _821 = imem_write_idx == _820;
    assign _822 = _136 & _821;
    always @(posedge _163) begin
        if (_822)
            imem_28 <= _138;
    end
    assign _814 = 5'b11011;
    assign _815 = imem_write_idx == _814;
    assign _816 = _136 & _815;
    always @(posedge _163) begin
        if (_816)
            imem_27 <= _138;
    end
    assign _808 = 5'b11010;
    assign _809 = imem_write_idx == _808;
    assign _810 = _136 & _809;
    always @(posedge _163) begin
        if (_810)
            imem_26 <= _138;
    end
    assign _802 = 5'b11001;
    assign _803 = imem_write_idx == _802;
    assign _804 = _136 & _803;
    always @(posedge _163) begin
        if (_804)
            imem_25 <= _138;
    end
    assign _796 = 5'b11000;
    assign _797 = imem_write_idx == _796;
    assign _798 = _136 & _797;
    always @(posedge _163) begin
        if (_798)
            imem_24 <= _138;
    end
    assign _790 = 5'b10111;
    assign _791 = imem_write_idx == _790;
    assign _792 = _136 & _791;
    always @(posedge _163) begin
        if (_792)
            imem_23 <= _138;
    end
    assign _784 = 5'b10110;
    assign _785 = imem_write_idx == _784;
    assign _786 = _136 & _785;
    always @(posedge _163) begin
        if (_786)
            imem_22 <= _138;
    end
    assign _778 = 5'b10101;
    assign _779 = imem_write_idx == _778;
    assign _780 = _136 & _779;
    always @(posedge _163) begin
        if (_780)
            imem_21 <= _138;
    end
    assign _772 = 5'b10100;
    assign _773 = imem_write_idx == _772;
    assign _774 = _136 & _773;
    always @(posedge _163) begin
        if (_774)
            imem_20 <= _138;
    end
    assign _766 = 5'b10011;
    assign _767 = imem_write_idx == _766;
    assign _768 = _136 & _767;
    always @(posedge _163) begin
        if (_768)
            imem_19 <= _138;
    end
    assign _760 = 5'b10010;
    assign _761 = imem_write_idx == _760;
    assign _762 = _136 & _761;
    always @(posedge _163) begin
        if (_762)
            imem_18 <= _138;
    end
    assign _754 = 5'b10001;
    assign _755 = imem_write_idx == _754;
    assign _756 = _136 & _755;
    always @(posedge _163) begin
        if (_756)
            imem_17 <= _138;
    end
    assign _748 = 5'b10000;
    assign _749 = imem_write_idx == _748;
    assign _750 = _136 & _749;
    always @(posedge _163) begin
        if (_750)
            imem_16 <= _138;
    end
    assign _742 = 5'b01111;
    assign _743 = imem_write_idx == _742;
    assign _744 = _136 & _743;
    always @(posedge _163) begin
        if (_744)
            imem_15 <= _138;
    end
    assign _736 = 5'b01110;
    assign _737 = imem_write_idx == _736;
    assign _738 = _136 & _737;
    always @(posedge _163) begin
        if (_738)
            imem_14 <= _138;
    end
    assign _730 = 5'b01101;
    assign _731 = imem_write_idx == _730;
    assign _732 = _136 & _731;
    always @(posedge _163) begin
        if (_732)
            imem_13 <= _138;
    end
    assign _724 = 5'b01100;
    assign _725 = imem_write_idx == _724;
    assign _726 = _136 & _725;
    always @(posedge _163) begin
        if (_726)
            imem_12 <= _138;
    end
    assign _718 = 5'b01011;
    assign _719 = imem_write_idx == _718;
    assign _720 = _136 & _719;
    always @(posedge _163) begin
        if (_720)
            imem_11 <= _138;
    end
    assign _712 = 5'b01010;
    assign _713 = imem_write_idx == _712;
    assign _714 = _136 & _713;
    always @(posedge _163) begin
        if (_714)
            imem_10 <= _138;
    end
    assign _706 = 5'b01001;
    assign _707 = imem_write_idx == _706;
    assign _708 = _136 & _707;
    always @(posedge _163) begin
        if (_708)
            imem_9 <= _138;
    end
    assign _700 = 5'b01000;
    assign _701 = imem_write_idx == _700;
    assign _702 = _136 & _701;
    always @(posedge _163) begin
        if (_702)
            imem_8 <= _138;
    end
    assign _694 = 5'b00111;
    assign _695 = imem_write_idx == _694;
    assign _696 = _136 & _695;
    always @(posedge _163) begin
        if (_696)
            imem_7 <= _138;
    end
    assign _688 = 5'b00110;
    assign _689 = imem_write_idx == _688;
    assign _690 = _136 & _689;
    always @(posedge _163) begin
        if (_690)
            imem_6 <= _138;
    end
    assign _682 = 5'b00101;
    assign _683 = imem_write_idx == _682;
    assign _684 = _136 & _683;
    always @(posedge _163) begin
        if (_684)
            imem_5 <= _138;
    end
    assign _676 = 5'b00100;
    assign _677 = imem_write_idx == _676;
    assign _678 = _136 & _677;
    always @(posedge _163) begin
        if (_678)
            imem_4 <= _138;
    end
    assign _670 = 5'b00011;
    assign _671 = imem_write_idx == _670;
    assign _672 = _136 & _671;
    always @(posedge _163) begin
        if (_672)
            imem_3 <= _138;
    end
    assign _664 = 5'b00010;
    assign _665 = imem_write_idx == _664;
    assign _666 = _136 & _665;
    always @(posedge _163) begin
        if (_666)
            imem_2 <= _138;
    end
    assign _658 = 5'b00001;
    assign _659 = imem_write_idx == _658;
    assign _660 = _136 & _659;
    always @(posedge _163) begin
        if (_660)
            imem_1 <= _138;
    end
    assign _134 = imem_addr;
    assign imem_write_idx = _134[4:0];
    assign _653 = imem_write_idx == _512;
    assign _136 = imem_write;
    assign _654 = _136 & _653;
    assign _138 = imem_data;
    always @(posedge _163) begin
        if (_654)
            imem_0 <= _138;
    end
    assign _323 = _318[4:0];
    always @* begin
        case (_323)
        0:
            _848 <= imem_0;
        1:
            _848 <= imem_1;
        2:
            _848 <= imem_2;
        3:
            _848 <= imem_3;
        4:
            _848 <= imem_4;
        5:
            _848 <= imem_5;
        6:
            _848 <= imem_6;
        7:
            _848 <= imem_7;
        8:
            _848 <= imem_8;
        9:
            _848 <= imem_9;
        10:
            _848 <= imem_10;
        11:
            _848 <= imem_11;
        12:
            _848 <= imem_12;
        13:
            _848 <= imem_13;
        14:
            _848 <= imem_14;
        15:
            _848 <= imem_15;
        16:
            _848 <= imem_16;
        17:
            _848 <= imem_17;
        18:
            _848 <= imem_18;
        19:
            _848 <= imem_19;
        20:
            _848 <= imem_20;
        21:
            _848 <= imem_21;
        22:
            _848 <= imem_22;
        23:
            _848 <= imem_23;
        24:
            _848 <= imem_24;
        25:
            _848 <= imem_25;
        26:
            _848 <= imem_26;
        27:
            _848 <= imem_27;
        28:
            _848 <= imem_28;
        29:
            _848 <= imem_29;
        30:
            _848 <= imem_30;
        default:
            _848 <= imem_31;
        endcase
    end
    assign _139 = _848;
    assign _141 = instr_data;
    assign _143 = instr_sm;
    assign _173 = _143 == _452;
    assign _145 = instr_write;
    assign _174 = _145 & _173;
    assign _147 = pinctrl2;
    assign _149 = shiftctrl2;
    assign _151 = execctrl2;
    assign _171 = _153[15:8];
    assign _153 = clkdiv2;
    assign _170 = _153[31:16];
    assign _155 = clkdiv_restart;
    assign _169 = _155[2:2];
    assign _157 = sm_restart;
    assign _168 = _157[2:2];
    assign _159 = sm_enable;
    assign _167 = _159[2:2];
    assign _161 = rst_n;
    assign _163 = clock;
    sm
        sm_1
        ( .clk(_163),
          .rst_n(_161),
          .sm_num(_452),
          .enable(_167),
          .restart(_168),
          .clkdiv_restart(_169),
          .clkdiv_int(_170),
          .clkdiv_frac(_171),
          .execctrl(_151),
          .shiftctrl(_149),
          .pinctrl(_147),
          .instr_write(_174),
          .instr_data(_141),
          .imem_word(_139),
          .in_sel(in_sel),
          .tx_head(_128),
          .tx_empty(_115),
          .tx_level(_114),
          .rx_full(_113),
          .rx_level(_112),
          .irq_q(_111),
          .imem_abandon(_72),
          .page(gnd),
          .halt(_315),
          .step(_316),
          .phase(_318[371:347]),
          .exec_stalled(_318[346:346]),
          .dbg_cnt(_318[345:314]),
          .osr(_318[313:282]),
          .isr(_318[281:250]),
          .y(_318[249:218]),
          .x(_318[217:186]),
          .illegal(_318[185:185]),
          .rxstall(_318[184:184]),
          .txstall(_318[183:183]),
          .rx_push_data(_318[182:151]),
          .rx_push(_318[150:150]),
          .tx_pop(_318[149:149]),
          .irq_clr(_318[148:141]),
          .irq_set(_318[140:133]),
          .dir_val(_318[132:101]),
          .dir_mask(_318[100:69]),
          .lvl_val(_318[68:37]),
          .lvl_mask(_318[36:5]),
          .pc(_318[4:0]) );
    assign _623 = _318[36:5];
    assign _625 = _623 & _624;
    assign _640 = _625 | _639;
    always @(posedge _163 or negedge _161) begin
        if (_161 == 0)
            pins_out_q <= _165;
        else
            pins_out_q <= _640;
    end
    assign pins_out = pins_out_q;
    assign pins_oe = pins_oe_q;
    assign irq = _601;
    assign rxf_data = rxf_data_0;
    assign fstat = _569;
    assign flevel = _552;
    assign fdebug = fdebug_q;
    assign dbg_pc0 = _385;
    assign dbg_pc1 = _354;
    assign dbg_pc2 = _323;
    assign dbg_pc3 = _433;
    assign dbg_x0 = _393;
    assign dbg_x1 = _362;
    assign dbg_x2 = _331;
    assign dbg_x3 = _430;
    assign dbg_y0 = _394;
    assign dbg_y1 = _363;
    assign dbg_y2 = _332;
    assign dbg_y3 = _429;
    assign dbg_isr0 = _395;
    assign dbg_isr1 = _364;
    assign dbg_isr2 = _333;
    assign dbg_isr3 = _428;
    assign dbg_osr0 = _396;
    assign dbg_osr1 = _365;
    assign dbg_osr2 = _334;
    assign dbg_osr3 = _427;
    assign dbg_cnt0 = _397;
    assign dbg_cnt1 = _366;
    assign dbg_cnt2 = _335;
    assign dbg_cnt3 = _426;
    assign dbg_exec_stalled0 = _381;
    assign dbg_exec_stalled1 = _350;
    assign dbg_exec_stalled2 = _319;
    assign dbg_exec_stalled3 = _425;
    assign dbg_phase0 = _422;
    assign dbg_phase1 = _421;
    assign dbg_phase2 = _420;
    assign dbg_phase3 = _419;
    assign dbg_instr0 = _102;
    assign dbg_instr1 = _83;
    assign dbg_instr2 = _139;
    assign dbg_instr3 = _416;
    assign dbg_word0 = _398;
    assign dbg_word1 = _367;
    assign dbg_word2 = _336;
    assign dbg_word3 = _165;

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
    wire [27:0] _645;
    wire [31:0] _646;
    wire [31:0] _608;
    wire [31:0] _4;
    wire [5:0] _143;
    wire _144;
    wire _141;
    wire _145;
    wire [23:0] _44;
    wire [23:0] _43;
    wire [23:0] _45;
    reg [23:0] _146;
    wire [7:0] _643;
    wire [31:0] _644;
    wire [5:0] _639;
    wire _640;
    wire _638;
    wire _641;
    reg [31:0] _642;
    wire [31:0] _609;
    wire [31:0] _5;
    wire [31:0] _610;
    wire [31:0] _6;
    wire [31:0] _7;
    wire [31:0] _635;
    wire [5:0] _153;
    wire _154;
    wire _152;
    wire _155;
    wire [7:0] _149;
    reg [7:0] _156;
    wire [31:0] _633;
    wire [5:0] _371;
    wire _372;
    wire _370;
    wire _373;
    wire [11:0] _367;
    reg [11:0] _374;
    wire [19:0] _630;
    wire [31:0] _631;
    wire [7:0] _611;
    wire [7:0] _8;
    wire [31:0] _629;
    wire [31:0] _612;
    wire [31:0] _9;
    wire [31:0] _613;
    wire [31:0] _10;
    wire [31:0] _627;
    wire [31:0] _625;
    wire [31:0] _624;
    reg [31:0] _647;
    wire [31:0] _614;
    wire [31:0] _11;
    wire [31:0] _615;
    wire [31:0] _12;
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
    wire _542;
    reg _550;
    wire [30:0] _540;
    wire [31:0] _551;
    wire _536;
    wire _533;
    wire _531;
    wire _534;
    wire _537;
    reg _538;
    wire [31:0] _539;
    wire _524;
    wire _521;
    wire _519;
    wire _522;
    wire _525;
    reg _526;
    wire [31:0] _527;
    wire [15:0] _515;
    wire _512;
    wire _513;
    wire _509;
    wire _506;
    wire _507;
    wire _508;
    wire _510;
    wire _511;
    wire _514;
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
    wire [31:0] _616;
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
    wire _312;
    wire _309;
    wire _307;
    wire _310;
    wire _313;
    reg [31:0] _314;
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
    wire _278;
    wire _275;
    wire _273;
    wire _276;
    wire _279;
    wire [31:0] _270;
    reg [31:0] _280;
    wire [3:0] _265;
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
    wire _242;
    wire _239;
    wire _237;
    wire _240;
    wire _243;
    wire [31:0] _234;
    reg [31:0] _244;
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
    wire [3:0] _203;
    wire _205;
    wire _201;
    wire _198;
    wire _202;
    wire _206;
    wire [31:0] _190;
    reg [31:0] _207;
    wire [5:0] _142;
    wire _186;
    wire [4:0] _102;
    wire _103;
    wire _100;
    wire _78;
    wire _101;
    wire _104;
    wire _184;
    wire _187;
    wire [3:0] _179;
    wire [3:0] _181;
    reg [3:0] _188;
    wire [1155:0] _607;
    wire [31:0] _617;
    wire [31:0] _16;
    wire [1:0] _199;
    reg [31:0] _622;
    wire _195;
    wire _196;
    wire _193;
    wire _194;
    wire _197;
    wire [31:0] _623;
    wire _138;
    wire _139;
    wire _135;
    wire _136;
    wire [5:0] _133;
    wire [15:0] _130;
    wire [30:0] _618;
    reg [30:0] _621;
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
    wire [31:0] _648;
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
    assign _645 = 28'b0000000000000000000000000000;
    assign _646 = { _645,
                    _585 };
    assign _608 = _607[103:72];
    assign _4 = _608;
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
    assign _643 = 8'b00000000;
    assign _644 = { _643,
                    _146 };
    assign _639 = 6'b001110;
    assign _640 = _142 == _639;
    assign _638 = _104 & _140;
    assign _641 = _638 & _640;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _642 <= _364;
        else
            if (_641)
                _642 <= _42;
    end
    assign _609 = _607[63:32];
    assign _5 = _609;
    assign _610 = _607[31:0];
    assign _6 = _610;
    assign _7 = _391;
    assign _635 = { _643,
                    _343 };
    assign _153 = 6'b001001;
    assign _154 = _142 == _153;
    assign _152 = _104 & _140;
    assign _155 = _152 & _154;
    assign _149 = _42[7:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _156 <= _643;
        else
            if (_155)
                _156 <= _149;
    end
    assign _633 = { _360,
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
    assign _630 = 20'b00000000000000000000;
    assign _631 = { _630,
                    _374 };
    assign _611 = _607[71:64];
    assign _8 = _611;
    assign _629 = { _360,
                    _8 };
    assign _612 = _607[167:136];
    assign _9 = _612;
    assign _613 = _607[199:168];
    assign _10 = _613;
    assign _627 = { _645,
                    _188 };
    assign _625 = 32'b00100000001000000000001100000100;
    assign _624 = 32'b01010000010011000100011101010100;
    always @* begin
        case (_142)
        0:
            _647 <= _624;
        1:
            _647 <= _625;
        2:
            _647 <= _627;
        3:
            _647 <= _13;
        4:
            _647 <= _10;
        5:
            _647 <= _9;
        6:
            _647 <= _629;
        7:
            _647 <= _364;
        8:
            _647 <= _631;
        9:
            _647 <= _633;
        10:
            _647 <= _635;
        11:
            _647 <= _7;
        12:
            _647 <= _6;
        13:
            _647 <= _5;
        14:
            _647 <= _642;
        15:
            _647 <= _644;
        16:
            _647 <= _364;
        17:
            _647 <= _364;
        18:
            _647 <= _364;
        19:
            _647 <= _364;
        20:
            _647 <= _4;
        21:
            _647 <= _4;
        22:
            _647 <= _4;
        23:
            _647 <= _364;
        24:
            _647 <= _646;
        25:
            _647 <= _364;
        26:
            _647 <= _364;
        27:
            _647 <= _364;
        28:
            _647 <= _364;
        29:
            _647 <= _364;
        30:
            _647 <= _364;
        31:
            _647 <= _364;
        32:
            _647 <= _364;
        33:
            _647 <= _364;
        34:
            _647 <= _364;
        35:
            _647 <= _364;
        36:
            _647 <= _364;
        37:
            _647 <= _364;
        38:
            _647 <= _364;
        39:
            _647 <= _364;
        40:
            _647 <= _364;
        41:
            _647 <= _364;
        42:
            _647 <= _364;
        43:
            _647 <= _364;
        44:
            _647 <= _364;
        45:
            _647 <= _364;
        46:
            _647 <= _364;
        47:
            _647 <= _364;
        48:
            _647 <= _364;
        49:
            _647 <= _364;
        50:
            _647 <= _364;
        51:
            _647 <= _364;
        52:
            _647 <= _364;
        53:
            _647 <= _364;
        54:
            _647 <= _364;
        55:
            _647 <= _364;
        56:
            _647 <= _364;
        57:
            _647 <= _364;
        58:
            _647 <= _364;
        59:
            _647 <= _364;
        60:
            _647 <= _364;
        61:
            _647 <= _364;
        62:
            _647 <= _364;
        default:
            _647 <= _364;
        endcase
    end
    assign _614 = _607[1123:1092];
    assign _11 = _614;
    assign _615 = _607[1091:1060];
    assign _12 = _615;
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
    assign _577 = 4'b0111;
    assign _576 = _42[3:0];
    assign _578 = _576 & _577;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _585 <= _580;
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
    assign _575 = { _630,
                    _558,
                    _563,
                    _568,
                    _573,
                    _643 };
    assign _547 = 4'b0110;
    assign _548 = _203 == _547;
    assign _545 = _199 == _561;
    assign _543 = _104 & _197;
    assign _546 = _543 & _545;
    assign _549 = _546 & _548;
    assign _542 = 1'b0;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _550 <= _542;
        else
            if (_549)
                _550 <= gnd;
    end
    assign _540 = 31'b0000000000000000000000000000000;
    assign _551 = { _540,
                    _550 };
    assign _536 = _203 == _547;
    assign _533 = _199 == _566;
    assign _531 = _104 & _197;
    assign _534 = _531 & _533;
    assign _537 = _534 & _536;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _538 <= _542;
        else
            if (_537)
                _538 <= gnd;
    end
    assign _539 = { _540,
                    _538 };
    assign _524 = _203 == _547;
    assign _521 = _199 == _571;
    assign _519 = _104 & _197;
    assign _522 = _519 & _521;
    assign _525 = _522 & _524;
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _526 <= _542;
        else
            if (_525)
                _526 <= gnd;
    end
    assign _527 = { _540,
                    _526 };
    assign _515 = _42[15:0];
    assign _512 = _142[5:5];
    assign _513 = ~ _512;
    assign _509 = _131[8:8];
    assign _506 = _131[9:9];
    assign _507 = ~ _506;
    assign _508 = _134 & _507;
    assign _510 = _508 & _509;
    assign _511 = _510 & _104;
    assign _514 = _511 & _513;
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
    assign _616 = _607[135:104];
    assign _13 = _616;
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
    assign _460 = _457 ? _459 : _643;
    assign _452 = _42[7:0];
    assign _448 = 6'b000110;
    assign _449 = _142 == _448;
    assign _447 = _104 & _140;
    assign _450 = _447 & _449;
    assign _453 = _450 ? _452 : _643;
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
    assign _391 = { _643,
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
    assign _344 = { _643,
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
    assign _265 = 4'b0001;
    assign _266 = _203 == _265;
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
    assign _254 = _203 == _265;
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
    assign _242 = _203 == _265;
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
    assign _229 = _203 == _580;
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
    assign _217 = _203 == _580;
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
    assign _203 = _131[5:2];
    assign _205 = _203 == _580;
    assign _201 = _199 == _571;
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
    assign _142 = _131[7:2];
    assign _186 = _142 == _393;
    assign _102 = 5'b11111;
    assign _103 = _95 == _102;
    assign _100 = ~ _99;
    assign _78 = _67 & _77;
    assign _101 = _78 & _100;
    assign _104 = _101 & _103;
    assign _184 = _104 & _140;
    assign _187 = _184 & _186;
    assign _179 = _42[3:0];
    assign _181 = _179 & _577;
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
          .imem_write(_514),
          .imem_addr(_142),
          .imem_data(_515),
          .ext0(_527),
          .ext1(_539),
          .ext2(_551),
          .ext3(_364),
          .fdebug_set(_575),
          .halt(_585),
          .step(_604),
          .dbg_sel(_605),
          .dbg_word3(_607[1155:1124]),
          .dbg_word2(_607[1123:1092]),
          .dbg_word1(_607[1091:1060]),
          .dbg_word0(_607[1059:1028]),
          .dbg_instr3(_607[1027:1012]),
          .dbg_instr2(_607[1011:996]),
          .dbg_instr1(_607[995:980]),
          .dbg_instr0(_607[979:964]),
          .dbg_phase3(_607[963:939]),
          .dbg_phase2(_607[938:914]),
          .dbg_phase1(_607[913:889]),
          .dbg_phase0(_607[888:864]),
          .dbg_exec_stalled3(_607[863:863]),
          .dbg_exec_stalled2(_607[862:862]),
          .dbg_exec_stalled1(_607[861:861]),
          .dbg_exec_stalled0(_607[860:860]),
          .dbg_cnt3(_607[859:828]),
          .dbg_cnt2(_607[827:796]),
          .dbg_cnt1(_607[795:764]),
          .dbg_cnt0(_607[763:732]),
          .dbg_osr3(_607[731:700]),
          .dbg_osr2(_607[699:668]),
          .dbg_osr1(_607[667:636]),
          .dbg_osr0(_607[635:604]),
          .dbg_isr3(_607[603:572]),
          .dbg_isr2(_607[571:540]),
          .dbg_isr1(_607[539:508]),
          .dbg_isr0(_607[507:476]),
          .dbg_y3(_607[475:444]),
          .dbg_y2(_607[443:412]),
          .dbg_y1(_607[411:380]),
          .dbg_y0(_607[379:348]),
          .dbg_x3(_607[347:316]),
          .dbg_x2(_607[315:284]),
          .dbg_x1(_607[283:252]),
          .dbg_x0(_607[251:220]),
          .dbg_pc3(_607[219:215]),
          .dbg_pc2(_607[214:210]),
          .dbg_pc1(_607[209:205]),
          .dbg_pc0(_607[204:200]),
          .fdebug(_607[199:168]),
          .flevel(_607[167:136]),
          .fstat(_607[135:104]),
          .rxf_data(_607[103:72]),
          .irq(_607[71:64]),
          .pins_oe(_607[63:32]),
          .pins_out(_607[31:0]) );
    assign _617 = _607[1059:1028];
    assign _16 = _617;
    assign _199 = _131[7:6];
    always @* begin
        case (_199)
        0:
            _622 <= _16;
        1:
            _622 <= _12;
        2:
            _622 <= _11;
        default:
            _622 <= _364;
        endcase
    end
    assign _195 = _131[8:8];
    assign _196 = ~ _195;
    assign _193 = _131[9:9];
    assign _194 = _134 & _193;
    assign _197 = _194 & _196;
    assign _623 = _197 ? _622 : _364;
    assign _138 = _131[8:8];
    assign _139 = ~ _138;
    assign _135 = _131[9:9];
    assign _136 = ~ _135;
    assign _133 = 6'b000000;
    assign _130 = 16'b0000000000000000;
    assign _618 = _42[30:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _621 <= _540;
        else
            if (_67)
                _621 <= _618;
    end
    assign _17 = _621;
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
    assign _648 = _140 ? _647 : _623;
    assign _19 = _648;
    assign _353 = _22[30:0];
    assign _355 = { _353,
                    _542 };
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
