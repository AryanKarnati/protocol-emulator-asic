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
    wire _898;
    wire illegal_0;
    wire _900;
    wire rxstall_0;
    wire out_empty_stall;
    wire txstall_0;
    wire [31:0] rx_push_data_0;
    wire rx_push_0;
    wire _906;
    wire _907;
    wire tx_pop_0;
    wire _938;
    wire _939;
    wire [2:0] _934;
    wire _935;
    wire _936;
    wire [2:0] _931;
    wire _932;
    wire _933;
    wire [2:0] _928;
    wire _929;
    wire _930;
    wire [2:0] _925;
    wire _926;
    wire _927;
    wire [2:0] _922;
    wire _923;
    wire _924;
    wire [2:0] _919;
    wire _920;
    wire _921;
    wire [2:0] _916;
    wire _917;
    wire [1:0] _911;
    wire _912;
    wire wait_done;
    wire _913;
    wire wait_irq_clr;
    wire irq_clr_now;
    wire _915;
    wire _918;
    wire [7:0] irq_clr_out;
    wire _965;
    wire _966;
    wire _962;
    wire _963;
    wire _959;
    wire _960;
    wire _956;
    wire _957;
    wire _953;
    wire _954;
    wire _950;
    wire _951;
    wire _947;
    wire _948;
    wire _944;
    wire _941;
    wire irq_set_now;
    wire _945;
    wire [7:0] irq_set_out;
    wire [31:0] _1276;
    wire _1134;
    wire [1:0] _1135;
    wire [3:0] _1136;
    wire [7:0] _1137;
    wire [15:0] _1138;
    wire [31:0] _1139;
    wire [31:0] _1140;
    wire [31:0] dir_eff_val;
    wire [31:0] _1277;
    wire [31:0] ss_dir_val;
    wire [31:0] dir_val_out;
    wire _1279;
    wire [1:0] _1280;
    wire [3:0] _1281;
    wire [7:0] _1282;
    wire [15:0] _1283;
    wire [31:0] _1284;
    wire [31:0] _1285;
    wire [31:0] dir_eff_mask;
    wire [31:0] ss_dir_mask;
    wire [31:0] dir_mask_out;
    wire [31:0] _1318;
    wire [31:0] _1303;
    wire [1:0] _1141;
    wire [3:0] _1142;
    wire [7:0] _1143;
    wire [15:0] _1144;
    wire [31:0] _1145;
    wire [31:0] dir_new_val;
    wire [15:0] _1174;
    wire [15:0] _1173;
    wire [31:0] _1175;
    wire [7:0] _1170;
    wire [23:0] _1169;
    wire [31:0] _1171;
    wire [3:0] _1166;
    wire [27:0] _1165;
    wire [31:0] _1167;
    wire [1:0] _1162;
    wire [29:0] _1161;
    wire [31:0] _1163;
    wire _1158;
    wire [30:0] _1157;
    wire [31:0] _1159;
    wire [31:0] _1155;
    wire [31:0] _1156;
    wire _1154;
    wire [31:0] _1160;
    wire _1153;
    wire [31:0] _1164;
    wire _1152;
    wire [31:0] _1168;
    wire _1151;
    wire [31:0] _1172;
    wire _1150;
    wire [31:0] _1176;
    wire [31:0] pin_val;
    wire [1:0] _1294;
    wire [3:0] _1295;
    wire [7:0] _1296;
    wire [15:0] _1297;
    wire [31:0] _1298;
    wire [31:0] lvl_new_val;
    wire [31:0] _1300;
    wire [31:0] _1301;
    wire [31:0] _1302;
    reg [31:0] sticky_val_q;
    wire [31:0] _21;
    wire _1307;
    wire _1308;
    wire [1:0] _1309;
    wire [3:0] _1310;
    wire [7:0] _1311;
    wire [15:0] _1312;
    wire [31:0] _1313;
    wire [31:0] _1314;
    wire [31:0] lvl_eff_val;
    wire [31:0] _1319;
    wire [31:0] _1305;
    wire [15:0] _994;
    wire [15:0] _993;
    wire [31:0] _995;
    wire [7:0] _990;
    wire [23:0] _989;
    wire [31:0] _991;
    wire [3:0] _986;
    wire [27:0] _985;
    wire [31:0] _987;
    wire [1:0] _982;
    wire [29:0] _981;
    wire [31:0] _983;
    wire _978;
    wire [30:0] _977;
    wire [31:0] _979;
    wire [4:0] _975;
    wire [26:0] _974;
    wire [31:0] _976;
    wire _973;
    wire [31:0] _980;
    wire _972;
    wire [31:0] _984;
    wire _971;
    wire [31:0] _988;
    wire _970;
    wire [31:0] _992;
    wire _969;
    wire [31:0] _996;
    wire [31:0] ss_val;
    wire [31:0] ss_lvl_val;
    wire [31:0] lvl_val_out;
    wire [1:0] _1286;
    wire [3:0] _1287;
    wire [7:0] _1288;
    wire [15:0] _1289;
    wire [31:0] _1290;
    wire [31:0] dir_new_mask;
    wire [15:0] _1269;
    wire [15:0] _1268;
    wire [31:0] _1270;
    wire [7:0] _1265;
    wire [23:0] _1264;
    wire [31:0] _1266;
    wire [3:0] _1261;
    wire [27:0] _1260;
    wire [31:0] _1262;
    wire [1:0] _1257;
    wire [29:0] _1256;
    wire [31:0] _1258;
    wire _1253;
    wire [30:0] _1252;
    wire [31:0] _1254;
    wire [5:0] _1249;
    wire _1250;
    wire [5:0] _1247;
    wire _1248;
    wire [5:0] _1245;
    wire _1246;
    wire [5:0] _1243;
    wire _1244;
    wire [5:0] _1241;
    wire _1242;
    wire [5:0] _1239;
    wire _1240;
    wire [5:0] _1237;
    wire _1238;
    wire [5:0] _1235;
    wire _1236;
    wire [5:0] _1233;
    wire _1234;
    wire [5:0] _1231;
    wire _1232;
    wire [5:0] _1229;
    wire _1230;
    wire [5:0] _1227;
    wire _1228;
    wire [5:0] _1225;
    wire _1226;
    wire [5:0] _1223;
    wire _1224;
    wire [5:0] _1221;
    wire _1222;
    wire [5:0] _1219;
    wire _1220;
    wire [5:0] _1217;
    wire _1218;
    wire [5:0] _1215;
    wire _1216;
    wire [5:0] _1213;
    wire _1214;
    wire [5:0] _1211;
    wire _1212;
    wire [5:0] _1209;
    wire _1210;
    wire [5:0] _1207;
    wire _1208;
    wire [5:0] _1205;
    wire _1206;
    wire [5:0] _1203;
    wire _1204;
    wire [5:0] _1201;
    wire _1202;
    wire [5:0] _1199;
    wire _1200;
    wire [5:0] _1197;
    wire _1198;
    wire [5:0] _1195;
    wire _1196;
    wire [5:0] _1193;
    wire _1194;
    wire [5:0] _1191;
    wire _1192;
    wire [5:0] _1189;
    wire _1190;
    wire [2:0] _1185;
    wire [5:0] _1186;
    wire [5:0] _1183;
    wire [5:0] _1187;
    wire [5:0] _1182;
    wire _1188;
    wire [31:0] _1251;
    wire _1181;
    wire [31:0] _1255;
    wire _1180;
    wire [31:0] _1259;
    wire _1179;
    wire [31:0] _1263;
    wire _1178;
    wire [31:0] _1267;
    wire [4:0] _1148;
    wire [4:0] _1147;
    wire set_write;
    wire [4:0] _1149;
    wire _1177;
    wire [31:0] pin_mask;
    wire [1:0] _1321;
    wire [3:0] _1322;
    wire [7:0] _1323;
    wire [15:0] _1324;
    wire [31:0] _1325;
    wire [31:0] lvl_new_mask;
    wire [31:0] _1327;
    wire [31:0] _1328;
    wire [31:0] _1329;
    reg [31:0] sticky_mask_q;
    wire [31:0] _23;
    wire _1332;
    wire _1333;
    reg sticky_isdir_q;
    wire _24;
    wire _1344;
    wire _1132;
    wire _1133;
    wire _1345;
    wire [1:0] _1346;
    wire [3:0] _1347;
    wire [7:0] _1348;
    wire [15:0] _1349;
    wire [31:0] _1350;
    wire [31:0] _1351;
    wire _1128;
    wire set_dirs;
    wire _1125;
    wire out_dirs;
    wire dir_write_now;
    wire _1121;
    wire set_pins;
    wire _1117;
    wire mov_pins;
    wire _1114;
    wire out_pins;
    wire _1119;
    wire lvl_write_now;
    wire write_any;
    wire [31:0] lvl_eff_mask;
    wire _1106;
    wire [1:0] _1107;
    wire [3:0] _1108;
    wire [7:0] _1109;
    wire [15:0] _1110;
    wire [31:0] _1111;
    wire [31:0] _1316;
    wire _1097;
    wire _1336;
    wire latch_ss_next;
    reg latch_ss_q;
    wire _25;
    wire _1092;
    wire _1340;
    wire imem_ss_next;
    reg imem_ss_q;
    wire _26;
    wire imem_ss_base;
    wire ss_flag;
    wire _1095;
    wire _1096;
    wire ss_apply;
    wire [1:0] _1099;
    wire [3:0] _1100;
    wire [7:0] _1101;
    wire [15:0] _1102;
    wire [31:0] _1103;
    wire [15:0] _1089;
    wire [15:0] _1088;
    wire [31:0] _1090;
    wire [7:0] _1085;
    wire [23:0] _1084;
    wire [31:0] _1086;
    wire [3:0] _1081;
    wire [27:0] _1080;
    wire [31:0] _1082;
    wire [1:0] _1077;
    wire [29:0] _1076;
    wire [31:0] _1078;
    wire _1073;
    wire [30:0] _1072;
    wire [31:0] _1074;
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
    wire _1050;
    wire _1048;
    wire _1046;
    wire _1044;
    wire _1042;
    wire _1040;
    wire _1038;
    wire _1036;
    wire _1034;
    wire _1032;
    wire _1030;
    wire _1028;
    wire _1026;
    wire _1024;
    wire _1022;
    wire _1020;
    wire _1018;
    wire _1016;
    wire _1014;
    wire _1012;
    wire _1010;
    wire [4:0] _1005;
    wire [5:0] _1006;
    wire [5:0] _1004;
    wire [5:0] ss_nbits;
    wire _1008;
    wire [31:0] _1071;
    wire _1001;
    wire [31:0] _1075;
    wire _1000;
    wire [31:0] _1079;
    wire _999;
    wire [31:0] _1083;
    wire _998;
    wire [31:0] _1087;
    wire [4:0] _968;
    wire _997;
    wire [31:0] _1091;
    wire [31:0] ss_mask;
    wire [31:0] ss_lvl_mask;
    wire [31:0] lvl_mask_out;
    wire [4:0] _1366;
    wire [4:0] _1364;
    wire [4:0] _1363;
    wire [4:0] _1365;
    wire [4:0] pc_target;
    wire [4:0] _1360;
    wire [4:0] _1358;
    wire [4:0] _1359;
    wire [4:0] _1356;
    wire _1357;
    wire [4:0] pc_adv;
    wire [4:0] _28;
    wire _1354;
    wire imem_done;
    wire [4:0] _1362;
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
    wire _1372;
    wire latch_forced_next;
    reg latch_forced_q;
    wire _29;
    wire _1376;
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
    wire [4:0] _1396;
    wire [4:0] _1391;
    wire exec_form;
    wire [4:0] _1393;
    wire _1388;
    wire _1386;
    wire complete;
    wire _1389;
    wire [4:0] _1394;
    wire _1384;
    wire _1382;
    wire _1383;
    wire dec_now;
    wire [4:0] delay_next;
    wire [4:0] _1399;
    reg [4:0] delay_q;
    wire [4:0] _34;
    wire delay_zero;
    wire _111;
    wire _112;
    wire attempt_imem;
    wire _1403;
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
    wire _1440;
    wire _431;
    wire _385;
    wire _187;
    wire _121;
    wire _122;
    wire _117;
    wire [2:0] _116;
    wire [15:0] _1438;
    wire [15:0] _43;
    wire [15:0] _1433;
    wire [31:0] _843;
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
    wire [5:0] _1408;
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
    wire _1407;
    wire [5:0] _1410;
    wire [5:0] _1411;
    wire [5:0] isr_cnt_next;
    wire [5:0] _1415;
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
    wire [31:0] _845;
    wire _655;
    wire mov_isr;
    wire [31:0] isr_next;
    wire [31:0] _848;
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
    wire [31:0] _873;
    wire [31:0] _874;
    wire _865;
    wire set_y;
    wire [31:0] _870;
    wire _858;
    wire out_y;
    wire [31:0] _871;
    wire _855;
    wire mov_y;
    wire [31:0] _872;
    wire _852;
    wire y_dec;
    wire [31:0] y_next;
    reg [31:0] y_q;
    wire [31:0] _56;
    wire [31:0] _894;
    wire [4:0] _868;
    wire [31:0] _869;
    wire [2:0] _863;
    wire _888;
    wire _861;
    wire _860;
    wire _862;
    wire set_x;
    wire [31:0] _890;
    wire [2:0] _387;
    wire _885;
    wire out_x;
    wire [31:0] _891;
    wire _882;
    wire mov_x;
    wire [31:0] _892;
    wire [2:0] _339;
    wire _879;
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
    wire [5:0] _1425;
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
    wire _1419;
    wire _1420;
    wire _1421;
    wire [5:0] _1423;
    wire [5:0] osr_cnt_next;
    wire [5:0] _1428;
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
    wire [15:0] _1432;
    wire [2:0] _395;
    wire _434;
    wire _393;
    wire _392;
    wire _394;
    wire mov_exec;
    wire [15:0] exec_lo16;
    wire [15:0] _1435;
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
    wire _1441;
    wire _88;
    wire _1442;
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
    assign _898 = ~ ok;
    assign illegal_0 = attempt & _898;
    assign _900 = push_stall | push_drop;
    assign rxstall_0 = _900 | in_stall;
    assign out_empty_stall = out_hit & _79;
    assign txstall_0 = pull_stall | out_empty_stall;
    assign rx_push_data_0 = in_push ? isr_new_in : _49;
    assign rx_push_0 = push_fire | in_push;
    assign _906 = pull_data | out_refill_stall;
    assign _907 = _906 | out_refill_after;
    assign tx_pop_0 = _907 | tx_pop_refill;
    assign _938 = flag_idx == _449;
    assign _939 = _915 & _938;
    assign _934 = 3'b001;
    assign _935 = flag_idx == _934;
    assign _936 = _915 & _935;
    assign _931 = 3'b010;
    assign _932 = flag_idx == _931;
    assign _933 = _915 & _932;
    assign _928 = 3'b011;
    assign _929 = flag_idx == _928;
    assign _930 = _915 & _929;
    assign _925 = 3'b100;
    assign _926 = flag_idx == _925;
    assign _927 = _915 & _926;
    assign _922 = 3'b101;
    assign _923 = flag_idx == _922;
    assign _924 = _915 & _923;
    assign _919 = 3'b110;
    assign _920 = flag_idx == _919;
    assign _921 = _915 & _920;
    assign _916 = 3'b111;
    assign _917 = flag_idx == _916;
    assign _911 = 2'b10;
    assign _912 = _197 == _911;
    assign wait_done = _196 & wait_cond;
    assign _913 = wait_done & _912;
    assign wait_irq_clr = _913 & _308;
    assign irq_clr_now = _315 & _316;
    assign _915 = irq_clr_now | wait_irq_clr;
    assign _918 = _915 & _917;
    assign irq_clr_out = { _918,
                           _921,
                           _924,
                           _927,
                           _930,
                           _933,
                           _936,
                           _939 };
    assign _965 = flag_idx == _449;
    assign _966 = irq_set_now & _965;
    assign _962 = flag_idx == _934;
    assign _963 = irq_set_now & _962;
    assign _959 = flag_idx == _931;
    assign _960 = irq_set_now & _959;
    assign _956 = flag_idx == _928;
    assign _957 = irq_set_now & _956;
    assign _953 = flag_idx == _925;
    assign _954 = irq_set_now & _953;
    assign _950 = flag_idx == _922;
    assign _951 = irq_set_now & _950;
    assign _947 = flag_idx == _919;
    assign _948 = irq_set_now & _947;
    assign _944 = flag_idx == _916;
    assign _941 = ~ irq_state;
    assign irq_set_now = irq_set_form & _941;
    assign _945 = irq_set_now & _944;
    assign irq_set_out = { _945,
                           _948,
                           _951,
                           _954,
                           _957,
                           _960,
                           _963,
                           _966 };
    assign _1276 = ~ ss_dir_mask;
    assign _1134 = _1133 & _24;
    assign _1135 = { _1134,
                     _1134 };
    assign _1136 = { _1135,
                     _1135 };
    assign _1137 = { _1136,
                     _1136 };
    assign _1138 = { _1137,
                     _1137 };
    assign _1139 = { _1138,
                     _1138 };
    assign _1140 = _1139 & _21;
    assign dir_eff_val = write_any ? dir_new_val : _1140;
    assign _1277 = dir_eff_val & _1276;
    assign ss_dir_val = ss_val & _1111;
    assign dir_val_out = ss_dir_val | _1277;
    assign _1279 = _1133 & _24;
    assign _1280 = { _1279,
                     _1279 };
    assign _1281 = { _1280,
                     _1280 };
    assign _1282 = { _1281,
                     _1281 };
    assign _1283 = { _1282,
                     _1282 };
    assign _1284 = { _1283,
                     _1283 };
    assign _1285 = _1284 & _23;
    assign dir_eff_mask = write_any ? dir_new_mask : _1285;
    assign ss_dir_mask = ss_mask & _1111;
    assign dir_mask_out = ss_dir_mask | dir_eff_mask;
    assign _1318 = ~ ss_lvl_mask;
    assign _1303 = 32'b00000000000000000000000000000000;
    assign _1141 = { dir_write_now,
                     dir_write_now };
    assign _1142 = { _1141,
                     _1141 };
    assign _1143 = { _1142,
                     _1142 };
    assign _1144 = { _1143,
                     _1143 };
    assign _1145 = { _1144,
                     _1144 };
    assign dir_new_val = _1145 & pin_val;
    assign _1174 = _1172[31:16];
    assign _1173 = _1172[15:0];
    assign _1175 = { _1173,
                     _1174 };
    assign _1170 = _1168[31:24];
    assign _1169 = _1168[23:0];
    assign _1171 = { _1169,
                     _1170 };
    assign _1166 = _1164[31:28];
    assign _1165 = _1164[27:0];
    assign _1167 = { _1165,
                     _1166 };
    assign _1162 = _1160[31:30];
    assign _1161 = _1160[29:0];
    assign _1163 = { _1161,
                     _1162 };
    assign _1158 = _1156[31:31];
    assign _1157 = _1156[30:0];
    assign _1159 = { _1157,
                     _1158 };
    assign _1155 = set_write ? _869 : out_data;
    assign _1156 = mov_pins ? mov_data : _1155;
    assign _1154 = _1149[0:0];
    assign _1160 = _1154 ? _1159 : _1156;
    assign _1153 = _1149[1:1];
    assign _1164 = _1153 ? _1163 : _1160;
    assign _1152 = _1149[2:2];
    assign _1168 = _1152 ? _1167 : _1164;
    assign _1151 = _1149[3:3];
    assign _1172 = _1151 ? _1171 : _1168;
    assign _1150 = _1149[4:4];
    assign _1176 = _1150 ? _1175 : _1172;
    assign pin_val = _1176 & pin_mask;
    assign _1294 = { lvl_write_now,
                     lvl_write_now };
    assign _1295 = { _1294,
                     _1294 };
    assign _1296 = { _1295,
                     _1295 };
    assign _1297 = { _1296,
                     _1296 };
    assign _1298 = { _1297,
                     _1297 };
    assign lvl_new_val = _1298 & pin_val;
    assign _1300 = dir_write_now ? dir_new_val : lvl_new_val;
    assign _1301 = write_any ? _1300 : _21;
    assign _1302 = _88 ? _1303 : _1301;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            sticky_val_q <= _1303;
        else
            sticky_val_q <= _1302;
    end
    assign _21 = sticky_val_q;
    assign _1307 = ~ _24;
    assign _1308 = _1133 & _1307;
    assign _1309 = { _1308,
                     _1308 };
    assign _1310 = { _1309,
                     _1309 };
    assign _1311 = { _1310,
                     _1310 };
    assign _1312 = { _1311,
                     _1311 };
    assign _1313 = { _1312,
                     _1312 };
    assign _1314 = _1313 & _21;
    assign lvl_eff_val = write_any ? lvl_new_val : _1314;
    assign _1319 = lvl_eff_val & _1318;
    assign _1305 = ~ _1111;
    assign _994 = _992[31:16];
    assign _993 = _992[15:0];
    assign _995 = { _993,
                    _994 };
    assign _990 = _988[31:24];
    assign _989 = _988[23:0];
    assign _991 = { _989,
                    _990 };
    assign _986 = _984[31:28];
    assign _985 = _984[27:0];
    assign _987 = { _985,
                    _986 };
    assign _982 = _980[31:30];
    assign _981 = _980[29:0];
    assign _983 = { _981,
                    _982 };
    assign _978 = _976[31:31];
    assign _977 = _976[30:0];
    assign _979 = { _977,
                    _978 };
    assign _975 = _119[16:12];
    assign _974 = 27'b000000000000000000000000000;
    assign _976 = { _974,
                    _975 };
    assign _973 = _968[0:0];
    assign _980 = _973 ? _979 : _976;
    assign _972 = _968[1:1];
    assign _984 = _972 ? _983 : _980;
    assign _971 = _968[2:2];
    assign _988 = _971 ? _987 : _984;
    assign _970 = _968[3:3];
    assign _992 = _970 ? _991 : _988;
    assign _969 = _968[4:4];
    assign _996 = _969 ? _995 : _992;
    assign ss_val = _996 & ss_mask;
    assign ss_lvl_val = ss_val & _1305;
    assign lvl_val_out = ss_lvl_val | _1319;
    assign _1286 = { dir_write_now,
                     dir_write_now };
    assign _1287 = { _1286,
                     _1286 };
    assign _1288 = { _1287,
                     _1287 };
    assign _1289 = { _1288,
                     _1288 };
    assign _1290 = { _1289,
                     _1289 };
    assign dir_new_mask = _1290 & pin_mask;
    assign _1269 = _1267[31:16];
    assign _1268 = _1267[15:0];
    assign _1270 = { _1268,
                     _1269 };
    assign _1265 = _1263[31:24];
    assign _1264 = _1263[23:0];
    assign _1266 = { _1264,
                     _1265 };
    assign _1261 = _1259[31:28];
    assign _1260 = _1259[27:0];
    assign _1262 = { _1260,
                     _1261 };
    assign _1257 = _1255[31:30];
    assign _1256 = _1255[29:0];
    assign _1258 = { _1256,
                     _1257 };
    assign _1253 = _1251[31:31];
    assign _1252 = _1251[30:0];
    assign _1254 = { _1252,
                     _1253 };
    assign _1249 = 6'b000000;
    assign _1250 = _1249 < _1187;
    assign _1247 = 6'b000001;
    assign _1248 = _1247 < _1187;
    assign _1245 = 6'b000010;
    assign _1246 = _1245 < _1187;
    assign _1243 = 6'b000011;
    assign _1244 = _1243 < _1187;
    assign _1241 = 6'b000100;
    assign _1242 = _1241 < _1187;
    assign _1239 = 6'b000101;
    assign _1240 = _1239 < _1187;
    assign _1237 = 6'b000110;
    assign _1238 = _1237 < _1187;
    assign _1235 = 6'b000111;
    assign _1236 = _1235 < _1187;
    assign _1233 = 6'b001000;
    assign _1234 = _1233 < _1187;
    assign _1231 = 6'b001001;
    assign _1232 = _1231 < _1187;
    assign _1229 = 6'b001010;
    assign _1230 = _1229 < _1187;
    assign _1227 = 6'b001011;
    assign _1228 = _1227 < _1187;
    assign _1225 = 6'b001100;
    assign _1226 = _1225 < _1187;
    assign _1223 = 6'b001101;
    assign _1224 = _1223 < _1187;
    assign _1221 = 6'b001110;
    assign _1222 = _1221 < _1187;
    assign _1219 = 6'b001111;
    assign _1220 = _1219 < _1187;
    assign _1217 = 6'b010000;
    assign _1218 = _1217 < _1187;
    assign _1215 = 6'b010001;
    assign _1216 = _1215 < _1187;
    assign _1213 = 6'b010010;
    assign _1214 = _1213 < _1187;
    assign _1211 = 6'b010011;
    assign _1212 = _1211 < _1187;
    assign _1209 = 6'b010100;
    assign _1210 = _1209 < _1187;
    assign _1207 = 6'b010101;
    assign _1208 = _1207 < _1187;
    assign _1205 = 6'b010110;
    assign _1206 = _1205 < _1187;
    assign _1203 = 6'b010111;
    assign _1204 = _1203 < _1187;
    assign _1201 = 6'b011000;
    assign _1202 = _1201 < _1187;
    assign _1199 = 6'b011001;
    assign _1200 = _1199 < _1187;
    assign _1197 = 6'b011010;
    assign _1198 = _1197 < _1187;
    assign _1195 = 6'b011011;
    assign _1196 = _1195 < _1187;
    assign _1193 = 6'b011100;
    assign _1194 = _1193 < _1187;
    assign _1191 = 6'b011101;
    assign _1192 = _1191 < _1187;
    assign _1189 = 6'b011110;
    assign _1190 = _1189 < _1187;
    assign _1185 = _61[28:26];
    assign _1186 = { _449,
                     _1185 };
    assign _1183 = _61[25:20];
    assign _1187 = set_write ? _1186 : _1183;
    assign _1182 = 6'b011111;
    assign _1188 = _1182 < _1187;
    assign _1251 = { _1188,
                     _1190,
                     _1192,
                     _1194,
                     _1196,
                     _1198,
                     _1200,
                     _1202,
                     _1204,
                     _1206,
                     _1208,
                     _1210,
                     _1212,
                     _1214,
                     _1216,
                     _1218,
                     _1220,
                     _1222,
                     _1224,
                     _1226,
                     _1228,
                     _1230,
                     _1232,
                     _1234,
                     _1236,
                     _1238,
                     _1240,
                     _1242,
                     _1244,
                     _1246,
                     _1248,
                     _1250 };
    assign _1181 = _1149[0:0];
    assign _1255 = _1181 ? _1254 : _1251;
    assign _1180 = _1149[1:1];
    assign _1259 = _1180 ? _1258 : _1255;
    assign _1179 = _1149[2:2];
    assign _1263 = _1179 ? _1262 : _1259;
    assign _1178 = _1149[3:3];
    assign _1267 = _1178 ? _1266 : _1263;
    assign _1148 = _61[9:5];
    assign _1147 = _61[4:0];
    assign set_write = set_pins | set_dirs;
    assign _1149 = set_write ? _1148 : _1147;
    assign _1177 = _1149[4:4];
    assign pin_mask = _1177 ? _1270 : _1267;
    assign _1321 = { lvl_write_now,
                     lvl_write_now };
    assign _1322 = { _1321,
                     _1321 };
    assign _1323 = { _1322,
                     _1322 };
    assign _1324 = { _1323,
                     _1323 };
    assign _1325 = { _1324,
                     _1324 };
    assign lvl_new_mask = _1325 & pin_mask;
    assign _1327 = dir_write_now ? dir_new_mask : lvl_new_mask;
    assign _1328 = write_any ? _1327 : _23;
    assign _1329 = _88 ? _1303 : _1328;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            sticky_mask_q <= _1303;
        else
            sticky_mask_q <= _1329;
    end
    assign _23 = sticky_mask_q;
    assign _1332 = write_any ? dir_write_now : _24;
    assign _1333 = _88 ? gnd : _1332;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            sticky_isdir_q <= gnd;
        else
            sticky_isdir_q <= _1333;
    end
    assign _24 = sticky_isdir_q;
    assign _1344 = ~ _24;
    assign _1132 = _55[17:17];
    assign _1133 = _1132 & _77;
    assign _1345 = _1133 & _1344;
    assign _1346 = { _1345,
                     _1345 };
    assign _1347 = { _1346,
                     _1346 };
    assign _1348 = { _1347,
                     _1347 };
    assign _1349 = { _1348,
                     _1348 };
    assign _1350 = { _1349,
                     _1349 };
    assign _1351 = _1350 & _23;
    assign _1128 = _863 == _925;
    assign set_dirs = _862 & _1128;
    assign _1125 = _387 == _925;
    assign out_dirs = out_run & _1125;
    assign dir_write_now = out_dirs | set_dirs;
    assign _1121 = _863 == _449;
    assign set_pins = _862 & _1121;
    assign _1117 = _395 == _449;
    assign mov_pins = _394 & _1117;
    assign _1114 = _387 == _449;
    assign out_pins = out_run & _1114;
    assign _1119 = out_pins | mov_pins;
    assign lvl_write_now = _1119 | set_pins;
    assign write_any = lvl_write_now | dir_write_now;
    assign lvl_eff_mask = write_any ? lvl_new_mask : _1351;
    assign _1106 = _55[29:29];
    assign _1107 = { _1106,
                     _1106 };
    assign _1108 = { _1107,
                     _1107 };
    assign _1109 = { _1108,
                     _1108 };
    assign _1110 = { _1109,
                     _1109 };
    assign _1111 = { _1110,
                     _1110 };
    assign _1316 = ~ _1111;
    assign _1097 = _119[11:11];
    assign _1336 = attempt_latch ? stall : _25;
    assign latch_ss_next = clr_latch_scope ? gnd : _1336;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            latch_ss_q <= gnd;
        else
            latch_ss_q <= latch_ss_next;
    end
    assign _25 = latch_ss_q;
    assign _1092 = ~ page_chg;
    assign _1340 = attempt_imem ? stall : imem_ss_base;
    assign imem_ss_next = imem_clr ? gnd : _1340;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            imem_ss_q <= gnd;
        else
            imem_ss_q <= imem_ss_next;
    end
    assign _26 = imem_ss_q;
    assign imem_ss_base = _26 & _1092;
    assign ss_flag = _91 ? _25 : imem_ss_base;
    assign _1095 = ~ ss_flag;
    assign _1096 = attempt & _1095;
    assign ss_apply = _1096 & _1097;
    assign _1099 = { ss_apply,
                     ss_apply };
    assign _1100 = { _1099,
                     _1099 };
    assign _1101 = { _1100,
                     _1100 };
    assign _1102 = { _1101,
                     _1101 };
    assign _1103 = { _1102,
                     _1102 };
    assign _1089 = _1087[31:16];
    assign _1088 = _1087[15:0];
    assign _1090 = { _1088,
                     _1089 };
    assign _1085 = _1083[31:24];
    assign _1084 = _1083[23:0];
    assign _1086 = { _1084,
                     _1085 };
    assign _1081 = _1079[31:28];
    assign _1080 = _1079[27:0];
    assign _1082 = { _1080,
                     _1081 };
    assign _1077 = _1075[31:30];
    assign _1076 = _1075[29:0];
    assign _1078 = { _1076,
                     _1077 };
    assign _1073 = _1071[31:31];
    assign _1072 = _1071[30:0];
    assign _1074 = { _1072,
                     _1073 };
    assign _1070 = _1249 < ss_nbits;
    assign _1068 = _1247 < ss_nbits;
    assign _1066 = _1245 < ss_nbits;
    assign _1064 = _1243 < ss_nbits;
    assign _1062 = _1241 < ss_nbits;
    assign _1060 = _1239 < ss_nbits;
    assign _1058 = _1237 < ss_nbits;
    assign _1056 = _1235 < ss_nbits;
    assign _1054 = _1233 < ss_nbits;
    assign _1052 = _1231 < ss_nbits;
    assign _1050 = _1229 < ss_nbits;
    assign _1048 = _1227 < ss_nbits;
    assign _1046 = _1225 < ss_nbits;
    assign _1044 = _1223 < ss_nbits;
    assign _1042 = _1221 < ss_nbits;
    assign _1040 = _1219 < ss_nbits;
    assign _1038 = _1217 < ss_nbits;
    assign _1036 = _1215 < ss_nbits;
    assign _1034 = _1213 < ss_nbits;
    assign _1032 = _1211 < ss_nbits;
    assign _1030 = _1209 < ss_nbits;
    assign _1028 = _1207 < ss_nbits;
    assign _1026 = _1205 < ss_nbits;
    assign _1024 = _1203 < ss_nbits;
    assign _1022 = _1201 < ss_nbits;
    assign _1020 = _1199 < ss_nbits;
    assign _1018 = _1197 < ss_nbits;
    assign _1016 = _1195 < ss_nbits;
    assign _1014 = _1193 < ss_nbits;
    assign _1012 = _1191 < ss_nbits;
    assign _1010 = _1189 < ss_nbits;
    assign _1005 = 5'b00000;
    assign _1006 = { _1005,
                     _117 };
    assign _1004 = { _449,
                     _116 };
    assign ss_nbits = _1004 - _1006;
    assign _1008 = _1182 < ss_nbits;
    assign _1071 = { _1008,
                     _1010,
                     _1012,
                     _1014,
                     _1016,
                     _1018,
                     _1020,
                     _1022,
                     _1024,
                     _1026,
                     _1028,
                     _1030,
                     _1032,
                     _1034,
                     _1036,
                     _1038,
                     _1040,
                     _1042,
                     _1044,
                     _1046,
                     _1048,
                     _1050,
                     _1052,
                     _1054,
                     _1056,
                     _1058,
                     _1060,
                     _1062,
                     _1064,
                     _1066,
                     _1068,
                     _1070 };
    assign _1001 = _968[0:0];
    assign _1075 = _1001 ? _1074 : _1071;
    assign _1000 = _968[1:1];
    assign _1079 = _1000 ? _1078 : _1075;
    assign _999 = _968[2:2];
    assign _1083 = _999 ? _1082 : _1079;
    assign _998 = _968[3:3];
    assign _1087 = _998 ? _1086 : _1083;
    assign _968 = _61[14:10];
    assign _997 = _968[4:4];
    assign _1091 = _997 ? _1090 : _1087;
    assign ss_mask = _1091 & _1103;
    assign ss_lvl_mask = ss_mask & _1316;
    assign lvl_mask_out = ss_lvl_mask | lvl_eff_mask;
    assign _1366 = word[4:0];
    assign _1364 = out_data[4:0];
    assign _1363 = mov_data[4:0];
    assign _1365 = out_pc ? _1364 : _1363;
    assign pc_target = jmp_taken ? _1366 : _1365;
    assign _1360 = _55[11:7];
    assign _1358 = 5'b00001;
    assign _1359 = _28 + _1358;
    assign _1356 = _55[16:12];
    assign _1357 = _28 == _1356;
    assign pc_adv = _1357 ? _1360 : _1359;
    assign _28 = pc_q;
    assign _1354 = ~ stall;
    assign imem_done = attempt_imem & _1354;
    assign _1362 = imem_done ? pc_adv : _28;
    assign _397 = _395 == _922;
    assign mov_pc = _394 & _397;
    assign _389 = _387 == _922;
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
    assign _344 = _56 == _1303;
    assign _342 = ~ _341;
    assign _341 = _57 == _1303;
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
    assign _1372 = exec_set ? gnd : _29;
    assign latch_forced_next = _90 ? vdd : _1372;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            latch_forced_q <= gnd;
        else
            latch_forced_q <= latch_forced_next;
    end
    assign _29 = latch_forced_q;
    assign _1376 = attempt_latch ? irq_stall : _30;
    assign _429 = _88 | _90;
    assign clr_latch_scope = _429 | exec_set;
    assign latch_irqw_next = clr_latch_scope ? gnd : _1376;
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
    assign _1396 = _34 - _1358;
    assign _1391 = _119[21:17];
    assign exec_form = out_exec | mov_exec;
    assign _1393 = exec_form ? _1005 : _1391;
    assign _1388 = ~ forced_act;
    assign _1386 = ~ stall;
    assign complete = attempt & _1386;
    assign _1389 = complete & _1388;
    assign _1394 = _1389 ? _1393 : _34;
    assign _1384 = ~ delay_zero;
    assign _1382 = ~ forced_act;
    assign _1383 = tick_en & _1382;
    assign dec_now = _1383 & _1384;
    assign delay_next = dec_now ? _1396 : _1394;
    assign _1399 = _88 ? _1005 : delay_next;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            delay_q <= _1005;
        else
            delay_q <= _1399;
    end
    assign _34 = delay_q;
    assign delay_zero = _34 == _1005;
    assign _111 = ~ _91;
    assign _112 = _111 & tick_en;
    assign attempt_imem = _112 & delay_zero;
    assign _1403 = attempt_imem ? irq_stall : imem_irqw_base;
    assign _36 = imem_abandon;
    assign pc_write_latch = latch_done & pc_write_now;
    assign _401 = _88 | pc_write_latch;
    assign imem_clr = _401 | _36;
    assign imem_irqw_next = imem_clr ? gnd : _1403;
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
    assign _1440 = latch_done ? gnd : _91;
    assign _431 = _387 == _916;
    assign _385 = ~ autopull_hit;
    assign _187 = _119[4:4];
    assign _121 = _119[10:10];
    assign _122 = ~ _121;
    assign _117 = _55[30:30];
    assign _116 = _61[31:29];
    assign _1438 = 16'b0000000000000000;
    assign _43 = instr_data;
    assign _1433 = mov_data[15:0];
    assign _843 = _81 & _738;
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
    assign _802 = { _1438,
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
    assign _737 = _1249 < _171;
    assign _735 = _1247 < _171;
    assign _733 = _1245 < _171;
    assign _731 = _1243 < _171;
    assign _729 = _1241 < _171;
    assign _727 = _1239 < _171;
    assign _725 = _1237 < _171;
    assign _723 = _1235 < _171;
    assign _721 = _1233 < _171;
    assign _719 = _1231 < _171;
    assign _717 = _1229 < _171;
    assign _715 = _1227 < _171;
    assign _713 = _1225 < _171;
    assign _711 = _1223 < _171;
    assign _709 = _1221 < _171;
    assign _707 = _1219 < _171;
    assign _705 = _1217 < _171;
    assign _703 = _1215 < _171;
    assign _701 = _1213 < _171;
    assign _699 = _1211 < _171;
    assign _697 = _1209 < _171;
    assign _695 = _1207 < _171;
    assign _693 = _1205 < _171;
    assign _691 = _1203 < _171;
    assign _689 = _1201 < _171;
    assign _687 = _1199 < _171;
    assign _685 = _1197 < _171;
    assign _683 = _1195 < _171;
    assign _681 = _1193 < _171;
    assign _679 = _1191 < _171;
    assign _677 = _1189 < _171;
    assign _675 = _1182 < _171;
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
            _673 <= _1303;
        4:
            _673 <= _1303;
        5:
            _673 <= _1303;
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
    assign _613 = { _1438,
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
    assign _615 = _553 ? _1303 : _614;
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
    assign _1408 = in_shift ? isr_cnt_new : _48;
    assign _666 = ~ _47;
    assign push_fire = push_try & _666;
    assign _47 = rx_full;
    assign _139 = word[5:5];
    assign _663 = ~ _139;
    assign _132 = { gnd,
                    _129 };
    assign _129 = _83[24:20];
    assign _131 = _129 == _1005;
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
    assign _1407 = in_push | push_clr;
    assign _1410 = _1407 ? _1249 : _1408;
    assign _1411 = out_isr ? _171 : _1410;
    assign isr_cnt_next = mov_isr ? _1249 : _1411;
    assign _1415 = _88 ? _1249 : isr_cnt_next;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            isr_cnt_q <= _1249;
        else
            isr_cnt_q <= _1415;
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
    assign _842 = _669 ? _1303 : _841;
    assign _658 = _387 == _919;
    assign out_isr = out_run & _658;
    assign _845 = out_isr ? out_data : _842;
    assign _655 = _395 == _919;
    assign mov_isr = _394 & _655;
    assign isr_next = mov_isr ? mov_data : _845;
    assign _848 = _88 ? _1303 : isr_next;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            isr_q <= _1303;
        else
            isr_q <= _848;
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
    assign _873 = 32'b00000000000000000000000000000001;
    assign _874 = _56 - _873;
    assign _865 = _863 == _931;
    assign set_y = _862 & _865;
    assign _870 = set_y ? _869 : _56;
    assign _858 = _387 == _931;
    assign out_y = out_run & _858;
    assign _871 = out_y ? out_data : _870;
    assign _855 = _395 == _931;
    assign mov_y = _394 & _855;
    assign _872 = mov_y ? mov_data : _871;
    assign _852 = _339 == _925;
    assign y_dec = _338 & _852;
    assign y_next = y_dec ? _874 : _872;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            y_q <= _1303;
        else
            y_q <= y_next;
    end
    assign _56 = y_q;
    assign _894 = _57 - _873;
    assign _868 = word[4:0];
    assign _869 = { _974,
                    _868 };
    assign _863 = word[7:5];
    assign _888 = _863 == _934;
    assign _861 = _119[9:9];
    assign _860 = attempt & ok;
    assign _862 = _860 & _861;
    assign set_x = _862 & _888;
    assign _890 = set_x ? _869 : _57;
    assign _387 = word[7:5];
    assign _885 = _387 == _934;
    assign out_x = out_run & _885;
    assign _891 = out_x ? out_data : _890;
    assign _882 = _395 == _934;
    assign mov_x = _394 & _882;
    assign _892 = mov_x ? mov_data : _891;
    assign _339 = word[7:5];
    assign _879 = _339 == _931;
    assign x_dec = _338 & _879;
    assign x_next = x_dec ? _894 : _892;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            x_q <= _1303;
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
            mov_src_val <= _1303;
        4:
            mov_src_val <= _1303;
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
    assign _1425 = out_refill_after ? _1249 : osr_cnt_after;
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
    assign _491 = _395 == _916;
    assign mov_osr = _394 & _491;
    assign _163 = word[5:5];
    assign _485 = ~ _163;
    assign _484 = pull_try & _79;
    assign pull_nb_empty = _484 & _485;
    assign _471 = ~ _79;
    assign _156 = _80 < _155;
    assign _149 = word[6:6];
    assign _157 = _149 & _156;
    assign _147 = _80 == _1249;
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
    assign _152 = _150 == _1005;
    assign _155 = _152 ? _552 : _153;
    assign _189 = _80 < _155;
    assign _190 = ~ _189;
    assign autopull_hit = _145 & _190;
    assign out_hit = _188 & autopull_hit;
    assign out_refill_stall = out_hit & _468;
    assign _1419 = out_refill_stall | pull_clr;
    assign _1420 = _1419 | mov_osr;
    assign _1421 = _1420 | tx_pop_refill;
    assign _1423 = _1421 ? _1249 : _80;
    assign osr_cnt_next = out_run ? _1425 : _1423;
    assign _1428 = _88 ? _552 : osr_cnt_next;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            osr_cnt_q <= _552;
        else
            osr_cnt_q <= _1428;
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
            osr_q <= _1303;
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
    assign _804 = _743 ? _1303 : _803;
    assign _167 = _119[3:3];
    assign shift_b_out = _167 ? _837 : _804;
    assign _83 = shiftctrl;
    assign _547 = _83[19:19];
    assign out_data = _547 ? _843 : shift_b_out;
    assign _1432 = out_data[15:0];
    assign _395 = word[7:5];
    assign _434 = _395 == _925;
    assign _393 = _119[7:7];
    assign _392 = attempt & ok;
    assign _394 = _392 & _393;
    assign mov_exec = _394 & _434;
    assign exec_lo16 = mov_exec ? _1433 : _1432;
    assign _1435 = exec_set ? exec_lo16 : _84;
    assign latch_instr_next = _90 ? _43 : _1435;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            latch_instr_q <= _1438;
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
    assign _1441 = exec_set ? vdd : _1440;
    assign _88 = restart;
    assign _1442 = _88 ? gnd : _1441;
    assign _90 = instr_write;
    assign latch_valid_next = _90 ? vdd : _1442;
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
    assign pc_next = pc_write_now ? pc_target : _1362;
    always @(posedge _73 or negedge _71) begin
        if (_71 == 0)
            pc_q <= _1005;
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
    irq_force,
    irq_clear,
    ext1,
    pinctrl1,
    shiftctrl1,
    execctrl1,
    clkdiv1,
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
    input [7:0] irq_force;
    input [7:0] irq_clear;
    input [31:0] ext1;
    input [31:0] pinctrl1;
    input [31:0] shiftctrl1;
    input [31:0] execctrl1;
    input [31:0] clkdiv1;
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
    wire _360;
    wire [31:0] _361;
    wire [31:0] _358;
    wire [31:0] _356;
    wire [30:0] _352;
    wire [31:0] _353;
    reg [31:0] _368;
    wire _392;
    wire [31:0] _393;
    wire [31:0] _390;
    wire [31:0] _388;
    wire [30:0] _384;
    wire [31:0] _385;
    wire [3:0] _5;
    reg [31:0] _400;
    wire [15:0] _414;
    wire [15:0] _413;
    wire [15:0] _415;
    wire [24:0] _417;
    wire [24:0] _416;
    wire [24:0] _418;
    wire [24:0] _419;
    wire [24:0] _420;
    wire [24:0] _421;
    wire _423;
    wire _422;
    wire _424;
    wire _319;
    wire _351;
    wire _383;
    wire [31:0] _425;
    wire [31:0] _335;
    wire [31:0] _367;
    wire [31:0] _399;
    wire [31:0] _426;
    wire [31:0] _334;
    wire [31:0] _366;
    wire [31:0] _398;
    wire [31:0] _427;
    wire [31:0] _333;
    wire [31:0] _365;
    wire [31:0] _397;
    wire [31:0] _428;
    wire [31:0] _332;
    wire [31:0] _364;
    wire [31:0] _396;
    wire [31:0] _429;
    wire [31:0] _331;
    wire [31:0] _363;
    wire [31:0] _395;
    wire [4:0] _431;
    wire [4:0] _430;
    wire [4:0] _432;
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
    wire gnd;
    wire [31:0] _496;
    wire [31:0] _46;
    wire [31:0] _433;
    wire [31:0] _47;
    wire [31:0] _434;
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
    wire _409;
    wire _408;
    wire [1:0] _410;
    wire [29:0] _407;
    wire [31:0] _411;
    wire [31:0] _53;
    wire [31:0] _55;
    wire [31:0] _57;
    wire [31:0] _59;
    wire [31:0] _61;
    wire [31:0] _402;
    wire [31:0] _403;
    wire [31:0] _404;
    wire [31:0] _405;
    wire [31:0] _406;
    wire [31:0] _412;
    wire [31:0] _599;
    wire [7:0] _600;
    wire [7:0] _601;
    wire [31:0] _63;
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
    wire [31:0] _65;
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
    wire _314;
    wire _646;
    wire _647;
    wire _66;
    wire [7:0] _68;
    wire [7:0] _592;
    wire [7:0] _590;
    wire [7:0] _589;
    wire [7:0] _591;
    wire [7:0] _593;
    wire [7:0] _70;
    wire [7:0] _584;
    wire _348;
    wire _347;
    wire _346;
    wire _650;
    wire _651;
    wire _71;
    wire [3:0] _532;
    wire [3:0] _72;
    wire _567;
    wire _73;
    wire [3:0] _537;
    wire [3:0] _74;
    wire _555;
    wire _75;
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
    wire [31:0] _652;
    wire [31:0] _76;
    wire [4:0] _355;
    wire [31:0] _78;
    wire _648;
    wire [5:0] _649;
    reg [15:0] _1037;
    wire [15:0] _79;
    wire _344;
    wire _345;
    wire [31:0] _81;
    wire [31:0] _83;
    wire [31:0] _85;
    wire [7:0] _342;
    wire [31:0] _87;
    wire [15:0] _341;
    wire _340;
    wire _339;
    wire _338;
    wire [371:0] _350;
    wire [7:0] _582;
    wire [3:0] _89;
    wire _380;
    wire [3:0] _91;
    wire _379;
    wire _378;
    wire _1040;
    wire _1041;
    wire _92;
    wire [3:0] _542;
    wire [3:0] _93;
    wire _568;
    wire _94;
    wire [3:0] _547;
    wire [3:0] _95;
    wire _556;
    wire _96;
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
    wire [31:0] _1042;
    wire [31:0] _97;
    wire [4:0] _387;
    wire [31:0] _99;
    wire _1038;
    wire [5:0] _1039;
    reg [15:0] _1043;
    wire [15:0] _100;
    wire _376;
    wire _377;
    wire [31:0] _102;
    wire [31:0] _104;
    wire [31:0] _106;
    wire [7:0] _374;
    wire [31:0] _108;
    wire [15:0] _373;
    wire _372;
    wire _371;
    wire _370;
    wire [371:0] _382;
    wire [7:0] _581;
    wire [7:0] _583;
    wire [7:0] _585;
    wire [7:0] _586;
    wire [7:0] _587;
    wire [7:0] _588;
    wire [7:0] _594;
    wire [7:0] _595;
    reg [7:0] irq_q;
    wire [7:0] _109;
    wire [3:0] _522;
    wire [3:0] _110;
    wire _566;
    wire _111;
    wire [3:0] _527;
    wire [3:0] _112;
    wire _554;
    wire _113;
    wire [1:0] _452;
    wire [1:0] _115;
    wire _453;
    wire _117;
    wire _454;
    wire [31:0] _451;
    wire _450;
    wire _449;
    wire [31:0] _119;
    wire [1:0] _121;
    wire _447;
    wire _123;
    wire _448;
    wire [3:0] _125;
    wire _445;
    wire _444;
    wire _443;
    wire [77:0] _456;
    wire [31:0] _1044;
    wire [31:0] _126;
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
    wire [31:0] _128;
    reg [31:0] in_r1;
    reg [31:0] in_r2;
    reg [31:0] in_r3;
    wire _186;
    wire [31:0] _130;
    wire _175;
    wire _188;
    wire [31:0] in_sel;
    wire [5:0] _1033;
    wire _1034;
    wire _1035;
    reg [15:0] imem_63;
    wire [5:0] _1027;
    wire _1028;
    wire _1029;
    reg [15:0] imem_62;
    wire [5:0] _1021;
    wire _1022;
    wire _1023;
    reg [15:0] imem_61;
    wire [5:0] _1015;
    wire _1016;
    wire _1017;
    reg [15:0] imem_60;
    wire [5:0] _1009;
    wire _1010;
    wire _1011;
    reg [15:0] imem_59;
    wire [5:0] _1003;
    wire _1004;
    wire _1005;
    reg [15:0] imem_58;
    wire [5:0] _997;
    wire _998;
    wire _999;
    reg [15:0] imem_57;
    wire [5:0] _991;
    wire _992;
    wire _993;
    reg [15:0] imem_56;
    wire [5:0] _985;
    wire _986;
    wire _987;
    reg [15:0] imem_55;
    wire [5:0] _979;
    wire _980;
    wire _981;
    reg [15:0] imem_54;
    wire [5:0] _973;
    wire _974;
    wire _975;
    reg [15:0] imem_53;
    wire [5:0] _967;
    wire _968;
    wire _969;
    reg [15:0] imem_52;
    wire [5:0] _961;
    wire _962;
    wire _963;
    reg [15:0] imem_51;
    wire [5:0] _955;
    wire _956;
    wire _957;
    reg [15:0] imem_50;
    wire [5:0] _949;
    wire _950;
    wire _951;
    reg [15:0] imem_49;
    wire [5:0] _943;
    wire _944;
    wire _945;
    reg [15:0] imem_48;
    wire [5:0] _937;
    wire _938;
    wire _939;
    reg [15:0] imem_47;
    wire [5:0] _931;
    wire _932;
    wire _933;
    reg [15:0] imem_46;
    wire [5:0] _925;
    wire _926;
    wire _927;
    reg [15:0] imem_45;
    wire [5:0] _919;
    wire _920;
    wire _921;
    reg [15:0] imem_44;
    wire [5:0] _913;
    wire _914;
    wire _915;
    reg [15:0] imem_43;
    wire [5:0] _907;
    wire _908;
    wire _909;
    reg [15:0] imem_42;
    wire [5:0] _901;
    wire _902;
    wire _903;
    reg [15:0] imem_41;
    wire [5:0] _895;
    wire _896;
    wire _897;
    reg [15:0] imem_40;
    wire [5:0] _889;
    wire _890;
    wire _891;
    reg [15:0] imem_39;
    wire [5:0] _883;
    wire _884;
    wire _885;
    reg [15:0] imem_38;
    wire [5:0] _877;
    wire _878;
    wire _879;
    reg [15:0] imem_37;
    wire [5:0] _871;
    wire _872;
    wire _873;
    reg [15:0] imem_36;
    wire [5:0] _865;
    wire _866;
    wire _867;
    reg [15:0] imem_35;
    wire [5:0] _859;
    wire _860;
    wire _861;
    reg [15:0] imem_34;
    wire [5:0] _853;
    wire _854;
    wire _855;
    reg [15:0] imem_33;
    wire [5:0] _847;
    wire _848;
    wire _849;
    reg [15:0] imem_32;
    wire [5:0] _841;
    wire _842;
    wire _843;
    reg [15:0] imem_31;
    wire [5:0] _835;
    wire _836;
    wire _837;
    reg [15:0] imem_30;
    wire [5:0] _829;
    wire _830;
    wire _831;
    reg [15:0] imem_29;
    wire [5:0] _823;
    wire _824;
    wire _825;
    reg [15:0] imem_28;
    wire [5:0] _817;
    wire _818;
    wire _819;
    reg [15:0] imem_27;
    wire [5:0] _811;
    wire _812;
    wire _813;
    reg [15:0] imem_26;
    wire [5:0] _805;
    wire _806;
    wire _807;
    reg [15:0] imem_25;
    wire [5:0] _799;
    wire _800;
    wire _801;
    reg [15:0] imem_24;
    wire [5:0] _793;
    wire _794;
    wire _795;
    reg [15:0] imem_23;
    wire [5:0] _787;
    wire _788;
    wire _789;
    reg [15:0] imem_22;
    wire [5:0] _781;
    wire _782;
    wire _783;
    reg [15:0] imem_21;
    wire [5:0] _775;
    wire _776;
    wire _777;
    reg [15:0] imem_20;
    wire [5:0] _769;
    wire _770;
    wire _771;
    reg [15:0] imem_19;
    wire [5:0] _763;
    wire _764;
    wire _765;
    reg [15:0] imem_18;
    wire [5:0] _757;
    wire _758;
    wire _759;
    reg [15:0] imem_17;
    wire [5:0] _751;
    wire _752;
    wire _753;
    reg [15:0] imem_16;
    wire [5:0] _745;
    wire _746;
    wire _747;
    reg [15:0] imem_15;
    wire [5:0] _739;
    wire _740;
    wire _741;
    reg [15:0] imem_14;
    wire [5:0] _733;
    wire _734;
    wire _735;
    reg [15:0] imem_13;
    wire [5:0] _727;
    wire _728;
    wire _729;
    reg [15:0] imem_12;
    wire [5:0] _721;
    wire _722;
    wire _723;
    reg [15:0] imem_11;
    wire [5:0] _715;
    wire _716;
    wire _717;
    reg [15:0] imem_10;
    wire [5:0] _709;
    wire _710;
    wire _711;
    reg [15:0] imem_9;
    wire [5:0] _703;
    wire _704;
    wire _705;
    reg [15:0] imem_8;
    wire [5:0] _697;
    wire _698;
    wire _699;
    reg [15:0] imem_7;
    wire [5:0] _691;
    wire _692;
    wire _693;
    reg [15:0] imem_6;
    wire [5:0] _685;
    wire _686;
    wire _687;
    reg [15:0] imem_5;
    wire [5:0] _679;
    wire _680;
    wire _681;
    reg [15:0] imem_4;
    wire [5:0] _673;
    wire _674;
    wire _675;
    reg [15:0] imem_3;
    wire [5:0] _667;
    wire _668;
    wire _669;
    reg [15:0] imem_2;
    wire [5:0] _661;
    wire _662;
    wire _663;
    reg [15:0] imem_1;
    wire [5:0] _655;
    wire [5:0] imem_write_idx;
    wire _656;
    wire _134;
    wire _657;
    wire [15:0] _136;
    reg [15:0] imem_0;
    wire [4:0] _323;
    wire [31:0] _138;
    wire _644;
    wire [5:0] _645;
    reg [15:0] _1045;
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
    assign _328 = _138[0:0];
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
    assign _360 = _78[0:0];
    assign _361 = { _327,
                    _360 };
    assign _358 = { _325,
                    _79 };
    assign _356 = { _322,
                    _355 };
    assign _352 = _85[30:0];
    assign _353 = { _351,
                    _352 };
    always @* begin
        case (_5)
        0:
            _368 <= _87;
        1:
            _368 <= _353;
        2:
            _368 <= _83;
        3:
            _368 <= _356;
        4:
            _368 <= _358;
        5:
            _368 <= _81;
        6:
            _368 <= _361;
        7:
            _368 <= _165;
        8:
            _368 <= _165;
        9:
            _368 <= _165;
        10:
            _368 <= _165;
        11:
            _368 <= _363;
        12:
            _368 <= _364;
        13:
            _368 <= _365;
        14:
            _368 <= _366;
        default:
            _368 <= _367;
        endcase
    end
    assign _392 = _99[0:0];
    assign _393 = { _327,
                    _392 };
    assign _390 = { _325,
                    _100 };
    assign _388 = { _322,
                    _387 };
    assign _384 = _106[30:0];
    assign _385 = { _383,
                    _384 };
    assign _5 = dbg_sel;
    always @* begin
        case (_5)
        0:
            _400 <= _108;
        1:
            _400 <= _385;
        2:
            _400 <= _104;
        3:
            _400 <= _388;
        4:
            _400 <= _390;
        5:
            _400 <= _102;
        6:
            _400 <= _393;
        7:
            _400 <= _165;
        8:
            _400 <= _165;
        9:
            _400 <= _165;
        10:
            _400 <= _165;
        11:
            _400 <= _395;
        12:
            _400 <= _396;
        13:
            _400 <= _397;
        14:
            _400 <= _398;
        default:
            _400 <= _399;
        endcase
    end
    assign _414 = _412[15:0];
    assign _413 = _412[15:0];
    assign _415 = _413 ^ _414;
    assign _417 = _412[24:0];
    assign _416 = _412[24:0];
    assign _418 = _416 ^ _417;
    assign _419 = _318[371:347];
    assign _420 = _350[371:347];
    assign _421 = _382[371:347];
    assign _423 = _412[0:0];
    assign _422 = _412[0:0];
    assign _424 = _422 ^ _423;
    assign _319 = _318[346:346];
    assign _351 = _350[346:346];
    assign _383 = _382[346:346];
    assign _425 = _412 ^ _412;
    assign _335 = _318[345:314];
    assign _367 = _350[345:314];
    assign _399 = _382[345:314];
    assign _426 = _412 ^ _412;
    assign _334 = _318[313:282];
    assign _366 = _350[313:282];
    assign _398 = _382[313:282];
    assign _427 = _412 ^ _412;
    assign _333 = _318[281:250];
    assign _365 = _350[281:250];
    assign _397 = _382[281:250];
    assign _428 = _412 ^ _412;
    assign _332 = _318[249:218];
    assign _364 = _350[249:218];
    assign _396 = _382[249:218];
    assign _429 = _412 ^ _412;
    assign _331 = _318[217:186];
    assign _363 = _350[217:186];
    assign _395 = _382[217:186];
    assign _431 = _412[4:0];
    assign _430 = _412[4:0];
    assign _432 = _430 ^ _431;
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
    assign _495 = _382[184:184];
    assign _494 = _350[184:184];
    assign _493 = _318[184:184];
    assign _491 = _486[77:77];
    assign _490 = _471[77:77];
    assign _489 = _456[77:77];
    assign _487 = _486[38:38];
    assign _472 = _471[38:38];
    assign _457 = _456[38:38];
    assign _441 = _382[183:183];
    assign _440 = _350[183:183];
    assign _439 = _318[183:183];
    assign _438 = _382[185:185];
    assign _437 = _350[185:185];
    assign _436 = _318[185:185];
    assign gnd = 1'b0;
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
    assign _433 = ~ _46;
    assign _47 = fdebug_q;
    assign _434 = _47 & _433;
    assign _497 = _434 | _496;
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
        case (_115)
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
    assign _409 = _89[3:3];
    assign _408 = _91[3:3];
    assign _410 = { _408,
                    _409 };
    assign _407 = 30'b000000000000000000000000000000;
    assign _411 = { _407,
                    _410 };
    assign _53 = ext3;
    assign _55 = pinctrl3;
    assign _57 = shiftctrl3;
    assign _59 = execctrl3;
    assign _61 = clkdiv3;
    assign _402 = _165 ^ _61;
    assign _403 = _402 ^ _59;
    assign _404 = _403 ^ _57;
    assign _405 = _404 ^ _55;
    assign _406 = _405 ^ _53;
    assign _412 = _406 ^ _411;
    assign _599 = _412 ^ _412;
    assign _600 = _599[7:0];
    assign _601 = irq_q | _600;
    assign _63 = pins_oe_q;
    assign _613 = ~ _610;
    assign _614 = _613 & _63;
    assign _611 = _382[132:101];
    assign _610 = _382[100:69];
    assign _612 = _610 & _611;
    assign _615 = _612 | _614;
    assign _609 = ~ _606;
    assign _616 = _609 & _615;
    assign _607 = _350[132:101];
    assign _606 = _350[100:69];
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
    assign _65 = pins_out_q;
    assign _634 = ~ _631;
    assign _635 = _634 & _65;
    assign _632 = _382[68:37];
    assign _631 = _382[36:5];
    assign _633 = _631 & _632;
    assign _636 = _633 | _635;
    assign _630 = ~ _627;
    assign _637 = _630 & _636;
    assign _628 = _350[68:37];
    assign _627 = _350[36:5];
    assign _629 = _627 & _628;
    assign _638 = _629 | _637;
    assign _626 = ~ _623;
    assign _639 = _626 & _638;
    assign _624 = _318[68:37];
    assign _316 = _89[2:2];
    assign _315 = _91[2:2];
    assign _314 = _138[0:0];
    assign _646 = imem_write_idx == _645;
    assign _647 = _134 & _646;
    assign _66 = _647;
    assign _68 = irq_force;
    assign _592 = _318[140:133];
    assign _590 = _350[140:133];
    assign _589 = _382[140:133];
    assign _591 = _589 | _590;
    assign _593 = _591 | _592;
    assign _70 = irq_clear;
    assign _584 = _318[148:141];
    assign _348 = _89[1:1];
    assign _347 = _91[1:1];
    assign _346 = _78[0:0];
    assign _650 = imem_write_idx == _649;
    assign _651 = _134 & _650;
    assign _71 = _651;
    assign _532 = _471[74:71];
    assign _72 = _532;
    assign _567 = _471[75:75];
    assign _73 = _567;
    assign _537 = _471[35:32];
    assign _74 = _537;
    assign _555 = _471[37:37];
    assign _75 = _555;
    assign _467 = 2'b01;
    assign _468 = _115 == _467;
    assign _469 = _117 & _468;
    assign _466 = _350[182:151];
    assign _465 = _350[150:150];
    assign _464 = _350[149:149];
    assign _462 = _121 == _467;
    assign _463 = _123 & _462;
    assign _460 = _125[1:1];
    assign _459 = _83[31:31];
    assign _458 = _83[30:30];
    fifo_join
        fifo_join_0
        ( .clk(_163),
          .rst_n(_161),
          .join_tx(_458),
          .join_rx(_459),
          .flush(_460),
          .host_tx_push(_463),
          .host_tx_data(_119),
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
    assign _652 = _471[31:0];
    assign _76 = _652;
    assign _355 = _350[4:0];
    assign _78 = ext1;
    assign _648 = _78[0:0];
    assign _649 = { _648,
                    _355 };
    always @* begin
        case (_649)
        0:
            _1037 <= imem_0;
        1:
            _1037 <= imem_1;
        2:
            _1037 <= imem_2;
        3:
            _1037 <= imem_3;
        4:
            _1037 <= imem_4;
        5:
            _1037 <= imem_5;
        6:
            _1037 <= imem_6;
        7:
            _1037 <= imem_7;
        8:
            _1037 <= imem_8;
        9:
            _1037 <= imem_9;
        10:
            _1037 <= imem_10;
        11:
            _1037 <= imem_11;
        12:
            _1037 <= imem_12;
        13:
            _1037 <= imem_13;
        14:
            _1037 <= imem_14;
        15:
            _1037 <= imem_15;
        16:
            _1037 <= imem_16;
        17:
            _1037 <= imem_17;
        18:
            _1037 <= imem_18;
        19:
            _1037 <= imem_19;
        20:
            _1037 <= imem_20;
        21:
            _1037 <= imem_21;
        22:
            _1037 <= imem_22;
        23:
            _1037 <= imem_23;
        24:
            _1037 <= imem_24;
        25:
            _1037 <= imem_25;
        26:
            _1037 <= imem_26;
        27:
            _1037 <= imem_27;
        28:
            _1037 <= imem_28;
        29:
            _1037 <= imem_29;
        30:
            _1037 <= imem_30;
        31:
            _1037 <= imem_31;
        32:
            _1037 <= imem_32;
        33:
            _1037 <= imem_33;
        34:
            _1037 <= imem_34;
        35:
            _1037 <= imem_35;
        36:
            _1037 <= imem_36;
        37:
            _1037 <= imem_37;
        38:
            _1037 <= imem_38;
        39:
            _1037 <= imem_39;
        40:
            _1037 <= imem_40;
        41:
            _1037 <= imem_41;
        42:
            _1037 <= imem_42;
        43:
            _1037 <= imem_43;
        44:
            _1037 <= imem_44;
        45:
            _1037 <= imem_45;
        46:
            _1037 <= imem_46;
        47:
            _1037 <= imem_47;
        48:
            _1037 <= imem_48;
        49:
            _1037 <= imem_49;
        50:
            _1037 <= imem_50;
        51:
            _1037 <= imem_51;
        52:
            _1037 <= imem_52;
        53:
            _1037 <= imem_53;
        54:
            _1037 <= imem_54;
        55:
            _1037 <= imem_55;
        56:
            _1037 <= imem_56;
        57:
            _1037 <= imem_57;
        58:
            _1037 <= imem_58;
        59:
            _1037 <= imem_59;
        60:
            _1037 <= imem_60;
        61:
            _1037 <= imem_61;
        62:
            _1037 <= imem_62;
        default:
            _1037 <= imem_63;
        endcase
    end
    assign _79 = _1037;
    assign _344 = _143 == _467;
    assign _345 = _145 & _344;
    assign _81 = pinctrl1;
    assign _83 = shiftctrl1;
    assign _85 = execctrl1;
    assign _342 = _87[15:8];
    assign _87 = clkdiv1;
    assign _341 = _87[31:16];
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
          .execctrl(_85),
          .shiftctrl(_83),
          .pinctrl(_81),
          .instr_write(_345),
          .instr_data(_141),
          .imem_word(_79),
          .in_sel(in_sel),
          .tx_head(_76),
          .tx_empty(_75),
          .tx_level(_74),
          .rx_full(_73),
          .rx_level(_72),
          .irq_q(_109),
          .imem_abandon(_71),
          .page(_346),
          .halt(_347),
          .step(_348),
          .phase(_350[371:347]),
          .exec_stalled(_350[346:346]),
          .dbg_cnt(_350[345:314]),
          .osr(_350[313:282]),
          .isr(_350[281:250]),
          .y(_350[249:218]),
          .x(_350[217:186]),
          .illegal(_350[185:185]),
          .rxstall(_350[184:184]),
          .txstall(_350[183:183]),
          .rx_push_data(_350[182:151]),
          .rx_push(_350[150:150]),
          .tx_pop(_350[149:149]),
          .irq_clr(_350[148:141]),
          .irq_set(_350[140:133]),
          .dir_val(_350[132:101]),
          .dir_mask(_350[100:69]),
          .lvl_val(_350[68:37]),
          .lvl_mask(_350[36:5]),
          .pc(_350[4:0]) );
    assign _582 = _350[148:141];
    assign _89 = step;
    assign _380 = _89[0:0];
    assign _91 = halt;
    assign _379 = _91[0:0];
    assign _378 = _99[0:0];
    assign _1040 = imem_write_idx == _1039;
    assign _1041 = _134 & _1040;
    assign _92 = _1041;
    assign _542 = _486[74:71];
    assign _93 = _542;
    assign _568 = _486[75:75];
    assign _94 = _568;
    assign _547 = _486[35:32];
    assign _95 = _547;
    assign _556 = _486[37:37];
    assign _96 = _556;
    assign _482 = 2'b00;
    assign _483 = _115 == _482;
    assign _484 = _117 & _483;
    assign _481 = _382[182:151];
    assign _480 = _382[150:150];
    assign _479 = _382[149:149];
    assign _477 = _121 == _482;
    assign _478 = _123 & _477;
    assign _475 = _125[0:0];
    assign _474 = _104[31:31];
    assign _473 = _104[30:30];
    fifo_join
        fifo_join
        ( .clk(_163),
          .rst_n(_161),
          .join_tx(_473),
          .join_rx(_474),
          .flush(_475),
          .host_tx_push(_478),
          .host_tx_data(_119),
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
    assign _1042 = _486[31:0];
    assign _97 = _1042;
    assign _387 = _382[4:0];
    assign _99 = ext0;
    assign _1038 = _99[0:0];
    assign _1039 = { _1038,
                     _387 };
    always @* begin
        case (_1039)
        0:
            _1043 <= imem_0;
        1:
            _1043 <= imem_1;
        2:
            _1043 <= imem_2;
        3:
            _1043 <= imem_3;
        4:
            _1043 <= imem_4;
        5:
            _1043 <= imem_5;
        6:
            _1043 <= imem_6;
        7:
            _1043 <= imem_7;
        8:
            _1043 <= imem_8;
        9:
            _1043 <= imem_9;
        10:
            _1043 <= imem_10;
        11:
            _1043 <= imem_11;
        12:
            _1043 <= imem_12;
        13:
            _1043 <= imem_13;
        14:
            _1043 <= imem_14;
        15:
            _1043 <= imem_15;
        16:
            _1043 <= imem_16;
        17:
            _1043 <= imem_17;
        18:
            _1043 <= imem_18;
        19:
            _1043 <= imem_19;
        20:
            _1043 <= imem_20;
        21:
            _1043 <= imem_21;
        22:
            _1043 <= imem_22;
        23:
            _1043 <= imem_23;
        24:
            _1043 <= imem_24;
        25:
            _1043 <= imem_25;
        26:
            _1043 <= imem_26;
        27:
            _1043 <= imem_27;
        28:
            _1043 <= imem_28;
        29:
            _1043 <= imem_29;
        30:
            _1043 <= imem_30;
        31:
            _1043 <= imem_31;
        32:
            _1043 <= imem_32;
        33:
            _1043 <= imem_33;
        34:
            _1043 <= imem_34;
        35:
            _1043 <= imem_35;
        36:
            _1043 <= imem_36;
        37:
            _1043 <= imem_37;
        38:
            _1043 <= imem_38;
        39:
            _1043 <= imem_39;
        40:
            _1043 <= imem_40;
        41:
            _1043 <= imem_41;
        42:
            _1043 <= imem_42;
        43:
            _1043 <= imem_43;
        44:
            _1043 <= imem_44;
        45:
            _1043 <= imem_45;
        46:
            _1043 <= imem_46;
        47:
            _1043 <= imem_47;
        48:
            _1043 <= imem_48;
        49:
            _1043 <= imem_49;
        50:
            _1043 <= imem_50;
        51:
            _1043 <= imem_51;
        52:
            _1043 <= imem_52;
        53:
            _1043 <= imem_53;
        54:
            _1043 <= imem_54;
        55:
            _1043 <= imem_55;
        56:
            _1043 <= imem_56;
        57:
            _1043 <= imem_57;
        58:
            _1043 <= imem_58;
        59:
            _1043 <= imem_59;
        60:
            _1043 <= imem_60;
        61:
            _1043 <= imem_61;
        62:
            _1043 <= imem_62;
        default:
            _1043 <= imem_63;
        endcase
    end
    assign _100 = _1043;
    assign _376 = _143 == _482;
    assign _377 = _145 & _376;
    assign _102 = pinctrl0;
    assign _104 = shiftctrl0;
    assign _106 = execctrl0;
    assign _374 = _108[15:8];
    assign _108 = clkdiv0;
    assign _373 = _108[31:16];
    assign _372 = _155[0:0];
    assign _371 = _157[0:0];
    assign _370 = _159[0:0];
    sm
        sm
        ( .clk(_163),
          .rst_n(_161),
          .sm_num(_482),
          .enable(_370),
          .restart(_371),
          .clkdiv_restart(_372),
          .clkdiv_int(_373),
          .clkdiv_frac(_374),
          .execctrl(_106),
          .shiftctrl(_104),
          .pinctrl(_102),
          .instr_write(_377),
          .instr_data(_141),
          .imem_word(_100),
          .in_sel(in_sel),
          .tx_head(_97),
          .tx_empty(_96),
          .tx_level(_95),
          .rx_full(_94),
          .rx_level(_93),
          .irq_q(_109),
          .imem_abandon(_92),
          .page(_378),
          .halt(_379),
          .step(_380),
          .phase(_382[371:347]),
          .exec_stalled(_382[346:346]),
          .dbg_cnt(_382[345:314]),
          .osr(_382[313:282]),
          .isr(_382[281:250]),
          .y(_382[249:218]),
          .x(_382[217:186]),
          .illegal(_382[185:185]),
          .rxstall(_382[184:184]),
          .txstall(_382[183:183]),
          .rx_push_data(_382[182:151]),
          .rx_push(_382[150:150]),
          .tx_pop(_382[149:149]),
          .irq_clr(_382[148:141]),
          .irq_set(_382[140:133]),
          .dir_val(_382[132:101]),
          .dir_mask(_382[100:69]),
          .lvl_val(_382[68:37]),
          .lvl_mask(_382[36:5]),
          .pc(_382[4:0]) );
    assign _581 = _382[148:141];
    assign _583 = _581 | _582;
    assign _585 = _583 | _584;
    assign _586 = _585 | _70;
    assign _587 = ~ _586;
    assign _588 = _109 & _587;
    assign _594 = _588 | _593;
    assign _595 = _594 | _68;
    always @(posedge _163 or negedge _161) begin
        if (_161 == 0)
            irq_q <= _521;
        else
            irq_q <= _595;
    end
    assign _109 = irq_q;
    assign _522 = _456[74:71];
    assign _110 = _522;
    assign _566 = _456[75:75];
    assign _111 = _566;
    assign _527 = _456[35:32];
    assign _112 = _527;
    assign _554 = _456[37:37];
    assign _113 = _554;
    assign _452 = 2'b10;
    assign _115 = rxf_sm;
    assign _453 = _115 == _452;
    assign _117 = rxf_pop;
    assign _454 = _117 & _453;
    assign _451 = _318[182:151];
    assign _450 = _318[150:150];
    assign _449 = _318[149:149];
    assign _119 = txf_data;
    assign _121 = txf_sm;
    assign _447 = _121 == _452;
    assign _123 = txf_push;
    assign _448 = _123 & _447;
    assign _125 = fifo_flush;
    assign _445 = _125[2:2];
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
          .host_tx_data(_119),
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
    assign _1044 = _456[31:0];
    assign _126 = _1044;
    assign _311 = in_r1[0:0];
    assign _310 = in_r3[0:0];
    assign _309 = _130[0:0];
    assign _312 = _309 ? _311 : _310;
    assign _307 = in_r1[1:1];
    assign _306 = in_r3[1:1];
    assign _305 = _130[1:1];
    assign _308 = _305 ? _307 : _306;
    assign _303 = in_r1[2:2];
    assign _302 = in_r3[2:2];
    assign _301 = _130[2:2];
    assign _304 = _301 ? _303 : _302;
    assign _299 = in_r1[3:3];
    assign _298 = in_r3[3:3];
    assign _297 = _130[3:3];
    assign _300 = _297 ? _299 : _298;
    assign _295 = in_r1[4:4];
    assign _294 = in_r3[4:4];
    assign _293 = _130[4:4];
    assign _296 = _293 ? _295 : _294;
    assign _291 = in_r1[5:5];
    assign _290 = in_r3[5:5];
    assign _289 = _130[5:5];
    assign _292 = _289 ? _291 : _290;
    assign _287 = in_r1[6:6];
    assign _286 = in_r3[6:6];
    assign _285 = _130[6:6];
    assign _288 = _285 ? _287 : _286;
    assign _283 = in_r1[7:7];
    assign _282 = in_r3[7:7];
    assign _281 = _130[7:7];
    assign _284 = _281 ? _283 : _282;
    assign _279 = in_r1[8:8];
    assign _278 = in_r3[8:8];
    assign _277 = _130[8:8];
    assign _280 = _277 ? _279 : _278;
    assign _275 = in_r1[9:9];
    assign _274 = in_r3[9:9];
    assign _273 = _130[9:9];
    assign _276 = _273 ? _275 : _274;
    assign _271 = in_r1[10:10];
    assign _270 = in_r3[10:10];
    assign _269 = _130[10:10];
    assign _272 = _269 ? _271 : _270;
    assign _267 = in_r1[11:11];
    assign _266 = in_r3[11:11];
    assign _265 = _130[11:11];
    assign _268 = _265 ? _267 : _266;
    assign _263 = in_r1[12:12];
    assign _262 = in_r3[12:12];
    assign _261 = _130[12:12];
    assign _264 = _261 ? _263 : _262;
    assign _259 = in_r1[13:13];
    assign _258 = in_r3[13:13];
    assign _257 = _130[13:13];
    assign _260 = _257 ? _259 : _258;
    assign _255 = in_r1[14:14];
    assign _254 = in_r3[14:14];
    assign _253 = _130[14:14];
    assign _256 = _253 ? _255 : _254;
    assign _251 = in_r1[15:15];
    assign _250 = in_r3[15:15];
    assign _249 = _130[15:15];
    assign _252 = _249 ? _251 : _250;
    assign _247 = in_r1[16:16];
    assign _246 = in_r3[16:16];
    assign _245 = _130[16:16];
    assign _248 = _245 ? _247 : _246;
    assign _243 = in_r1[17:17];
    assign _242 = in_r3[17:17];
    assign _241 = _130[17:17];
    assign _244 = _241 ? _243 : _242;
    assign _239 = in_r1[18:18];
    assign _238 = in_r3[18:18];
    assign _237 = _130[18:18];
    assign _240 = _237 ? _239 : _238;
    assign _235 = in_r1[19:19];
    assign _234 = in_r3[19:19];
    assign _233 = _130[19:19];
    assign _236 = _233 ? _235 : _234;
    assign _231 = in_r1[20:20];
    assign _230 = in_r3[20:20];
    assign _229 = _130[20:20];
    assign _232 = _229 ? _231 : _230;
    assign _227 = in_r1[21:21];
    assign _226 = in_r3[21:21];
    assign _225 = _130[21:21];
    assign _228 = _225 ? _227 : _226;
    assign _223 = in_r1[22:22];
    assign _222 = in_r3[22:22];
    assign _221 = _130[22:22];
    assign _224 = _221 ? _223 : _222;
    assign _219 = in_r1[23:23];
    assign _218 = in_r3[23:23];
    assign _217 = _130[23:23];
    assign _220 = _217 ? _219 : _218;
    assign _215 = in_r1[24:24];
    assign _214 = in_r3[24:24];
    assign _213 = _130[24:24];
    assign _216 = _213 ? _215 : _214;
    assign _211 = in_r1[25:25];
    assign _210 = in_r3[25:25];
    assign _209 = _130[25:25];
    assign _212 = _209 ? _211 : _210;
    assign _207 = in_r1[26:26];
    assign _206 = in_r3[26:26];
    assign _205 = _130[26:26];
    assign _208 = _205 ? _207 : _206;
    assign _203 = in_r1[27:27];
    assign _202 = in_r3[27:27];
    assign _201 = _130[27:27];
    assign _204 = _201 ? _203 : _202;
    assign _199 = in_r1[28:28];
    assign _198 = in_r3[28:28];
    assign _197 = _130[28:28];
    assign _200 = _197 ? _199 : _198;
    assign _195 = in_r1[29:29];
    assign _194 = in_r3[29:29];
    assign _193 = _130[29:29];
    assign _196 = _193 ? _195 : _194;
    assign _191 = in_r1[30:30];
    assign _190 = in_r3[30:30];
    assign _189 = _130[30:30];
    assign _192 = _189 ? _191 : _190;
    assign _187 = in_r1[31:31];
    assign vdd = 1'b1;
    assign _128 = pins_in;
    always @(posedge _163 or negedge _161) begin
        if (_161 == 0)
            in_r1 <= _165;
        else
            in_r1 <= _128;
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
    assign _130 = sync_bypass;
    assign _175 = _130[31:31];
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
    assign _1033 = 6'b111111;
    assign _1034 = imem_write_idx == _1033;
    assign _1035 = _134 & _1034;
    always @(posedge _163) begin
        if (_1035)
            imem_63 <= _136;
    end
    assign _1027 = 6'b111110;
    assign _1028 = imem_write_idx == _1027;
    assign _1029 = _134 & _1028;
    always @(posedge _163) begin
        if (_1029)
            imem_62 <= _136;
    end
    assign _1021 = 6'b111101;
    assign _1022 = imem_write_idx == _1021;
    assign _1023 = _134 & _1022;
    always @(posedge _163) begin
        if (_1023)
            imem_61 <= _136;
    end
    assign _1015 = 6'b111100;
    assign _1016 = imem_write_idx == _1015;
    assign _1017 = _134 & _1016;
    always @(posedge _163) begin
        if (_1017)
            imem_60 <= _136;
    end
    assign _1009 = 6'b111011;
    assign _1010 = imem_write_idx == _1009;
    assign _1011 = _134 & _1010;
    always @(posedge _163) begin
        if (_1011)
            imem_59 <= _136;
    end
    assign _1003 = 6'b111010;
    assign _1004 = imem_write_idx == _1003;
    assign _1005 = _134 & _1004;
    always @(posedge _163) begin
        if (_1005)
            imem_58 <= _136;
    end
    assign _997 = 6'b111001;
    assign _998 = imem_write_idx == _997;
    assign _999 = _134 & _998;
    always @(posedge _163) begin
        if (_999)
            imem_57 <= _136;
    end
    assign _991 = 6'b111000;
    assign _992 = imem_write_idx == _991;
    assign _993 = _134 & _992;
    always @(posedge _163) begin
        if (_993)
            imem_56 <= _136;
    end
    assign _985 = 6'b110111;
    assign _986 = imem_write_idx == _985;
    assign _987 = _134 & _986;
    always @(posedge _163) begin
        if (_987)
            imem_55 <= _136;
    end
    assign _979 = 6'b110110;
    assign _980 = imem_write_idx == _979;
    assign _981 = _134 & _980;
    always @(posedge _163) begin
        if (_981)
            imem_54 <= _136;
    end
    assign _973 = 6'b110101;
    assign _974 = imem_write_idx == _973;
    assign _975 = _134 & _974;
    always @(posedge _163) begin
        if (_975)
            imem_53 <= _136;
    end
    assign _967 = 6'b110100;
    assign _968 = imem_write_idx == _967;
    assign _969 = _134 & _968;
    always @(posedge _163) begin
        if (_969)
            imem_52 <= _136;
    end
    assign _961 = 6'b110011;
    assign _962 = imem_write_idx == _961;
    assign _963 = _134 & _962;
    always @(posedge _163) begin
        if (_963)
            imem_51 <= _136;
    end
    assign _955 = 6'b110010;
    assign _956 = imem_write_idx == _955;
    assign _957 = _134 & _956;
    always @(posedge _163) begin
        if (_957)
            imem_50 <= _136;
    end
    assign _949 = 6'b110001;
    assign _950 = imem_write_idx == _949;
    assign _951 = _134 & _950;
    always @(posedge _163) begin
        if (_951)
            imem_49 <= _136;
    end
    assign _943 = 6'b110000;
    assign _944 = imem_write_idx == _943;
    assign _945 = _134 & _944;
    always @(posedge _163) begin
        if (_945)
            imem_48 <= _136;
    end
    assign _937 = 6'b101111;
    assign _938 = imem_write_idx == _937;
    assign _939 = _134 & _938;
    always @(posedge _163) begin
        if (_939)
            imem_47 <= _136;
    end
    assign _931 = 6'b101110;
    assign _932 = imem_write_idx == _931;
    assign _933 = _134 & _932;
    always @(posedge _163) begin
        if (_933)
            imem_46 <= _136;
    end
    assign _925 = 6'b101101;
    assign _926 = imem_write_idx == _925;
    assign _927 = _134 & _926;
    always @(posedge _163) begin
        if (_927)
            imem_45 <= _136;
    end
    assign _919 = 6'b101100;
    assign _920 = imem_write_idx == _919;
    assign _921 = _134 & _920;
    always @(posedge _163) begin
        if (_921)
            imem_44 <= _136;
    end
    assign _913 = 6'b101011;
    assign _914 = imem_write_idx == _913;
    assign _915 = _134 & _914;
    always @(posedge _163) begin
        if (_915)
            imem_43 <= _136;
    end
    assign _907 = 6'b101010;
    assign _908 = imem_write_idx == _907;
    assign _909 = _134 & _908;
    always @(posedge _163) begin
        if (_909)
            imem_42 <= _136;
    end
    assign _901 = 6'b101001;
    assign _902 = imem_write_idx == _901;
    assign _903 = _134 & _902;
    always @(posedge _163) begin
        if (_903)
            imem_41 <= _136;
    end
    assign _895 = 6'b101000;
    assign _896 = imem_write_idx == _895;
    assign _897 = _134 & _896;
    always @(posedge _163) begin
        if (_897)
            imem_40 <= _136;
    end
    assign _889 = 6'b100111;
    assign _890 = imem_write_idx == _889;
    assign _891 = _134 & _890;
    always @(posedge _163) begin
        if (_891)
            imem_39 <= _136;
    end
    assign _883 = 6'b100110;
    assign _884 = imem_write_idx == _883;
    assign _885 = _134 & _884;
    always @(posedge _163) begin
        if (_885)
            imem_38 <= _136;
    end
    assign _877 = 6'b100101;
    assign _878 = imem_write_idx == _877;
    assign _879 = _134 & _878;
    always @(posedge _163) begin
        if (_879)
            imem_37 <= _136;
    end
    assign _871 = 6'b100100;
    assign _872 = imem_write_idx == _871;
    assign _873 = _134 & _872;
    always @(posedge _163) begin
        if (_873)
            imem_36 <= _136;
    end
    assign _865 = 6'b100011;
    assign _866 = imem_write_idx == _865;
    assign _867 = _134 & _866;
    always @(posedge _163) begin
        if (_867)
            imem_35 <= _136;
    end
    assign _859 = 6'b100010;
    assign _860 = imem_write_idx == _859;
    assign _861 = _134 & _860;
    always @(posedge _163) begin
        if (_861)
            imem_34 <= _136;
    end
    assign _853 = 6'b100001;
    assign _854 = imem_write_idx == _853;
    assign _855 = _134 & _854;
    always @(posedge _163) begin
        if (_855)
            imem_33 <= _136;
    end
    assign _847 = 6'b100000;
    assign _848 = imem_write_idx == _847;
    assign _849 = _134 & _848;
    always @(posedge _163) begin
        if (_849)
            imem_32 <= _136;
    end
    assign _841 = 6'b011111;
    assign _842 = imem_write_idx == _841;
    assign _843 = _134 & _842;
    always @(posedge _163) begin
        if (_843)
            imem_31 <= _136;
    end
    assign _835 = 6'b011110;
    assign _836 = imem_write_idx == _835;
    assign _837 = _134 & _836;
    always @(posedge _163) begin
        if (_837)
            imem_30 <= _136;
    end
    assign _829 = 6'b011101;
    assign _830 = imem_write_idx == _829;
    assign _831 = _134 & _830;
    always @(posedge _163) begin
        if (_831)
            imem_29 <= _136;
    end
    assign _823 = 6'b011100;
    assign _824 = imem_write_idx == _823;
    assign _825 = _134 & _824;
    always @(posedge _163) begin
        if (_825)
            imem_28 <= _136;
    end
    assign _817 = 6'b011011;
    assign _818 = imem_write_idx == _817;
    assign _819 = _134 & _818;
    always @(posedge _163) begin
        if (_819)
            imem_27 <= _136;
    end
    assign _811 = 6'b011010;
    assign _812 = imem_write_idx == _811;
    assign _813 = _134 & _812;
    always @(posedge _163) begin
        if (_813)
            imem_26 <= _136;
    end
    assign _805 = 6'b011001;
    assign _806 = imem_write_idx == _805;
    assign _807 = _134 & _806;
    always @(posedge _163) begin
        if (_807)
            imem_25 <= _136;
    end
    assign _799 = 6'b011000;
    assign _800 = imem_write_idx == _799;
    assign _801 = _134 & _800;
    always @(posedge _163) begin
        if (_801)
            imem_24 <= _136;
    end
    assign _793 = 6'b010111;
    assign _794 = imem_write_idx == _793;
    assign _795 = _134 & _794;
    always @(posedge _163) begin
        if (_795)
            imem_23 <= _136;
    end
    assign _787 = 6'b010110;
    assign _788 = imem_write_idx == _787;
    assign _789 = _134 & _788;
    always @(posedge _163) begin
        if (_789)
            imem_22 <= _136;
    end
    assign _781 = 6'b010101;
    assign _782 = imem_write_idx == _781;
    assign _783 = _134 & _782;
    always @(posedge _163) begin
        if (_783)
            imem_21 <= _136;
    end
    assign _775 = 6'b010100;
    assign _776 = imem_write_idx == _775;
    assign _777 = _134 & _776;
    always @(posedge _163) begin
        if (_777)
            imem_20 <= _136;
    end
    assign _769 = 6'b010011;
    assign _770 = imem_write_idx == _769;
    assign _771 = _134 & _770;
    always @(posedge _163) begin
        if (_771)
            imem_19 <= _136;
    end
    assign _763 = 6'b010010;
    assign _764 = imem_write_idx == _763;
    assign _765 = _134 & _764;
    always @(posedge _163) begin
        if (_765)
            imem_18 <= _136;
    end
    assign _757 = 6'b010001;
    assign _758 = imem_write_idx == _757;
    assign _759 = _134 & _758;
    always @(posedge _163) begin
        if (_759)
            imem_17 <= _136;
    end
    assign _751 = 6'b010000;
    assign _752 = imem_write_idx == _751;
    assign _753 = _134 & _752;
    always @(posedge _163) begin
        if (_753)
            imem_16 <= _136;
    end
    assign _745 = 6'b001111;
    assign _746 = imem_write_idx == _745;
    assign _747 = _134 & _746;
    always @(posedge _163) begin
        if (_747)
            imem_15 <= _136;
    end
    assign _739 = 6'b001110;
    assign _740 = imem_write_idx == _739;
    assign _741 = _134 & _740;
    always @(posedge _163) begin
        if (_741)
            imem_14 <= _136;
    end
    assign _733 = 6'b001101;
    assign _734 = imem_write_idx == _733;
    assign _735 = _134 & _734;
    always @(posedge _163) begin
        if (_735)
            imem_13 <= _136;
    end
    assign _727 = 6'b001100;
    assign _728 = imem_write_idx == _727;
    assign _729 = _134 & _728;
    always @(posedge _163) begin
        if (_729)
            imem_12 <= _136;
    end
    assign _721 = 6'b001011;
    assign _722 = imem_write_idx == _721;
    assign _723 = _134 & _722;
    always @(posedge _163) begin
        if (_723)
            imem_11 <= _136;
    end
    assign _715 = 6'b001010;
    assign _716 = imem_write_idx == _715;
    assign _717 = _134 & _716;
    always @(posedge _163) begin
        if (_717)
            imem_10 <= _136;
    end
    assign _709 = 6'b001001;
    assign _710 = imem_write_idx == _709;
    assign _711 = _134 & _710;
    always @(posedge _163) begin
        if (_711)
            imem_9 <= _136;
    end
    assign _703 = 6'b001000;
    assign _704 = imem_write_idx == _703;
    assign _705 = _134 & _704;
    always @(posedge _163) begin
        if (_705)
            imem_8 <= _136;
    end
    assign _697 = 6'b000111;
    assign _698 = imem_write_idx == _697;
    assign _699 = _134 & _698;
    always @(posedge _163) begin
        if (_699)
            imem_7 <= _136;
    end
    assign _691 = 6'b000110;
    assign _692 = imem_write_idx == _691;
    assign _693 = _134 & _692;
    always @(posedge _163) begin
        if (_693)
            imem_6 <= _136;
    end
    assign _685 = 6'b000101;
    assign _686 = imem_write_idx == _685;
    assign _687 = _134 & _686;
    always @(posedge _163) begin
        if (_687)
            imem_5 <= _136;
    end
    assign _679 = 6'b000100;
    assign _680 = imem_write_idx == _679;
    assign _681 = _134 & _680;
    always @(posedge _163) begin
        if (_681)
            imem_4 <= _136;
    end
    assign _673 = 6'b000011;
    assign _674 = imem_write_idx == _673;
    assign _675 = _134 & _674;
    always @(posedge _163) begin
        if (_675)
            imem_3 <= _136;
    end
    assign _667 = 6'b000010;
    assign _668 = imem_write_idx == _667;
    assign _669 = _134 & _668;
    always @(posedge _163) begin
        if (_669)
            imem_2 <= _136;
    end
    assign _661 = 6'b000001;
    assign _662 = imem_write_idx == _661;
    assign _663 = _134 & _662;
    always @(posedge _163) begin
        if (_663)
            imem_1 <= _136;
    end
    assign _655 = 6'b000000;
    assign imem_write_idx = imem_addr;
    assign _656 = imem_write_idx == _655;
    assign _134 = imem_write;
    assign _657 = _134 & _656;
    assign _136 = imem_data;
    always @(posedge _163) begin
        if (_657)
            imem_0 <= _136;
    end
    assign _323 = _318[4:0];
    assign _138 = ext2;
    assign _644 = _138[0:0];
    assign _645 = { _644,
                    _323 };
    always @* begin
        case (_645)
        0:
            _1045 <= imem_0;
        1:
            _1045 <= imem_1;
        2:
            _1045 <= imem_2;
        3:
            _1045 <= imem_3;
        4:
            _1045 <= imem_4;
        5:
            _1045 <= imem_5;
        6:
            _1045 <= imem_6;
        7:
            _1045 <= imem_7;
        8:
            _1045 <= imem_8;
        9:
            _1045 <= imem_9;
        10:
            _1045 <= imem_10;
        11:
            _1045 <= imem_11;
        12:
            _1045 <= imem_12;
        13:
            _1045 <= imem_13;
        14:
            _1045 <= imem_14;
        15:
            _1045 <= imem_15;
        16:
            _1045 <= imem_16;
        17:
            _1045 <= imem_17;
        18:
            _1045 <= imem_18;
        19:
            _1045 <= imem_19;
        20:
            _1045 <= imem_20;
        21:
            _1045 <= imem_21;
        22:
            _1045 <= imem_22;
        23:
            _1045 <= imem_23;
        24:
            _1045 <= imem_24;
        25:
            _1045 <= imem_25;
        26:
            _1045 <= imem_26;
        27:
            _1045 <= imem_27;
        28:
            _1045 <= imem_28;
        29:
            _1045 <= imem_29;
        30:
            _1045 <= imem_30;
        31:
            _1045 <= imem_31;
        32:
            _1045 <= imem_32;
        33:
            _1045 <= imem_33;
        34:
            _1045 <= imem_34;
        35:
            _1045 <= imem_35;
        36:
            _1045 <= imem_36;
        37:
            _1045 <= imem_37;
        38:
            _1045 <= imem_38;
        39:
            _1045 <= imem_39;
        40:
            _1045 <= imem_40;
        41:
            _1045 <= imem_41;
        42:
            _1045 <= imem_42;
        43:
            _1045 <= imem_43;
        44:
            _1045 <= imem_44;
        45:
            _1045 <= imem_45;
        46:
            _1045 <= imem_46;
        47:
            _1045 <= imem_47;
        48:
            _1045 <= imem_48;
        49:
            _1045 <= imem_49;
        50:
            _1045 <= imem_50;
        51:
            _1045 <= imem_51;
        52:
            _1045 <= imem_52;
        53:
            _1045 <= imem_53;
        54:
            _1045 <= imem_54;
        55:
            _1045 <= imem_55;
        56:
            _1045 <= imem_56;
        57:
            _1045 <= imem_57;
        58:
            _1045 <= imem_58;
        59:
            _1045 <= imem_59;
        60:
            _1045 <= imem_60;
        61:
            _1045 <= imem_61;
        62:
            _1045 <= imem_62;
        default:
            _1045 <= imem_63;
        endcase
    end
    assign _139 = _1045;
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
          .tx_head(_126),
          .tx_empty(_113),
          .tx_level(_112),
          .rx_full(_111),
          .rx_level(_110),
          .irq_q(_109),
          .imem_abandon(_66),
          .page(_314),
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
    assign dbg_pc0 = _387;
    assign dbg_pc1 = _355;
    assign dbg_pc2 = _323;
    assign dbg_pc3 = _432;
    assign dbg_x0 = _395;
    assign dbg_x1 = _363;
    assign dbg_x2 = _331;
    assign dbg_x3 = _429;
    assign dbg_y0 = _396;
    assign dbg_y1 = _364;
    assign dbg_y2 = _332;
    assign dbg_y3 = _428;
    assign dbg_isr0 = _397;
    assign dbg_isr1 = _365;
    assign dbg_isr2 = _333;
    assign dbg_isr3 = _427;
    assign dbg_osr0 = _398;
    assign dbg_osr1 = _366;
    assign dbg_osr2 = _334;
    assign dbg_osr3 = _426;
    assign dbg_cnt0 = _399;
    assign dbg_cnt1 = _367;
    assign dbg_cnt2 = _335;
    assign dbg_cnt3 = _425;
    assign dbg_exec_stalled0 = _383;
    assign dbg_exec_stalled1 = _351;
    assign dbg_exec_stalled2 = _319;
    assign dbg_exec_stalled3 = _424;
    assign dbg_phase0 = _421;
    assign dbg_phase1 = _420;
    assign dbg_phase2 = _419;
    assign dbg_phase3 = _418;
    assign dbg_instr0 = _100;
    assign dbg_instr1 = _79;
    assign dbg_instr2 = _139;
    assign dbg_instr3 = _415;
    assign dbg_word0 = _400;
    assign dbg_word1 = _368;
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
    wire _540;
    reg _550;
    wire [30:0] _539;
    wire [31:0] _551;
    wire _535;
    wire _532;
    wire _530;
    wire _533;
    wire _536;
    wire _527;
    reg _537;
    wire [31:0] _538;
    wire _522;
    wire _519;
    wire _517;
    wire _520;
    wire _523;
    wire _514;
    reg _524;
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
    assign _625 = 32'b00100000010000000000001100000100;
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
    assign _540 = _42[0:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _550 <= _542;
        else
            if (_549)
                _550 <= _540;
    end
    assign _539 = 31'b0000000000000000000000000000000;
    assign _551 = { _539,
                    _550 };
    assign _535 = _203 == _547;
    assign _532 = _199 == _566;
    assign _530 = _104 & _197;
    assign _533 = _530 & _532;
    assign _536 = _533 & _535;
    assign _527 = _42[0:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _537 <= _542;
        else
            if (_536)
                _537 <= _527;
    end
    assign _538 = { _539,
                    _537 };
    assign _522 = _203 == _547;
    assign _519 = _199 == _571;
    assign _517 = _104 & _197;
    assign _520 = _517 & _519;
    assign _523 = _520 & _522;
    assign _514 = _42[0:0];
    always @(posedge _26 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _524 <= _542;
        else
            if (_523)
                _524 <= _514;
    end
    assign _525 = { _539,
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
            _621 <= _539;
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
