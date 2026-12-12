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

    wire [16:0] _70;
    reg [16:0] _72;
    wire [16:0] _2;
    wire [3:0] _73;
    wire [20:0] _74;
    wire _75;
    reg _76;
    wire _6;
    wire [7:0] _77;
    wire [31:0] _78;
    wire [31:0] cfg_rd_0;
    wire [31:0] _380;
    wire [31:0] _378;
    wire _375;
    wire [31:0] _376;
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
    wire _342;
    wire _341;
    wire _340;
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
    wire [5:0] _286;
    wire _287;
    wire [5:0] _284;
    wire _285;
    wire [5:0] _282;
    wire _283;
    wire [5:0] _280;
    wire _281;
    wire [5:0] _278;
    wire _279;
    wire [5:0] _276;
    wire _277;
    wire [4:0] _271;
    wire [5:0] _272;
    wire [5:0] _274;
    wire [5:0] _270;
    wire _275;
    wire [31:0] _338;
    wire _339;
    wire [31:0] _371;
    wire [31:0] crc_step;
    wire [1:0] _88;
    wire _89;
    wire _90;
    reg [31:0] poly_q;
    wire _260;
    wire _259;
    wire fb;
    wire crc_bit;
    wire _262;
    wire [1:0] _263;
    wire [3:0] _264;
    wire [7:0] _265;
    wire [15:0] _266;
    wire [31:0] _267;
    wire [31:0] _268;
    wire [30:0] _240;
    wire [31:0] _241;
    wire [30:0] _236;
    wire [31:0] _238;
    wire _235;
    wire [31:0] _242;
    wire [31:0] _269;
    wire [31:0] _373;
    wire _208;
    wire _207;
    wire _209;
    wire _210;
    wire _205;
    wire _187;
    wire _206;
    wire tx_crc_fire;
    wire _186;
    wire _233;
    wire _185;
    wire crc_fire;
    wire [31:0] _374;
    wire [31:0] _377;
    wire [1:0] _180;
    wire _181;
    wire _182;
    wire [31:0] _379;
    reg [31:0] _381;
    wire [31:0] _11;
    wire in_short_0;
    wire _708;
    wire _706;
    wire _704;
    wire _702;
    wire _700;
    wire _698;
    wire _696;
    wire _694;
    wire _692;
    wire _690;
    wire _688;
    wire _686;
    wire _684;
    wire _682;
    wire _680;
    wire _678;
    wire _676;
    wire _674;
    wire _672;
    wire _670;
    wire _668;
    wire _666;
    wire _664;
    wire _662;
    wire _660;
    wire _658;
    wire _656;
    wire _654;
    wire _652;
    wire _650;
    wire _648;
    wire _646;
    wire [31:0] _709;
    wire [31:0] _710;
    wire _642;
    wire _640;
    wire _638;
    wire _636;
    wire _634;
    wire _632;
    wire _630;
    wire _628;
    wire _626;
    wire _624;
    wire _622;
    wire _620;
    wire _618;
    wire _616;
    wire _614;
    wire _612;
    wire _610;
    wire _608;
    wire _606;
    wire _604;
    wire _602;
    wire _600;
    wire _598;
    wire _596;
    wire _594;
    wire _592;
    wire _590;
    wire _588;
    wire _586;
    wire _584;
    wire _582;
    wire _580;
    wire [31:0] _643;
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
    wire _553;
    wire _552;
    wire _551;
    wire _550;
    wire _549;
    wire _548;
    wire _547;
    wire [15:0] _406;
    wire [15:0] _405;
    wire [31:0] _407;
    wire [23:0] _402;
    wire [7:0] _401;
    wire [31:0] _403;
    wire [27:0] _398;
    wire [3:0] _397;
    wire [31:0] _399;
    wire [29:0] _394;
    wire [1:0] _393;
    wire [31:0] _395;
    wire [30:0] _390;
    wire _389;
    wire [31:0] _391;
    wire [15:0] _538;
    wire [15:0] _537;
    wire [31:0] _539;
    wire [23:0] _533;
    wire [31:0] _535;
    wire [27:0] _529;
    wire [31:0] _531;
    wire [1:0] _526;
    wire [29:0] _525;
    wire [31:0] _527;
    wire [31:0] _523;
    wire [31:0] _522;
    wire _521;
    wire [31:0] _524;
    wire _520;
    wire [31:0] _528;
    wire _519;
    wire [31:0] _532;
    wire _518;
    wire [31:0] _536;
    wire [4:0] _516;
    wire _517;
    wire [31:0] _540;
    wire _515;
    wire [31:0] _541;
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
    wire _472;
    wire _470;
    wire _468;
    wire _466;
    wire _464;
    wire _462;
    wire _460;
    wire _458;
    wire _456;
    wire _454;
    wire _452;
    wire _450;
    wire _448;
    wire _446;
    wire _444;
    wire _442;
    wire _440;
    wire _438;
    wire _436;
    wire _434;
    wire _432;
    wire _430;
    wire _428;
    wire _426;
    wire _424;
    wire _422;
    wire _420;
    wire _418;
    wire _416;
    wire _414;
    wire _412;
    wire _410;
    wire [31:0] _473;
    wire _474;
    wire [31:0] _506;
    wire [31:0] _507;
    wire [31:0] _508;
    wire [31:0] _509;
    wire [31:0] _542;
    wire [31:0] _543;
    reg [31:0] _545;
    wire [31:0] _14;
    wire _388;
    wire [31:0] _392;
    wire _387;
    wire [31:0] _396;
    wire _386;
    wire [31:0] _400;
    wire _385;
    wire [31:0] _404;
    wire [4:0] _383;
    wire _384;
    wire [31:0] _408;
    wire _546;
    wire [31:0] _578;
    wire [31:0] _644;
    wire _16;
    wire [31:0] in_val_0;
    wire [4:0] _783;
    wire _784;
    wire [4:0] _781;
    wire _782;
    wire [4:0] _779;
    wire _780;
    wire [4:0] _777;
    wire _778;
    wire [4:0] _775;
    wire _776;
    wire [4:0] _773;
    wire _774;
    wire [4:0] _771;
    wire _772;
    wire [4:0] _769;
    wire _770;
    wire [4:0] _767;
    wire _768;
    wire [4:0] _765;
    wire _766;
    wire [4:0] _763;
    wire _764;
    wire [4:0] _761;
    wire _762;
    wire [4:0] _759;
    wire _760;
    wire [4:0] _757;
    wire _758;
    wire [4:0] _755;
    wire _756;
    wire [4:0] _753;
    wire _754;
    wire [4:0] _751;
    wire _752;
    wire [4:0] _749;
    wire _750;
    wire [4:0] _747;
    wire _748;
    wire [4:0] _745;
    wire _746;
    wire [4:0] _743;
    wire _744;
    wire [4:0] _741;
    wire _742;
    wire [4:0] _739;
    wire _740;
    wire [4:0] _737;
    wire _738;
    wire [4:0] _735;
    wire _736;
    wire [4:0] _733;
    wire _734;
    wire [4:0] _731;
    wire _732;
    wire [4:0] _729;
    wire _730;
    wire [4:0] _727;
    wire _728;
    wire [4:0] _725;
    wire _726;
    wire [4:0] _723;
    wire _724;
    wire [4:0] _721;
    wire [4:0] _19;
    wire [4:0] _720;
    wire _722;
    wire [31:0] _785;
    wire _712;
    wire _713;
    wire [1:0] _714;
    wire [3:0] _715;
    wire [7:0] _716;
    wire [15:0] _717;
    wire [31:0] _718;
    wire [31:0] _786;
    wire _801;
    wire _799;
    wire _800;
    wire _802;
    wire _792;
    wire _790;
    wire _794;
    wire _795;
    reg _797;
    wire _21;
    wire _791;
    wire tx_level_new;
    wire _789;
    wire _798;
    wire level_0;
    wire _804;
    wire _805;
    wire _806;
    wire no_shift_0;
    wire _175;
    wire _174;
    wire _173;
    wire _172;
    wire _171;
    wire _170;
    wire _169;
    wire _168;
    wire _167;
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
    wire [4:0] _151;
    reg s2;
    wire _177;
    wire _148;
    wire _121;
    wire _149;
    wire v24;
    wire _119;
    wire v25;
    wire [5:0] _872;
    wire [5:0] _27;
    wire [5:0] _510;
    wire _513;
    wire app;
    wire [5:0] _809;
    wire [5:0] _810;
    wire [5:0] _812;
    reg [5:0] _815;
    wire [5:0] _28;
    wire _30;
    wire [5:0] cnt_after;
    wire _873;
    wire _231;
    wire rx_data;
    wire ovf;
    wire _866;
    wire _867;
    wire _868;
    wire _869;
    wire [2:0] _850;
    wire [2:0] _843;
    wire [2:0] _844;
    wire _817;
    wire _818;
    wire _819;
    wire _820;
    reg _822;
    wire _31;
    wire _837;
    wire _835;
    wire _836;
    wire _838;
    wire [2:0] _840;
    wire [2:0] _831;
    wire [2:0] _828;
    wire _829;
    wire [2:0] _832;
    wire _823;
    wire _824;
    reg _826;
    wire _32;
    wire _254;
    wire _255;
    wire _253;
    wire _256;
    wire [1:0] _250;
    wire _252;
    wire rx_bit;
    wire [2:0] _833;
    wire [2:0] _841;
    wire [2:0] _845;
    wire rx_upd;
    wire [2:0] _846;
    wire [2:0] _848;
    reg [2:0] _851;
    wire [2:0] _33;
    wire _228;
    wire _229;
    wire [14:0] _222;
    wire [16:0] _223;
    wire _224;
    wire _225;
    wire _860;
    wire _861;
    wire _862;
    wire _863;
    reg _865;
    wire _34;
    wire _215;
    wire _216;
    wire _217;
    wire rx_del;
    wire sample_nrzi;
    wire sample;
    wire _227;
    wire stuff_rx;
    wire rx_err_st;
    wire _871;
    wire _875;
    wire _876;
    reg _878;
    wire v26;
    wire [2:0] _107;
    wire [5:0] _108;
    wire [5:0] _110;
    wire [4:0] _111;
    wire [5:0] _113;
    wire [4:0] _893;
    wire _891;
    wire [4:0] _894;
    wire [15:0] _221;
    wire [16:0] _855;
    wire [17:0] _856;
    wire [16:0] _852;
    wire [16:0] _879;
    wire [16:0] _880;
    wire [16:0] _881;
    wire [16:0] _883;
    reg [16:0] _886;
    wire [16:0] _36;
    wire _212;
    wire _214;
    wire [16:0] _219;
    wire [16:0] _853;
    wire [17:0] _854;
    wire [17:0] _857;
    wire _858;
    wire _859;
    wire wrap;
    wire [4:0] _895;
    reg _888;
    wire _37;
    wire _146;
    wire _145;
    wire _144;
    wire _143;
    wire _142;
    wire _141;
    wire _140;
    wire _139;
    wire _138;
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
    wire [31:0] _39;
    wire _123;
    wire [1:0] _83;
    wire _84;
    wire _85;
    wire [31:0] _79;
    wire [31:0] _80;
    reg [31:0] rxcfg_q;
    wire [4:0] _122;
    reg s;
    wire edge_0;
    wire [4:0] _897;
    wire [4:0] _898;
    wire [4:0] _900;
    reg [4:0] _903;
    wire [4:0] _40;
    wire [5:0] _98;
    wire _114;
    wire idle_ge;
    reg _905;
    wire _41;
    wire _116;
    wire _96;
    wire v27;
    wire _961;
    wire _960;
    wire _962;
    wire [2:0] _950;
    wire _943;
    wire _941;
    wire _942;
    wire _944;
    wire [2:0] _946;
    wire [2:0] _937;
    wire _935;
    wire [2:0] _938;
    wire _909;
    wire _910;
    reg _912;
    wire _42;
    wire _917;
    wire _918;
    wire _919;
    wire _920;
    reg _922;
    wire _43;
    wire _246;
    wire _247;
    wire _45;
    wire _248;
    wire _243;
    wire coded_m2;
    wire b;
    wire [2:0] _939;
    wire _245;
    wire [2:0] _947;
    wire _907;
    wire _906;
    wire man_first_proc;
    wire _923;
    wire _924;
    reg _926;
    wire _46;
    wire _202;
    wire _203;
    wire stuff_out_0;
    wire [2:0] _951;
    wire vdd;
    wire gnd;
    wire _928;
    wire _927;
    wire _929;
    wire _930;
    reg _932;
    wire _47;
    wire [1:0] _190;
    wire _192;
    wire _913;
    wire _914;
    wire _49;
    wire _51;
    wire coded_0;
    wire coded_proc;
    wire _915;
    wire tx_run_en;
    wire [2:0] _952;
    wire _183;
    wire clr;
    wire [2:0] _954;
    reg [2:0] _957;
    wire [2:0] _52;
    wire _199;
    wire _200;
    wire [1:0] _54;
    wire _104;
    wire _56;
    wire _105;
    wire [23:0] _102;
    wire [31:0] _58;
    wire [23:0] _100;
    reg [23:0] cfg_q;
    wire [2:0] _194;
    wire _196;
    wire _197;
    wire _193;
    wire stuff_active;
    wire stuff_due_tx;
    wire _60;
    wire _62;
    wire _64;
    wire [4:0] _66;
    wire [3:0] _92;
    reg [3:0] en_q;
    wire _188;
    wire _959;
    wire v28;
    wire [7:0] vpins_0;
    assign _70 = 17'b00000000000000000;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _72 <= _70;
        else
            _72 <= _70;
    end
    assign _2 = _72;
    assign _73 = 4'b0000;
    assign _74 = { _73,
                   _36 };
    assign _75 = 1'b0;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _76 <= vdd;
        else
            _76 <= vdd;
    end
    assign _6 = _76;
    assign _77 = 8'b00000000;
    assign _78 = { _77,
                   v26,
                   _37,
                   _41,
                   _6,
                   _34,
                   _32,
                   _46,
                   _42,
                   _47,
                   _21,
                   _43,
                   _52,
                   _31,
                   _33,
                   _28 };
    assign cfg_rd_0 = { v27,
                        v26,
                        v25,
                        v24,
                        en_q,
                        cfg_q };
    assign _380 = 32'b00000000000000000000000000000000;
    assign _378 = _58 & crc_step;
    assign _375 = cfg_q[19:19];
    assign _376 = _375 ? crc_step : _380;
    assign _370 = _338[31:31];
    assign _369 = _338[30:30];
    assign _368 = _338[29:29];
    assign _367 = _338[28:28];
    assign _366 = _338[27:27];
    assign _365 = _338[26:26];
    assign _364 = _338[25:25];
    assign _363 = _338[24:24];
    assign _362 = _338[23:23];
    assign _361 = _338[22:22];
    assign _360 = _338[21:21];
    assign _359 = _338[20:20];
    assign _358 = _338[19:19];
    assign _357 = _338[18:18];
    assign _356 = _338[17:17];
    assign _355 = _338[16:16];
    assign _354 = _338[15:15];
    assign _353 = _338[14:14];
    assign _352 = _338[13:13];
    assign _351 = _338[12:12];
    assign _350 = _338[11:11];
    assign _349 = _338[10:10];
    assign _348 = _338[9:9];
    assign _347 = _338[8:8];
    assign _346 = _338[7:7];
    assign _345 = _338[6:6];
    assign _344 = _338[5:5];
    assign _343 = _338[4:4];
    assign _342 = _338[3:3];
    assign _341 = _338[2:2];
    assign _340 = _338[1:1];
    assign _336 = 6'b000000;
    assign _337 = _336 < _274;
    assign _334 = 6'b000001;
    assign _335 = _334 < _274;
    assign _332 = 6'b000010;
    assign _333 = _332 < _274;
    assign _330 = 6'b000011;
    assign _331 = _330 < _274;
    assign _328 = 6'b000100;
    assign _329 = _328 < _274;
    assign _326 = 6'b000101;
    assign _327 = _326 < _274;
    assign _324 = 6'b000110;
    assign _325 = _324 < _274;
    assign _322 = 6'b000111;
    assign _323 = _322 < _274;
    assign _320 = 6'b001000;
    assign _321 = _320 < _274;
    assign _318 = 6'b001001;
    assign _319 = _318 < _274;
    assign _316 = 6'b001010;
    assign _317 = _316 < _274;
    assign _314 = 6'b001011;
    assign _315 = _314 < _274;
    assign _312 = 6'b001100;
    assign _313 = _312 < _274;
    assign _310 = 6'b001101;
    assign _311 = _310 < _274;
    assign _308 = 6'b001110;
    assign _309 = _308 < _274;
    assign _306 = 6'b001111;
    assign _307 = _306 < _274;
    assign _304 = 6'b010000;
    assign _305 = _304 < _274;
    assign _302 = 6'b010001;
    assign _303 = _302 < _274;
    assign _300 = 6'b010010;
    assign _301 = _300 < _274;
    assign _298 = 6'b010011;
    assign _299 = _298 < _274;
    assign _296 = 6'b010100;
    assign _297 = _296 < _274;
    assign _294 = 6'b010101;
    assign _295 = _294 < _274;
    assign _292 = 6'b010110;
    assign _293 = _292 < _274;
    assign _290 = 6'b010111;
    assign _291 = _290 < _274;
    assign _288 = 6'b011000;
    assign _289 = _288 < _274;
    assign _286 = 6'b011001;
    assign _287 = _286 < _274;
    assign _284 = 6'b011010;
    assign _285 = _284 < _274;
    assign _282 = 6'b011011;
    assign _283 = _282 < _274;
    assign _280 = 6'b011100;
    assign _281 = _280 < _274;
    assign _278 = 6'b011101;
    assign _279 = _278 < _274;
    assign _276 = 6'b011110;
    assign _277 = _276 < _274;
    assign _271 = cfg_q[17:13];
    assign _272 = { gnd,
                    _271 };
    assign _274 = _272 + _334;
    assign _270 = 6'b011111;
    assign _275 = _270 < _274;
    assign _338 = { _275,
                    _277,
                    _279,
                    _281,
                    _283,
                    _285,
                    _287,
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
                    _337 };
    assign _339 = _338[0:0];
    assign _371 = { _339,
                    _340,
                    _341,
                    _342,
                    _343,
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
                    _370 };
    assign crc_step = _235 ? _338 : _371;
    assign _88 = 2'b01;
    assign _89 = _54 == _88;
    assign _90 = _56 & _89;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            poly_q <= _380;
        else
            if (_90)
                poly_q <= _58;
    end
    assign _260 = _11[0:0];
    assign _259 = _11[31:31];
    assign fb = _235 ? _260 : _259;
    assign crc_bit = _186 ? rx_bit : b;
    assign _262 = crc_bit ^ fb;
    assign _263 = { _262,
                    _262 };
    assign _264 = { _263,
                    _263 };
    assign _265 = { _264,
                    _264 };
    assign _266 = { _265,
                    _265 };
    assign _267 = { _266,
                    _266 };
    assign _268 = _267 & poly_q;
    assign _240 = _11[31:1];
    assign _241 = { _75,
                    _240 };
    assign _236 = _11[30:0];
    assign _238 = { _236,
                    _75 };
    assign _235 = cfg_q[18:18];
    assign _242 = _235 ? _241 : _238;
    assign _269 = _242 ^ _268;
    assign _373 = _269 & crc_step;
    assign _208 = ~ _47;
    assign _207 = coded_0 & _192;
    assign _209 = _207 & _208;
    assign _210 = ~ _209;
    assign _205 = ~ stuff_out_0;
    assign _187 = _51 & _49;
    assign _206 = _187 & _205;
    assign tx_crc_fire = _206 & _210;
    assign _186 = cfg_q[12:12];
    assign _233 = _186 ? rx_data : tx_crc_fire;
    assign _185 = en_q[0:0];
    assign crc_fire = _185 & _233;
    assign _374 = crc_fire ? _373 : _11;
    assign _377 = clr ? _376 : _374;
    assign _180 = 2'b11;
    assign _181 = _54 == _180;
    assign _182 = _56 & _181;
    assign _379 = _182 ? _378 : _377;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _381 <= _380;
        else
            _381 <= _379;
    end
    assign _11 = _381;
    assign in_short_0 = _28 < _27;
    assign _708 = _336 < _27;
    assign _706 = _334 < _27;
    assign _704 = _332 < _27;
    assign _702 = _330 < _27;
    assign _700 = _328 < _27;
    assign _698 = _326 < _27;
    assign _696 = _324 < _27;
    assign _694 = _322 < _27;
    assign _692 = _320 < _27;
    assign _690 = _318 < _27;
    assign _688 = _316 < _27;
    assign _686 = _314 < _27;
    assign _684 = _312 < _27;
    assign _682 = _310 < _27;
    assign _680 = _308 < _27;
    assign _678 = _306 < _27;
    assign _676 = _304 < _27;
    assign _674 = _302 < _27;
    assign _672 = _300 < _27;
    assign _670 = _298 < _27;
    assign _668 = _296 < _27;
    assign _666 = _294 < _27;
    assign _664 = _292 < _27;
    assign _662 = _290 < _27;
    assign _660 = _288 < _27;
    assign _658 = _286 < _27;
    assign _656 = _284 < _27;
    assign _654 = _282 < _27;
    assign _652 = _280 < _27;
    assign _650 = _278 < _27;
    assign _648 = _276 < _27;
    assign _646 = _270 < _27;
    assign _709 = { _646,
                    _648,
                    _650,
                    _652,
                    _654,
                    _656,
                    _658,
                    _660,
                    _662,
                    _664,
                    _666,
                    _668,
                    _670,
                    _672,
                    _674,
                    _676,
                    _678,
                    _680,
                    _682,
                    _684,
                    _686,
                    _688,
                    _690,
                    _692,
                    _694,
                    _696,
                    _698,
                    _700,
                    _702,
                    _704,
                    _706,
                    _708 };
    assign _710 = _14 & _709;
    assign _642 = _336 < _27;
    assign _640 = _334 < _27;
    assign _638 = _332 < _27;
    assign _636 = _330 < _27;
    assign _634 = _328 < _27;
    assign _632 = _326 < _27;
    assign _630 = _324 < _27;
    assign _628 = _322 < _27;
    assign _626 = _320 < _27;
    assign _624 = _318 < _27;
    assign _622 = _316 < _27;
    assign _620 = _314 < _27;
    assign _618 = _312 < _27;
    assign _616 = _310 < _27;
    assign _614 = _308 < _27;
    assign _612 = _306 < _27;
    assign _610 = _304 < _27;
    assign _608 = _302 < _27;
    assign _606 = _300 < _27;
    assign _604 = _298 < _27;
    assign _602 = _296 < _27;
    assign _600 = _294 < _27;
    assign _598 = _292 < _27;
    assign _596 = _290 < _27;
    assign _594 = _288 < _27;
    assign _592 = _286 < _27;
    assign _590 = _284 < _27;
    assign _588 = _282 < _27;
    assign _586 = _280 < _27;
    assign _584 = _278 < _27;
    assign _582 = _276 < _27;
    assign _580 = _270 < _27;
    assign _643 = { _580,
                    _582,
                    _584,
                    _586,
                    _588,
                    _590,
                    _592,
                    _594,
                    _596,
                    _598,
                    _600,
                    _602,
                    _604,
                    _606,
                    _608,
                    _610,
                    _612,
                    _614,
                    _616,
                    _618,
                    _620,
                    _622,
                    _624,
                    _626,
                    _628,
                    _630,
                    _632,
                    _634,
                    _636,
                    _638,
                    _640,
                    _642 };
    assign _577 = _408[31:31];
    assign _576 = _408[30:30];
    assign _575 = _408[29:29];
    assign _574 = _408[28:28];
    assign _573 = _408[27:27];
    assign _572 = _408[26:26];
    assign _571 = _408[25:25];
    assign _570 = _408[24:24];
    assign _569 = _408[23:23];
    assign _568 = _408[22:22];
    assign _567 = _408[21:21];
    assign _566 = _408[20:20];
    assign _565 = _408[19:19];
    assign _564 = _408[18:18];
    assign _563 = _408[17:17];
    assign _562 = _408[16:16];
    assign _561 = _408[15:15];
    assign _560 = _408[14:14];
    assign _559 = _408[13:13];
    assign _558 = _408[12:12];
    assign _557 = _408[11:11];
    assign _556 = _408[10:10];
    assign _555 = _408[9:9];
    assign _554 = _408[8:8];
    assign _553 = _408[7:7];
    assign _552 = _408[6:6];
    assign _551 = _408[5:5];
    assign _550 = _408[4:4];
    assign _549 = _408[3:3];
    assign _548 = _408[2:2];
    assign _547 = _408[1:1];
    assign _406 = _404[31:16];
    assign _405 = _404[15:0];
    assign _407 = { _405,
                    _406 };
    assign _402 = _400[31:8];
    assign _401 = _400[7:0];
    assign _403 = { _401,
                    _402 };
    assign _398 = _396[31:4];
    assign _397 = _396[3:0];
    assign _399 = { _397,
                    _398 };
    assign _394 = _392[31:2];
    assign _393 = _392[1:0];
    assign _395 = { _393,
                    _394 };
    assign _390 = _14[31:1];
    assign _389 = _14[0:0];
    assign _391 = { _389,
                    _390 };
    assign _538 = 16'b0000000000000000;
    assign _537 = _536[15:0];
    assign _539 = { _537,
                    _538 };
    assign _533 = _532[23:0];
    assign _535 = { _533,
                    _77 };
    assign _529 = _528[27:0];
    assign _531 = { _529,
                    _73 };
    assign _526 = 2'b00;
    assign _525 = _524[29:0];
    assign _527 = { _525,
                    _526 };
    assign _523 = 32'b00000000000000000000000000000010;
    assign _522 = 32'b00000000000000000000000000000001;
    assign _521 = _516[0:0];
    assign _524 = _521 ? _523 : _522;
    assign _520 = _516[1:1];
    assign _528 = _520 ? _527 : _524;
    assign _519 = _516[2:2];
    assign _532 = _519 ? _531 : _528;
    assign _518 = _516[3:3];
    assign _536 = _518 ? _535 : _532;
    assign _516 = cnt_after[4:0];
    assign _517 = _516[4:4];
    assign _540 = _517 ? _539 : _536;
    assign _515 = app & rx_bit;
    assign _541 = _515 ? _540 : _380;
    assign _505 = _473[31:31];
    assign _504 = _473[30:30];
    assign _503 = _473[29:29];
    assign _502 = _473[28:28];
    assign _501 = _473[27:27];
    assign _500 = _473[26:26];
    assign _499 = _473[25:25];
    assign _498 = _473[24:24];
    assign _497 = _473[23:23];
    assign _496 = _473[22:22];
    assign _495 = _473[21:21];
    assign _494 = _473[20:20];
    assign _493 = _473[19:19];
    assign _492 = _473[18:18];
    assign _491 = _473[17:17];
    assign _490 = _473[16:16];
    assign _489 = _473[15:15];
    assign _488 = _473[14:14];
    assign _487 = _473[13:13];
    assign _486 = _473[12:12];
    assign _485 = _473[11:11];
    assign _484 = _473[10:10];
    assign _483 = _473[9:9];
    assign _482 = _473[8:8];
    assign _481 = _473[7:7];
    assign _480 = _473[6:6];
    assign _479 = _473[5:5];
    assign _478 = _473[4:4];
    assign _477 = _473[3:3];
    assign _476 = _473[2:2];
    assign _475 = _473[1:1];
    assign _472 = _336 < _27;
    assign _470 = _334 < _27;
    assign _468 = _332 < _27;
    assign _466 = _330 < _27;
    assign _464 = _328 < _27;
    assign _462 = _326 < _27;
    assign _460 = _324 < _27;
    assign _458 = _322 < _27;
    assign _456 = _320 < _27;
    assign _454 = _318 < _27;
    assign _452 = _316 < _27;
    assign _450 = _314 < _27;
    assign _448 = _312 < _27;
    assign _446 = _310 < _27;
    assign _444 = _308 < _27;
    assign _442 = _306 < _27;
    assign _440 = _304 < _27;
    assign _438 = _302 < _27;
    assign _436 = _300 < _27;
    assign _434 = _298 < _27;
    assign _432 = _296 < _27;
    assign _430 = _294 < _27;
    assign _428 = _292 < _27;
    assign _426 = _290 < _27;
    assign _424 = _288 < _27;
    assign _422 = _286 < _27;
    assign _420 = _284 < _27;
    assign _418 = _282 < _27;
    assign _416 = _280 < _27;
    assign _414 = _278 < _27;
    assign _412 = _276 < _27;
    assign _410 = _270 < _27;
    assign _473 = { _410,
                    _412,
                    _414,
                    _416,
                    _418,
                    _420,
                    _422,
                    _424,
                    _426,
                    _428,
                    _430,
                    _432,
                    _434,
                    _436,
                    _438,
                    _440,
                    _442,
                    _444,
                    _446,
                    _448,
                    _450,
                    _452,
                    _454,
                    _456,
                    _458,
                    _460,
                    _462,
                    _464,
                    _466,
                    _468,
                    _470,
                    _472 };
    assign _474 = _473[0:0];
    assign _506 = { _474,
                    _475,
                    _476,
                    _477,
                    _478,
                    _479,
                    _480,
                    _481,
                    _482,
                    _483,
                    _484,
                    _485,
                    _486,
                    _487,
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
                    _505 };
    assign _507 = ~ _506;
    assign _508 = _408 & _507;
    assign _509 = _30 ? _508 : _14;
    assign _542 = _509 | _541;
    assign _543 = clr ? _380 : _542;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _545 <= _380;
        else
            _545 <= _543;
    end
    assign _14 = _545;
    assign _388 = _383[0:0];
    assign _392 = _388 ? _391 : _14;
    assign _387 = _383[1:1];
    assign _396 = _387 ? _395 : _392;
    assign _386 = _383[2:2];
    assign _400 = _386 ? _399 : _396;
    assign _385 = _383[3:3];
    assign _404 = _385 ? _403 : _400;
    assign _383 = _27[4:0];
    assign _384 = _383[4:4];
    assign _408 = _384 ? _407 : _404;
    assign _546 = _408[0:0];
    assign _578 = { _546,
                    _547,
                    _548,
                    _549,
                    _550,
                    _551,
                    _552,
                    _553,
                    _554,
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
                    _577 };
    assign _644 = _578 & _643;
    assign _16 = in_right;
    assign in_val_0 = _16 ? _710 : _644;
    assign _783 = 5'b00000;
    assign _784 = _720 == _783;
    assign _781 = 5'b00001;
    assign _782 = _720 == _781;
    assign _779 = 5'b00010;
    assign _780 = _720 == _779;
    assign _777 = 5'b00011;
    assign _778 = _720 == _777;
    assign _775 = 5'b00100;
    assign _776 = _720 == _775;
    assign _773 = 5'b00101;
    assign _774 = _720 == _773;
    assign _771 = 5'b00110;
    assign _772 = _720 == _771;
    assign _769 = 5'b00111;
    assign _770 = _720 == _769;
    assign _767 = 5'b01000;
    assign _768 = _720 == _767;
    assign _765 = 5'b01001;
    assign _766 = _720 == _765;
    assign _763 = 5'b01010;
    assign _764 = _720 == _763;
    assign _761 = 5'b01011;
    assign _762 = _720 == _761;
    assign _759 = 5'b01100;
    assign _760 = _720 == _759;
    assign _757 = 5'b01101;
    assign _758 = _720 == _757;
    assign _755 = 5'b01110;
    assign _756 = _720 == _755;
    assign _753 = 5'b01111;
    assign _754 = _720 == _753;
    assign _751 = 5'b10000;
    assign _752 = _720 == _751;
    assign _749 = 5'b10001;
    assign _750 = _720 == _749;
    assign _747 = 5'b10010;
    assign _748 = _720 == _747;
    assign _745 = 5'b10011;
    assign _746 = _720 == _745;
    assign _743 = 5'b10100;
    assign _744 = _720 == _743;
    assign _741 = 5'b10101;
    assign _742 = _720 == _741;
    assign _739 = 5'b10110;
    assign _740 = _720 == _739;
    assign _737 = 5'b10111;
    assign _738 = _720 == _737;
    assign _735 = 5'b11000;
    assign _736 = _720 == _735;
    assign _733 = 5'b11001;
    assign _734 = _720 == _733;
    assign _731 = 5'b11010;
    assign _732 = _720 == _731;
    assign _729 = 5'b11011;
    assign _730 = _720 == _729;
    assign _727 = 5'b11100;
    assign _728 = _720 == _727;
    assign _725 = 5'b11101;
    assign _726 = _720 == _725;
    assign _723 = 5'b11110;
    assign _724 = _720 == _723;
    assign _721 = 5'b11111;
    assign _19 = out_base;
    assign _720 = _19 + _781;
    assign _722 = _720 == _721;
    assign _785 = { _722,
                    _724,
                    _726,
                    _728,
                    _730,
                    _732,
                    _734,
                    _736,
                    _738,
                    _740,
                    _742,
                    _744,
                    _746,
                    _748,
                    _750,
                    _752,
                    _754,
                    _756,
                    _758,
                    _760,
                    _762,
                    _764,
                    _766,
                    _768,
                    _770,
                    _772,
                    _774,
                    _776,
                    _778,
                    _780,
                    _782,
                    _784 };
    assign _712 = cfg_q[4:4];
    assign _713 = coded_0 & _712;
    assign _714 = { _713,
                    _713 };
    assign _715 = { _714,
                    _714 };
    assign _716 = { _715,
                    _715 };
    assign _717 = { _716,
                    _716 };
    assign _718 = { _717,
                    _717 };
    assign _786 = _718 & _785;
    assign _801 = cfg_q[3:3];
    assign _799 = ~ b;
    assign _800 = _47 ? b : _799;
    assign _802 = _800 ^ _801;
    assign _792 = ~ _21;
    assign _790 = coded_proc & _789;
    assign _794 = _790 ? tx_level_new : _21;
    assign _795 = clr ? vdd : _794;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _797 <= vdd;
        else
            _797 <= _795;
    end
    assign _21 = _797;
    assign _791 = b == _253;
    assign tx_level_new = _791 ? _792 : _21;
    assign _789 = _190 == _88;
    assign _798 = _789 ? tx_level_new : b;
    assign level_0 = _192 ? _802 : _798;
    assign _804 = ~ _47;
    assign _805 = _192 & _804;
    assign _806 = stuff_out_0 | _805;
    assign no_shift_0 = coded_0 & _806;
    assign _175 = _39[23:23];
    assign _174 = _39[22:22];
    assign _173 = _39[21:21];
    assign _172 = _39[20:20];
    assign _171 = _39[19:19];
    assign _170 = _39[18:18];
    assign _169 = _39[17:17];
    assign _168 = _39[16:16];
    assign _167 = _39[15:15];
    assign _166 = _39[14:14];
    assign _165 = _39[13:13];
    assign _164 = _39[12:12];
    assign _163 = _39[11:11];
    assign _162 = _39[10:10];
    assign _161 = _39[9:9];
    assign _160 = _39[8:8];
    assign _159 = _39[7:7];
    assign _158 = _39[6:6];
    assign _157 = _39[5:5];
    assign _156 = _39[4:4];
    assign _155 = _39[3:3];
    assign _154 = _39[2:2];
    assign _153 = _39[1:1];
    assign _152 = _39[0:0];
    assign _151 = _122 + _781;
    always @* begin
        case (_151)
        0:
            s2 <= _152;
        1:
            s2 <= _153;
        2:
            s2 <= _154;
        3:
            s2 <= _155;
        4:
            s2 <= _156;
        5:
            s2 <= _157;
        6:
            s2 <= _158;
        7:
            s2 <= _159;
        8:
            s2 <= _160;
        9:
            s2 <= _161;
        10:
            s2 <= _162;
        11:
            s2 <= _163;
        12:
            s2 <= _164;
        13:
            s2 <= _165;
        14:
            s2 <= _166;
        15:
            s2 <= _167;
        16:
            s2 <= _168;
        17:
            s2 <= _169;
        18:
            s2 <= _170;
        19:
            s2 <= _171;
        20:
            s2 <= _172;
        21:
            s2 <= _173;
        22:
            s2 <= _174;
        23:
            s2 <= _175;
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
    assign _177 = ~ s2;
    assign _148 = ~ s;
    assign _121 = cfg_q[11:11];
    assign _149 = _121 & _148;
    assign v24 = _149 & _177;
    assign _119 = _28 == _336;
    assign v25 = ~ _119;
    assign _872 = 6'b100000;
    assign _27 = in_n;
    assign _510 = _28 - _27;
    assign _513 = cnt_after < _872;
    assign app = rx_data & _513;
    assign _809 = { _783,
                    app };
    assign _810 = cnt_after + _809;
    assign _812 = clr ? _336 : _810;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _815 <= _336;
        else
            _815 <= _812;
    end
    assign _28 = _815;
    assign _30 = in_fire;
    assign cnt_after = _30 ? _510 : _28;
    assign _873 = cnt_after == _872;
    assign _231 = ~ stuff_rx;
    assign rx_data = rx_del & _231;
    assign ovf = rx_data & _873;
    assign _866 = ~ _31;
    assign _867 = _245 ? _866 : gnd;
    assign _868 = rx_bit == _867;
    assign _869 = ~ _868;
    assign _850 = 3'b000;
    assign _843 = 3'b001;
    assign _844 = _245 ? _843 : _850;
    assign _817 = _245 ? rx_bit : gnd;
    assign _818 = stuff_rx ? _817 : rx_bit;
    assign _819 = rx_upd ? _818 : _31;
    assign _820 = clr ? gnd : _819;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _822 <= gnd;
        else
            _822 <= _820;
    end
    assign _31 = _822;
    assign _837 = rx_bit == _31;
    assign _835 = _33 == _850;
    assign _836 = ~ _835;
    assign _838 = _836 & _837;
    assign _840 = _838 ? _832 : _843;
    assign _831 = _33 + _843;
    assign _828 = 3'b111;
    assign _829 = _33 == _828;
    assign _832 = _829 ? _33 : _831;
    assign _823 = rx_del ? s : _32;
    assign _824 = clr ? vdd : _823;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _826 <= vdd;
        else
            _826 <= _824;
    end
    assign _32 = _826;
    assign _254 = s ^ _32;
    assign _255 = ~ _254;
    assign _253 = cfg_q[2:2];
    assign _256 = _253 ? _254 : _255;
    assign _250 = cfg_q[10:9];
    assign _252 = _250 == _88;
    assign rx_bit = _252 ? _256 : s;
    assign _833 = rx_bit ? _832 : _850;
    assign _841 = _245 ? _840 : _833;
    assign _845 = stuff_rx ? _844 : _841;
    assign rx_upd = rx_del & stuff_active;
    assign _846 = rx_upd ? _845 : _33;
    assign _848 = clr ? _850 : _846;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _851 <= _850;
        else
            _851 <= _848;
    end
    assign _33 = _851;
    assign _228 = _33 < _194;
    assign _229 = ~ _228;
    assign _222 = _221[15:1];
    assign _223 = { _526,
                    _222 };
    assign _224 = _219 < _223;
    assign _225 = ~ _224;
    assign _860 = _215 | _225;
    assign _861 = _859 ? gnd : _860;
    assign _862 = _96 ? _861 : _34;
    assign _863 = clr ? gnd : _862;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _865 <= gnd;
        else
            _865 <= _863;
    end
    assign _34 = _865;
    assign _215 = _214 ? gnd : _34;
    assign _216 = ~ _215;
    assign _217 = _96 & _216;
    assign rx_del = _217 & _225;
    assign _227 = rx_del & stuff_active;
    assign stuff_rx = _227 & _229;
    assign rx_err_st = stuff_rx & _869;
    assign _871 = v26 | rx_err_st;
    assign _875 = _871 | ovf;
    assign _876 = clr ? gnd : _875;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _878 <= gnd;
        else
            _878 <= _876;
    end
    assign v26 = _878;
    assign _107 = cfg_q[23:21];
    assign _108 = { _850,
                    _107 };
    assign _110 = _108 + _334;
    assign _111 = _110[4:0];
    assign _113 = { _111,
                    _75 };
    assign _893 = _40 + _781;
    assign _891 = _40 == _721;
    assign _894 = _891 ? _40 : _893;
    assign _221 = rxcfg_q[23:8];
    assign _855 = { gnd,
                    _221 };
    assign _856 = { gnd,
                    _855 };
    assign _852 = 17'b00000000000010000;
    assign _879 = _857[16:0];
    assign _880 = _859 ? _879 : _853;
    assign _881 = _96 ? _880 : _36;
    assign _883 = clr ? _70 : _881;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _886 <= _70;
        else
            _886 <= _883;
    end
    assign _36 = _886;
    assign _212 = cfg_q[20:20];
    assign _214 = _212 & edge_0;
    assign _219 = _214 ? _70 : _36;
    assign _853 = _219 + _852;
    assign _854 = { gnd,
                    _853 };
    assign _857 = _854 - _856;
    assign _858 = _857[17:17];
    assign _859 = ~ _858;
    assign wrap = _96 & _859;
    assign _895 = wrap ? _894 : _40;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _888 <= gnd;
        else
            _888 <= s;
    end
    assign _37 = _888;
    assign _146 = _39[23:23];
    assign _145 = _39[22:22];
    assign _144 = _39[21:21];
    assign _143 = _39[20:20];
    assign _142 = _39[19:19];
    assign _141 = _39[18:18];
    assign _140 = _39[17:17];
    assign _139 = _39[16:16];
    assign _138 = _39[15:15];
    assign _137 = _39[14:14];
    assign _136 = _39[13:13];
    assign _135 = _39[12:12];
    assign _134 = _39[11:11];
    assign _133 = _39[10:10];
    assign _132 = _39[9:9];
    assign _131 = _39[8:8];
    assign _130 = _39[7:7];
    assign _129 = _39[6:6];
    assign _128 = _39[5:5];
    assign _127 = _39[4:4];
    assign _126 = _39[3:3];
    assign _125 = _39[2:2];
    assign _124 = _39[1:1];
    assign _39 = pins;
    assign _123 = _39[0:0];
    assign _83 = 2'b10;
    assign _84 = _54 == _83;
    assign _85 = _56 & _84;
    assign _79 = 32'b00000000111111111111111100011111;
    assign _80 = _58 & _79;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            rxcfg_q <= _380;
        else
            if (_85)
                rxcfg_q <= _80;
    end
    assign _122 = rxcfg_q[4:0];
    always @* begin
        case (_122)
        0:
            s <= _123;
        1:
            s <= _124;
        2:
            s <= _125;
        3:
            s <= _126;
        4:
            s <= _127;
        5:
            s <= _128;
        6:
            s <= _129;
        7:
            s <= _130;
        8:
            s <= _131;
        9:
            s <= _132;
        10:
            s <= _133;
        11:
            s <= _134;
        12:
            s <= _135;
        13:
            s <= _136;
        14:
            s <= _137;
        15:
            s <= _138;
        16:
            s <= _139;
        17:
            s <= _140;
        18:
            s <= _141;
        19:
            s <= _142;
        20:
            s <= _143;
        21:
            s <= _144;
        22:
            s <= _145;
        23:
            s <= _146;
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
    assign edge_0 = s ^ _37;
    assign _897 = edge_0 ? _783 : _895;
    assign _898 = _96 ? _897 : _40;
    assign _900 = clr ? _783 : _898;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _903 <= _783;
        else
            _903 <= _900;
    end
    assign _40 = _903;
    assign _98 = { gnd,
                   _40 };
    assign _114 = _98 < _113;
    assign idle_ge = ~ _114;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _905 <= gnd;
        else
            _905 <= gnd;
    end
    assign _41 = _905;
    assign _116 = _41 | idle_ge;
    assign _96 = en_q[3:3];
    assign v27 = _96 & _116;
    assign _961 = ~ _47;
    assign _960 = ~ _192;
    assign _962 = _960 | _961;
    assign _950 = _245 ? _843 : _850;
    assign _943 = b == _43;
    assign _941 = _52 == _850;
    assign _942 = ~ _941;
    assign _944 = _942 & _943;
    assign _946 = _944 ? _938 : _843;
    assign _937 = _52 + _843;
    assign _935 = _52 == _828;
    assign _938 = _935 ? _52 : _937;
    assign _909 = man_first_proc ? b : _42;
    assign _910 = clr ? gnd : _909;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _912 <= gnd;
        else
            _912 <= _910;
    end
    assign _42 = _912;
    assign _917 = _245 ? b : gnd;
    assign _918 = stuff_out_0 ? _917 : b;
    assign _919 = tx_run_en ? _918 : _43;
    assign _920 = clr ? gnd : _919;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _922 <= gnd;
        else
            _922 <= _920;
    end
    assign _43 = _922;
    assign _246 = ~ _43;
    assign _247 = _245 ? _246 : gnd;
    assign _45 = out_data0;
    assign _248 = stuff_out_0 ? _247 : _45;
    assign _243 = coded_0 & _192;
    assign coded_m2 = _243 & _47;
    assign b = coded_m2 ? _42 : _248;
    assign _939 = b ? _938 : _850;
    assign _245 = cfg_q[8:8];
    assign _947 = _245 ? _946 : _939;
    assign _907 = ~ _47;
    assign _906 = coded_proc & _192;
    assign man_first_proc = _906 & _907;
    assign _923 = man_first_proc ? stuff_out_0 : _46;
    assign _924 = clr ? gnd : _923;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _926 <= gnd;
        else
            _926 <= _924;
    end
    assign _46 = _926;
    assign _202 = _47 ? _46 : stuff_due_tx;
    assign _203 = _192 ? _202 : stuff_due_tx;
    assign stuff_out_0 = coded_0 & _203;
    assign _951 = stuff_out_0 ? _950 : _947;
    assign vdd = 1'b1;
    assign gnd = 1'b0;
    assign _928 = ~ _47;
    assign _927 = coded_proc & _192;
    assign _929 = _927 ? _928 : _47;
    assign _930 = clr ? gnd : _929;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _932 <= gnd;
        else
            _932 <= _930;
    end
    assign _47 = _932;
    assign _190 = cfg_q[1:0];
    assign _192 = _190 == _83;
    assign _913 = ~ _192;
    assign _914 = _913 | _47;
    assign _49 = out_proc;
    assign _51 = out_pins1;
    assign coded_0 = _188 & _51;
    assign coded_proc = coded_0 & _49;
    assign _915 = coded_proc & _914;
    assign tx_run_en = _915 & stuff_active;
    assign _952 = tx_run_en ? _951 : _52;
    assign _183 = _66[4:4];
    assign clr = _60 & _183;
    assign _954 = clr ? _850 : _952;
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            _957 <= _850;
        else
            _957 <= _954;
    end
    assign _52 = _957;
    assign _199 = _52 < _194;
    assign _200 = ~ _199;
    assign _54 = wr_reg;
    assign _104 = _54 == _526;
    assign _56 = wr;
    assign _105 = _56 & _104;
    assign _102 = 24'b000000000000000000000000;
    assign _58 = wdata;
    assign _100 = _58[23:0];
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            cfg_q <= _102;
        else
            if (_105)
                cfg_q <= _100;
    end
    assign _194 = cfg_q[7:5];
    assign _196 = _194 == _850;
    assign _197 = ~ _196;
    assign _193 = en_q[1:1];
    assign stuff_active = _193 & _197;
    assign stuff_due_tx = stuff_active & _200;
    assign _60 = set_fire;
    assign _62 = rst_n;
    assign _64 = clk;
    assign _66 = set_imm;
    assign _92 = _66[3:0];
    always @(posedge _64 or negedge _62) begin
        if (_62 == 0)
            en_q <= _73;
        else
            if (_60)
                en_q <= _92;
    end
    assign _188 = en_q[2:2];
    assign _959 = _188 & stuff_due_tx;
    assign v28 = _959 & _962;
    assign vpins_0 = { _850,
                       v28,
                       v27,
                       v26,
                       v25,
                       v24 };
    assign sample_nrzi = rx_del;
    assign sample = rx_del;
    assign vpins = vpins_0;
    assign stuff_out = stuff_out_0;
    assign no_shift = no_shift_0;
    assign coded = coded_0;
    assign level = level_0;
    assign dm = _786;
    assign in_val = in_val_0;
    assign in_short = in_short_0;
    assign crc = _11;
    assign cfg_rd = cfg_rd_0;
    assign poly_rd = poly_q;
    assign rxcfg_rd = rxcfg_q;
    assign dbg_flags = _78;
    assign dbg_stage = _14;
    assign dbg_p = _74;
    assign dbg_t = _2;
    assign dbg_i = _40;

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
    dbg_sel,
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
    lcu_i,
    rb_word
);

    input [3:0] dbg_sel;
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
    output [31:0] rb_word;

    wire [15:0] _673;
    wire [31:0] _674;
    wire [26:0] _372;
    wire [31:0] _672;
    wire [30:0] _370;
    wire [31:0] _371;
    wire [3:0] _2;
    reg [31:0] _933;
    wire [4:0] _934;
    wire [16:0] _935;
    wire [20:0] _936;
    wire [31:0] _937;
    wire [31:0] _938;
    wire [31:0] _700;
    wire [31:0] _699;
    wire [31:0] _698;
    wire [24:0] _939;
    wire _368;
    wire _14;
    wire _365;
    wire _366;
    wire exec_stalled_next;
    reg exec_stalled_q;
    wire [1:0] _931;
    wire [2:0] _929;
    wire [3:0] _971;
    wire [3:0] imem_stall_base;
    wire [3:0] _967;
    wire [3:0] imem_stall_next;
    reg [3:0] imem_stall_q;
    wire [3:0] _16;
    wire [3:0] _964;
    wire [3:0] _962;
    wire [3:0] _960;
    wire [3:0] _958;
    wire [3:0] _955;
    wire [3:0] _953;
    wire [3:0] _952;
    reg [3:0] _956;
    wire [3:0] _950;
    wire [3:0] _951;
    wire [3:0] _957;
    wire [3:0] _959;
    wire [3:0] _961;
    wire _948;
    wire [3:0] _963;
    wire [3:0] stall_code;
    wire [3:0] stall_reason_now;
    wire [3:0] _982;
    wire [3:0] latch_stall_next;
    reg [3:0] latch_stall_q;
    wire [3:0] _17;
    wire _926;
    wire _927;
    wire [3:0] stall_reason;
    wire [31:0] dbg_cnt_0;
    wire _988;
    wire illegal_0;
    wire _990;
    wire rxstall_0;
    wire out_empty_stall;
    wire txstall_0;
    wire [31:0] rx_push_data_0;
    wire rx_push_0;
    wire _996;
    wire _997;
    wire tx_pop_0;
    wire _1028;
    wire _1029;
    wire [2:0] _1024;
    wire _1025;
    wire _1026;
    wire [2:0] _1021;
    wire _1022;
    wire _1023;
    wire [2:0] _1018;
    wire _1019;
    wire _1020;
    wire [2:0] _1015;
    wire _1016;
    wire _1017;
    wire [2:0] _1012;
    wire _1013;
    wire _1014;
    wire [2:0] _1009;
    wire _1010;
    wire _1011;
    wire [2:0] _1006;
    wire _1007;
    wire [1:0] _1001;
    wire _1002;
    wire wait_done;
    wire _1003;
    wire wait_irq_clr;
    wire irq_clr_now;
    wire _1005;
    wire _1008;
    wire [7:0] irq_clr_out;
    wire _1055;
    wire _1056;
    wire _1052;
    wire _1053;
    wire _1049;
    wire _1050;
    wire _1046;
    wire _1047;
    wire _1043;
    wire _1044;
    wire _1040;
    wire _1041;
    wire _1037;
    wire _1038;
    wire _1034;
    wire _1031;
    wire irq_set_now;
    wire _1035;
    wire [7:0] irq_set_out;
    wire [31:0] _1368;
    wire _1224;
    wire [1:0] _1225;
    wire [3:0] _1226;
    wire [7:0] _1227;
    wire [15:0] _1228;
    wire [31:0] _1229;
    wire [31:0] _1230;
    wire [31:0] dir_eff_val;
    wire [31:0] _1369;
    wire [31:0] ss_dir_val;
    wire [31:0] dir_val_out;
    wire _1371;
    wire [1:0] _1372;
    wire [3:0] _1373;
    wire [7:0] _1374;
    wire [15:0] _1375;
    wire [31:0] _1376;
    wire [31:0] _1377;
    wire [31:0] dir_eff_mask;
    wire [31:0] ss_dir_mask;
    wire [31:0] dir_mask_out;
    wire [31:0] _1422;
    wire [31:0] _1407;
    wire [1:0] _1231;
    wire [3:0] _1232;
    wire [7:0] _1233;
    wire [15:0] _1234;
    wire [31:0] _1235;
    wire [31:0] dir_new_val;
    wire _1395;
    wire [1:0] _1396;
    wire [3:0] _1397;
    wire [7:0] _1398;
    wire [15:0] _1399;
    wire [31:0] _1400;
    wire [31:0] _1401;
    wire [31:0] _1393;
    wire [15:0] _1266;
    wire [15:0] _1265;
    wire [31:0] _1267;
    wire [7:0] _1262;
    wire [23:0] _1261;
    wire [31:0] _1263;
    wire [3:0] _1258;
    wire [27:0] _1257;
    wire [31:0] _1259;
    wire [1:0] _1254;
    wire [29:0] _1253;
    wire [31:0] _1255;
    wire _1250;
    wire [30:0] _1249;
    wire [31:0] _1251;
    wire _1386;
    wire _33;
    wire [31:0] _1247;
    wire [31:0] _1244;
    wire [31:0] _1245;
    wire _1387;
    wire _34;
    wire [31:0] pin_data;
    wire _1243;
    wire [31:0] _1252;
    wire _1242;
    wire [31:0] _1256;
    wire _1241;
    wire [31:0] _1260;
    wire _1240;
    wire [31:0] _1264;
    wire _1239;
    wire [31:0] _1268;
    wire [31:0] pin_val;
    wire [31:0] _1394;
    wire [31:0] _1402;
    wire [1:0] _1388;
    wire [3:0] _1389;
    wire [7:0] _1390;
    wire [15:0] _1391;
    wire [31:0] _1392;
    wire [31:0] lvl_new_val;
    wire [31:0] _1404;
    wire [31:0] _1405;
    wire [31:0] _1406;
    reg [31:0] sticky_val_q;
    wire [31:0] _35;
    wire _1411;
    wire _1412;
    wire [1:0] _1413;
    wire [3:0] _1414;
    wire [7:0] _1415;
    wire [15:0] _1416;
    wire [31:0] _1417;
    wire [31:0] _1418;
    wire [31:0] lvl_eff_val;
    wire [31:0] _1423;
    wire [31:0] _1409;
    wire [15:0] _1084;
    wire [15:0] _1083;
    wire [31:0] _1085;
    wire [7:0] _1080;
    wire [23:0] _1079;
    wire [31:0] _1081;
    wire [3:0] _1076;
    wire [27:0] _1075;
    wire [31:0] _1077;
    wire [1:0] _1072;
    wire [29:0] _1071;
    wire [31:0] _1073;
    wire _1068;
    wire [30:0] _1067;
    wire [31:0] _1069;
    wire [4:0] _1065;
    wire [31:0] _1066;
    wire _1063;
    wire [31:0] _1070;
    wire _1062;
    wire [31:0] _1074;
    wire _1061;
    wire [31:0] _1078;
    wire _1060;
    wire [31:0] _1082;
    wire _1059;
    wire [31:0] _1086;
    wire [31:0] ss_val;
    wire [31:0] ss_lvl_val;
    wire [31:0] lvl_val_out;
    wire [1:0] _1378;
    wire [3:0] _1379;
    wire [7:0] _1380;
    wire [15:0] _1381;
    wire [31:0] _1382;
    wire [31:0] dir_new_mask;
    wire [31:0] _1425;
    wire [31:0] _37;
    wire [15:0] _1361;
    wire [15:0] _1360;
    wire [31:0] _1362;
    wire [7:0] _1357;
    wire [23:0] _1356;
    wire [31:0] _1358;
    wire [3:0] _1353;
    wire [27:0] _1352;
    wire [31:0] _1354;
    wire [1:0] _1349;
    wire [29:0] _1348;
    wire [31:0] _1350;
    wire _1345;
    wire [30:0] _1344;
    wire [31:0] _1346;
    wire [5:0] _1341;
    wire _1342;
    wire [5:0] _1339;
    wire _1340;
    wire [5:0] _1337;
    wire _1338;
    wire [5:0] _1335;
    wire _1336;
    wire [5:0] _1333;
    wire _1334;
    wire [5:0] _1331;
    wire _1332;
    wire [5:0] _1329;
    wire _1330;
    wire [5:0] _1327;
    wire _1328;
    wire [5:0] _1325;
    wire _1326;
    wire [5:0] _1323;
    wire _1324;
    wire [5:0] _1321;
    wire _1322;
    wire [5:0] _1319;
    wire _1320;
    wire [5:0] _1317;
    wire _1318;
    wire [5:0] _1315;
    wire _1316;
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
    wire [2:0] _1277;
    wire [5:0] _1278;
    wire [5:0] _1275;
    wire [5:0] _1279;
    wire [5:0] _1274;
    wire _1280;
    wire [31:0] _1343;
    wire _1273;
    wire [31:0] _1347;
    wire _1272;
    wire [31:0] _1351;
    wire _1271;
    wire [31:0] _1355;
    wire _1270;
    wire [31:0] _1359;
    wire [4:0] _1237;
    wire set_write;
    wire [4:0] _1238;
    wire _1269;
    wire [31:0] pin_mask;
    wire [31:0] _1431;
    wire [1:0] _1426;
    wire [3:0] _1427;
    wire [7:0] _1428;
    wire [15:0] _1429;
    wire [31:0] _1430;
    wire [31:0] lvl_new_mask;
    wire [31:0] _1433;
    wire [31:0] _1434;
    wire [31:0] _1435;
    reg [31:0] sticky_mask_q;
    wire [31:0] _38;
    wire _1438;
    wire _1439;
    reg sticky_isdir_q;
    wire _39;
    wire _1450;
    wire _1222;
    wire _1223;
    wire _1451;
    wire [1:0] _1452;
    wire [3:0] _1453;
    wire [7:0] _1454;
    wire [15:0] _1455;
    wire [31:0] _1456;
    wire [31:0] _1457;
    wire _1218;
    wire set_dirs;
    wire _1215;
    wire out_dirs;
    wire dir_write_now;
    wire _1211;
    wire set_pins;
    wire _1207;
    wire mov_pins;
    wire _1204;
    wire out_pins;
    wire _1209;
    wire lvl_write_now;
    wire write_any;
    wire [31:0] lvl_eff_mask;
    wire _1196;
    wire [1:0] _1197;
    wire [3:0] _1198;
    wire [7:0] _1199;
    wire [15:0] _1200;
    wire [31:0] _1201;
    wire [31:0] _1420;
    wire _1187;
    wire _1442;
    wire latch_ss_next;
    reg latch_ss_q;
    wire _40;
    wire _1182;
    wire _1446;
    wire imem_ss_next;
    reg imem_ss_q;
    wire _41;
    wire imem_ss_base;
    wire ss_flag;
    wire _1185;
    wire _1186;
    wire ss_apply;
    wire [1:0] _1189;
    wire [3:0] _1190;
    wire [7:0] _1191;
    wire [15:0] _1192;
    wire [31:0] _1193;
    wire [15:0] _1179;
    wire [15:0] _1178;
    wire [31:0] _1180;
    wire [7:0] _1175;
    wire [23:0] _1174;
    wire [31:0] _1176;
    wire [3:0] _1171;
    wire [27:0] _1170;
    wire [31:0] _1172;
    wire [1:0] _1167;
    wire [29:0] _1166;
    wire [31:0] _1168;
    wire _1163;
    wire [30:0] _1162;
    wire [31:0] _1164;
    wire _1160;
    wire _1158;
    wire _1156;
    wire _1154;
    wire _1152;
    wire _1150;
    wire _1148;
    wire _1146;
    wire _1144;
    wire _1142;
    wire _1140;
    wire _1138;
    wire _1136;
    wire _1134;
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
    wire [4:0] _1095;
    wire [5:0] _1096;
    wire [5:0] _1094;
    wire [5:0] ss_nbits;
    wire _1098;
    wire [31:0] _1161;
    wire _1091;
    wire [31:0] _1165;
    wire _1090;
    wire [31:0] _1169;
    wire _1089;
    wire [31:0] _1173;
    wire _1088;
    wire [31:0] _1177;
    wire [4:0] _1058;
    wire _1087;
    wire [31:0] _1181;
    wire [31:0] ss_mask;
    wire [31:0] ss_lvl_mask;
    wire [31:0] lvl_mask_out;
    wire [4:0] _666;
    wire [4:0] _664;
    wire [4:0] _494;
    wire [4:0] _665;
    wire [4:0] pc_target;
    wire [4:0] _443;
    wire [4:0] _441;
    wire [4:0] _442;
    wire [4:0] _439;
    wire _440;
    wire [4:0] pc_adv;
    wire [4:0] _43;
    wire _437;
    wire imem_done;
    wire [4:0] _445;
    wire _434;
    wire mov_pc;
    wire _426;
    wire out_pc;
    wire _419;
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
    wire _386;
    wire [4:0] _385;
    reg _418;
    wire _383;
    wire _384;
    wire _382;
    wire _381;
    wire _379;
    wire _378;
    reg jmp_cond_val;
    wire _374;
    wire _122;
    wire _123;
    wire _133;
    wire _136;
    wire _1460;
    wire latch_forced_next;
    reg latch_forced_q;
    wire _44;
    wire _1464;
    wire _973;
    wire clr_latch_scope;
    wire latch_irqw_next;
    reg latch_irqw_q;
    wire _45;
    reg page_prev_q;
    wire _46;
    wire _48;
    wire page_chg;
    wire _358;
    wire [4:0] _1484;
    wire [4:0] _1479;
    wire exec_form;
    wire [4:0] _1481;
    wire _1476;
    wire _1474;
    wire complete;
    wire _1477;
    wire [4:0] _1482;
    wire _1472;
    wire _1470;
    wire _1471;
    wire dec_now;
    wire [4:0] delay_next;
    wire [4:0] _1487;
    reg [4:0] delay_q;
    wire [4:0] _49;
    wire delay_zero;
    wire _138;
    wire _139;
    wire attempt_imem;
    wire _1491;
    wire _51;
    wire pc_write_latch;
    wire _943;
    wire imem_clr;
    wire imem_irqw_next;
    reg imem_irqw_q;
    wire _52;
    wire imem_irqw_base;
    wire irq_state;
    wire _361;
    wire _362;
    wire _355;
    wire _352;
    wire _353;
    wire _350;
    wire _349;
    wire _351;
    wire irq_set_form;
    wire irqw_form;
    wire irq_stall;
    wire _344;
    wire _341;
    wire _340;
    wire _339;
    wire _338;
    wire _337;
    wire _336;
    wire _335;
    wire [7:0] _54;
    wire _334;
    wire [1:0] _56;
    wire [1:0] _330;
    wire [1:0] _331;
    wire _329;
    wire [2:0] _332;
    wire [2:0] _328;
    wire _327;
    wire [2:0] flag_idx;
    reg flag_val;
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
    wire _295;
    wire _294;
    reg _326;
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
    wire _236;
    wire _235;
    wire [4:0] _232;
    reg _267;
    wire [1:0] _231;
    reg wait_bit;
    wire wait_cond;
    wire _346;
    wire _229;
    wire _228;
    wire _230;
    wire wait_stall;
    wire _186;
    wire pull_stall;
    wire _164;
    wire push_stall;
    wire _189;
    wire _216;
    wire _217;
    wire _227;
    wire _348;
    wire stall;
    wire _940;
    wire latch_done;
    wire _1534;
    wire _975;
    wire _422;
    wire _219;
    wire _144;
    wire [2:0] _143;
    wire [15:0] _58;
    wire [15:0] _1527;
    wire [31:0] _662;
    wire _659;
    wire _658;
    wire _657;
    wire _656;
    wire _655;
    wire _654;
    wire _653;
    wire _652;
    wire _651;
    wire _650;
    wire _649;
    wire _648;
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
    wire [31:0] _660;
    wire [15:0] _624;
    wire [31:0] _625;
    wire [23:0] _620;
    wire [7:0] _619;
    wire [31:0] _621;
    wire [27:0] _616;
    wire [31:0] _617;
    wire [29:0] _612;
    wire [31:0] _613;
    wire [30:0] _608;
    wire [31:0] _609;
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
    wire [31:0] _605;
    wire [31:0] _60;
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
    wire _461;
    wire _460;
    wire [31:0] _492;
    wire [31:0] _459;
    wire _570;
    wire _568;
    wire _566;
    wire _564;
    wire _562;
    wire _560;
    wire _558;
    wire _556;
    wire _554;
    wire _552;
    wire _550;
    wire _548;
    wire _546;
    wire _544;
    wire _542;
    wire _540;
    wire _538;
    wire _536;
    wire _534;
    wire _532;
    wire _530;
    wire _528;
    wire _526;
    wire _524;
    wire _522;
    wire _520;
    wire _518;
    wire _516;
    wire _514;
    wire _512;
    wire _510;
    wire _508;
    wire [31:0] _571;
    wire [31:0] _1495;
    wire [31:0] _61;
    reg [31:0] _506;
    wire [31:0] in_data;
    wire [31:0] _862;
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
    wire _846;
    wire _845;
    wire _844;
    wire _843;
    wire _842;
    wire _841;
    wire _840;
    wire _839;
    wire _838;
    wire _837;
    wire _836;
    wire _835;
    wire _834;
    wire _833;
    wire _832;
    wire _831;
    wire _830;
    wire _829;
    wire _828;
    wire [31:0] _860;
    wire [15:0] _824;
    wire [31:0] _825;
    wire [23:0] _820;
    wire [31:0] _821;
    wire [27:0] _816;
    wire [31:0] _817;
    wire [29:0] _812;
    wire [31:0] _813;
    wire [30:0] _808;
    wire [31:0] _809;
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
    wire _791;
    wire _790;
    wire _789;
    wire _788;
    wire _787;
    wire _786;
    wire _785;
    wire _784;
    wire _783;
    wire _782;
    wire _781;
    wire _780;
    wire _779;
    wire _778;
    wire _777;
    wire _776;
    wire _775;
    wire _774;
    wire _773;
    wire [31:0] _805;
    wire [31:0] _772;
    wire [31:0] _806;
    wire _771;
    wire [31:0] _810;
    wire _770;
    wire [31:0] _814;
    wire _769;
    wire [31:0] _818;
    wire _768;
    wire [31:0] _822;
    wire [4:0] _766;
    wire _767;
    wire [31:0] _826;
    wire [5:0] _764;
    wire _765;
    wire [31:0] _827;
    wire _762;
    wire _761;
    wire shift_a_left;
    wire [31:0] osr_shifted;
    wire [31:0] shift_a_out;
    wire [31:0] isr_new_in;
    wire [31:0] _864;
    wire _758;
    wire [31:0] _865;
    wire [31:0] _866;
    wire [31:0] isr_next;
    wire [31:0] _869;
    reg [31:0] isr_q;
    wire [31:0] _62;
    wire [3:0] _64;
    wire _451;
    wire [3:0] _449;
    wire [3:0] _66;
    wire _450;
    wire [31:0] _68;
    wire _448;
    wire status_bit;
    wire [1:0] _453;
    wire [3:0] _454;
    wire [7:0] _455;
    wire [15:0] _456;
    wire [31:0] _457;
    wire [31:0] _1496;
    wire [31:0] _69;
    wire [31:0] _738;
    wire [31:0] _739;
    wire _733;
    wire set_y;
    wire [31:0] _735;
    wire _730;
    wire out_y;
    wire [31:0] _736;
    wire _727;
    wire mov_y;
    wire [31:0] _737;
    wire _724;
    wire y_dec;
    wire [31:0] y_next;
    reg [31:0] y_q;
    wire [31:0] _70;
    wire [31:0] _719;
    wire [31:0] _714;
    wire _711;
    wire set_x;
    wire [31:0] _715;
    wire _708;
    wire out_x;
    wire [31:0] _716;
    wire _705;
    wire mov_x;
    wire [31:0] _717;
    wire [2:0] _376;
    wire _702;
    wire x_dec;
    wire [31:0] x_next;
    reg [31:0] x_q;
    wire [31:0] _71;
    wire [15:0] _291;
    wire [15:0] _290;
    wire [31:0] _292;
    wire [23:0] _287;
    wire [7:0] _286;
    wire [31:0] _288;
    wire [27:0] _283;
    wire [3:0] _282;
    wire [31:0] _284;
    wire [29:0] _279;
    wire [1:0] _278;
    wire [31:0] _280;
    wire [30:0] _275;
    wire _274;
    wire [31:0] _276;
    wire [23:0] _233;
    wire [7:0] _1497;
    wire [7:0] _72;
    wire [31:0] in_sel_0;
    wire _273;
    wire [31:0] _277;
    wire _272;
    wire [31:0] _281;
    wire _271;
    wire [31:0] _285;
    wire _270;
    wire [31:0] _289;
    wire [4:0] _268;
    wire _269;
    wire [31:0] _293;
    wire [2:0] _447;
    reg [31:0] mov_src_val;
    wire [1:0] _446;
    reg [31:0] mov_data;
    wire [31:0] _918;
    wire [31:0] _919;
    wire [31:0] _920;
    wire _887;
    wire [5:0] _881;
    wire [6:0] _878;
    wire [6:0] _876;
    wire [5:0] _1505;
    wire _915;
    wire _910;
    wire _904;
    wire _901;
    wire _902;
    wire _898;
    wire _899;
    wire _896;
    wire _74;
    reg step_q;
    wire _76;
    wire [7:0] _78;
    wire [15:0] _80;
    wire [25:0] _125;
    wire _126;
    wire _82;
    wire tick;
    wire _84;
    wire tick_en;
    wire _895;
    wire _897;
    wire _900;
    wire _903;
    wire _905;
    wire _911;
    wire tx_pop_refill;
    wire _913;
    wire mov_osr;
    wire _187;
    wire _907;
    wire _906;
    wire pull_nb_empty;
    wire _892;
    wire _180;
    wire _173;
    wire _181;
    wire _171;
    wire _172;
    wire _182;
    wire pull_noop;
    wire _184;
    wire _167;
    wire _166;
    wire _168;
    wire pull_try;
    wire pull_data;
    wire pull_clr;
    wire _86;
    wire _889;
    wire _1498;
    wire _87;
    wire _225;
    wire [5:0] _177;
    wire [4:0] _174;
    wire _176;
    wire [5:0] _179;
    wire _221;
    wire _222;
    wire autopull_hit;
    wire _224;
    wire out_hit;
    wire out_refill_stall;
    wire _1499;
    wire _1500;
    wire _1501;
    wire [5:0] _1503;
    wire [5:0] osr_cnt_next;
    wire [5:0] _1508;
    reg [5:0] osr_cnt_q;
    wire [5:0] _88;
    wire [6:0] _875;
    wire [6:0] _877;
    wire _879;
    wire _880;
    wire [5:0] osr_cnt_after;
    wire _884;
    wire _885;
    wire _169;
    wire _695;
    wire [5:0] _208;
    wire [6:0] _203;
    wire vdd;
    wire _759;
    wire in_shift;
    wire [5:0] _1513;
    wire _755;
    wire push_fire;
    wire _163;
    wire _752;
    wire [5:0] _156;
    wire [4:0] _153;
    wire _155;
    wire [5:0] _158;
    wire _159;
    wire _151;
    wire _152;
    wire push_noop;
    wire _161;
    wire _149;
    wire _148;
    wire _150;
    wire push_try;
    wire _753;
    wire push_drop;
    wire push_clr;
    wire _90;
    wire _750;
    wire _749;
    wire in_push;
    wire _1512;
    wire [5:0] _1515;
    wire _747;
    wire out_isr;
    wire [5:0] _1516;
    wire _744;
    wire mov_isr;
    wire [5:0] isr_cnt_next;
    wire [5:0] _1520;
    reg [5:0] isr_cnt_q;
    wire [5:0] _91;
    wire gnd;
    wire [6:0] _201;
    wire [6:0] _204;
    wire _206;
    wire _207;
    wire [5:0] isr_cnt_new;
    wire _211;
    wire _212;
    wire _200;
    wire in_thr_hit;
    wire _198;
    wire in_now;
    wire _214;
    wire in_stall;
    wire _693;
    wire _1524;
    wire _92;
    wire lcu_short;
    wire _691;
    wire [2:0] _193;
    wire _195;
    wire _190;
    wire _192;
    wire in_lcu;
    wire _692;
    wire in_fire;
    wire _690;
    wire [31:0] _94;
    wire [4:0] _689;
    wire _687;
    wire [2:0] _424;
    wire _684;
    wire _685;
    wire out_pins1;
    wire [4:0] _682;
    wire [2:0] _678;
    wire _680;
    wire _676;
    wire _675;
    wire _677;
    wire set_lcu_fire;
    wire [31:0] _96;
    wire [31:0] _98;
    wire [1:0] _100;
    wire _102;
    wire _104;
    wire _106;
    wire [311:0] _697;
    wire _1525;
    wire _107;
    wire _872;
    wire out_shift;
    wire _874;
    wire _886;
    wire out_refill_after;
    wire _891;
    wire _894;
    wire _917;
    wire [31:0] osr_next;
    reg [31:0] osr_q;
    wire [31:0] _108;
    wire [31:0] _606;
    wire _505;
    wire [31:0] _610;
    wire _504;
    wire [31:0] _614;
    wire _503;
    wire [31:0] _618;
    wire _502;
    wire [31:0] _622;
    wire [4:0] _500;
    wire _501;
    wire [31:0] _626;
    wire [5:0] _202;
    wire [5:0] _497;
    wire _499;
    wire [31:0] _627;
    wire _191;
    wire [31:0] shift_b_out;
    wire [31:0] _110;
    wire _495;
    wire [31:0] out_data;
    wire [15:0] _1526;
    wire [2:0] _432;
    wire _978;
    wire _430;
    wire _429;
    wire _431;
    wire mov_exec;
    wire [15:0] exec_lo16;
    wire [15:0] _1529;
    wire [15:0] latch_instr_next;
    reg [15:0] latch_instr_q;
    wire [15:0] _111;
    wire [15:0] _113;
    wire [15:0] word;
    wire [27:0] _146;
    wire ok;
    wire _218;
    wire _220;
    wire out_run;
    wire out_exec;
    wire exec_set;
    wire _1535;
    wire _115;
    wire _1536;
    wire _117;
    wire latch_valid_next;
    reg latch_valid_q;
    wire _118;
    wire forced_act;
    wire attempt_latch;
    wire attempt;
    wire _373;
    wire _375;
    wire jmp_taken;
    wire _428;
    wire pc_write_now;
    wire [4:0] pc_next;
    reg [4:0] pc_q;
    assign _673 = 16'b0000000000000000;
    assign _674 = { _673,
                    _113 };
    assign _372 = 27'b000000000000000000000000000;
    assign _672 = { _372,
                    pc_q };
    assign _370 = 31'b0000000000000000000000000000000;
    assign _371 = { exec_stalled_q,
                    _370 };
    assign _2 = dbg_sel;
    always @* begin
        case (_2)
        0:
            _933 <= _1407;
        1:
            _933 <= _371;
        2:
            _933 <= _1407;
        3:
            _933 <= _672;
        4:
            _933 <= _674;
        5:
            _933 <= _1407;
        6:
            _933 <= _1407;
        7:
            _933 <= _698;
        8:
            _933 <= _699;
        9:
            _933 <= _700;
        10:
            _933 <= _69;
        11:
            _933 <= x_q;
        12:
            _933 <= y_q;
        13:
            _933 <= isr_q;
        14:
            _933 <= osr_q;
        default:
            _933 <= dbg_cnt_0;
        endcase
    end
    assign _934 = _697[311:307];
    assign _935 = _697[306:290];
    assign _936 = _697[289:269];
    assign _937 = _697[268:237];
    assign _938 = _697[236:205];
    assign _700 = _697[204:173];
    assign _699 = _697[172:141];
    assign _698 = _697[140:109];
    assign _939 = _125[25:1];
    assign _368 = 1'b0;
    assign _14 = exec_stalled_q;
    assign _365 = forced_act ? stall : _14;
    assign _366 = _117 ? gnd : _365;
    assign exec_stalled_next = _115 ? gnd : _366;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            exec_stalled_q <= gnd;
        else
            exec_stalled_q <= exec_stalled_next;
    end
    assign _931 = 2'b00;
    assign _929 = 3'b000;
    assign _971 = 4'b0000;
    assign imem_stall_base = page_chg ? _971 : _16;
    assign _967 = attempt_imem ? stall_reason_now : imem_stall_base;
    assign imem_stall_next = imem_clr ? _971 : _967;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            imem_stall_q <= _971;
        else
            imem_stall_q <= imem_stall_next;
    end
    assign _16 = imem_stall_q;
    assign _964 = 4'b1000;
    assign _962 = 4'b0010;
    assign _960 = 4'b0001;
    assign _958 = 4'b0011;
    assign _955 = 4'b0110;
    assign _953 = 4'b0101;
    assign _952 = 4'b0100;
    always @* begin
        case (_231)
        0:
            _956 <= _952;
        1:
            _956 <= _953;
        2:
            _956 <= _955;
        default:
            _956 <= _955;
        endcase
    end
    assign _950 = 4'b0111;
    assign _951 = irq_stall ? _950 : _971;
    assign _957 = wait_stall ? _956 : _951;
    assign _959 = out_hit ? _958 : _957;
    assign _961 = pull_stall ? _960 : _959;
    assign _948 = push_stall | in_stall;
    assign _963 = _948 ? _962 : _961;
    assign stall_code = lcu_short ? _964 : _963;
    assign stall_reason_now = stall ? stall_code : _971;
    assign _982 = attempt_latch ? stall_reason_now : _17;
    assign latch_stall_next = clr_latch_scope ? _971 : _982;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            latch_stall_q <= _971;
        else
            latch_stall_q <= latch_stall_next;
    end
    assign _17 = latch_stall_q;
    assign _926 = _17 == _971;
    assign _927 = ~ _926;
    assign stall_reason = _927 ? _17 : _16;
    assign dbg_cnt_0 = { _971,
                         stall_reason,
                         _929,
                         _49,
                         _931,
                         _88,
                         _931,
                         _91 };
    assign _988 = ~ ok;
    assign illegal_0 = attempt & _988;
    assign _990 = push_stall | push_drop;
    assign rxstall_0 = _990 | in_stall;
    assign out_empty_stall = out_hit & _86;
    assign txstall_0 = pull_stall | out_empty_stall;
    assign rx_push_data_0 = in_push ? isr_new_in : _62;
    assign rx_push_0 = push_fire | in_push;
    assign _996 = pull_data | out_refill_stall;
    assign _997 = _996 | out_refill_after;
    assign tx_pop_0 = _997 | tx_pop_refill;
    assign _1028 = flag_idx == _929;
    assign _1029 = _1005 & _1028;
    assign _1024 = 3'b001;
    assign _1025 = flag_idx == _1024;
    assign _1026 = _1005 & _1025;
    assign _1021 = 3'b010;
    assign _1022 = flag_idx == _1021;
    assign _1023 = _1005 & _1022;
    assign _1018 = 3'b011;
    assign _1019 = flag_idx == _1018;
    assign _1020 = _1005 & _1019;
    assign _1015 = 3'b100;
    assign _1016 = flag_idx == _1015;
    assign _1017 = _1005 & _1016;
    assign _1012 = 3'b101;
    assign _1013 = flag_idx == _1012;
    assign _1014 = _1005 & _1013;
    assign _1009 = 3'b110;
    assign _1010 = flag_idx == _1009;
    assign _1011 = _1005 & _1010;
    assign _1006 = 3'b111;
    assign _1007 = flag_idx == _1006;
    assign _1001 = 2'b10;
    assign _1002 = _231 == _1001;
    assign wait_done = _230 & wait_cond;
    assign _1003 = wait_done & _1002;
    assign wait_irq_clr = _1003 & _344;
    assign irq_clr_now = _351 & _352;
    assign _1005 = irq_clr_now | wait_irq_clr;
    assign _1008 = _1005 & _1007;
    assign irq_clr_out = { _1008,
                           _1011,
                           _1014,
                           _1017,
                           _1020,
                           _1023,
                           _1026,
                           _1029 };
    assign _1055 = flag_idx == _929;
    assign _1056 = irq_set_now & _1055;
    assign _1052 = flag_idx == _1024;
    assign _1053 = irq_set_now & _1052;
    assign _1049 = flag_idx == _1021;
    assign _1050 = irq_set_now & _1049;
    assign _1046 = flag_idx == _1018;
    assign _1047 = irq_set_now & _1046;
    assign _1043 = flag_idx == _1015;
    assign _1044 = irq_set_now & _1043;
    assign _1040 = flag_idx == _1012;
    assign _1041 = irq_set_now & _1040;
    assign _1037 = flag_idx == _1009;
    assign _1038 = irq_set_now & _1037;
    assign _1034 = flag_idx == _1006;
    assign _1031 = ~ irq_state;
    assign irq_set_now = irq_set_form & _1031;
    assign _1035 = irq_set_now & _1034;
    assign irq_set_out = { _1035,
                           _1038,
                           _1041,
                           _1044,
                           _1047,
                           _1050,
                           _1053,
                           _1056 };
    assign _1368 = ~ ss_dir_mask;
    assign _1224 = _1223 & _39;
    assign _1225 = { _1224,
                     _1224 };
    assign _1226 = { _1225,
                     _1225 };
    assign _1227 = { _1226,
                     _1226 };
    assign _1228 = { _1227,
                     _1227 };
    assign _1229 = { _1228,
                     _1228 };
    assign _1230 = _1229 & _35;
    assign dir_eff_val = write_any ? dir_new_val : _1230;
    assign _1369 = dir_eff_val & _1368;
    assign ss_dir_val = ss_val & _1201;
    assign dir_val_out = ss_dir_val | _1369;
    assign _1371 = _1223 & _39;
    assign _1372 = { _1371,
                     _1371 };
    assign _1373 = { _1372,
                     _1372 };
    assign _1374 = { _1373,
                     _1373 };
    assign _1375 = { _1374,
                     _1374 };
    assign _1376 = { _1375,
                     _1375 };
    assign _1377 = _1376 & _38;
    assign dir_eff_mask = write_any ? dir_new_mask : _1377;
    assign ss_dir_mask = ss_mask & _1201;
    assign dir_mask_out = ss_dir_mask | dir_eff_mask;
    assign _1422 = ~ ss_lvl_mask;
    assign _1407 = 32'b00000000000000000000000000000000;
    assign _1231 = { dir_write_now,
                     dir_write_now };
    assign _1232 = { _1231,
                     _1231 };
    assign _1233 = { _1232,
                     _1232 };
    assign _1234 = { _1233,
                     _1233 };
    assign _1235 = { _1234,
                     _1234 };
    assign dir_new_val = _1235 & pin_val;
    assign _1395 = ~ _33;
    assign _1396 = { _1395,
                     _1395 };
    assign _1397 = { _1396,
                     _1396 };
    assign _1398 = { _1397,
                     _1397 };
    assign _1399 = { _1398,
                     _1398 };
    assign _1400 = { _1399,
                     _1399 };
    assign _1401 = _37 & _1400;
    assign _1393 = ~ _37;
    assign _1266 = _1264[31:16];
    assign _1265 = _1264[15:0];
    assign _1267 = { _1265,
                     _1266 };
    assign _1262 = _1260[31:24];
    assign _1261 = _1260[23:0];
    assign _1263 = { _1261,
                     _1262 };
    assign _1258 = _1256[31:28];
    assign _1257 = _1256[27:0];
    assign _1259 = { _1257,
                     _1258 };
    assign _1254 = _1252[31:30];
    assign _1253 = _1252[29:0];
    assign _1255 = { _1253,
                     _1254 };
    assign _1250 = pin_data[31:31];
    assign _1249 = pin_data[30:0];
    assign _1251 = { _1249,
                     _1250 };
    assign _1386 = _697[11:11];
    assign _33 = _1386;
    assign _1247 = { _370,
                     _33 };
    assign _1244 = set_write ? _714 : out_data;
    assign _1245 = mov_pins ? mov_data : _1244;
    assign _1387 = _697[10:10];
    assign _34 = _1387;
    assign pin_data = _34 ? _1247 : _1245;
    assign _1243 = _1238[0:0];
    assign _1252 = _1243 ? _1251 : pin_data;
    assign _1242 = _1238[1:1];
    assign _1256 = _1242 ? _1255 : _1252;
    assign _1241 = _1238[2:2];
    assign _1260 = _1241 ? _1259 : _1256;
    assign _1240 = _1238[3:3];
    assign _1264 = _1240 ? _1263 : _1260;
    assign _1239 = _1238[4:4];
    assign _1268 = _1239 ? _1267 : _1264;
    assign pin_val = _1268 & pin_mask;
    assign _1394 = pin_val & _1393;
    assign _1402 = _1394 | _1401;
    assign _1388 = { lvl_write_now,
                     lvl_write_now };
    assign _1389 = { _1388,
                     _1388 };
    assign _1390 = { _1389,
                     _1389 };
    assign _1391 = { _1390,
                     _1390 };
    assign _1392 = { _1391,
                     _1391 };
    assign lvl_new_val = _1392 & _1402;
    assign _1404 = dir_write_now ? dir_new_val : lvl_new_val;
    assign _1405 = write_any ? _1404 : _35;
    assign _1406 = _115 ? _1407 : _1405;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            sticky_val_q <= _1407;
        else
            sticky_val_q <= _1406;
    end
    assign _35 = sticky_val_q;
    assign _1411 = ~ _39;
    assign _1412 = _1223 & _1411;
    assign _1413 = { _1412,
                     _1412 };
    assign _1414 = { _1413,
                     _1413 };
    assign _1415 = { _1414,
                     _1414 };
    assign _1416 = { _1415,
                     _1415 };
    assign _1417 = { _1416,
                     _1416 };
    assign _1418 = _1417 & _35;
    assign lvl_eff_val = write_any ? lvl_new_val : _1418;
    assign _1423 = lvl_eff_val & _1422;
    assign _1409 = ~ _1201;
    assign _1084 = _1082[31:16];
    assign _1083 = _1082[15:0];
    assign _1085 = { _1083,
                     _1084 };
    assign _1080 = _1078[31:24];
    assign _1079 = _1078[23:0];
    assign _1081 = { _1079,
                     _1080 };
    assign _1076 = _1074[31:28];
    assign _1075 = _1074[27:0];
    assign _1077 = { _1075,
                     _1076 };
    assign _1072 = _1070[31:30];
    assign _1071 = _1070[29:0];
    assign _1073 = { _1071,
                     _1072 };
    assign _1068 = _1066[31:31];
    assign _1067 = _1066[30:0];
    assign _1069 = { _1067,
                     _1068 };
    assign _1065 = _146[16:12];
    assign _1066 = { _372,
                     _1065 };
    assign _1063 = _1058[0:0];
    assign _1070 = _1063 ? _1069 : _1066;
    assign _1062 = _1058[1:1];
    assign _1074 = _1062 ? _1073 : _1070;
    assign _1061 = _1058[2:2];
    assign _1078 = _1061 ? _1077 : _1074;
    assign _1060 = _1058[3:3];
    assign _1082 = _1060 ? _1081 : _1078;
    assign _1059 = _1058[4:4];
    assign _1086 = _1059 ? _1085 : _1082;
    assign ss_val = _1086 & ss_mask;
    assign ss_lvl_val = ss_val & _1409;
    assign lvl_val_out = ss_lvl_val | _1423;
    assign _1378 = { dir_write_now,
                     dir_write_now };
    assign _1379 = { _1378,
                     _1378 };
    assign _1380 = { _1379,
                     _1379 };
    assign _1381 = { _1380,
                     _1380 };
    assign _1382 = { _1381,
                     _1381 };
    assign dir_new_mask = _1382 & pin_mask;
    assign _1425 = _697[43:12];
    assign _37 = _1425;
    assign _1361 = _1359[31:16];
    assign _1360 = _1359[15:0];
    assign _1362 = { _1360,
                     _1361 };
    assign _1357 = _1355[31:24];
    assign _1356 = _1355[23:0];
    assign _1358 = { _1356,
                     _1357 };
    assign _1353 = _1351[31:28];
    assign _1352 = _1351[27:0];
    assign _1354 = { _1352,
                     _1353 };
    assign _1349 = _1347[31:30];
    assign _1348 = _1347[29:0];
    assign _1350 = { _1348,
                     _1349 };
    assign _1345 = _1343[31:31];
    assign _1344 = _1343[30:0];
    assign _1346 = { _1344,
                     _1345 };
    assign _1341 = 6'b000000;
    assign _1342 = _1341 < _1279;
    assign _1339 = 6'b000001;
    assign _1340 = _1339 < _1279;
    assign _1337 = 6'b000010;
    assign _1338 = _1337 < _1279;
    assign _1335 = 6'b000011;
    assign _1336 = _1335 < _1279;
    assign _1333 = 6'b000100;
    assign _1334 = _1333 < _1279;
    assign _1331 = 6'b000101;
    assign _1332 = _1331 < _1279;
    assign _1329 = 6'b000110;
    assign _1330 = _1329 < _1279;
    assign _1327 = 6'b000111;
    assign _1328 = _1327 < _1279;
    assign _1325 = 6'b001000;
    assign _1326 = _1325 < _1279;
    assign _1323 = 6'b001001;
    assign _1324 = _1323 < _1279;
    assign _1321 = 6'b001010;
    assign _1322 = _1321 < _1279;
    assign _1319 = 6'b001011;
    assign _1320 = _1319 < _1279;
    assign _1317 = 6'b001100;
    assign _1318 = _1317 < _1279;
    assign _1315 = 6'b001101;
    assign _1316 = _1315 < _1279;
    assign _1313 = 6'b001110;
    assign _1314 = _1313 < _1279;
    assign _1311 = 6'b001111;
    assign _1312 = _1311 < _1279;
    assign _1309 = 6'b010000;
    assign _1310 = _1309 < _1279;
    assign _1307 = 6'b010001;
    assign _1308 = _1307 < _1279;
    assign _1305 = 6'b010010;
    assign _1306 = _1305 < _1279;
    assign _1303 = 6'b010011;
    assign _1304 = _1303 < _1279;
    assign _1301 = 6'b010100;
    assign _1302 = _1301 < _1279;
    assign _1299 = 6'b010101;
    assign _1300 = _1299 < _1279;
    assign _1297 = 6'b010110;
    assign _1298 = _1297 < _1279;
    assign _1295 = 6'b010111;
    assign _1296 = _1295 < _1279;
    assign _1293 = 6'b011000;
    assign _1294 = _1293 < _1279;
    assign _1291 = 6'b011001;
    assign _1292 = _1291 < _1279;
    assign _1289 = 6'b011010;
    assign _1290 = _1289 < _1279;
    assign _1287 = 6'b011011;
    assign _1288 = _1287 < _1279;
    assign _1285 = 6'b011100;
    assign _1286 = _1285 < _1279;
    assign _1283 = 6'b011101;
    assign _1284 = _1283 < _1279;
    assign _1281 = 6'b011110;
    assign _1282 = _1281 < _1279;
    assign _1277 = _94[28:26];
    assign _1278 = { _929,
                     _1277 };
    assign _1275 = _94[25:20];
    assign _1279 = set_write ? _1278 : _1275;
    assign _1274 = 6'b011111;
    assign _1280 = _1274 < _1279;
    assign _1343 = { _1280,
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
                     _1314,
                     _1316,
                     _1318,
                     _1320,
                     _1322,
                     _1324,
                     _1326,
                     _1328,
                     _1330,
                     _1332,
                     _1334,
                     _1336,
                     _1338,
                     _1340,
                     _1342 };
    assign _1273 = _1238[0:0];
    assign _1347 = _1273 ? _1346 : _1343;
    assign _1272 = _1238[1:1];
    assign _1351 = _1272 ? _1350 : _1347;
    assign _1271 = _1238[2:2];
    assign _1355 = _1271 ? _1354 : _1351;
    assign _1270 = _1238[3:3];
    assign _1359 = _1270 ? _1358 : _1355;
    assign _1237 = _94[9:5];
    assign set_write = set_pins | set_dirs;
    assign _1238 = set_write ? _1237 : _689;
    assign _1269 = _1238[4:4];
    assign pin_mask = _1269 ? _1362 : _1359;
    assign _1431 = pin_mask | _37;
    assign _1426 = { lvl_write_now,
                     lvl_write_now };
    assign _1427 = { _1426,
                     _1426 };
    assign _1428 = { _1427,
                     _1427 };
    assign _1429 = { _1428,
                     _1428 };
    assign _1430 = { _1429,
                     _1429 };
    assign lvl_new_mask = _1430 & _1431;
    assign _1433 = dir_write_now ? dir_new_mask : lvl_new_mask;
    assign _1434 = write_any ? _1433 : _38;
    assign _1435 = _115 ? _1407 : _1434;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            sticky_mask_q <= _1407;
        else
            sticky_mask_q <= _1435;
    end
    assign _38 = sticky_mask_q;
    assign _1438 = write_any ? dir_write_now : _39;
    assign _1439 = _115 ? gnd : _1438;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            sticky_isdir_q <= gnd;
        else
            sticky_isdir_q <= _1439;
    end
    assign _39 = sticky_isdir_q;
    assign _1450 = ~ _39;
    assign _1222 = _68[17:17];
    assign _1223 = _1222 & _84;
    assign _1451 = _1223 & _1450;
    assign _1452 = { _1451,
                     _1451 };
    assign _1453 = { _1452,
                     _1452 };
    assign _1454 = { _1453,
                     _1453 };
    assign _1455 = { _1454,
                     _1454 };
    assign _1456 = { _1455,
                     _1455 };
    assign _1457 = _1456 & _38;
    assign _1218 = _678 == _1015;
    assign set_dirs = _677 & _1218;
    assign _1215 = _424 == _1015;
    assign out_dirs = out_run & _1215;
    assign dir_write_now = out_dirs | set_dirs;
    assign _1211 = _678 == _929;
    assign set_pins = _677 & _1211;
    assign _1207 = _432 == _929;
    assign mov_pins = _431 & _1207;
    assign _1204 = _424 == _929;
    assign out_pins = out_run & _1204;
    assign _1209 = out_pins | mov_pins;
    assign lvl_write_now = _1209 | set_pins;
    assign write_any = lvl_write_now | dir_write_now;
    assign lvl_eff_mask = write_any ? lvl_new_mask : _1457;
    assign _1196 = _68[29:29];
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
    assign _1420 = ~ _1201;
    assign _1187 = _146[11:11];
    assign _1442 = attempt_latch ? stall : _40;
    assign latch_ss_next = clr_latch_scope ? gnd : _1442;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            latch_ss_q <= gnd;
        else
            latch_ss_q <= latch_ss_next;
    end
    assign _40 = latch_ss_q;
    assign _1182 = ~ page_chg;
    assign _1446 = attempt_imem ? stall : imem_ss_base;
    assign imem_ss_next = imem_clr ? gnd : _1446;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            imem_ss_q <= gnd;
        else
            imem_ss_q <= imem_ss_next;
    end
    assign _41 = imem_ss_q;
    assign imem_ss_base = _41 & _1182;
    assign ss_flag = _118 ? _40 : imem_ss_base;
    assign _1185 = ~ ss_flag;
    assign _1186 = attempt & _1185;
    assign ss_apply = _1186 & _1187;
    assign _1189 = { ss_apply,
                     ss_apply };
    assign _1190 = { _1189,
                     _1189 };
    assign _1191 = { _1190,
                     _1190 };
    assign _1192 = { _1191,
                     _1191 };
    assign _1193 = { _1192,
                     _1192 };
    assign _1179 = _1177[31:16];
    assign _1178 = _1177[15:0];
    assign _1180 = { _1178,
                     _1179 };
    assign _1175 = _1173[31:24];
    assign _1174 = _1173[23:0];
    assign _1176 = { _1174,
                     _1175 };
    assign _1171 = _1169[31:28];
    assign _1170 = _1169[27:0];
    assign _1172 = { _1170,
                     _1171 };
    assign _1167 = _1165[31:30];
    assign _1166 = _1165[29:0];
    assign _1168 = { _1166,
                     _1167 };
    assign _1163 = _1161[31:31];
    assign _1162 = _1161[30:0];
    assign _1164 = { _1162,
                     _1163 };
    assign _1160 = _1341 < ss_nbits;
    assign _1158 = _1339 < ss_nbits;
    assign _1156 = _1337 < ss_nbits;
    assign _1154 = _1335 < ss_nbits;
    assign _1152 = _1333 < ss_nbits;
    assign _1150 = _1331 < ss_nbits;
    assign _1148 = _1329 < ss_nbits;
    assign _1146 = _1327 < ss_nbits;
    assign _1144 = _1325 < ss_nbits;
    assign _1142 = _1323 < ss_nbits;
    assign _1140 = _1321 < ss_nbits;
    assign _1138 = _1319 < ss_nbits;
    assign _1136 = _1317 < ss_nbits;
    assign _1134 = _1315 < ss_nbits;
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
    assign _1095 = 5'b00000;
    assign _1096 = { _1095,
                     _144 };
    assign _1094 = { _929,
                     _143 };
    assign ss_nbits = _1094 - _1096;
    assign _1098 = _1274 < ss_nbits;
    assign _1161 = { _1098,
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
                     _1132,
                     _1134,
                     _1136,
                     _1138,
                     _1140,
                     _1142,
                     _1144,
                     _1146,
                     _1148,
                     _1150,
                     _1152,
                     _1154,
                     _1156,
                     _1158,
                     _1160 };
    assign _1091 = _1058[0:0];
    assign _1165 = _1091 ? _1164 : _1161;
    assign _1090 = _1058[1:1];
    assign _1169 = _1090 ? _1168 : _1165;
    assign _1089 = _1058[2:2];
    assign _1173 = _1089 ? _1172 : _1169;
    assign _1088 = _1058[3:3];
    assign _1177 = _1088 ? _1176 : _1173;
    assign _1058 = _94[14:10];
    assign _1087 = _1058[4:4];
    assign _1181 = _1087 ? _1180 : _1177;
    assign ss_mask = _1181 & _1193;
    assign ss_lvl_mask = ss_mask & _1420;
    assign lvl_mask_out = ss_lvl_mask | lvl_eff_mask;
    assign _666 = word[4:0];
    assign _664 = out_data[4:0];
    assign _494 = mov_data[4:0];
    assign _665 = out_pc ? _664 : _494;
    assign pc_target = jmp_taken ? _666 : _665;
    assign _443 = _68[11:7];
    assign _441 = 5'b00001;
    assign _442 = _43 + _441;
    assign _439 = _68[16:12];
    assign _440 = _43 == _439;
    assign pc_adv = _440 ? _443 : _442;
    assign _43 = pc_q;
    assign _437 = ~ stall;
    assign imem_done = attempt_imem & _437;
    assign _445 = imem_done ? pc_adv : _43;
    assign _434 = _432 == _1012;
    assign mov_pc = _431 & _434;
    assign _426 = _424 == _1012;
    assign out_pc = out_run & _426;
    assign _419 = _88 < _179;
    assign _417 = in_sel_0[31:31];
    assign _416 = in_sel_0[30:30];
    assign _415 = in_sel_0[29:29];
    assign _414 = in_sel_0[28:28];
    assign _413 = in_sel_0[27:27];
    assign _412 = in_sel_0[26:26];
    assign _411 = in_sel_0[25:25];
    assign _410 = in_sel_0[24:24];
    assign _409 = in_sel_0[23:23];
    assign _408 = in_sel_0[22:22];
    assign _407 = in_sel_0[21:21];
    assign _406 = in_sel_0[20:20];
    assign _405 = in_sel_0[19:19];
    assign _404 = in_sel_0[18:18];
    assign _403 = in_sel_0[17:17];
    assign _402 = in_sel_0[16:16];
    assign _401 = in_sel_0[15:15];
    assign _400 = in_sel_0[14:14];
    assign _399 = in_sel_0[13:13];
    assign _398 = in_sel_0[12:12];
    assign _397 = in_sel_0[11:11];
    assign _396 = in_sel_0[10:10];
    assign _395 = in_sel_0[9:9];
    assign _394 = in_sel_0[8:8];
    assign _393 = in_sel_0[7:7];
    assign _392 = in_sel_0[6:6];
    assign _391 = in_sel_0[5:5];
    assign _390 = in_sel_0[4:4];
    assign _389 = in_sel_0[3:3];
    assign _388 = in_sel_0[2:2];
    assign _387 = in_sel_0[1:1];
    assign _386 = in_sel_0[0:0];
    assign _385 = _68[28:24];
    always @* begin
        case (_385)
        0:
            _418 <= _386;
        1:
            _418 <= _387;
        2:
            _418 <= _388;
        3:
            _418 <= _389;
        4:
            _418 <= _390;
        5:
            _418 <= _391;
        6:
            _418 <= _392;
        7:
            _418 <= _393;
        8:
            _418 <= _394;
        9:
            _418 <= _395;
        10:
            _418 <= _396;
        11:
            _418 <= _397;
        12:
            _418 <= _398;
        13:
            _418 <= _399;
        14:
            _418 <= _400;
        15:
            _418 <= _401;
        16:
            _418 <= _402;
        17:
            _418 <= _403;
        18:
            _418 <= _404;
        19:
            _418 <= _405;
        20:
            _418 <= _406;
        21:
            _418 <= _407;
        22:
            _418 <= _408;
        23:
            _418 <= _409;
        24:
            _418 <= _410;
        25:
            _418 <= _411;
        26:
            _418 <= _412;
        27:
            _418 <= _413;
        28:
            _418 <= _414;
        29:
            _418 <= _415;
        30:
            _418 <= _416;
        default:
            _418 <= _417;
        endcase
    end
    assign _383 = _71 == _70;
    assign _384 = ~ _383;
    assign _382 = ~ _381;
    assign _381 = _70 == _1407;
    assign _379 = ~ _378;
    assign _378 = _71 == _1407;
    always @* begin
        case (_376)
        0:
            jmp_cond_val <= vdd;
        1:
            jmp_cond_val <= _378;
        2:
            jmp_cond_val <= _379;
        3:
            jmp_cond_val <= _381;
        4:
            jmp_cond_val <= _382;
        5:
            jmp_cond_val <= _384;
        6:
            jmp_cond_val <= _418;
        default:
            jmp_cond_val <= _419;
        endcase
    end
    assign _374 = _146[1:1];
    assign _122 = ~ _44;
    assign _123 = _118 & _122;
    assign _133 = _123 & tick_en;
    assign _136 = _133 & delay_zero;
    assign _1460 = exec_set ? gnd : _44;
    assign latch_forced_next = _117 ? vdd : _1460;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            latch_forced_q <= gnd;
        else
            latch_forced_q <= latch_forced_next;
    end
    assign _44 = latch_forced_q;
    assign _1464 = attempt_latch ? irq_stall : _45;
    assign _973 = _115 | _117;
    assign clr_latch_scope = _973 | exec_set;
    assign latch_irqw_next = clr_latch_scope ? gnd : _1464;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            latch_irqw_q <= gnd;
        else
            latch_irqw_q <= latch_irqw_next;
    end
    assign _45 = latch_irqw_q;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            page_prev_q <= gnd;
        else
            page_prev_q <= _48;
    end
    assign _46 = page_prev_q;
    assign _48 = page;
    assign page_chg = _48 ^ _46;
    assign _358 = ~ page_chg;
    assign _1484 = _49 - _441;
    assign _1479 = _146[21:17];
    assign exec_form = out_exec | mov_exec;
    assign _1481 = exec_form ? _1095 : _1479;
    assign _1476 = ~ forced_act;
    assign _1474 = ~ stall;
    assign complete = attempt & _1474;
    assign _1477 = complete & _1476;
    assign _1482 = _1477 ? _1481 : _49;
    assign _1472 = ~ delay_zero;
    assign _1470 = ~ forced_act;
    assign _1471 = tick_en & _1470;
    assign dec_now = _1471 & _1472;
    assign delay_next = dec_now ? _1484 : _1482;
    assign _1487 = _115 ? _1095 : delay_next;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            delay_q <= _1095;
        else
            delay_q <= _1487;
    end
    assign _49 = delay_q;
    assign delay_zero = _49 == _1095;
    assign _138 = ~ _118;
    assign _139 = _138 & tick_en;
    assign attempt_imem = _139 & delay_zero;
    assign _1491 = attempt_imem ? irq_stall : imem_irqw_base;
    assign _51 = imem_abandon;
    assign pc_write_latch = latch_done & pc_write_now;
    assign _943 = _115 | pc_write_latch;
    assign imem_clr = _943 | _51;
    assign imem_irqw_next = imem_clr ? gnd : _1491;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            imem_irqw_q <= gnd;
        else
            imem_irqw_q <= imem_irqw_next;
    end
    assign _52 = imem_irqw_q;
    assign imem_irqw_base = _52 & _358;
    assign irq_state = _118 ? _45 : imem_irqw_base;
    assign _361 = ~ irq_state;
    assign _362 = _361 | flag_val;
    assign _355 = word[5:5];
    assign _352 = word[6:6];
    assign _353 = ~ _352;
    assign _350 = _146[8:8];
    assign _349 = attempt & ok;
    assign _351 = _349 & _350;
    assign irq_set_form = _351 & _353;
    assign irqw_form = irq_set_form & _355;
    assign irq_stall = irqw_form & _362;
    assign _344 = word[7:7];
    assign _341 = _54[7:7];
    assign _340 = _54[6:6];
    assign _339 = _54[5:5];
    assign _338 = _54[4:4];
    assign _337 = _54[3:3];
    assign _336 = _54[2:2];
    assign _335 = _54[1:1];
    assign _54 = irq_q;
    assign _334 = _54[0:0];
    assign _56 = sm_num;
    assign _330 = _328[1:0];
    assign _331 = _330 + _56;
    assign _329 = _328[2:2];
    assign _332 = { _329,
                    _331 };
    assign _328 = word[2:0];
    assign _327 = word[4:4];
    assign flag_idx = _327 ? _332 : _328;
    always @* begin
        case (flag_idx)
        0:
            flag_val <= _334;
        1:
            flag_val <= _335;
        2:
            flag_val <= _336;
        3:
            flag_val <= _337;
        4:
            flag_val <= _338;
        5:
            flag_val <= _339;
        6:
            flag_val <= _340;
        default:
            flag_val <= _341;
        endcase
    end
    assign _325 = _293[31:31];
    assign _324 = _293[30:30];
    assign _323 = _293[29:29];
    assign _322 = _293[28:28];
    assign _321 = _293[27:27];
    assign _320 = _293[26:26];
    assign _319 = _293[25:25];
    assign _318 = _293[24:24];
    assign _317 = _293[23:23];
    assign _316 = _293[22:22];
    assign _315 = _293[21:21];
    assign _314 = _293[20:20];
    assign _313 = _293[19:19];
    assign _312 = _293[18:18];
    assign _311 = _293[17:17];
    assign _310 = _293[16:16];
    assign _309 = _293[15:15];
    assign _308 = _293[14:14];
    assign _307 = _293[13:13];
    assign _306 = _293[12:12];
    assign _305 = _293[11:11];
    assign _304 = _293[10:10];
    assign _303 = _293[9:9];
    assign _302 = _293[8:8];
    assign _301 = _293[7:7];
    assign _300 = _293[6:6];
    assign _299 = _293[5:5];
    assign _298 = _293[4:4];
    assign _297 = _293[3:3];
    assign _296 = _293[2:2];
    assign _295 = _293[1:1];
    assign _294 = _293[0:0];
    always @* begin
        case (_232)
        0:
            _326 <= _294;
        1:
            _326 <= _295;
        2:
            _326 <= _296;
        3:
            _326 <= _297;
        4:
            _326 <= _298;
        5:
            _326 <= _299;
        6:
            _326 <= _300;
        7:
            _326 <= _301;
        8:
            _326 <= _302;
        9:
            _326 <= _303;
        10:
            _326 <= _304;
        11:
            _326 <= _305;
        12:
            _326 <= _306;
        13:
            _326 <= _307;
        14:
            _326 <= _308;
        15:
            _326 <= _309;
        16:
            _326 <= _310;
        17:
            _326 <= _311;
        18:
            _326 <= _312;
        19:
            _326 <= _313;
        20:
            _326 <= _314;
        21:
            _326 <= _315;
        22:
            _326 <= _316;
        23:
            _326 <= _317;
        24:
            _326 <= _318;
        25:
            _326 <= _319;
        26:
            _326 <= _320;
        27:
            _326 <= _321;
        28:
            _326 <= _322;
        29:
            _326 <= _323;
        30:
            _326 <= _324;
        default:
            _326 <= _325;
        endcase
    end
    assign _266 = in_sel_0[31:31];
    assign _265 = in_sel_0[30:30];
    assign _264 = in_sel_0[29:29];
    assign _263 = in_sel_0[28:28];
    assign _262 = in_sel_0[27:27];
    assign _261 = in_sel_0[26:26];
    assign _260 = in_sel_0[25:25];
    assign _259 = in_sel_0[24:24];
    assign _258 = in_sel_0[23:23];
    assign _257 = in_sel_0[22:22];
    assign _256 = in_sel_0[21:21];
    assign _255 = in_sel_0[20:20];
    assign _254 = in_sel_0[19:19];
    assign _253 = in_sel_0[18:18];
    assign _252 = in_sel_0[17:17];
    assign _251 = in_sel_0[16:16];
    assign _250 = in_sel_0[15:15];
    assign _249 = in_sel_0[14:14];
    assign _248 = in_sel_0[13:13];
    assign _247 = in_sel_0[12:12];
    assign _246 = in_sel_0[11:11];
    assign _245 = in_sel_0[10:10];
    assign _244 = in_sel_0[9:9];
    assign _243 = in_sel_0[8:8];
    assign _242 = in_sel_0[7:7];
    assign _241 = in_sel_0[6:6];
    assign _240 = in_sel_0[5:5];
    assign _239 = in_sel_0[4:4];
    assign _238 = in_sel_0[3:3];
    assign _237 = in_sel_0[2:2];
    assign _236 = in_sel_0[1:1];
    assign _235 = in_sel_0[0:0];
    assign _232 = word[4:0];
    always @* begin
        case (_232)
        0:
            _267 <= _235;
        1:
            _267 <= _236;
        2:
            _267 <= _237;
        3:
            _267 <= _238;
        4:
            _267 <= _239;
        5:
            _267 <= _240;
        6:
            _267 <= _241;
        7:
            _267 <= _242;
        8:
            _267 <= _243;
        9:
            _267 <= _244;
        10:
            _267 <= _245;
        11:
            _267 <= _246;
        12:
            _267 <= _247;
        13:
            _267 <= _248;
        14:
            _267 <= _249;
        15:
            _267 <= _250;
        16:
            _267 <= _251;
        17:
            _267 <= _252;
        18:
            _267 <= _253;
        19:
            _267 <= _254;
        20:
            _267 <= _255;
        21:
            _267 <= _256;
        22:
            _267 <= _257;
        23:
            _267 <= _258;
        24:
            _267 <= _259;
        25:
            _267 <= _260;
        26:
            _267 <= _261;
        27:
            _267 <= _262;
        28:
            _267 <= _263;
        29:
            _267 <= _264;
        30:
            _267 <= _265;
        default:
            _267 <= _266;
        endcase
    end
    assign _231 = word[6:5];
    always @* begin
        case (_231)
        0:
            wait_bit <= _267;
        1:
            wait_bit <= _326;
        2:
            wait_bit <= flag_val;
        default:
            wait_bit <= vdd;
        endcase
    end
    assign wait_cond = wait_bit == _344;
    assign _346 = ~ wait_cond;
    assign _229 = _146[2:2];
    assign _228 = attempt & ok;
    assign _230 = _228 & _229;
    assign wait_stall = _230 & _346;
    assign _186 = pull_try & _86;
    assign pull_stall = _186 & _187;
    assign _164 = push_try & _163;
    assign push_stall = _164 & _90;
    assign _189 = push_stall | pull_stall;
    assign _216 = _189 | in_stall;
    assign _217 = _216 | lcu_short;
    assign _227 = _217 | out_hit;
    assign _348 = _227 | wait_stall;
    assign stall = _348 | irq_stall;
    assign _940 = ~ stall;
    assign latch_done = attempt_latch & _940;
    assign _1534 = latch_done ? gnd : _118;
    assign _975 = _424 == _1006;
    assign _422 = ~ out_hit;
    assign _219 = _146[4:4];
    assign _144 = _68[30:30];
    assign _143 = _94[31:29];
    assign _58 = instr_data;
    assign _1527 = mov_data[15:0];
    assign _662 = _108 & _571;
    assign _659 = _627[31:31];
    assign _658 = _627[30:30];
    assign _657 = _627[29:29];
    assign _656 = _627[28:28];
    assign _655 = _627[27:27];
    assign _654 = _627[26:26];
    assign _653 = _627[25:25];
    assign _652 = _627[24:24];
    assign _651 = _627[23:23];
    assign _650 = _627[22:22];
    assign _649 = _627[21:21];
    assign _648 = _627[20:20];
    assign _647 = _627[19:19];
    assign _646 = _627[18:18];
    assign _645 = _627[17:17];
    assign _644 = _627[16:16];
    assign _643 = _627[15:15];
    assign _642 = _627[14:14];
    assign _641 = _627[13:13];
    assign _640 = _627[12:12];
    assign _639 = _627[11:11];
    assign _638 = _627[10:10];
    assign _637 = _627[9:9];
    assign _636 = _627[8:8];
    assign _635 = _627[7:7];
    assign _634 = _627[6:6];
    assign _633 = _627[5:5];
    assign _632 = _627[4:4];
    assign _631 = _627[3:3];
    assign _630 = _627[2:2];
    assign _629 = _627[1:1];
    assign _628 = _627[0:0];
    assign _660 = { _628,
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
                    _647,
                    _648,
                    _649,
                    _650,
                    _651,
                    _652,
                    _653,
                    _654,
                    _655,
                    _656,
                    _657,
                    _658,
                    _659 };
    assign _624 = _622[31:16];
    assign _625 = { _673,
                    _624 };
    assign _620 = _618[31:8];
    assign _619 = 8'b00000000;
    assign _621 = { _619,
                    _620 };
    assign _616 = _614[31:4];
    assign _617 = { _971,
                    _616 };
    assign _612 = _610[31:2];
    assign _613 = { _931,
                    _612 };
    assign _608 = _606[31:1];
    assign _609 = { _368,
                    _608 };
    assign _604 = in_data[31:31];
    assign _603 = in_data[30:30];
    assign _602 = in_data[29:29];
    assign _601 = in_data[28:28];
    assign _600 = in_data[27:27];
    assign _599 = in_data[26:26];
    assign _598 = in_data[25:25];
    assign _597 = in_data[24:24];
    assign _596 = in_data[23:23];
    assign _595 = in_data[22:22];
    assign _594 = in_data[21:21];
    assign _593 = in_data[20:20];
    assign _592 = in_data[19:19];
    assign _591 = in_data[18:18];
    assign _590 = in_data[17:17];
    assign _589 = in_data[16:16];
    assign _588 = in_data[15:15];
    assign _587 = in_data[14:14];
    assign _586 = in_data[13:13];
    assign _585 = in_data[12:12];
    assign _584 = in_data[11:11];
    assign _583 = in_data[10:10];
    assign _582 = in_data[9:9];
    assign _581 = in_data[8:8];
    assign _580 = in_data[7:7];
    assign _579 = in_data[6:6];
    assign _578 = in_data[5:5];
    assign _577 = in_data[4:4];
    assign _576 = in_data[3:3];
    assign _575 = in_data[2:2];
    assign _574 = in_data[1:1];
    assign _573 = in_data[0:0];
    assign _605 = { _573,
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
                    _592,
                    _593,
                    _594,
                    _595,
                    _596,
                    _597,
                    _598,
                    _599,
                    _600,
                    _601,
                    _602,
                    _603,
                    _604 };
    assign _60 = tx_head;
    assign _491 = mov_src_val[31:31];
    assign _490 = mov_src_val[30:30];
    assign _489 = mov_src_val[29:29];
    assign _488 = mov_src_val[28:28];
    assign _487 = mov_src_val[27:27];
    assign _486 = mov_src_val[26:26];
    assign _485 = mov_src_val[25:25];
    assign _484 = mov_src_val[24:24];
    assign _483 = mov_src_val[23:23];
    assign _482 = mov_src_val[22:22];
    assign _481 = mov_src_val[21:21];
    assign _480 = mov_src_val[20:20];
    assign _479 = mov_src_val[19:19];
    assign _478 = mov_src_val[18:18];
    assign _477 = mov_src_val[17:17];
    assign _476 = mov_src_val[16:16];
    assign _475 = mov_src_val[15:15];
    assign _474 = mov_src_val[14:14];
    assign _473 = mov_src_val[13:13];
    assign _472 = mov_src_val[12:12];
    assign _471 = mov_src_val[11:11];
    assign _470 = mov_src_val[10:10];
    assign _469 = mov_src_val[9:9];
    assign _468 = mov_src_val[8:8];
    assign _467 = mov_src_val[7:7];
    assign _466 = mov_src_val[6:6];
    assign _465 = mov_src_val[5:5];
    assign _464 = mov_src_val[4:4];
    assign _463 = mov_src_val[3:3];
    assign _462 = mov_src_val[2:2];
    assign _461 = mov_src_val[1:1];
    assign _460 = mov_src_val[0:0];
    assign _492 = { _460,
                    _461,
                    _462,
                    _463,
                    _464,
                    _465,
                    _466,
                    _467,
                    _468,
                    _469,
                    _470,
                    _471,
                    _472,
                    _473,
                    _474,
                    _475,
                    _476,
                    _477,
                    _478,
                    _479,
                    _480,
                    _481,
                    _482,
                    _483,
                    _484,
                    _485,
                    _486,
                    _487,
                    _488,
                    _489,
                    _490,
                    _491 };
    assign _459 = ~ mov_src_val;
    assign _570 = _1341 < _202;
    assign _568 = _1339 < _202;
    assign _566 = _1337 < _202;
    assign _564 = _1335 < _202;
    assign _562 = _1333 < _202;
    assign _560 = _1331 < _202;
    assign _558 = _1329 < _202;
    assign _556 = _1327 < _202;
    assign _554 = _1325 < _202;
    assign _552 = _1323 < _202;
    assign _550 = _1321 < _202;
    assign _548 = _1319 < _202;
    assign _546 = _1317 < _202;
    assign _544 = _1315 < _202;
    assign _542 = _1313 < _202;
    assign _540 = _1311 < _202;
    assign _538 = _1309 < _202;
    assign _536 = _1307 < _202;
    assign _534 = _1305 < _202;
    assign _532 = _1303 < _202;
    assign _530 = _1301 < _202;
    assign _528 = _1299 < _202;
    assign _526 = _1297 < _202;
    assign _524 = _1295 < _202;
    assign _522 = _1293 < _202;
    assign _520 = _1291 < _202;
    assign _518 = _1289 < _202;
    assign _516 = _1287 < _202;
    assign _514 = _1285 < _202;
    assign _512 = _1283 < _202;
    assign _510 = _1281 < _202;
    assign _508 = _1274 < _202;
    assign _571 = { _508,
                    _510,
                    _512,
                    _514,
                    _516,
                    _518,
                    _520,
                    _522,
                    _524,
                    _526,
                    _528,
                    _530,
                    _532,
                    _534,
                    _536,
                    _538,
                    _540,
                    _542,
                    _544,
                    _546,
                    _548,
                    _550,
                    _552,
                    _554,
                    _556,
                    _558,
                    _560,
                    _562,
                    _564,
                    _566,
                    _568,
                    _570 };
    assign _1495 = _697[75:44];
    assign _61 = _1495;
    always @* begin
        case (_193)
        0:
            _506 <= _293;
        1:
            _506 <= _71;
        2:
            _506 <= _70;
        3:
            _506 <= _1407;
        4:
            _506 <= _61;
        5:
            _506 <= _1407;
        6:
            _506 <= _62;
        default:
            _506 <= _108;
        endcase
    end
    assign in_data = _506 & _571;
    assign _862 = _695 ? shift_b_out : in_data;
    assign _859 = _827[31:31];
    assign _858 = _827[30:30];
    assign _857 = _827[29:29];
    assign _856 = _827[28:28];
    assign _855 = _827[27:27];
    assign _854 = _827[26:26];
    assign _853 = _827[25:25];
    assign _852 = _827[24:24];
    assign _851 = _827[23:23];
    assign _850 = _827[22:22];
    assign _849 = _827[21:21];
    assign _848 = _827[20:20];
    assign _847 = _827[19:19];
    assign _846 = _827[18:18];
    assign _845 = _827[17:17];
    assign _844 = _827[16:16];
    assign _843 = _827[15:15];
    assign _842 = _827[14:14];
    assign _841 = _827[13:13];
    assign _840 = _827[12:12];
    assign _839 = _827[11:11];
    assign _838 = _827[10:10];
    assign _837 = _827[9:9];
    assign _836 = _827[8:8];
    assign _835 = _827[7:7];
    assign _834 = _827[6:6];
    assign _833 = _827[5:5];
    assign _832 = _827[4:4];
    assign _831 = _827[3:3];
    assign _830 = _827[2:2];
    assign _829 = _827[1:1];
    assign _828 = _827[0:0];
    assign _860 = { _828,
                    _829,
                    _830,
                    _831,
                    _832,
                    _833,
                    _834,
                    _835,
                    _836,
                    _837,
                    _838,
                    _839,
                    _840,
                    _841,
                    _842,
                    _843,
                    _844,
                    _845,
                    _846,
                    _847,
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
                    _859 };
    assign _824 = _822[31:16];
    assign _825 = { _673,
                    _824 };
    assign _820 = _818[31:8];
    assign _821 = { _619,
                    _820 };
    assign _816 = _814[31:4];
    assign _817 = { _971,
                    _816 };
    assign _812 = _810[31:2];
    assign _813 = { _931,
                    _812 };
    assign _808 = _806[31:1];
    assign _809 = { _368,
                    _808 };
    assign _804 = _772[31:31];
    assign _803 = _772[30:30];
    assign _802 = _772[29:29];
    assign _801 = _772[28:28];
    assign _800 = _772[27:27];
    assign _799 = _772[26:26];
    assign _798 = _772[25:25];
    assign _797 = _772[24:24];
    assign _796 = _772[23:23];
    assign _795 = _772[22:22];
    assign _794 = _772[21:21];
    assign _793 = _772[20:20];
    assign _792 = _772[19:19];
    assign _791 = _772[18:18];
    assign _790 = _772[17:17];
    assign _789 = _772[16:16];
    assign _788 = _772[15:15];
    assign _787 = _772[14:14];
    assign _786 = _772[13:13];
    assign _785 = _772[12:12];
    assign _784 = _772[11:11];
    assign _783 = _772[10:10];
    assign _782 = _772[9:9];
    assign _781 = _772[8:8];
    assign _780 = _772[7:7];
    assign _779 = _772[6:6];
    assign _778 = _772[5:5];
    assign _777 = _772[4:4];
    assign _776 = _772[3:3];
    assign _775 = _772[2:2];
    assign _774 = _772[1:1];
    assign _773 = _772[0:0];
    assign _805 = { _773,
                    _774,
                    _775,
                    _776,
                    _777,
                    _778,
                    _779,
                    _780,
                    _781,
                    _782,
                    _783,
                    _784,
                    _785,
                    _786,
                    _787,
                    _788,
                    _789,
                    _790,
                    _791,
                    _792,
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
                    _804 };
    assign _772 = _191 ? _62 : _108;
    assign _806 = shift_a_left ? _805 : _772;
    assign _771 = _766[0:0];
    assign _810 = _771 ? _809 : _806;
    assign _770 = _766[1:1];
    assign _814 = _770 ? _813 : _810;
    assign _769 = _766[2:2];
    assign _818 = _769 ? _817 : _814;
    assign _768 = _766[3:3];
    assign _822 = _768 ? _821 : _818;
    assign _766 = _202[4:0];
    assign _767 = _766[4:4];
    assign _826 = _767 ? _825 : _822;
    assign _764 = 6'b100000;
    assign _765 = _202 == _764;
    assign _827 = _765 ? _1407 : _826;
    assign _762 = ~ _695;
    assign _761 = ~ _495;
    assign shift_a_left = _191 ? _762 : _761;
    assign osr_shifted = shift_a_left ? _860 : _827;
    assign isr_new_in = osr_shifted | _862;
    assign _864 = in_shift ? isr_new_in : _62;
    assign _758 = in_push | push_clr;
    assign _865 = _758 ? _1407 : _864;
    assign _866 = out_isr ? out_data : _865;
    assign isr_next = mov_isr ? mov_data : _866;
    assign _869 = _115 ? _1407 : isr_next;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            isr_q <= _1407;
        else
            isr_q <= _869;
    end
    assign _62 = isr_q;
    assign _64 = rx_level;
    assign _451 = _64 < _449;
    assign _449 = _68[3:0];
    assign _66 = tx_level;
    assign _450 = _66 < _449;
    assign _68 = execctrl;
    assign _448 = _68[4:4];
    assign status_bit = _448 ? _451 : _450;
    assign _453 = { status_bit,
                    status_bit };
    assign _454 = { _453,
                    _453 };
    assign _455 = { _454,
                    _454 };
    assign _456 = { _455,
                    _455 };
    assign _457 = { _456,
                    _456 };
    assign _1496 = _697[108:77];
    assign _69 = _1496;
    assign _738 = 32'b00000000000000000000000000000001;
    assign _739 = _70 - _738;
    assign _733 = _678 == _1021;
    assign set_y = _677 & _733;
    assign _735 = set_y ? _714 : _70;
    assign _730 = _424 == _1021;
    assign out_y = out_run & _730;
    assign _736 = out_y ? out_data : _735;
    assign _727 = _432 == _1021;
    assign mov_y = _431 & _727;
    assign _737 = mov_y ? mov_data : _736;
    assign _724 = _376 == _1015;
    assign y_dec = _375 & _724;
    assign y_next = y_dec ? _739 : _737;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            y_q <= _1407;
        else
            y_q <= y_next;
    end
    assign _70 = y_q;
    assign _719 = _71 - _738;
    assign _714 = { _372,
                    _682 };
    assign _711 = _678 == _1024;
    assign set_x = _677 & _711;
    assign _715 = set_x ? _714 : _71;
    assign _708 = _424 == _1024;
    assign out_x = out_run & _708;
    assign _716 = out_x ? out_data : _715;
    assign _705 = _432 == _1024;
    assign mov_x = _431 & _705;
    assign _717 = mov_x ? mov_data : _716;
    assign _376 = word[7:5];
    assign _702 = _376 == _1021;
    assign x_dec = _375 & _702;
    assign x_next = x_dec ? _719 : _717;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            x_q <= _1407;
        else
            x_q <= x_next;
    end
    assign _71 = x_q;
    assign _291 = _289[31:16];
    assign _290 = _289[15:0];
    assign _292 = { _290,
                    _291 };
    assign _287 = _285[31:8];
    assign _286 = _285[7:0];
    assign _288 = { _286,
                    _287 };
    assign _283 = _281[31:4];
    assign _282 = _281[3:0];
    assign _284 = { _282,
                    _283 };
    assign _279 = _277[31:2];
    assign _278 = _277[1:0];
    assign _280 = { _278,
                    _279 };
    assign _275 = in_sel_0[31:1];
    assign _274 = in_sel_0[0:0];
    assign _276 = { _274,
                    _275 };
    assign _233 = _96[23:0];
    assign _1497 = _697[7:0];
    assign _72 = _1497;
    assign in_sel_0 = { _72,
                        _233 };
    assign _273 = _268[0:0];
    assign _277 = _273 ? _276 : in_sel_0;
    assign _272 = _268[1:1];
    assign _281 = _272 ? _280 : _277;
    assign _271 = _268[2:2];
    assign _285 = _271 ? _284 : _281;
    assign _270 = _268[3:3];
    assign _289 = _270 ? _288 : _285;
    assign _268 = _94[19:15];
    assign _269 = _268[4:4];
    assign _293 = _269 ? _292 : _289;
    assign _447 = word[2:0];
    always @* begin
        case (_447)
        0:
            mov_src_val <= _293;
        1:
            mov_src_val <= _71;
        2:
            mov_src_val <= _70;
        3:
            mov_src_val <= _1407;
        4:
            mov_src_val <= _69;
        5:
            mov_src_val <= _457;
        6:
            mov_src_val <= _62;
        default:
            mov_src_val <= _108;
        endcase
    end
    assign _446 = word[4:3];
    always @* begin
        case (_446)
        0:
            mov_data <= mov_src_val;
        1:
            mov_data <= _459;
        2:
            mov_data <= _492;
        default:
            mov_data <= mov_src_val;
        endcase
    end
    assign _918 = mov_osr ? mov_data : _108;
    assign _919 = pull_nb_empty ? _71 : _918;
    assign _920 = out_shift ? osr_shifted : _919;
    assign _887 = ~ _86;
    assign _881 = _877[5:0];
    assign _878 = 7'b0100000;
    assign _876 = { gnd,
                    _202 };
    assign _1505 = out_refill_after ? _1341 : osr_cnt_after;
    assign _915 = ~ mov_osr;
    assign _910 = ~ pull_clr;
    assign _904 = ~ _86;
    assign _901 = _88 < _179;
    assign _902 = ~ _901;
    assign _898 = ~ _220;
    assign _899 = _898 | _87;
    assign _896 = ~ forced_act;
    assign _74 = step;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            step_q <= gnd;
        else
            step_q <= _74;
    end
    assign _76 = clkdiv_restart;
    assign _78 = clkdiv_frac;
    assign _80 = clkdiv_int;
    clkdiv_dbg
        clkdiv_dbg
        ( .clk(_106),
          .rst_n(_104),
          .int_(_80),
          .frac(_78),
          .restart(_76),
          .phase(_125[25:1]),
          .tick(_125[0:0]) );
    assign _126 = _125[0:0];
    assign _82 = halt;
    assign tick = _82 ? step_q : _126;
    assign _84 = enable;
    assign tick_en = _84 & tick;
    assign _895 = _169 & tick_en;
    assign _897 = _895 & _896;
    assign _900 = _897 & _899;
    assign _903 = _900 & _902;
    assign _905 = _903 & _904;
    assign _911 = _905 & _910;
    assign tx_pop_refill = _911 & _915;
    assign _913 = _432 == _1006;
    assign mov_osr = _431 & _913;
    assign _187 = word[5:5];
    assign _907 = ~ _187;
    assign _906 = pull_try & _86;
    assign pull_nb_empty = _906 & _907;
    assign _892 = ~ _86;
    assign _180 = _88 < _179;
    assign _173 = word[6:6];
    assign _181 = _173 & _180;
    assign _171 = _88 == _1341;
    assign _172 = _169 & _171;
    assign _182 = _172 | _181;
    assign pull_noop = _168 & _182;
    assign _184 = ~ pull_noop;
    assign _167 = _146[6:6];
    assign _166 = attempt & ok;
    assign _168 = _166 & _167;
    assign pull_try = _168 & _184;
    assign pull_data = pull_try & _892;
    assign pull_clr = pull_data | pull_nb_empty;
    assign _86 = tx_empty;
    assign _889 = ~ _86;
    assign _1498 = _697[8:8];
    assign _87 = _1498;
    assign _225 = ~ _87;
    assign _177 = { gnd,
                    _174 };
    assign _174 = _110[29:25];
    assign _176 = _174 == _1095;
    assign _179 = _176 ? _764 : _177;
    assign _221 = _88 < _179;
    assign _222 = ~ _221;
    assign autopull_hit = _169 & _222;
    assign _224 = _220 & autopull_hit;
    assign out_hit = _224 & _225;
    assign out_refill_stall = out_hit & _889;
    assign _1499 = out_refill_stall | pull_clr;
    assign _1500 = _1499 | mov_osr;
    assign _1501 = _1500 | tx_pop_refill;
    assign _1503 = _1501 ? _1341 : _88;
    assign osr_cnt_next = out_shift ? _1505 : _1503;
    assign _1508 = _115 ? _764 : osr_cnt_next;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            osr_cnt_q <= _764;
        else
            osr_cnt_q <= _1508;
    end
    assign _88 = osr_cnt_q;
    assign _875 = { gnd,
                    _88 };
    assign _877 = _875 + _876;
    assign _879 = _877 < _878;
    assign _880 = ~ _879;
    assign osr_cnt_after = _880 ? _764 : _881;
    assign _884 = osr_cnt_after < _179;
    assign _885 = ~ _884;
    assign _169 = _110[17:17];
    assign _695 = _110[18:18];
    assign _208 = _204[5:0];
    assign _203 = { gnd,
                    _202 };
    assign vdd = 1'b1;
    assign _759 = ~ in_thr_hit;
    assign in_shift = in_now & _759;
    assign _1513 = in_shift ? isr_cnt_new : _91;
    assign _755 = ~ _90;
    assign push_fire = push_try & _755;
    assign _163 = word[5:5];
    assign _752 = ~ _163;
    assign _156 = { gnd,
                    _153 };
    assign _153 = _110[24:20];
    assign _155 = _153 == _1095;
    assign _158 = _155 ? _764 : _156;
    assign _159 = _91 < _158;
    assign _151 = word[6:6];
    assign _152 = _150 & _151;
    assign push_noop = _152 & _159;
    assign _161 = ~ push_noop;
    assign _149 = _146[5:5];
    assign _148 = attempt & ok;
    assign _150 = _148 & _149;
    assign push_try = _150 & _161;
    assign _753 = push_try & _752;
    assign push_drop = _753 & _90;
    assign push_clr = push_drop | push_fire;
    assign _90 = rx_full;
    assign _750 = ~ _90;
    assign _749 = in_now & in_thr_hit;
    assign in_push = _749 & _750;
    assign _1512 = in_push | push_clr;
    assign _1515 = _1512 ? _1341 : _1513;
    assign _747 = _424 == _1009;
    assign out_isr = out_run & _747;
    assign _1516 = out_isr ? _202 : _1515;
    assign _744 = _432 == _1009;
    assign mov_isr = _431 & _744;
    assign isr_cnt_next = mov_isr ? _1341 : _1516;
    assign _1520 = _115 ? _1341 : isr_cnt_next;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            isr_cnt_q <= _1341;
        else
            isr_cnt_q <= _1520;
    end
    assign _91 = isr_cnt_q;
    assign gnd = 1'b0;
    assign _201 = { gnd,
                    _91 };
    assign _204 = _201 + _203;
    assign _206 = _204 < _878;
    assign _207 = ~ _206;
    assign isr_cnt_new = _207 ? _764 : _208;
    assign _211 = isr_cnt_new < _158;
    assign _212 = ~ _211;
    assign _200 = _110[16:16];
    assign in_thr_hit = _200 & _212;
    assign _198 = ~ lcu_short;
    assign in_now = _192 & _198;
    assign _214 = in_now & in_thr_hit;
    assign in_stall = _214 & _90;
    assign _693 = ~ in_stall;
    assign _1524 = _697[76:76];
    assign _92 = _1524;
    assign lcu_short = in_lcu & _92;
    assign _691 = ~ lcu_short;
    assign _193 = word[7:5];
    assign _195 = _193 == _1015;
    assign _190 = attempt & ok;
    assign _192 = _190 & _191;
    assign in_lcu = _192 & _195;
    assign _692 = in_lcu & _691;
    assign in_fire = _692 & _693;
    assign _690 = out_data[0:0];
    assign _94 = pinctrl;
    assign _689 = _94[4:0];
    assign _687 = _202 == _1339;
    assign _424 = word[7:5];
    assign _684 = _424 == _929;
    assign _685 = _220 & _684;
    assign out_pins1 = _685 & _687;
    assign _682 = word[4:0];
    assign _678 = word[7:5];
    assign _680 = _678 == _1018;
    assign _676 = _146[9:9];
    assign _675 = attempt & ok;
    assign _677 = _675 & _676;
    assign set_lcu_fire = _677 & _680;
    assign _96 = in_sel;
    assign _98 = lcu_wdata;
    assign _100 = lcu_reg;
    assign _102 = lcu_wr;
    assign _104 = rst_n;
    assign _106 = clk;
    lcu
        lcu
        ( .clk(_106),
          .rst_n(_104),
          .wr(_102),
          .wr_reg(_100),
          .wdata(_98),
          .pins(_96),
          .set_fire(set_lcu_fire),
          .set_imm(_682),
          .out_pins1(out_pins1),
          .out_proc(out_run),
          .out_base(_689),
          .out_data0(_690),
          .in_fire(in_fire),
          .in_n(_202),
          .in_right(_695),
          .dbg_i(_697[311:307]),
          .dbg_t(_697[306:290]),
          .dbg_p(_697[289:269]),
          .dbg_stage(_697[268:237]),
          .dbg_flags(_697[236:205]),
          .rxcfg_rd(_697[204:173]),
          .poly_rd(_697[172:141]),
          .cfg_rd(_697[140:109]),
          .crc(_697[108:77]),
          .in_short(_697[76:76]),
          .in_val(_697[75:44]),
          .dm(_697[43:12]),
          .level(_697[11:11]),
          .coded(_697[10:10]),
          .no_shift(_697[9:9]),
          .stuff_out(_697[8:8]),
          .vpins(_697[7:0]) );
    assign _1525 = _697[9:9];
    assign _107 = _1525;
    assign _872 = ~ _107;
    assign out_shift = out_run & _872;
    assign _874 = out_shift & _169;
    assign _886 = _874 & _885;
    assign out_refill_after = _886 & _887;
    assign _891 = out_refill_after | out_refill_stall;
    assign _894 = _891 | pull_data;
    assign _917 = _894 | tx_pop_refill;
    assign osr_next = _917 ? _60 : _920;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            osr_q <= _1407;
        else
            osr_q <= osr_next;
    end
    assign _108 = osr_q;
    assign _606 = _191 ? _605 : _108;
    assign _505 = _500[0:0];
    assign _610 = _505 ? _609 : _606;
    assign _504 = _500[1:1];
    assign _614 = _504 ? _613 : _610;
    assign _503 = _500[2:2];
    assign _618 = _503 ? _617 : _614;
    assign _502 = _500[3:3];
    assign _622 = _502 ? _621 : _618;
    assign _500 = _497[4:0];
    assign _501 = _500[4:4];
    assign _626 = _501 ? _625 : _622;
    assign _202 = _146[27:22];
    assign _497 = _764 - _202;
    assign _499 = _497 == _764;
    assign _627 = _499 ? _1407 : _626;
    assign _191 = _146[3:3];
    assign shift_b_out = _191 ? _660 : _627;
    assign _110 = shiftctrl;
    assign _495 = _110[19:19];
    assign out_data = _495 ? _662 : shift_b_out;
    assign _1526 = out_data[15:0];
    assign _432 = word[7:5];
    assign _978 = _432 == _1015;
    assign _430 = _146[7:7];
    assign _429 = attempt & ok;
    assign _431 = _429 & _430;
    assign mov_exec = _431 & _978;
    assign exec_lo16 = mov_exec ? _1527 : _1526;
    assign _1529 = exec_set ? exec_lo16 : _111;
    assign latch_instr_next = _117 ? _58 : _1529;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            latch_instr_q <= _673;
        else
            latch_instr_q <= latch_instr_next;
    end
    assign _111 = latch_instr_q;
    assign _113 = imem_word;
    assign word = _118 ? _111 : _113;
    decode
        decode
        ( .instr(word),
          .sideset_count(_143),
          .side_en(_144),
          .bit_count(_146[27:22]),
          .delay(_146[21:17]),
          .side_value(_146[16:12]),
          .side_valid(_146[11:11]),
          .uses_lcu(_146[10:10]),
          .is_set(_146[9:9]),
          .is_irq(_146[8:8]),
          .is_mov(_146[7:7]),
          .is_pull(_146[6:6]),
          .is_push(_146[5:5]),
          .is_out(_146[4:4]),
          .is_in(_146[3:3]),
          .is_wait(_146[2:2]),
          .is_jmp(_146[1:1]),
          .legal(_146[0:0]) );
    assign ok = _146[0:0];
    assign _218 = attempt & ok;
    assign _220 = _218 & _219;
    assign out_run = _220 & _422;
    assign out_exec = out_run & _975;
    assign exec_set = out_exec | mov_exec;
    assign _1535 = exec_set ? vdd : _1534;
    assign _115 = restart;
    assign _1536 = _115 ? gnd : _1535;
    assign _117 = instr_write;
    assign latch_valid_next = _117 ? vdd : _1536;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            latch_valid_q <= gnd;
        else
            latch_valid_q <= latch_valid_next;
    end
    assign _118 = latch_valid_q;
    assign forced_act = _118 & _44;
    assign attempt_latch = forced_act | _136;
    assign attempt = attempt_latch | attempt_imem;
    assign _373 = attempt & ok;
    assign _375 = _373 & _374;
    assign jmp_taken = _375 & jmp_cond_val;
    assign _428 = jmp_taken | out_pc;
    assign pc_write_now = _428 | mov_pc;
    assign pc_next = pc_write_now ? pc_target : _445;
    always @(posedge _106 or negedge _104) begin
        if (_104 == 0)
            pc_q <= _1095;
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
    assign phase = _939;
    assign lcu_cfg_rd = _698;
    assign lcu_poly_rd = _699;
    assign lcu_rxcfg_rd = _700;
    assign lcu_crc_rd = _69;
    assign lcu_flags = _938;
    assign lcu_stage = _937;
    assign lcu_p = _936;
    assign lcu_t = _935;
    assign lcu_i = _934;
    assign rb_word = _933;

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
    irq_force,
    irq_clear,
    ext1,
    pinctrl1,
    shiftctrl1,
    execctrl1,
    clkdiv1,
    dbg_sel,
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
    input [3:0] dbg_sel;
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
    wire [31:0] _418;
    wire [31:0] _419;
    wire [31:0] _420;
    wire [15:0] _422;
    wire [15:0] _421;
    wire [15:0] _423;
    wire [24:0] _425;
    wire [24:0] _424;
    wire [24:0] _426;
    wire [24:0] _427;
    wire [24:0] _428;
    wire [24:0] _429;
    wire _431;
    wire _430;
    wire _432;
    wire _433;
    wire _434;
    wire _435;
    wire [31:0] _436;
    wire [31:0] _437;
    wire [31:0] _438;
    wire [31:0] _439;
    wire [31:0] _440;
    wire [31:0] _441;
    wire [31:0] _442;
    wire [31:0] _443;
    wire [31:0] _444;
    wire [31:0] _445;
    wire [31:0] _446;
    wire [31:0] _447;
    wire [31:0] _448;
    wire [31:0] _449;
    wire [31:0] _450;
    wire [31:0] _451;
    wire [31:0] _452;
    wire [31:0] _453;
    wire [31:0] _454;
    wire [31:0] _455;
    wire [4:0] _457;
    wire [4:0] _456;
    wire [4:0] _458;
    wire _544;
    wire _543;
    wire _542;
    wire [4:0] _541;
    wire _540;
    wire _539;
    wire _538;
    wire _536;
    wire _535;
    wire _534;
    wire _532;
    wire _531;
    wire _530;
    wire _529;
    wire _528;
    wire [31:0] _62;
    wire _527;
    wire [31:0] _545;
    wire _524;
    wire _523;
    wire _522;
    wire _520;
    wire _519;
    wire _518;
    wire _516;
    wire _501;
    wire _486;
    wire _470;
    wire _469;
    wire _468;
    wire _467;
    wire _466;
    wire _465;
    wire gnd;
    wire [31:0] _525;
    wire [31:0] _64;
    wire [31:0] _462;
    wire [31:0] _65;
    wire [31:0] _463;
    wire [31:0] _526;
    wire [31:0] _546;
    reg [31:0] fdebug_q;
    wire _580;
    wire _579;
    wire _578;
    wire _577;
    wire _575;
    wire _574;
    wire _573;
    wire _572;
    wire _570;
    wire _569;
    wire _568;
    wire _567;
    wire _565;
    wire _564;
    wire _563;
    wire _562;
    wire _560;
    wire _559;
    wire _558;
    wire _557;
    wire _555;
    wire _554;
    wire _553;
    wire _552;
    wire [7:0] _550;
    wire [31:0] _581;
    wire _589;
    wire _588;
    wire _587;
    wire [31:0] _598;
    wire [31:0] _605;
    wire _591;
    wire [31:0] _607;
    wire [31:0] _602;
    wire _592;
    wire [31:0] _604;
    wire [31:0] _599;
    wire _593;
    wire [31:0] _601;
    reg [31:0] rxf_data_0;
    wire _204;
    wire [30:0] _203;
    wire [31:0] _205;
    wire _199;
    wire _198;
    wire [1:0] _200;
    wire [29:0] _197;
    wire [31:0] _201;
    wire [31:0] _71;
    wire [31:0] _73;
    wire [31:0] _75;
    wire [31:0] _77;
    wire [31:0] _79;
    wire [31:0] _192;
    wire [31:0] _193;
    wire [31:0] _194;
    wire [31:0] _195;
    wire [31:0] _196;
    wire [31:0] _202;
    wire [31:0] _206;
    wire [31:0] _628;
    wire [7:0] _629;
    wire [7:0] _630;
    wire [31:0] _81;
    wire [31:0] _642;
    wire [31:0] _643;
    wire [31:0] _640;
    wire [31:0] _639;
    wire [31:0] _641;
    wire [31:0] _644;
    wire [31:0] _638;
    wire [31:0] _645;
    wire [31:0] _636;
    wire [31:0] _635;
    wire [31:0] _637;
    wire [31:0] _646;
    wire [31:0] _634;
    wire [31:0] _647;
    wire [31:0] _632;
    wire [31:0] _631;
    wire [31:0] _633;
    wire [31:0] _648;
    reg [31:0] pins_oe_q;
    wire [31:0] _83;
    wire [31:0] _663;
    wire [31:0] _664;
    wire [31:0] _661;
    wire [31:0] _660;
    wire [31:0] _662;
    wire [31:0] _665;
    wire [31:0] _659;
    wire [31:0] _666;
    wire [31:0] _657;
    wire [31:0] _656;
    wire [31:0] _658;
    wire [31:0] _667;
    wire [31:0] _655;
    wire [31:0] _668;
    wire [31:0] _653;
    wire _361;
    wire _360;
    wire _359;
    wire _358;
    wire _675;
    wire _676;
    wire _84;
    wire [7:0] _86;
    wire [7:0] _621;
    wire [7:0] _619;
    wire [7:0] _618;
    wire [7:0] _620;
    wire [7:0] _622;
    wire [7:0] _88;
    wire [7:0] _613;
    wire _377;
    wire _376;
    wire _375;
    wire _374;
    wire _679;
    wire _680;
    wire _89;
    wire [3:0] _561;
    wire [3:0] _90;
    wire _596;
    wire _91;
    wire [3:0] _566;
    wire [3:0] _92;
    wire _584;
    wire _93;
    wire [1:0] _496;
    wire _497;
    wire _498;
    wire [31:0] _495;
    wire _494;
    wire _493;
    wire _491;
    wire _492;
    wire _489;
    wire _488;
    wire _487;
    wire [77:0] _500;
    wire [31:0] _681;
    wire [31:0] _94;
    wire [4:0] _460;
    wire [31:0] _96;
    wire _677;
    wire [5:0] _678;
    reg [15:0] _1066;
    wire [15:0] _97;
    wire _372;
    wire _373;
    wire [31:0] _99;
    wire [31:0] _101;
    wire [31:0] _103;
    wire [7:0] _370;
    wire [31:0] _105;
    wire [15:0] _369;
    wire _368;
    wire _367;
    wire _366;
    wire [638:0] _379;
    wire [7:0] _611;
    wire [3:0] _107;
    wire [31:0] _109;
    wire [1:0] _111;
    wire [3:0] _113;
    wire _393;
    wire [3:0] _115;
    wire _392;
    wire [3:0] _117;
    wire _391;
    wire _390;
    wire _1069;
    wire _1070;
    wire _118;
    wire [3:0] _571;
    wire [3:0] _119;
    wire _597;
    wire _120;
    wire [3:0] _576;
    wire [3:0] _121;
    wire _585;
    wire _122;
    wire [1:0] _511;
    wire _512;
    wire _513;
    wire [31:0] _510;
    wire _509;
    wire _508;
    wire _506;
    wire _507;
    wire _504;
    wire _503;
    wire _502;
    wire [77:0] _515;
    wire [31:0] _1071;
    wire [31:0] _123;
    wire [4:0] _461;
    wire [31:0] _125;
    wire _1067;
    wire [5:0] _1068;
    reg [15:0] _1072;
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
    wire [638:0] _395;
    wire [7:0] _610;
    wire [7:0] _612;
    wire [7:0] _614;
    wire [7:0] _615;
    wire [7:0] _616;
    wire [7:0] _617;
    wire [7:0] _623;
    wire [7:0] _624;
    reg [7:0] irq_q;
    wire [7:0] _135;
    wire [3:0] _551;
    wire [3:0] _136;
    wire _595;
    wire _137;
    wire [3:0] _556;
    wire [3:0] _138;
    wire _583;
    wire _139;
    wire [1:0] _481;
    wire [1:0] _141;
    wire _482;
    wire _143;
    wire _483;
    wire [31:0] _480;
    wire _479;
    wire _478;
    wire [31:0] _145;
    wire [1:0] _147;
    wire _476;
    wire _149;
    wire _477;
    wire [3:0] _151;
    wire _474;
    wire _473;
    wire _472;
    wire [77:0] _485;
    wire [31:0] _1073;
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
    wire [5:0] _1062;
    wire _1063;
    wire _1064;
    wire [15:0] _1061;
    reg [15:0] imem_63;
    wire [5:0] _1056;
    wire _1057;
    wire _1058;
    reg [15:0] imem_62;
    wire [5:0] _1050;
    wire _1051;
    wire _1052;
    reg [15:0] imem_61;
    wire [5:0] _1044;
    wire _1045;
    wire _1046;
    reg [15:0] imem_60;
    wire [5:0] _1038;
    wire _1039;
    wire _1040;
    reg [15:0] imem_59;
    wire [5:0] _1032;
    wire _1033;
    wire _1034;
    reg [15:0] imem_58;
    wire [5:0] _1026;
    wire _1027;
    wire _1028;
    reg [15:0] imem_57;
    wire [5:0] _1020;
    wire _1021;
    wire _1022;
    reg [15:0] imem_56;
    wire [5:0] _1014;
    wire _1015;
    wire _1016;
    reg [15:0] imem_55;
    wire [5:0] _1008;
    wire _1009;
    wire _1010;
    reg [15:0] imem_54;
    wire [5:0] _1002;
    wire _1003;
    wire _1004;
    reg [15:0] imem_53;
    wire [5:0] _996;
    wire _997;
    wire _998;
    reg [15:0] imem_52;
    wire [5:0] _990;
    wire _991;
    wire _992;
    reg [15:0] imem_51;
    wire [5:0] _984;
    wire _985;
    wire _986;
    reg [15:0] imem_50;
    wire [5:0] _978;
    wire _979;
    wire _980;
    reg [15:0] imem_49;
    wire [5:0] _972;
    wire _973;
    wire _974;
    reg [15:0] imem_48;
    wire [5:0] _966;
    wire _967;
    wire _968;
    reg [15:0] imem_47;
    wire [5:0] _960;
    wire _961;
    wire _962;
    reg [15:0] imem_46;
    wire [5:0] _954;
    wire _955;
    wire _956;
    reg [15:0] imem_45;
    wire [5:0] _948;
    wire _949;
    wire _950;
    reg [15:0] imem_44;
    wire [5:0] _942;
    wire _943;
    wire _944;
    reg [15:0] imem_43;
    wire [5:0] _936;
    wire _937;
    wire _938;
    reg [15:0] imem_42;
    wire [5:0] _930;
    wire _931;
    wire _932;
    reg [15:0] imem_41;
    wire [5:0] _924;
    wire _925;
    wire _926;
    reg [15:0] imem_40;
    wire [5:0] _918;
    wire _919;
    wire _920;
    reg [15:0] imem_39;
    wire [5:0] _912;
    wire _913;
    wire _914;
    reg [15:0] imem_38;
    wire [5:0] _906;
    wire _907;
    wire _908;
    reg [15:0] imem_37;
    wire [5:0] _900;
    wire _901;
    wire _902;
    reg [15:0] imem_36;
    wire [5:0] _894;
    wire _895;
    wire _896;
    reg [15:0] imem_35;
    wire [5:0] _888;
    wire _889;
    wire _890;
    reg [15:0] imem_34;
    wire [5:0] _882;
    wire _883;
    wire _884;
    reg [15:0] imem_33;
    wire [5:0] _876;
    wire _877;
    wire _878;
    reg [15:0] imem_32;
    wire [5:0] _870;
    wire _871;
    wire _872;
    reg [15:0] imem_31;
    wire [5:0] _864;
    wire _865;
    wire _866;
    reg [15:0] imem_30;
    wire [5:0] _858;
    wire _859;
    wire _860;
    reg [15:0] imem_29;
    wire [5:0] _852;
    wire _853;
    wire _854;
    reg [15:0] imem_28;
    wire [5:0] _846;
    wire _847;
    wire _848;
    reg [15:0] imem_27;
    wire [5:0] _840;
    wire _841;
    wire _842;
    reg [15:0] imem_26;
    wire [5:0] _834;
    wire _835;
    wire _836;
    reg [15:0] imem_25;
    wire [5:0] _828;
    wire _829;
    wire _830;
    reg [15:0] imem_24;
    wire [5:0] _822;
    wire _823;
    wire _824;
    reg [15:0] imem_23;
    wire [5:0] _816;
    wire _817;
    wire _818;
    reg [15:0] imem_22;
    wire [5:0] _810;
    wire _811;
    wire _812;
    reg [15:0] imem_21;
    wire [5:0] _804;
    wire _805;
    wire _806;
    reg [15:0] imem_20;
    wire [5:0] _798;
    wire _799;
    wire _800;
    reg [15:0] imem_19;
    wire [5:0] _792;
    wire _793;
    wire _794;
    reg [15:0] imem_18;
    wire [5:0] _786;
    wire _787;
    wire _788;
    reg [15:0] imem_17;
    wire [5:0] _780;
    wire _781;
    wire _782;
    reg [15:0] imem_16;
    wire [5:0] _774;
    wire _775;
    wire _776;
    reg [15:0] imem_15;
    wire [5:0] _768;
    wire _769;
    wire _770;
    reg [15:0] imem_14;
    wire [5:0] _762;
    wire _763;
    wire _764;
    reg [15:0] imem_13;
    wire [5:0] _756;
    wire _757;
    wire _758;
    reg [15:0] imem_12;
    wire [5:0] _750;
    wire _751;
    wire _752;
    reg [15:0] imem_11;
    wire [5:0] _744;
    wire _745;
    wire _746;
    reg [15:0] imem_10;
    wire [5:0] _738;
    wire _739;
    wire _740;
    reg [15:0] imem_9;
    wire [5:0] _732;
    wire _733;
    wire _734;
    reg [15:0] imem_8;
    wire [5:0] _726;
    wire _727;
    wire _728;
    reg [15:0] imem_7;
    wire [5:0] _720;
    wire _721;
    wire _722;
    reg [15:0] imem_6;
    wire [5:0] _714;
    wire _715;
    wire _716;
    reg [15:0] imem_5;
    wire [5:0] _708;
    wire _709;
    wire _710;
    reg [15:0] imem_4;
    wire [5:0] _702;
    wire _703;
    wire _704;
    reg [15:0] imem_3;
    wire [5:0] _696;
    wire _697;
    wire _698;
    reg [15:0] imem_2;
    wire [5:0] _690;
    wire _691;
    wire _692;
    reg [15:0] imem_1;
    wire [5:0] _684;
    wire [5:0] imem_write_idx;
    wire _685;
    wire _160;
    wire _686;
    wire [15:0] _162;
    reg [15:0] imem_0;
    wire [4:0] _459;
    wire [31:0] _164;
    wire _673;
    wire [5:0] _674;
    reg [15:0] _1074;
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
    wire [638:0] _363;
    wire [31:0] _652;
    wire [31:0] _654;
    wire [31:0] _669;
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
    assign _418 = _363[638:607];
    assign _419 = _379[638:607];
    assign _420 = _395[638:607];
    assign _422 = _206[15:0];
    assign _421 = _206[15:0];
    assign _423 = _421 ^ _422;
    assign _425 = _206[24:0];
    assign _424 = _206[24:0];
    assign _426 = _424 ^ _425;
    assign _427 = _363[371:347];
    assign _428 = _379[371:347];
    assign _429 = _395[371:347];
    assign _431 = _206[0:0];
    assign _430 = _206[0:0];
    assign _432 = _430 ^ _431;
    assign _433 = _363[346:346];
    assign _434 = _379[346:346];
    assign _435 = _395[346:346];
    assign _436 = _206 ^ _206;
    assign _437 = _363[345:314];
    assign _438 = _379[345:314];
    assign _439 = _395[345:314];
    assign _440 = _206 ^ _206;
    assign _441 = _363[313:282];
    assign _442 = _379[313:282];
    assign _443 = _395[313:282];
    assign _444 = _206 ^ _206;
    assign _445 = _363[281:250];
    assign _446 = _379[281:250];
    assign _447 = _395[281:250];
    assign _448 = _206 ^ _206;
    assign _449 = _363[249:218];
    assign _450 = _379[249:218];
    assign _451 = _395[249:218];
    assign _452 = _206 ^ _206;
    assign _453 = _363[217:186];
    assign _454 = _379[217:186];
    assign _455 = _395[217:186];
    assign _457 = _206[4:0];
    assign _456 = _206[4:0];
    assign _458 = _456 ^ _457;
    assign _544 = _62[0:0];
    assign _543 = _62[1:1];
    assign _542 = _62[2:2];
    assign _541 = 5'b00000;
    assign _540 = _62[8:8];
    assign _539 = _62[9:9];
    assign _538 = _62[10:10];
    assign _536 = _62[16:16];
    assign _535 = _62[17:17];
    assign _534 = _62[18:18];
    assign _532 = _62[24:24];
    assign _531 = _62[25:25];
    assign _530 = _62[26:26];
    assign _529 = _62[28:28];
    assign _528 = _62[29:29];
    assign _62 = fdebug_set;
    assign _527 = _62[30:30];
    assign _545 = { gnd,
                    _527,
                    _528,
                    _529,
                    gnd,
                    _530,
                    _531,
                    _532,
                    _541,
                    _534,
                    _535,
                    _536,
                    _541,
                    _538,
                    _539,
                    _540,
                    _541,
                    _542,
                    _543,
                    _544 };
    assign _524 = _395[184:184];
    assign _523 = _379[184:184];
    assign _522 = _363[184:184];
    assign _520 = _515[77:77];
    assign _519 = _500[77:77];
    assign _518 = _485[77:77];
    assign _516 = _515[38:38];
    assign _501 = _500[38:38];
    assign _486 = _485[38:38];
    assign _470 = _395[183:183];
    assign _469 = _379[183:183];
    assign _468 = _363[183:183];
    assign _467 = _395[185:185];
    assign _466 = _379[185:185];
    assign _465 = _363[185:185];
    assign gnd = 1'b0;
    assign _525 = { gnd,
                    _465,
                    _466,
                    _467,
                    gnd,
                    _468,
                    _469,
                    _470,
                    _541,
                    _486,
                    _501,
                    _516,
                    _541,
                    _518,
                    _519,
                    _520,
                    _541,
                    _522,
                    _523,
                    _524 };
    assign _64 = fdebug_clear;
    assign _462 = ~ _64;
    assign _65 = fdebug_q;
    assign _463 = _65 & _462;
    assign _526 = _463 | _525;
    assign _546 = _526 | _545;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            fdebug_q <= _417;
        else
            fdebug_q <= _546;
    end
    assign _580 = _576[0:0];
    assign _579 = _576[1:1];
    assign _578 = _576[2:2];
    assign _577 = _576[3:3];
    assign _575 = _571[0:0];
    assign _574 = _571[1:1];
    assign _573 = _571[2:2];
    assign _572 = _571[3:3];
    assign _570 = _566[0:0];
    assign _569 = _566[1:1];
    assign _568 = _566[2:2];
    assign _567 = _566[3:3];
    assign _565 = _561[0:0];
    assign _564 = _561[1:1];
    assign _563 = _561[2:2];
    assign _562 = _561[3:3];
    assign _560 = _556[0:0];
    assign _559 = _556[1:1];
    assign _558 = _556[2:2];
    assign _557 = _556[3:3];
    assign _555 = _551[0:0];
    assign _554 = _551[1:1];
    assign _553 = _551[2:2];
    assign _552 = _551[3:3];
    assign _550 = 8'b00000000;
    assign _581 = { _550,
                    _552,
                    _553,
                    _554,
                    _555,
                    _557,
                    _558,
                    _559,
                    _560,
                    _562,
                    _563,
                    _564,
                    _565,
                    _567,
                    _568,
                    _569,
                    _570,
                    _572,
                    _573,
                    _574,
                    _575,
                    _577,
                    _578,
                    _579,
                    _580 };
    assign _589 = _515[36:36];
    assign _588 = _500[36:36];
    assign _587 = _485[36:36];
    assign _598 = { _541,
                    _583,
                    _584,
                    _585,
                    _541,
                    _587,
                    _588,
                    _589,
                    _541,
                    _591,
                    _592,
                    _593,
                    _541,
                    _595,
                    _596,
                    _597 };
    assign _605 = _485[70:39];
    assign _591 = _485[76:76];
    assign _607 = _591 ? _417 : _605;
    assign _602 = _500[70:39];
    assign _592 = _500[76:76];
    assign _604 = _592 ? _417 : _602;
    assign _599 = _515[70:39];
    assign _593 = _515[76:76];
    assign _601 = _593 ? _417 : _599;
    always @* begin
        case (_141)
        0:
            rxf_data_0 <= _601;
        1:
            rxf_data_0 <= _604;
        2:
            rxf_data_0 <= _607;
        default:
            rxf_data_0 <= _417;
        endcase
    end
    assign _204 = _113[3:3];
    assign _203 = 31'b0000000000000000000000000000000;
    assign _205 = { _203,
                    _204 };
    assign _199 = _115[3:3];
    assign _198 = _117[3:3];
    assign _200 = { _198,
                    _199 };
    assign _197 = 30'b000000000000000000000000000000;
    assign _201 = { _197,
                    _200 };
    assign _71 = ext3;
    assign _73 = pinctrl3;
    assign _75 = shiftctrl3;
    assign _77 = execctrl3;
    assign _79 = clkdiv3;
    assign _192 = _417 ^ _79;
    assign _193 = _192 ^ _77;
    assign _194 = _193 ^ _75;
    assign _195 = _194 ^ _73;
    assign _196 = _195 ^ _71;
    assign _202 = _196 ^ _201;
    assign _206 = _202 ^ _205;
    assign _628 = _206 ^ _206;
    assign _629 = _628[7:0];
    assign _630 = irq_q | _629;
    assign _81 = pins_oe_q;
    assign _642 = ~ _639;
    assign _643 = _642 & _81;
    assign _640 = _395[132:101];
    assign _639 = _395[100:69];
    assign _641 = _639 & _640;
    assign _644 = _641 | _643;
    assign _638 = ~ _635;
    assign _645 = _638 & _644;
    assign _636 = _379[132:101];
    assign _635 = _379[100:69];
    assign _637 = _635 & _636;
    assign _646 = _637 | _645;
    assign _634 = ~ _631;
    assign _647 = _634 & _646;
    assign _632 = _363[132:101];
    assign _631 = _363[100:69];
    assign _633 = _631 & _632;
    assign _648 = _633 | _647;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            pins_oe_q <= _417;
        else
            pins_oe_q <= _648;
    end
    assign _83 = pins_out_q;
    assign _663 = ~ _660;
    assign _664 = _663 & _83;
    assign _661 = _395[68:37];
    assign _660 = _395[36:5];
    assign _662 = _660 & _661;
    assign _665 = _662 | _664;
    assign _659 = ~ _656;
    assign _666 = _659 & _665;
    assign _657 = _379[68:37];
    assign _656 = _379[36:5];
    assign _658 = _656 & _657;
    assign _667 = _658 | _666;
    assign _655 = ~ _652;
    assign _668 = _655 & _667;
    assign _653 = _363[68:37];
    assign _361 = _113[2:2];
    assign _360 = _115[2:2];
    assign _359 = _117[2:2];
    assign _358 = _164[0:0];
    assign _675 = imem_write_idx == _674;
    assign _676 = _160 & _675;
    assign _84 = _676;
    assign _86 = irq_force;
    assign _621 = _363[140:133];
    assign _619 = _379[140:133];
    assign _618 = _395[140:133];
    assign _620 = _618 | _619;
    assign _622 = _620 | _621;
    assign _88 = irq_clear;
    assign _613 = _363[148:141];
    assign _377 = _113[1:1];
    assign _376 = _115[1:1];
    assign _375 = _117[1:1];
    assign _374 = _96[0:0];
    assign _679 = imem_write_idx == _678;
    assign _680 = _160 & _679;
    assign _89 = _680;
    assign _561 = _500[74:71];
    assign _90 = _561;
    assign _596 = _500[75:75];
    assign _91 = _596;
    assign _566 = _500[35:32];
    assign _92 = _566;
    assign _584 = _500[37:37];
    assign _93 = _584;
    assign _496 = 2'b01;
    assign _497 = _141 == _496;
    assign _498 = _143 & _497;
    assign _495 = _379[182:151];
    assign _494 = _379[150:150];
    assign _493 = _379[149:149];
    assign _491 = _147 == _496;
    assign _492 = _149 & _491;
    assign _489 = _151[1:1];
    assign _488 = _101[31:31];
    assign _487 = _101[30:30];
    fifo_join
        fifo_join_0
        ( .clk(_189),
          .rst_n(_187),
          .join_tx(_487),
          .join_rx(_488),
          .flush(_489),
          .host_tx_push(_492),
          .host_tx_data(_145),
          .sm_tx_pop(_493),
          .sm_rx_push(_494),
          .sm_rx_data(_495),
          .host_rx_pop(_498),
          .rx_underflow(_500[77:77]),
          .rx_empty(_500[76:76]),
          .rx_full(_500[75:75]),
          .rx_level(_500[74:71]),
          .rx_head(_500[70:39]),
          .tx_dropped(_500[38:38]),
          .tx_empty(_500[37:37]),
          .tx_full(_500[36:36]),
          .tx_level(_500[35:32]),
          .tx_head(_500[31:0]) );
    assign _681 = _500[31:0];
    assign _94 = _681;
    assign _460 = _379[4:0];
    assign _96 = ext1;
    assign _677 = _96[0:0];
    assign _678 = { _677,
                    _460 };
    always @* begin
        case (_678)
        0:
            _1066 <= imem_0;
        1:
            _1066 <= imem_1;
        2:
            _1066 <= imem_2;
        3:
            _1066 <= imem_3;
        4:
            _1066 <= imem_4;
        5:
            _1066 <= imem_5;
        6:
            _1066 <= imem_6;
        7:
            _1066 <= imem_7;
        8:
            _1066 <= imem_8;
        9:
            _1066 <= imem_9;
        10:
            _1066 <= imem_10;
        11:
            _1066 <= imem_11;
        12:
            _1066 <= imem_12;
        13:
            _1066 <= imem_13;
        14:
            _1066 <= imem_14;
        15:
            _1066 <= imem_15;
        16:
            _1066 <= imem_16;
        17:
            _1066 <= imem_17;
        18:
            _1066 <= imem_18;
        19:
            _1066 <= imem_19;
        20:
            _1066 <= imem_20;
        21:
            _1066 <= imem_21;
        22:
            _1066 <= imem_22;
        23:
            _1066 <= imem_23;
        24:
            _1066 <= imem_24;
        25:
            _1066 <= imem_25;
        26:
            _1066 <= imem_26;
        27:
            _1066 <= imem_27;
        28:
            _1066 <= imem_28;
        29:
            _1066 <= imem_29;
        30:
            _1066 <= imem_30;
        31:
            _1066 <= imem_31;
        32:
            _1066 <= imem_32;
        33:
            _1066 <= imem_33;
        34:
            _1066 <= imem_34;
        35:
            _1066 <= imem_35;
        36:
            _1066 <= imem_36;
        37:
            _1066 <= imem_37;
        38:
            _1066 <= imem_38;
        39:
            _1066 <= imem_39;
        40:
            _1066 <= imem_40;
        41:
            _1066 <= imem_41;
        42:
            _1066 <= imem_42;
        43:
            _1066 <= imem_43;
        44:
            _1066 <= imem_44;
        45:
            _1066 <= imem_45;
        46:
            _1066 <= imem_46;
        47:
            _1066 <= imem_47;
        48:
            _1066 <= imem_48;
        49:
            _1066 <= imem_49;
        50:
            _1066 <= imem_50;
        51:
            _1066 <= imem_51;
        52:
            _1066 <= imem_52;
        53:
            _1066 <= imem_53;
        54:
            _1066 <= imem_54;
        55:
            _1066 <= imem_55;
        56:
            _1066 <= imem_56;
        57:
            _1066 <= imem_57;
        58:
            _1066 <= imem_58;
        59:
            _1066 <= imem_59;
        60:
            _1066 <= imem_60;
        61:
            _1066 <= imem_61;
        62:
            _1066 <= imem_62;
        default:
            _1066 <= imem_63;
        endcase
    end
    assign _97 = _1066;
    assign _372 = _169 == _496;
    assign _373 = _171 & _372;
    assign _99 = pinctrl1;
    assign _101 = shiftctrl1;
    assign _103 = execctrl1;
    assign _370 = _105[15:8];
    assign _105 = clkdiv1;
    assign _369 = _105[31:16];
    assign _368 = _181[1:1];
    assign _367 = _183[1:1];
    assign _366 = _185[1:1];
    sm
        sm_0
        ( .clk(_189),
          .rst_n(_187),
          .sm_num(_496),
          .enable(_366),
          .restart(_367),
          .clkdiv_restart(_368),
          .clkdiv_int(_369),
          .clkdiv_frac(_370),
          .execctrl(_103),
          .shiftctrl(_101),
          .pinctrl(_99),
          .instr_write(_373),
          .instr_data(_167),
          .imem_word(_97),
          .in_sel(in_sel),
          .tx_head(_94),
          .tx_empty(_93),
          .tx_level(_92),
          .rx_full(_91),
          .rx_level(_90),
          .irq_q(_135),
          .imem_abandon(_89),
          .page(_374),
          .halt(_375),
          .step(_376),
          .lcu_wr(_377),
          .lcu_reg(_111),
          .lcu_wdata(_109),
          .dbg_sel(_107),
          .rb_word(_379[638:607]),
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
    assign _611 = _379[148:141];
    assign _107 = dbg_sel;
    assign _109 = lcu_wdata;
    assign _111 = lcu_reg;
    assign _113 = lcu_write;
    assign _393 = _113[0:0];
    assign _115 = step;
    assign _392 = _115[0:0];
    assign _117 = halt;
    assign _391 = _117[0:0];
    assign _390 = _125[0:0];
    assign _1069 = imem_write_idx == _1068;
    assign _1070 = _160 & _1069;
    assign _118 = _1070;
    assign _571 = _515[74:71];
    assign _119 = _571;
    assign _597 = _515[75:75];
    assign _120 = _597;
    assign _576 = _515[35:32];
    assign _121 = _576;
    assign _585 = _515[37:37];
    assign _122 = _585;
    assign _511 = 2'b00;
    assign _512 = _141 == _511;
    assign _513 = _143 & _512;
    assign _510 = _395[182:151];
    assign _509 = _395[150:150];
    assign _508 = _395[149:149];
    assign _506 = _147 == _511;
    assign _507 = _149 & _506;
    assign _504 = _151[0:0];
    assign _503 = _130[31:31];
    assign _502 = _130[30:30];
    fifo_join
        fifo_join
        ( .clk(_189),
          .rst_n(_187),
          .join_tx(_502),
          .join_rx(_503),
          .flush(_504),
          .host_tx_push(_507),
          .host_tx_data(_145),
          .sm_tx_pop(_508),
          .sm_rx_push(_509),
          .sm_rx_data(_510),
          .host_rx_pop(_513),
          .rx_underflow(_515[77:77]),
          .rx_empty(_515[76:76]),
          .rx_full(_515[75:75]),
          .rx_level(_515[74:71]),
          .rx_head(_515[70:39]),
          .tx_dropped(_515[38:38]),
          .tx_empty(_515[37:37]),
          .tx_full(_515[36:36]),
          .tx_level(_515[35:32]),
          .tx_head(_515[31:0]) );
    assign _1071 = _515[31:0];
    assign _123 = _1071;
    assign _461 = _395[4:0];
    assign _125 = ext0;
    assign _1067 = _125[0:0];
    assign _1068 = { _1067,
                     _461 };
    always @* begin
        case (_1068)
        0:
            _1072 <= imem_0;
        1:
            _1072 <= imem_1;
        2:
            _1072 <= imem_2;
        3:
            _1072 <= imem_3;
        4:
            _1072 <= imem_4;
        5:
            _1072 <= imem_5;
        6:
            _1072 <= imem_6;
        7:
            _1072 <= imem_7;
        8:
            _1072 <= imem_8;
        9:
            _1072 <= imem_9;
        10:
            _1072 <= imem_10;
        11:
            _1072 <= imem_11;
        12:
            _1072 <= imem_12;
        13:
            _1072 <= imem_13;
        14:
            _1072 <= imem_14;
        15:
            _1072 <= imem_15;
        16:
            _1072 <= imem_16;
        17:
            _1072 <= imem_17;
        18:
            _1072 <= imem_18;
        19:
            _1072 <= imem_19;
        20:
            _1072 <= imem_20;
        21:
            _1072 <= imem_21;
        22:
            _1072 <= imem_22;
        23:
            _1072 <= imem_23;
        24:
            _1072 <= imem_24;
        25:
            _1072 <= imem_25;
        26:
            _1072 <= imem_26;
        27:
            _1072 <= imem_27;
        28:
            _1072 <= imem_28;
        29:
            _1072 <= imem_29;
        30:
            _1072 <= imem_30;
        31:
            _1072 <= imem_31;
        32:
            _1072 <= imem_32;
        33:
            _1072 <= imem_33;
        34:
            _1072 <= imem_34;
        35:
            _1072 <= imem_35;
        36:
            _1072 <= imem_36;
        37:
            _1072 <= imem_37;
        38:
            _1072 <= imem_38;
        39:
            _1072 <= imem_39;
        40:
            _1072 <= imem_40;
        41:
            _1072 <= imem_41;
        42:
            _1072 <= imem_42;
        43:
            _1072 <= imem_43;
        44:
            _1072 <= imem_44;
        45:
            _1072 <= imem_45;
        46:
            _1072 <= imem_46;
        47:
            _1072 <= imem_47;
        48:
            _1072 <= imem_48;
        49:
            _1072 <= imem_49;
        50:
            _1072 <= imem_50;
        51:
            _1072 <= imem_51;
        52:
            _1072 <= imem_52;
        53:
            _1072 <= imem_53;
        54:
            _1072 <= imem_54;
        55:
            _1072 <= imem_55;
        56:
            _1072 <= imem_56;
        57:
            _1072 <= imem_57;
        58:
            _1072 <= imem_58;
        59:
            _1072 <= imem_59;
        60:
            _1072 <= imem_60;
        61:
            _1072 <= imem_61;
        62:
            _1072 <= imem_62;
        default:
            _1072 <= imem_63;
        endcase
    end
    assign _126 = _1072;
    assign _388 = _169 == _511;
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
          .sm_num(_511),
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
          .dbg_sel(_107),
          .rb_word(_395[638:607]),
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
    assign _610 = _395[148:141];
    assign _612 = _610 | _611;
    assign _614 = _612 | _613;
    assign _615 = _614 | _88;
    assign _616 = ~ _615;
    assign _617 = _135 & _616;
    assign _623 = _617 | _622;
    assign _624 = _623 | _86;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            irq_q <= _550;
        else
            irq_q <= _624;
    end
    assign _135 = irq_q;
    assign _551 = _485[74:71];
    assign _136 = _551;
    assign _595 = _485[75:75];
    assign _137 = _595;
    assign _556 = _485[35:32];
    assign _138 = _556;
    assign _583 = _485[37:37];
    assign _139 = _583;
    assign _481 = 2'b10;
    assign _141 = rxf_sm;
    assign _482 = _141 == _481;
    assign _143 = rxf_pop;
    assign _483 = _143 & _482;
    assign _480 = _363[182:151];
    assign _479 = _363[150:150];
    assign _478 = _363[149:149];
    assign _145 = txf_data;
    assign _147 = txf_sm;
    assign _476 = _147 == _481;
    assign _149 = txf_push;
    assign _477 = _149 & _476;
    assign _151 = fifo_flush;
    assign _474 = _151[2:2];
    assign _473 = _175[31:31];
    assign _472 = _175[30:30];
    fifo_join
        fifo_join_1
        ( .clk(_189),
          .rst_n(_187),
          .join_tx(_472),
          .join_rx(_473),
          .flush(_474),
          .host_tx_push(_477),
          .host_tx_data(_145),
          .sm_tx_pop(_478),
          .sm_rx_push(_479),
          .sm_rx_data(_480),
          .host_rx_pop(_483),
          .rx_underflow(_485[77:77]),
          .rx_empty(_485[76:76]),
          .rx_full(_485[75:75]),
          .rx_level(_485[74:71]),
          .rx_head(_485[70:39]),
          .tx_dropped(_485[38:38]),
          .tx_empty(_485[37:37]),
          .tx_full(_485[36:36]),
          .tx_level(_485[35:32]),
          .tx_head(_485[31:0]) );
    assign _1073 = _485[31:0];
    assign _152 = _1073;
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
    assign _1062 = 6'b111111;
    assign _1063 = imem_write_idx == _1062;
    assign _1064 = _160 & _1063;
    assign _1061 = 16'b0000000000000000;
    always @(posedge _189) begin
        if (_1064)
            imem_63 <= _162;
    end
    assign _1056 = 6'b111110;
    assign _1057 = imem_write_idx == _1056;
    assign _1058 = _160 & _1057;
    always @(posedge _189) begin
        if (_1058)
            imem_62 <= _162;
    end
    assign _1050 = 6'b111101;
    assign _1051 = imem_write_idx == _1050;
    assign _1052 = _160 & _1051;
    always @(posedge _189) begin
        if (_1052)
            imem_61 <= _162;
    end
    assign _1044 = 6'b111100;
    assign _1045 = imem_write_idx == _1044;
    assign _1046 = _160 & _1045;
    always @(posedge _189) begin
        if (_1046)
            imem_60 <= _162;
    end
    assign _1038 = 6'b111011;
    assign _1039 = imem_write_idx == _1038;
    assign _1040 = _160 & _1039;
    always @(posedge _189) begin
        if (_1040)
            imem_59 <= _162;
    end
    assign _1032 = 6'b111010;
    assign _1033 = imem_write_idx == _1032;
    assign _1034 = _160 & _1033;
    always @(posedge _189) begin
        if (_1034)
            imem_58 <= _162;
    end
    assign _1026 = 6'b111001;
    assign _1027 = imem_write_idx == _1026;
    assign _1028 = _160 & _1027;
    always @(posedge _189) begin
        if (_1028)
            imem_57 <= _162;
    end
    assign _1020 = 6'b111000;
    assign _1021 = imem_write_idx == _1020;
    assign _1022 = _160 & _1021;
    always @(posedge _189) begin
        if (_1022)
            imem_56 <= _162;
    end
    assign _1014 = 6'b110111;
    assign _1015 = imem_write_idx == _1014;
    assign _1016 = _160 & _1015;
    always @(posedge _189) begin
        if (_1016)
            imem_55 <= _162;
    end
    assign _1008 = 6'b110110;
    assign _1009 = imem_write_idx == _1008;
    assign _1010 = _160 & _1009;
    always @(posedge _189) begin
        if (_1010)
            imem_54 <= _162;
    end
    assign _1002 = 6'b110101;
    assign _1003 = imem_write_idx == _1002;
    assign _1004 = _160 & _1003;
    always @(posedge _189) begin
        if (_1004)
            imem_53 <= _162;
    end
    assign _996 = 6'b110100;
    assign _997 = imem_write_idx == _996;
    assign _998 = _160 & _997;
    always @(posedge _189) begin
        if (_998)
            imem_52 <= _162;
    end
    assign _990 = 6'b110011;
    assign _991 = imem_write_idx == _990;
    assign _992 = _160 & _991;
    always @(posedge _189) begin
        if (_992)
            imem_51 <= _162;
    end
    assign _984 = 6'b110010;
    assign _985 = imem_write_idx == _984;
    assign _986 = _160 & _985;
    always @(posedge _189) begin
        if (_986)
            imem_50 <= _162;
    end
    assign _978 = 6'b110001;
    assign _979 = imem_write_idx == _978;
    assign _980 = _160 & _979;
    always @(posedge _189) begin
        if (_980)
            imem_49 <= _162;
    end
    assign _972 = 6'b110000;
    assign _973 = imem_write_idx == _972;
    assign _974 = _160 & _973;
    always @(posedge _189) begin
        if (_974)
            imem_48 <= _162;
    end
    assign _966 = 6'b101111;
    assign _967 = imem_write_idx == _966;
    assign _968 = _160 & _967;
    always @(posedge _189) begin
        if (_968)
            imem_47 <= _162;
    end
    assign _960 = 6'b101110;
    assign _961 = imem_write_idx == _960;
    assign _962 = _160 & _961;
    always @(posedge _189) begin
        if (_962)
            imem_46 <= _162;
    end
    assign _954 = 6'b101101;
    assign _955 = imem_write_idx == _954;
    assign _956 = _160 & _955;
    always @(posedge _189) begin
        if (_956)
            imem_45 <= _162;
    end
    assign _948 = 6'b101100;
    assign _949 = imem_write_idx == _948;
    assign _950 = _160 & _949;
    always @(posedge _189) begin
        if (_950)
            imem_44 <= _162;
    end
    assign _942 = 6'b101011;
    assign _943 = imem_write_idx == _942;
    assign _944 = _160 & _943;
    always @(posedge _189) begin
        if (_944)
            imem_43 <= _162;
    end
    assign _936 = 6'b101010;
    assign _937 = imem_write_idx == _936;
    assign _938 = _160 & _937;
    always @(posedge _189) begin
        if (_938)
            imem_42 <= _162;
    end
    assign _930 = 6'b101001;
    assign _931 = imem_write_idx == _930;
    assign _932 = _160 & _931;
    always @(posedge _189) begin
        if (_932)
            imem_41 <= _162;
    end
    assign _924 = 6'b101000;
    assign _925 = imem_write_idx == _924;
    assign _926 = _160 & _925;
    always @(posedge _189) begin
        if (_926)
            imem_40 <= _162;
    end
    assign _918 = 6'b100111;
    assign _919 = imem_write_idx == _918;
    assign _920 = _160 & _919;
    always @(posedge _189) begin
        if (_920)
            imem_39 <= _162;
    end
    assign _912 = 6'b100110;
    assign _913 = imem_write_idx == _912;
    assign _914 = _160 & _913;
    always @(posedge _189) begin
        if (_914)
            imem_38 <= _162;
    end
    assign _906 = 6'b100101;
    assign _907 = imem_write_idx == _906;
    assign _908 = _160 & _907;
    always @(posedge _189) begin
        if (_908)
            imem_37 <= _162;
    end
    assign _900 = 6'b100100;
    assign _901 = imem_write_idx == _900;
    assign _902 = _160 & _901;
    always @(posedge _189) begin
        if (_902)
            imem_36 <= _162;
    end
    assign _894 = 6'b100011;
    assign _895 = imem_write_idx == _894;
    assign _896 = _160 & _895;
    always @(posedge _189) begin
        if (_896)
            imem_35 <= _162;
    end
    assign _888 = 6'b100010;
    assign _889 = imem_write_idx == _888;
    assign _890 = _160 & _889;
    always @(posedge _189) begin
        if (_890)
            imem_34 <= _162;
    end
    assign _882 = 6'b100001;
    assign _883 = imem_write_idx == _882;
    assign _884 = _160 & _883;
    always @(posedge _189) begin
        if (_884)
            imem_33 <= _162;
    end
    assign _876 = 6'b100000;
    assign _877 = imem_write_idx == _876;
    assign _878 = _160 & _877;
    always @(posedge _189) begin
        if (_878)
            imem_32 <= _162;
    end
    assign _870 = 6'b011111;
    assign _871 = imem_write_idx == _870;
    assign _872 = _160 & _871;
    always @(posedge _189) begin
        if (_872)
            imem_31 <= _162;
    end
    assign _864 = 6'b011110;
    assign _865 = imem_write_idx == _864;
    assign _866 = _160 & _865;
    always @(posedge _189) begin
        if (_866)
            imem_30 <= _162;
    end
    assign _858 = 6'b011101;
    assign _859 = imem_write_idx == _858;
    assign _860 = _160 & _859;
    always @(posedge _189) begin
        if (_860)
            imem_29 <= _162;
    end
    assign _852 = 6'b011100;
    assign _853 = imem_write_idx == _852;
    assign _854 = _160 & _853;
    always @(posedge _189) begin
        if (_854)
            imem_28 <= _162;
    end
    assign _846 = 6'b011011;
    assign _847 = imem_write_idx == _846;
    assign _848 = _160 & _847;
    always @(posedge _189) begin
        if (_848)
            imem_27 <= _162;
    end
    assign _840 = 6'b011010;
    assign _841 = imem_write_idx == _840;
    assign _842 = _160 & _841;
    always @(posedge _189) begin
        if (_842)
            imem_26 <= _162;
    end
    assign _834 = 6'b011001;
    assign _835 = imem_write_idx == _834;
    assign _836 = _160 & _835;
    always @(posedge _189) begin
        if (_836)
            imem_25 <= _162;
    end
    assign _828 = 6'b011000;
    assign _829 = imem_write_idx == _828;
    assign _830 = _160 & _829;
    always @(posedge _189) begin
        if (_830)
            imem_24 <= _162;
    end
    assign _822 = 6'b010111;
    assign _823 = imem_write_idx == _822;
    assign _824 = _160 & _823;
    always @(posedge _189) begin
        if (_824)
            imem_23 <= _162;
    end
    assign _816 = 6'b010110;
    assign _817 = imem_write_idx == _816;
    assign _818 = _160 & _817;
    always @(posedge _189) begin
        if (_818)
            imem_22 <= _162;
    end
    assign _810 = 6'b010101;
    assign _811 = imem_write_idx == _810;
    assign _812 = _160 & _811;
    always @(posedge _189) begin
        if (_812)
            imem_21 <= _162;
    end
    assign _804 = 6'b010100;
    assign _805 = imem_write_idx == _804;
    assign _806 = _160 & _805;
    always @(posedge _189) begin
        if (_806)
            imem_20 <= _162;
    end
    assign _798 = 6'b010011;
    assign _799 = imem_write_idx == _798;
    assign _800 = _160 & _799;
    always @(posedge _189) begin
        if (_800)
            imem_19 <= _162;
    end
    assign _792 = 6'b010010;
    assign _793 = imem_write_idx == _792;
    assign _794 = _160 & _793;
    always @(posedge _189) begin
        if (_794)
            imem_18 <= _162;
    end
    assign _786 = 6'b010001;
    assign _787 = imem_write_idx == _786;
    assign _788 = _160 & _787;
    always @(posedge _189) begin
        if (_788)
            imem_17 <= _162;
    end
    assign _780 = 6'b010000;
    assign _781 = imem_write_idx == _780;
    assign _782 = _160 & _781;
    always @(posedge _189) begin
        if (_782)
            imem_16 <= _162;
    end
    assign _774 = 6'b001111;
    assign _775 = imem_write_idx == _774;
    assign _776 = _160 & _775;
    always @(posedge _189) begin
        if (_776)
            imem_15 <= _162;
    end
    assign _768 = 6'b001110;
    assign _769 = imem_write_idx == _768;
    assign _770 = _160 & _769;
    always @(posedge _189) begin
        if (_770)
            imem_14 <= _162;
    end
    assign _762 = 6'b001101;
    assign _763 = imem_write_idx == _762;
    assign _764 = _160 & _763;
    always @(posedge _189) begin
        if (_764)
            imem_13 <= _162;
    end
    assign _756 = 6'b001100;
    assign _757 = imem_write_idx == _756;
    assign _758 = _160 & _757;
    always @(posedge _189) begin
        if (_758)
            imem_12 <= _162;
    end
    assign _750 = 6'b001011;
    assign _751 = imem_write_idx == _750;
    assign _752 = _160 & _751;
    always @(posedge _189) begin
        if (_752)
            imem_11 <= _162;
    end
    assign _744 = 6'b001010;
    assign _745 = imem_write_idx == _744;
    assign _746 = _160 & _745;
    always @(posedge _189) begin
        if (_746)
            imem_10 <= _162;
    end
    assign _738 = 6'b001001;
    assign _739 = imem_write_idx == _738;
    assign _740 = _160 & _739;
    always @(posedge _189) begin
        if (_740)
            imem_9 <= _162;
    end
    assign _732 = 6'b001000;
    assign _733 = imem_write_idx == _732;
    assign _734 = _160 & _733;
    always @(posedge _189) begin
        if (_734)
            imem_8 <= _162;
    end
    assign _726 = 6'b000111;
    assign _727 = imem_write_idx == _726;
    assign _728 = _160 & _727;
    always @(posedge _189) begin
        if (_728)
            imem_7 <= _162;
    end
    assign _720 = 6'b000110;
    assign _721 = imem_write_idx == _720;
    assign _722 = _160 & _721;
    always @(posedge _189) begin
        if (_722)
            imem_6 <= _162;
    end
    assign _714 = 6'b000101;
    assign _715 = imem_write_idx == _714;
    assign _716 = _160 & _715;
    always @(posedge _189) begin
        if (_716)
            imem_5 <= _162;
    end
    assign _708 = 6'b000100;
    assign _709 = imem_write_idx == _708;
    assign _710 = _160 & _709;
    always @(posedge _189) begin
        if (_710)
            imem_4 <= _162;
    end
    assign _702 = 6'b000011;
    assign _703 = imem_write_idx == _702;
    assign _704 = _160 & _703;
    always @(posedge _189) begin
        if (_704)
            imem_3 <= _162;
    end
    assign _696 = 6'b000010;
    assign _697 = imem_write_idx == _696;
    assign _698 = _160 & _697;
    always @(posedge _189) begin
        if (_698)
            imem_2 <= _162;
    end
    assign _690 = 6'b000001;
    assign _691 = imem_write_idx == _690;
    assign _692 = _160 & _691;
    always @(posedge _189) begin
        if (_692)
            imem_1 <= _162;
    end
    assign _684 = 6'b000000;
    assign imem_write_idx = imem_addr;
    assign _685 = imem_write_idx == _684;
    assign _160 = imem_write;
    assign _686 = _160 & _685;
    assign _162 = imem_data;
    always @(posedge _189) begin
        if (_686)
            imem_0 <= _162;
    end
    assign _459 = _363[4:0];
    assign _164 = ext2;
    assign _673 = _164[0:0];
    assign _674 = { _673,
                    _459 };
    always @* begin
        case (_674)
        0:
            _1074 <= imem_0;
        1:
            _1074 <= imem_1;
        2:
            _1074 <= imem_2;
        3:
            _1074 <= imem_3;
        4:
            _1074 <= imem_4;
        5:
            _1074 <= imem_5;
        6:
            _1074 <= imem_6;
        7:
            _1074 <= imem_7;
        8:
            _1074 <= imem_8;
        9:
            _1074 <= imem_9;
        10:
            _1074 <= imem_10;
        11:
            _1074 <= imem_11;
        12:
            _1074 <= imem_12;
        13:
            _1074 <= imem_13;
        14:
            _1074 <= imem_14;
        15:
            _1074 <= imem_15;
        16:
            _1074 <= imem_16;
        17:
            _1074 <= imem_17;
        18:
            _1074 <= imem_18;
        19:
            _1074 <= imem_19;
        20:
            _1074 <= imem_20;
        21:
            _1074 <= imem_21;
        22:
            _1074 <= imem_22;
        23:
            _1074 <= imem_23;
        24:
            _1074 <= imem_24;
        25:
            _1074 <= imem_25;
        26:
            _1074 <= imem_26;
        27:
            _1074 <= imem_27;
        28:
            _1074 <= imem_28;
        29:
            _1074 <= imem_29;
        30:
            _1074 <= imem_30;
        31:
            _1074 <= imem_31;
        32:
            _1074 <= imem_32;
        33:
            _1074 <= imem_33;
        34:
            _1074 <= imem_34;
        35:
            _1074 <= imem_35;
        36:
            _1074 <= imem_36;
        37:
            _1074 <= imem_37;
        38:
            _1074 <= imem_38;
        39:
            _1074 <= imem_39;
        40:
            _1074 <= imem_40;
        41:
            _1074 <= imem_41;
        42:
            _1074 <= imem_42;
        43:
            _1074 <= imem_43;
        44:
            _1074 <= imem_44;
        45:
            _1074 <= imem_45;
        46:
            _1074 <= imem_46;
        47:
            _1074 <= imem_47;
        48:
            _1074 <= imem_48;
        49:
            _1074 <= imem_49;
        50:
            _1074 <= imem_50;
        51:
            _1074 <= imem_51;
        52:
            _1074 <= imem_52;
        53:
            _1074 <= imem_53;
        54:
            _1074 <= imem_54;
        55:
            _1074 <= imem_55;
        56:
            _1074 <= imem_56;
        57:
            _1074 <= imem_57;
        58:
            _1074 <= imem_58;
        59:
            _1074 <= imem_59;
        60:
            _1074 <= imem_60;
        61:
            _1074 <= imem_61;
        62:
            _1074 <= imem_62;
        default:
            _1074 <= imem_63;
        endcase
    end
    assign _165 = _1074;
    assign _167 = instr_data;
    assign _169 = instr_sm;
    assign _217 = _169 == _481;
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
    sm
        sm_1
        ( .clk(_189),
          .rst_n(_187),
          .sm_num(_481),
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
          .imem_abandon(_84),
          .page(_358),
          .halt(_359),
          .step(_360),
          .lcu_wr(_361),
          .lcu_reg(_111),
          .lcu_wdata(_109),
          .dbg_sel(_107),
          .rb_word(_363[638:607]),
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
    assign _652 = _363[36:5];
    assign _654 = _652 & _653;
    assign _669 = _654 | _668;
    always @(posedge _189 or negedge _187) begin
        if (_187 == 0)
            pins_out_q <= _417;
        else
            pins_out_q <= _669;
    end
    assign pins_out = pins_out_q;
    assign pins_oe = pins_oe_q;
    assign irq = _630;
    assign rxf_data = rxf_data_0;
    assign fstat = _598;
    assign flevel = _581;
    assign fdebug = fdebug_q;
    assign dbg_pc0 = _461;
    assign dbg_pc1 = _460;
    assign dbg_pc2 = _459;
    assign dbg_pc3 = _458;
    assign dbg_x0 = _455;
    assign dbg_x1 = _454;
    assign dbg_x2 = _453;
    assign dbg_x3 = _452;
    assign dbg_y0 = _451;
    assign dbg_y1 = _450;
    assign dbg_y2 = _449;
    assign dbg_y3 = _448;
    assign dbg_isr0 = _447;
    assign dbg_isr1 = _446;
    assign dbg_isr2 = _445;
    assign dbg_isr3 = _444;
    assign dbg_osr0 = _443;
    assign dbg_osr1 = _442;
    assign dbg_osr2 = _441;
    assign dbg_osr3 = _440;
    assign dbg_cnt0 = _439;
    assign dbg_cnt1 = _438;
    assign dbg_cnt2 = _437;
    assign dbg_cnt3 = _436;
    assign dbg_exec_stalled0 = _435;
    assign dbg_exec_stalled1 = _434;
    assign dbg_exec_stalled2 = _433;
    assign dbg_exec_stalled3 = _432;
    assign dbg_phase0 = _429;
    assign dbg_phase1 = _428;
    assign dbg_phase2 = _427;
    assign dbg_phase3 = _426;
    assign dbg_instr0 = _126;
    assign dbg_instr1 = _97;
    assign dbg_instr2 = _165;
    assign dbg_instr3 = _423;
    assign dbg_word0 = _420;
    assign dbg_word1 = _419;
    assign dbg_word2 = _418;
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
    assign _670 = 32'b00111101010000000000001100000100;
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
