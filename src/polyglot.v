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
    rx_head,
    ext_d,
    rxf_sel,
    page,
    imem_abandon,
    irq_q,
    instr_data,
    tx_head,
    rx_level,
    tx_level,
    step,
    clkdiv_restart,
    halt,
    enable,
    tx_empty,
    rx_full,
    in_sel,
    lcu_wdata,
    lcu_reg,
    lcu_wr,
    dbg_sel,
    sm_num,
    cfg_smn,
    cfg_wr,
    rst_n,
    clk,
    cfg_wd,
    imem_word,
    restart,
    instr_write,
    clkdiv_frac,
    clkdiv_int,
    execctrl,
    pinctrl,
    shiftctrl,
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
    rb_word,
    ext_q,
    sh_fjoin
);

    input [31:0] rx_head;
    input ext_d;
    input rxf_sel;
    input page;
    input imem_abandon;
    input [7:0] irq_q;
    input [15:0] instr_data;
    input [31:0] tx_head;
    input [3:0] rx_level;
    input [3:0] tx_level;
    input step;
    input clkdiv_restart;
    input halt;
    input enable;
    input tx_empty;
    input rx_full;
    input [31:0] in_sel;
    input [31:0] lcu_wdata;
    input [1:0] lcu_reg;
    input lcu_wr;
    input [3:0] dbg_sel;
    input [1:0] sm_num;
    input [1:0] cfg_smn;
    input cfg_wr;
    input rst_n;
    input clk;
    input [31:0] cfg_wd;
    input [15:0] imem_word;
    input restart;
    input instr_write;
    input [7:0] clkdiv_frac;
    input [15:0] clkdiv_int;
    input [31:0] execctrl;
    input [31:0] pinctrl;
    input [31:0] shiftctrl;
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
    output ext_q;
    output [1:0] sh_fjoin;

    wire [1:0] _134;
    wire [31:0] _4;
    wire [3:0] _139;
    wire _140;
    wire _137;
    wire _138;
    wire _141;
    wire _136;
    wire _6;
    reg _142;
    wire [30:0] _727;
    wire [31:0] _728;
    wire [15:0] _725;
    wire [31:0] _726;
    wire [26:0] _423;
    wire [31:0] _724;
    wire [30:0] _421;
    wire [31:0] _422;
    reg [31:0] _987;
    wire _8;
    wire [31:0] _988;
    wire [4:0] _989;
    wire [16:0] _990;
    wire [20:0] _991;
    wire [31:0] _992;
    wire [31:0] _993;
    wire [31:0] _754;
    wire [31:0] _753;
    wire [31:0] _752;
    wire [24:0] _994;
    wire _20;
    wire _416;
    wire _417;
    wire exec_stalled_next;
    reg exec_stalled_q;
    wire [1:0] _985;
    wire [2:0] _983;
    wire [3:0] _1026;
    wire [3:0] imem_stall_base;
    wire [3:0] _1022;
    wire [3:0] imem_stall_next;
    reg [3:0] imem_stall_q;
    wire [3:0] _22;
    wire [3:0] _1019;
    wire [3:0] _1017;
    wire [3:0] _1015;
    wire [3:0] _1013;
    wire [3:0] _1008;
    wire [3:0] _1007;
    reg [3:0] _1011;
    wire [3:0] _1005;
    wire [3:0] _1006;
    wire [3:0] _1012;
    wire [3:0] _1014;
    wire [3:0] _1016;
    wire _1003;
    wire [3:0] _1018;
    wire [3:0] stall_code;
    wire [3:0] stall_reason_now;
    wire [3:0] _1037;
    wire [3:0] latch_stall_next;
    reg [3:0] latch_stall_q;
    wire [3:0] _23;
    wire _980;
    wire _981;
    wire [3:0] stall_reason;
    wire [31:0] dbg_cnt_0;
    wire _1043;
    wire illegal_0;
    wire _1045;
    wire rxstall_0;
    wire out_empty_stall;
    wire txstall_0;
    wire [31:0] rx_push_data_0;
    wire rx_push_0;
    wire _1051;
    wire _1052;
    wire tx_pop_0;
    wire _1083;
    wire _1084;
    wire [2:0] _1079;
    wire _1080;
    wire _1081;
    wire [2:0] _1076;
    wire _1077;
    wire _1078;
    wire [2:0] _1073;
    wire _1074;
    wire _1075;
    wire [2:0] _1070;
    wire _1071;
    wire _1072;
    wire [2:0] _1067;
    wire _1068;
    wire _1069;
    wire [2:0] _1064;
    wire _1065;
    wire _1066;
    wire [2:0] _1061;
    wire _1062;
    wire [1:0] _1056;
    wire _1057;
    wire wait_done;
    wire _1058;
    wire wait_irq_clr;
    wire irq_clr_now;
    wire _1060;
    wire _1063;
    wire [7:0] irq_clr_out;
    wire _1110;
    wire _1111;
    wire _1107;
    wire _1108;
    wire _1104;
    wire _1105;
    wire _1101;
    wire _1102;
    wire _1098;
    wire _1099;
    wire _1095;
    wire _1096;
    wire _1092;
    wire _1093;
    wire _1089;
    wire _1086;
    wire irq_set_now;
    wire _1090;
    wire [7:0] irq_set_out;
    wire [31:0] _1423;
    wire _1279;
    wire [1:0] _1280;
    wire [3:0] _1281;
    wire [7:0] _1282;
    wire [15:0] _1283;
    wire [31:0] _1284;
    wire [31:0] _1285;
    wire [31:0] dir_eff_val;
    wire [31:0] _1424;
    wire [31:0] ss_dir_val;
    wire [31:0] dir_val_out;
    wire _1426;
    wire [1:0] _1427;
    wire [3:0] _1428;
    wire [7:0] _1429;
    wire [15:0] _1430;
    wire [31:0] _1431;
    wire [31:0] _1432;
    wire [31:0] dir_eff_mask;
    wire [31:0] ss_dir_mask;
    wire [31:0] dir_mask_out;
    wire [31:0] _1477;
    wire [31:0] _1462;
    wire [1:0] _1286;
    wire [3:0] _1287;
    wire [7:0] _1288;
    wire [15:0] _1289;
    wire [31:0] _1290;
    wire [31:0] dir_new_val;
    wire _1450;
    wire [1:0] _1451;
    wire [3:0] _1452;
    wire [7:0] _1453;
    wire [15:0] _1454;
    wire [31:0] _1455;
    wire [31:0] _1456;
    wire [31:0] _1448;
    wire [15:0] _1321;
    wire [15:0] _1320;
    wire [31:0] _1322;
    wire [7:0] _1317;
    wire [23:0] _1316;
    wire [31:0] _1318;
    wire [3:0] _1313;
    wire [27:0] _1312;
    wire [31:0] _1314;
    wire [1:0] _1309;
    wire [29:0] _1308;
    wire [31:0] _1310;
    wire _1305;
    wire [30:0] _1304;
    wire [31:0] _1306;
    wire _1441;
    wire _39;
    wire [31:0] _1302;
    wire [31:0] _1299;
    wire [31:0] _1300;
    wire _1442;
    wire _40;
    wire [31:0] pin_data;
    wire _1298;
    wire [31:0] _1307;
    wire _1297;
    wire [31:0] _1311;
    wire _1296;
    wire [31:0] _1315;
    wire _1295;
    wire [31:0] _1319;
    wire _1294;
    wire [31:0] _1323;
    wire [31:0] pin_val;
    wire [31:0] _1449;
    wire [31:0] _1457;
    wire [1:0] _1443;
    wire [3:0] _1444;
    wire [7:0] _1445;
    wire [15:0] _1446;
    wire [31:0] _1447;
    wire [31:0] lvl_new_val;
    wire [31:0] _1459;
    wire [31:0] _1460;
    wire [31:0] _1461;
    reg [31:0] sticky_val_q;
    wire [31:0] _41;
    wire _1466;
    wire _1467;
    wire [1:0] _1468;
    wire [3:0] _1469;
    wire [7:0] _1470;
    wire [15:0] _1471;
    wire [31:0] _1472;
    wire [31:0] _1473;
    wire [31:0] lvl_eff_val;
    wire [31:0] _1478;
    wire [31:0] _1464;
    wire [15:0] _1139;
    wire [15:0] _1138;
    wire [31:0] _1140;
    wire [7:0] _1135;
    wire [23:0] _1134;
    wire [31:0] _1136;
    wire [3:0] _1131;
    wire [27:0] _1130;
    wire [31:0] _1132;
    wire [1:0] _1127;
    wire [29:0] _1126;
    wire [31:0] _1128;
    wire _1123;
    wire [30:0] _1122;
    wire [31:0] _1124;
    wire [4:0] _1120;
    wire [31:0] _1121;
    wire _1118;
    wire [31:0] _1125;
    wire _1117;
    wire [31:0] _1129;
    wire _1116;
    wire [31:0] _1133;
    wire _1115;
    wire [31:0] _1137;
    wire _1114;
    wire [31:0] _1141;
    wire [31:0] ss_val;
    wire [31:0] ss_lvl_val;
    wire [31:0] lvl_val_out;
    wire [1:0] _1433;
    wire [3:0] _1434;
    wire [7:0] _1435;
    wire [15:0] _1436;
    wire [31:0] _1437;
    wire [31:0] dir_new_mask;
    wire [31:0] _1480;
    wire [31:0] _43;
    wire [15:0] _1416;
    wire [15:0] _1415;
    wire [31:0] _1417;
    wire [7:0] _1412;
    wire [23:0] _1411;
    wire [31:0] _1413;
    wire [3:0] _1408;
    wire [27:0] _1407;
    wire [31:0] _1409;
    wire [1:0] _1404;
    wire [29:0] _1403;
    wire [31:0] _1405;
    wire _1400;
    wire [30:0] _1399;
    wire [31:0] _1401;
    wire [5:0] _1396;
    wire _1397;
    wire [5:0] _1394;
    wire _1395;
    wire [5:0] _1392;
    wire _1393;
    wire [5:0] _1390;
    wire _1391;
    wire [5:0] _1388;
    wire _1389;
    wire [5:0] _1386;
    wire _1387;
    wire [5:0] _1384;
    wire _1385;
    wire [5:0] _1382;
    wire _1383;
    wire [5:0] _1380;
    wire _1381;
    wire [5:0] _1378;
    wire _1379;
    wire [5:0] _1376;
    wire _1377;
    wire [5:0] _1374;
    wire _1375;
    wire [5:0] _1372;
    wire _1373;
    wire [5:0] _1370;
    wire _1371;
    wire [5:0] _1368;
    wire _1369;
    wire [5:0] _1366;
    wire _1367;
    wire [5:0] _1364;
    wire _1365;
    wire [5:0] _1362;
    wire _1363;
    wire [5:0] _1360;
    wire _1361;
    wire [5:0] _1358;
    wire _1359;
    wire [5:0] _1356;
    wire _1357;
    wire [5:0] _1354;
    wire _1355;
    wire [5:0] _1352;
    wire _1353;
    wire [5:0] _1350;
    wire _1351;
    wire [5:0] _1348;
    wire _1349;
    wire [5:0] _1346;
    wire _1347;
    wire [5:0] _1344;
    wire _1345;
    wire [5:0] _1342;
    wire _1343;
    wire [5:0] _1340;
    wire _1341;
    wire [5:0] _1338;
    wire _1339;
    wire [5:0] _1336;
    wire _1337;
    wire [2:0] _1332;
    wire [5:0] _1333;
    wire [5:0] _1330;
    wire [5:0] _1334;
    wire [5:0] _1329;
    wire _1335;
    wire [31:0] _1398;
    wire _1328;
    wire [31:0] _1402;
    wire _1327;
    wire [31:0] _1406;
    wire _1326;
    wire [31:0] _1410;
    wire _1325;
    wire [31:0] _1414;
    wire [4:0] _1292;
    wire set_write;
    wire [4:0] _1293;
    wire _1324;
    wire [31:0] pin_mask;
    wire [31:0] _1486;
    wire [1:0] _1481;
    wire [3:0] _1482;
    wire [7:0] _1483;
    wire [15:0] _1484;
    wire [31:0] _1485;
    wire [31:0] lvl_new_mask;
    wire [31:0] _1488;
    wire [31:0] _1489;
    wire [31:0] _1490;
    reg [31:0] sticky_mask_q;
    wire [31:0] _44;
    wire _1493;
    wire _1494;
    reg sticky_isdir_q;
    wire _45;
    wire _1505;
    wire _1277;
    wire _1278;
    wire _1506;
    wire [1:0] _1507;
    wire [3:0] _1508;
    wire [7:0] _1509;
    wire [15:0] _1510;
    wire [31:0] _1511;
    wire [31:0] _1512;
    wire _1273;
    wire set_dirs;
    wire _1270;
    wire out_dirs;
    wire dir_write_now;
    wire _1266;
    wire set_pins;
    wire _1262;
    wire mov_pins;
    wire _1259;
    wire out_pins;
    wire _1264;
    wire lvl_write_now;
    wire write_any;
    wire [31:0] lvl_eff_mask;
    wire _1251;
    wire [1:0] _1252;
    wire [3:0] _1253;
    wire [7:0] _1254;
    wire [15:0] _1255;
    wire [31:0] _1256;
    wire [31:0] _1475;
    wire _1242;
    wire _1497;
    wire latch_ss_next;
    reg latch_ss_q;
    wire _46;
    wire _1237;
    wire _1501;
    wire imem_ss_next;
    reg imem_ss_q;
    wire _47;
    wire imem_ss_base;
    wire ss_flag;
    wire _1240;
    wire _1241;
    wire ss_apply;
    wire [1:0] _1244;
    wire [3:0] _1245;
    wire [7:0] _1246;
    wire [15:0] _1247;
    wire [31:0] _1248;
    wire [15:0] _1234;
    wire [15:0] _1233;
    wire [31:0] _1235;
    wire [7:0] _1230;
    wire [23:0] _1229;
    wire [31:0] _1231;
    wire [3:0] _1226;
    wire [27:0] _1225;
    wire [31:0] _1227;
    wire [1:0] _1222;
    wire [29:0] _1221;
    wire [31:0] _1223;
    wire _1218;
    wire [30:0] _1217;
    wire [31:0] _1219;
    wire _1215;
    wire _1213;
    wire _1211;
    wire _1209;
    wire _1207;
    wire _1205;
    wire _1203;
    wire _1201;
    wire _1199;
    wire _1197;
    wire _1195;
    wire _1193;
    wire _1191;
    wire _1189;
    wire _1187;
    wire _1185;
    wire _1183;
    wire _1181;
    wire _1179;
    wire _1177;
    wire _1175;
    wire _1173;
    wire _1171;
    wire _1169;
    wire _1167;
    wire _1165;
    wire _1163;
    wire _1161;
    wire _1159;
    wire _1157;
    wire _1155;
    wire [4:0] _1150;
    wire [5:0] _1151;
    wire [5:0] _1149;
    wire [5:0] ss_nbits;
    wire _1153;
    wire [31:0] _1216;
    wire _1146;
    wire [31:0] _1220;
    wire _1145;
    wire [31:0] _1224;
    wire _1144;
    wire [31:0] _1228;
    wire _1143;
    wire [31:0] _1232;
    wire [4:0] _1113;
    wire _1142;
    wire [31:0] _1236;
    wire [31:0] ss_mask;
    wire [31:0] ss_lvl_mask;
    wire [31:0] lvl_mask_out;
    wire [4:0] _718;
    wire [4:0] _716;
    wire [4:0] _546;
    wire [4:0] _717;
    wire [4:0] pc_target;
    wire [4:0] _494;
    wire [4:0] _492;
    wire [4:0] _493;
    wire [4:0] _490;
    wire _491;
    wire [4:0] pc_adv;
    wire [4:0] _49;
    wire _488;
    wire imem_done;
    wire [4:0] _496;
    wire _485;
    wire mov_pc;
    wire _477;
    wire out_pc;
    wire _470;
    wire _468;
    wire _467;
    wire _466;
    wire _465;
    wire _464;
    wire _463;
    wire _462;
    wire _461;
    wire _460;
    wire _459;
    wire _458;
    wire _457;
    wire _456;
    wire _455;
    wire _454;
    wire _453;
    wire _452;
    wire _451;
    wire _450;
    wire _449;
    wire _448;
    wire _447;
    wire _446;
    wire _445;
    wire _444;
    wire _443;
    wire _442;
    wire _441;
    wire _440;
    wire _439;
    wire _438;
    wire _437;
    wire [4:0] _436;
    reg _469;
    wire _434;
    wire _435;
    wire _433;
    wire _432;
    wire _430;
    wire _429;
    reg jmp_cond_val;
    wire _425;
    wire _154;
    wire _155;
    wire _166;
    wire _169;
    wire _1515;
    wire latch_forced_next;
    reg latch_forced_q;
    wire _50;
    wire _1519;
    wire _1028;
    wire clr_latch_scope;
    wire latch_irqw_next;
    reg latch_irqw_q;
    wire _51;
    reg page_prev_q;
    wire _52;
    wire _54;
    wire page_chg;
    wire _409;
    wire [4:0] _1539;
    wire [4:0] _1534;
    wire exec_form;
    wire [4:0] _1536;
    wire _1531;
    wire _1529;
    wire complete;
    wire _1532;
    wire [4:0] _1537;
    wire _1527;
    wire _1525;
    wire _1526;
    wire dec_now;
    wire [4:0] delay_next;
    wire [4:0] _1542;
    reg [4:0] delay_q;
    wire [4:0] _55;
    wire delay_zero;
    wire _171;
    wire _172;
    wire attempt_imem;
    wire _1546;
    wire _57;
    wire pc_write_latch;
    wire _998;
    wire imem_clr;
    wire imem_irqw_next;
    reg imem_irqw_q;
    wire _58;
    wire imem_irqw_base;
    wire irq_state;
    wire _412;
    wire _413;
    wire _406;
    wire _403;
    wire _404;
    wire _401;
    wire _400;
    wire _402;
    wire irq_set_form;
    wire irqw_form;
    wire irq_stall;
    wire _395;
    wire _392;
    wire _391;
    wire _390;
    wire _389;
    wire _388;
    wire _387;
    wire _386;
    wire [7:0] _60;
    wire _385;
    wire [1:0] _381;
    wire [1:0] _382;
    wire _380;
    wire [2:0] _383;
    wire [2:0] _379;
    wire _378;
    wire [2:0] flag_idx;
    reg flag_val;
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
    wire _348;
    wire _347;
    wire _346;
    wire _345;
    reg _377;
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
    wire _287;
    wire _286;
    wire [4:0] _283;
    reg _318;
    wire [1:0] _282;
    reg wait_bit;
    wire wait_cond;
    wire _397;
    wire _280;
    wire _279;
    wire _281;
    wire wait_stall;
    wire _237;
    wire pull_stall;
    wire _215;
    wire push_stall;
    wire _240;
    wire _267;
    wire _268;
    wire _278;
    wire _399;
    wire stall;
    wire _995;
    wire latch_done;
    wire _1589;
    wire _1030;
    wire _473;
    wire _270;
    wire _195;
    wire [2:0] _184;
    wire [15:0] _62;
    wire [15:0] _1582;
    wire [31:0] _714;
    wire _711;
    wire _710;
    wire _709;
    wire _708;
    wire _707;
    wire _706;
    wire _705;
    wire _704;
    wire _703;
    wire _702;
    wire _701;
    wire _700;
    wire _699;
    wire _698;
    wire _697;
    wire _696;
    wire _695;
    wire _694;
    wire _693;
    wire _692;
    wire _691;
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
    wire [31:0] _712;
    wire [15:0] _676;
    wire [31:0] _677;
    wire [23:0] _672;
    wire [7:0] _671;
    wire [31:0] _673;
    wire [27:0] _668;
    wire [31:0] _669;
    wire [29:0] _664;
    wire [31:0] _665;
    wire [30:0] _660;
    wire [31:0] _661;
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
    wire _627;
    wire _626;
    wire _625;
    wire [31:0] _657;
    wire [31:0] _64;
    wire _543;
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
    wire [31:0] _544;
    wire [31:0] _511;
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
    wire _578;
    wire _576;
    wire _574;
    wire _572;
    wire _570;
    wire _568;
    wire _566;
    wire _564;
    wire _562;
    wire _560;
    wire [31:0] _623;
    wire [31:0] _1550;
    wire [31:0] _65;
    reg [31:0] _558;
    wire [31:0] in_data;
    wire [31:0] _916;
    wire _913;
    wire _912;
    wire _911;
    wire _910;
    wire _909;
    wire _908;
    wire _907;
    wire _906;
    wire _905;
    wire _904;
    wire _903;
    wire _902;
    wire _901;
    wire _900;
    wire _899;
    wire _898;
    wire _897;
    wire _896;
    wire _895;
    wire _894;
    wire _893;
    wire _892;
    wire _891;
    wire _890;
    wire _889;
    wire _888;
    wire _887;
    wire _886;
    wire _885;
    wire _884;
    wire _883;
    wire _882;
    wire [31:0] _914;
    wire [15:0] _878;
    wire [31:0] _879;
    wire [23:0] _874;
    wire [31:0] _875;
    wire [27:0] _870;
    wire [31:0] _871;
    wire [29:0] _866;
    wire [31:0] _867;
    wire [30:0] _862;
    wire [31:0] _863;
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
    wire _827;
    wire [31:0] _859;
    wire [31:0] _826;
    wire [31:0] _860;
    wire _825;
    wire [31:0] _864;
    wire _824;
    wire [31:0] _868;
    wire _823;
    wire [31:0] _872;
    wire _822;
    wire [31:0] _876;
    wire [4:0] _820;
    wire _821;
    wire [31:0] _880;
    wire [5:0] _818;
    wire _819;
    wire [31:0] _881;
    wire _816;
    wire _815;
    wire shift_a_left;
    wire [31:0] osr_shifted;
    wire [31:0] shift_a_out;
    wire [31:0] isr_new_in;
    wire [31:0] _918;
    wire _812;
    wire [31:0] _919;
    wire [31:0] _920;
    wire [31:0] isr_next;
    wire [31:0] _923;
    reg [31:0] isr_q;
    wire [31:0] _66;
    wire [3:0] _68;
    wire _503;
    wire [3:0] _501;
    wire [3:0] _70;
    wire _502;
    wire _192;
    wire _189;
    wire _190;
    wire _193;
    wire [31:0] _187;
    wire [31:0] _185;
    wire [31:0] _186;
    reg [31:0] _194;
    wire _500;
    wire status_bit;
    wire [1:0] _505;
    wire [3:0] _506;
    wire [7:0] _507;
    wire [15:0] _508;
    wire [31:0] _509;
    wire [31:0] _1551;
    wire [31:0] _71;
    wire [31:0] _792;
    wire [31:0] _793;
    wire _787;
    wire set_y;
    wire [31:0] _789;
    wire _784;
    wire out_y;
    wire [31:0] _790;
    wire _781;
    wire mov_y;
    wire [31:0] _791;
    wire _778;
    wire y_dec;
    wire [31:0] y_next;
    reg [31:0] y_q;
    wire [31:0] _72;
    wire [31:0] _773;
    wire [31:0] _768;
    wire _765;
    wire set_x;
    wire [31:0] _769;
    wire _762;
    wire out_x;
    wire [31:0] _770;
    wire _759;
    wire mov_x;
    wire [31:0] _771;
    wire [2:0] _427;
    wire _756;
    wire x_dec;
    wire [31:0] x_next;
    reg [31:0] x_q;
    wire [31:0] _73;
    wire [15:0] _342;
    wire [15:0] _341;
    wire [31:0] _343;
    wire [23:0] _338;
    wire [7:0] _337;
    wire [31:0] _339;
    wire [27:0] _334;
    wire [3:0] _333;
    wire [31:0] _335;
    wire [29:0] _330;
    wire [1:0] _329;
    wire [31:0] _331;
    wire [30:0] _326;
    wire _325;
    wire [31:0] _327;
    wire [23:0] _284;
    wire [7:0] _1552;
    wire [7:0] _74;
    wire [31:0] in_sel_0;
    wire _324;
    wire [31:0] _328;
    wire _323;
    wire [31:0] _332;
    wire _322;
    wire [31:0] _336;
    wire _321;
    wire [31:0] _340;
    wire [4:0] _319;
    wire _320;
    wire [31:0] _344;
    wire [2:0] _498;
    reg [31:0] mov_src_val;
    wire [1:0] _497;
    reg [31:0] mov_data;
    wire [31:0] _972;
    wire [31:0] _973;
    wire [31:0] _974;
    wire _941;
    wire [5:0] _935;
    wire [6:0] _932;
    wire [6:0] _930;
    wire [5:0] _1560;
    wire _969;
    wire _964;
    wire _958;
    wire _955;
    wire _956;
    wire _952;
    wire _953;
    wire _950;
    wire _76;
    reg step_q;
    wire _78;
    wire [7:0] _157;
    wire _150;
    wire _147;
    wire _148;
    wire _151;
    wire [31:0] _145;
    wire [31:0] _143;
    wire [31:0] _144;
    reg [31:0] _152;
    wire [15:0] _156;
    wire [25:0] _159;
    wire _160;
    wire _80;
    wire tick;
    wire _82;
    wire tick_en;
    wire _949;
    wire _951;
    wire _954;
    wire _957;
    wire _959;
    wire _965;
    wire tx_pop_refill;
    wire _967;
    wire mov_osr;
    wire _238;
    wire _961;
    wire _960;
    wire pull_nb_empty;
    wire _946;
    wire _231;
    wire _224;
    wire _232;
    wire _222;
    wire _223;
    wire _233;
    wire pull_noop;
    wire _235;
    wire _218;
    wire _217;
    wire _219;
    wire pull_try;
    wire pull_data;
    wire pull_clr;
    wire _84;
    wire _943;
    wire _1553;
    wire _85;
    wire _276;
    wire [5:0] _228;
    wire [4:0] _225;
    wire _227;
    wire [5:0] _230;
    wire _272;
    wire _273;
    wire autopull_hit;
    wire _275;
    wire out_hit;
    wire out_refill_stall;
    wire _1554;
    wire _1555;
    wire _1556;
    wire [5:0] _1558;
    wire [5:0] osr_cnt_next;
    wire [5:0] _1563;
    reg [5:0] osr_cnt_q;
    wire [5:0] _86;
    wire [6:0] _929;
    wire [6:0] _931;
    wire _933;
    wire _934;
    wire [5:0] osr_cnt_after;
    wire _938;
    wire _939;
    wire _220;
    wire _749;
    wire [5:0] _259;
    wire [6:0] _254;
    wire vdd;
    wire _813;
    wire in_shift;
    wire [5:0] _1568;
    wire _809;
    wire push_fire;
    wire _214;
    wire _806;
    wire [5:0] _207;
    wire [4:0] _204;
    wire _206;
    wire [5:0] _209;
    wire _210;
    wire _202;
    wire _203;
    wire push_noop;
    wire _212;
    wire _200;
    wire _199;
    wire _201;
    wire push_try;
    wire _807;
    wire push_drop;
    wire push_clr;
    wire _88;
    wire _804;
    wire _803;
    wire in_push;
    wire _1567;
    wire [5:0] _1570;
    wire _801;
    wire out_isr;
    wire [5:0] _1571;
    wire _798;
    wire mov_isr;
    wire [5:0] isr_cnt_next;
    wire [5:0] _1575;
    reg [5:0] isr_cnt_q;
    wire [5:0] _89;
    wire gnd;
    wire [6:0] _252;
    wire [6:0] _255;
    wire _257;
    wire _258;
    wire [5:0] isr_cnt_new;
    wire _262;
    wire _263;
    wire _251;
    wire in_thr_hit;
    wire _249;
    wire in_now;
    wire _265;
    wire in_stall;
    wire _747;
    wire _1579;
    wire _90;
    wire lcu_short;
    wire _745;
    wire [2:0] _244;
    wire _246;
    wire _241;
    wire _243;
    wire in_lcu;
    wire _746;
    wire in_fire;
    wire _744;
    wire _181;
    wire _178;
    wire _179;
    wire _182;
    wire [31:0] _176;
    reg [31:0] _183;
    wire [4:0] _743;
    wire _741;
    wire [2:0] _475;
    wire _738;
    wire _739;
    wire out_pins1;
    wire [4:0] _736;
    wire [2:0] _732;
    wire _734;
    wire _730;
    wire _729;
    wire _731;
    wire set_lcu_fire;
    wire [31:0] _92;
    wire [31:0] _94;
    wire [1:0] _96;
    wire _98;
    wire [311:0] _751;
    wire _1580;
    wire _99;
    wire _926;
    wire out_shift;
    wire _928;
    wire _940;
    wire out_refill_after;
    wire _945;
    wire _948;
    wire _971;
    wire [31:0] osr_next;
    reg [31:0] osr_q;
    wire [31:0] _100;
    wire [31:0] _658;
    wire _557;
    wire [31:0] _662;
    wire _556;
    wire [31:0] _666;
    wire _555;
    wire [31:0] _670;
    wire _554;
    wire [31:0] _674;
    wire [4:0] _552;
    wire _553;
    wire [31:0] _678;
    wire [5:0] _253;
    wire [5:0] _549;
    wire _551;
    wire [31:0] _679;
    wire _242;
    wire [31:0] shift_b_out;
    wire [3:0] _102;
    wire _131;
    wire [1:0] _104;
    wire [1:0] _106;
    wire _128;
    wire _108;
    wire _129;
    wire _132;
    wire [31:0] _126;
    wire _110;
    wire _112;
    wire [31:0] _124;
    wire [31:0] _114;
    wire [31:0] _125;
    reg [31:0] _133;
    wire _547;
    wire [31:0] out_data;
    wire [15:0] _1581;
    wire [2:0] _483;
    wire _1033;
    wire _481;
    wire _480;
    wire _482;
    wire mov_exec;
    wire [15:0] exec_lo16;
    wire [15:0] _1584;
    wire [15:0] latch_instr_next;
    reg [15:0] latch_instr_q;
    wire [15:0] _115;
    wire [15:0] _117;
    wire [15:0] word;
    wire [27:0] _197;
    wire ok;
    wire _269;
    wire _271;
    wire out_run;
    wire out_exec;
    wire exec_set;
    wire _1590;
    wire _119;
    wire _1591;
    wire _121;
    wire latch_valid_next;
    reg latch_valid_q;
    wire _122;
    wire forced_act;
    wire attempt_latch;
    wire attempt;
    wire _424;
    wire _426;
    wire jmp_taken;
    wire _479;
    wire pc_write_now;
    wire [4:0] pc_next;
    reg [4:0] pc_q;
    assign _134 = _133[31:30];
    assign _4 = rx_head;
    assign _139 = 4'b0110;
    assign _140 = _102 == _139;
    assign _137 = _106 == _104;
    assign _138 = _108 & _137;
    assign _141 = _138 & _140;
    assign _136 = 1'b0;
    assign _6 = ext_d;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            _142 <= gnd;
        else
            if (_141)
                _142 <= _6;
    end
    assign _727 = 31'b0000000000000000000000000000000;
    assign _728 = { _727,
                    _142 };
    assign _725 = 16'b0000000000000000;
    assign _726 = { _725,
                    _117 };
    assign _423 = 27'b000000000000000000000000000;
    assign _724 = { _423,
                    pc_q };
    assign _421 = _194[30:0];
    assign _422 = { exec_stalled_q,
                    _421 };
    always @* begin
        case (_102)
        0:
            _987 <= _152;
        1:
            _987 <= _422;
        2:
            _987 <= _133;
        3:
            _987 <= _724;
        4:
            _987 <= _726;
        5:
            _987 <= _183;
        6:
            _987 <= _728;
        7:
            _987 <= _752;
        8:
            _987 <= _753;
        9:
            _987 <= _754;
        10:
            _987 <= _71;
        11:
            _987 <= x_q;
        12:
            _987 <= y_q;
        13:
            _987 <= isr_q;
        14:
            _987 <= osr_q;
        default:
            _987 <= dbg_cnt_0;
        endcase
    end
    assign _8 = rxf_sel;
    assign _988 = _8 ? _4 : _987;
    assign _989 = _751[311:307];
    assign _990 = _751[306:290];
    assign _991 = _751[289:269];
    assign _992 = _751[268:237];
    assign _993 = _751[236:205];
    assign _754 = _751[204:173];
    assign _753 = _751[172:141];
    assign _752 = _751[140:109];
    assign _994 = _159[25:1];
    assign _20 = exec_stalled_q;
    assign _416 = forced_act ? stall : _20;
    assign _417 = _121 ? gnd : _416;
    assign exec_stalled_next = _119 ? gnd : _417;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            exec_stalled_q <= gnd;
        else
            exec_stalled_q <= exec_stalled_next;
    end
    assign _985 = 2'b00;
    assign _983 = 3'b000;
    assign _1026 = 4'b0000;
    assign imem_stall_base = page_chg ? _1026 : _22;
    assign _1022 = attempt_imem ? stall_reason_now : imem_stall_base;
    assign imem_stall_next = imem_clr ? _1026 : _1022;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            imem_stall_q <= _1026;
        else
            imem_stall_q <= imem_stall_next;
    end
    assign _22 = imem_stall_q;
    assign _1019 = 4'b1000;
    assign _1017 = 4'b0010;
    assign _1015 = 4'b0001;
    assign _1013 = 4'b0011;
    assign _1008 = 4'b0101;
    assign _1007 = 4'b0100;
    always @* begin
        case (_282)
        0:
            _1011 <= _1007;
        1:
            _1011 <= _1008;
        2:
            _1011 <= _139;
        default:
            _1011 <= _139;
        endcase
    end
    assign _1005 = 4'b0111;
    assign _1006 = irq_stall ? _1005 : _1026;
    assign _1012 = wait_stall ? _1011 : _1006;
    assign _1014 = out_hit ? _1013 : _1012;
    assign _1016 = pull_stall ? _1015 : _1014;
    assign _1003 = push_stall | in_stall;
    assign _1018 = _1003 ? _1017 : _1016;
    assign stall_code = lcu_short ? _1019 : _1018;
    assign stall_reason_now = stall ? stall_code : _1026;
    assign _1037 = attempt_latch ? stall_reason_now : _23;
    assign latch_stall_next = clr_latch_scope ? _1026 : _1037;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            latch_stall_q <= _1026;
        else
            latch_stall_q <= latch_stall_next;
    end
    assign _23 = latch_stall_q;
    assign _980 = _23 == _1026;
    assign _981 = ~ _980;
    assign stall_reason = _981 ? _23 : _22;
    assign dbg_cnt_0 = { _1026,
                         stall_reason,
                         _983,
                         _55,
                         _985,
                         _86,
                         _985,
                         _89 };
    assign _1043 = ~ ok;
    assign illegal_0 = attempt & _1043;
    assign _1045 = push_stall | push_drop;
    assign rxstall_0 = _1045 | in_stall;
    assign out_empty_stall = out_hit & _84;
    assign txstall_0 = pull_stall | out_empty_stall;
    assign rx_push_data_0 = in_push ? isr_new_in : _66;
    assign rx_push_0 = push_fire | in_push;
    assign _1051 = pull_data | out_refill_stall;
    assign _1052 = _1051 | out_refill_after;
    assign tx_pop_0 = _1052 | tx_pop_refill;
    assign _1083 = flag_idx == _983;
    assign _1084 = _1060 & _1083;
    assign _1079 = 3'b001;
    assign _1080 = flag_idx == _1079;
    assign _1081 = _1060 & _1080;
    assign _1076 = 3'b010;
    assign _1077 = flag_idx == _1076;
    assign _1078 = _1060 & _1077;
    assign _1073 = 3'b011;
    assign _1074 = flag_idx == _1073;
    assign _1075 = _1060 & _1074;
    assign _1070 = 3'b100;
    assign _1071 = flag_idx == _1070;
    assign _1072 = _1060 & _1071;
    assign _1067 = 3'b101;
    assign _1068 = flag_idx == _1067;
    assign _1069 = _1060 & _1068;
    assign _1064 = 3'b110;
    assign _1065 = flag_idx == _1064;
    assign _1066 = _1060 & _1065;
    assign _1061 = 3'b111;
    assign _1062 = flag_idx == _1061;
    assign _1056 = 2'b10;
    assign _1057 = _282 == _1056;
    assign wait_done = _281 & wait_cond;
    assign _1058 = wait_done & _1057;
    assign wait_irq_clr = _1058 & _395;
    assign irq_clr_now = _402 & _403;
    assign _1060 = irq_clr_now | wait_irq_clr;
    assign _1063 = _1060 & _1062;
    assign irq_clr_out = { _1063,
                           _1066,
                           _1069,
                           _1072,
                           _1075,
                           _1078,
                           _1081,
                           _1084 };
    assign _1110 = flag_idx == _983;
    assign _1111 = irq_set_now & _1110;
    assign _1107 = flag_idx == _1079;
    assign _1108 = irq_set_now & _1107;
    assign _1104 = flag_idx == _1076;
    assign _1105 = irq_set_now & _1104;
    assign _1101 = flag_idx == _1073;
    assign _1102 = irq_set_now & _1101;
    assign _1098 = flag_idx == _1070;
    assign _1099 = irq_set_now & _1098;
    assign _1095 = flag_idx == _1067;
    assign _1096 = irq_set_now & _1095;
    assign _1092 = flag_idx == _1064;
    assign _1093 = irq_set_now & _1092;
    assign _1089 = flag_idx == _1061;
    assign _1086 = ~ irq_state;
    assign irq_set_now = irq_set_form & _1086;
    assign _1090 = irq_set_now & _1089;
    assign irq_set_out = { _1090,
                           _1093,
                           _1096,
                           _1099,
                           _1102,
                           _1105,
                           _1108,
                           _1111 };
    assign _1423 = ~ ss_dir_mask;
    assign _1279 = _1278 & _45;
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
    assign _1285 = _1284 & _41;
    assign dir_eff_val = write_any ? dir_new_val : _1285;
    assign _1424 = dir_eff_val & _1423;
    assign ss_dir_val = ss_val & _1256;
    assign dir_val_out = ss_dir_val | _1424;
    assign _1426 = _1278 & _45;
    assign _1427 = { _1426,
                     _1426 };
    assign _1428 = { _1427,
                     _1427 };
    assign _1429 = { _1428,
                     _1428 };
    assign _1430 = { _1429,
                     _1429 };
    assign _1431 = { _1430,
                     _1430 };
    assign _1432 = _1431 & _44;
    assign dir_eff_mask = write_any ? dir_new_mask : _1432;
    assign ss_dir_mask = ss_mask & _1256;
    assign dir_mask_out = ss_dir_mask | dir_eff_mask;
    assign _1477 = ~ ss_lvl_mask;
    assign _1462 = 32'b00000000000000000000000000000000;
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
    assign dir_new_val = _1290 & pin_val;
    assign _1450 = ~ _39;
    assign _1451 = { _1450,
                     _1450 };
    assign _1452 = { _1451,
                     _1451 };
    assign _1453 = { _1452,
                     _1452 };
    assign _1454 = { _1453,
                     _1453 };
    assign _1455 = { _1454,
                     _1454 };
    assign _1456 = _43 & _1455;
    assign _1448 = ~ _43;
    assign _1321 = _1319[31:16];
    assign _1320 = _1319[15:0];
    assign _1322 = { _1320,
                     _1321 };
    assign _1317 = _1315[31:24];
    assign _1316 = _1315[23:0];
    assign _1318 = { _1316,
                     _1317 };
    assign _1313 = _1311[31:28];
    assign _1312 = _1311[27:0];
    assign _1314 = { _1312,
                     _1313 };
    assign _1309 = _1307[31:30];
    assign _1308 = _1307[29:0];
    assign _1310 = { _1308,
                     _1309 };
    assign _1305 = pin_data[31:31];
    assign _1304 = pin_data[30:0];
    assign _1306 = { _1304,
                     _1305 };
    assign _1441 = _751[11:11];
    assign _39 = _1441;
    assign _1302 = { _727,
                     _39 };
    assign _1299 = set_write ? _768 : out_data;
    assign _1300 = mov_pins ? mov_data : _1299;
    assign _1442 = _751[10:10];
    assign _40 = _1442;
    assign pin_data = _40 ? _1302 : _1300;
    assign _1298 = _1293[0:0];
    assign _1307 = _1298 ? _1306 : pin_data;
    assign _1297 = _1293[1:1];
    assign _1311 = _1297 ? _1310 : _1307;
    assign _1296 = _1293[2:2];
    assign _1315 = _1296 ? _1314 : _1311;
    assign _1295 = _1293[3:3];
    assign _1319 = _1295 ? _1318 : _1315;
    assign _1294 = _1293[4:4];
    assign _1323 = _1294 ? _1322 : _1319;
    assign pin_val = _1323 & pin_mask;
    assign _1449 = pin_val & _1448;
    assign _1457 = _1449 | _1456;
    assign _1443 = { lvl_write_now,
                     lvl_write_now };
    assign _1444 = { _1443,
                     _1443 };
    assign _1445 = { _1444,
                     _1444 };
    assign _1446 = { _1445,
                     _1445 };
    assign _1447 = { _1446,
                     _1446 };
    assign lvl_new_val = _1447 & _1457;
    assign _1459 = dir_write_now ? dir_new_val : lvl_new_val;
    assign _1460 = write_any ? _1459 : _41;
    assign _1461 = _119 ? _1462 : _1460;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            sticky_val_q <= _1462;
        else
            sticky_val_q <= _1461;
    end
    assign _41 = sticky_val_q;
    assign _1466 = ~ _45;
    assign _1467 = _1278 & _1466;
    assign _1468 = { _1467,
                     _1467 };
    assign _1469 = { _1468,
                     _1468 };
    assign _1470 = { _1469,
                     _1469 };
    assign _1471 = { _1470,
                     _1470 };
    assign _1472 = { _1471,
                     _1471 };
    assign _1473 = _1472 & _41;
    assign lvl_eff_val = write_any ? lvl_new_val : _1473;
    assign _1478 = lvl_eff_val & _1477;
    assign _1464 = ~ _1256;
    assign _1139 = _1137[31:16];
    assign _1138 = _1137[15:0];
    assign _1140 = { _1138,
                     _1139 };
    assign _1135 = _1133[31:24];
    assign _1134 = _1133[23:0];
    assign _1136 = { _1134,
                     _1135 };
    assign _1131 = _1129[31:28];
    assign _1130 = _1129[27:0];
    assign _1132 = { _1130,
                     _1131 };
    assign _1127 = _1125[31:30];
    assign _1126 = _1125[29:0];
    assign _1128 = { _1126,
                     _1127 };
    assign _1123 = _1121[31:31];
    assign _1122 = _1121[30:0];
    assign _1124 = { _1122,
                     _1123 };
    assign _1120 = _197[16:12];
    assign _1121 = { _423,
                     _1120 };
    assign _1118 = _1113[0:0];
    assign _1125 = _1118 ? _1124 : _1121;
    assign _1117 = _1113[1:1];
    assign _1129 = _1117 ? _1128 : _1125;
    assign _1116 = _1113[2:2];
    assign _1133 = _1116 ? _1132 : _1129;
    assign _1115 = _1113[3:3];
    assign _1137 = _1115 ? _1136 : _1133;
    assign _1114 = _1113[4:4];
    assign _1141 = _1114 ? _1140 : _1137;
    assign ss_val = _1141 & ss_mask;
    assign ss_lvl_val = ss_val & _1464;
    assign lvl_val_out = ss_lvl_val | _1478;
    assign _1433 = { dir_write_now,
                     dir_write_now };
    assign _1434 = { _1433,
                     _1433 };
    assign _1435 = { _1434,
                     _1434 };
    assign _1436 = { _1435,
                     _1435 };
    assign _1437 = { _1436,
                     _1436 };
    assign dir_new_mask = _1437 & pin_mask;
    assign _1480 = _751[43:12];
    assign _43 = _1480;
    assign _1416 = _1414[31:16];
    assign _1415 = _1414[15:0];
    assign _1417 = { _1415,
                     _1416 };
    assign _1412 = _1410[31:24];
    assign _1411 = _1410[23:0];
    assign _1413 = { _1411,
                     _1412 };
    assign _1408 = _1406[31:28];
    assign _1407 = _1406[27:0];
    assign _1409 = { _1407,
                     _1408 };
    assign _1404 = _1402[31:30];
    assign _1403 = _1402[29:0];
    assign _1405 = { _1403,
                     _1404 };
    assign _1400 = _1398[31:31];
    assign _1399 = _1398[30:0];
    assign _1401 = { _1399,
                     _1400 };
    assign _1396 = 6'b000000;
    assign _1397 = _1396 < _1334;
    assign _1394 = 6'b000001;
    assign _1395 = _1394 < _1334;
    assign _1392 = 6'b000010;
    assign _1393 = _1392 < _1334;
    assign _1390 = 6'b000011;
    assign _1391 = _1390 < _1334;
    assign _1388 = 6'b000100;
    assign _1389 = _1388 < _1334;
    assign _1386 = 6'b000101;
    assign _1387 = _1386 < _1334;
    assign _1384 = 6'b000110;
    assign _1385 = _1384 < _1334;
    assign _1382 = 6'b000111;
    assign _1383 = _1382 < _1334;
    assign _1380 = 6'b001000;
    assign _1381 = _1380 < _1334;
    assign _1378 = 6'b001001;
    assign _1379 = _1378 < _1334;
    assign _1376 = 6'b001010;
    assign _1377 = _1376 < _1334;
    assign _1374 = 6'b001011;
    assign _1375 = _1374 < _1334;
    assign _1372 = 6'b001100;
    assign _1373 = _1372 < _1334;
    assign _1370 = 6'b001101;
    assign _1371 = _1370 < _1334;
    assign _1368 = 6'b001110;
    assign _1369 = _1368 < _1334;
    assign _1366 = 6'b001111;
    assign _1367 = _1366 < _1334;
    assign _1364 = 6'b010000;
    assign _1365 = _1364 < _1334;
    assign _1362 = 6'b010001;
    assign _1363 = _1362 < _1334;
    assign _1360 = 6'b010010;
    assign _1361 = _1360 < _1334;
    assign _1358 = 6'b010011;
    assign _1359 = _1358 < _1334;
    assign _1356 = 6'b010100;
    assign _1357 = _1356 < _1334;
    assign _1354 = 6'b010101;
    assign _1355 = _1354 < _1334;
    assign _1352 = 6'b010110;
    assign _1353 = _1352 < _1334;
    assign _1350 = 6'b010111;
    assign _1351 = _1350 < _1334;
    assign _1348 = 6'b011000;
    assign _1349 = _1348 < _1334;
    assign _1346 = 6'b011001;
    assign _1347 = _1346 < _1334;
    assign _1344 = 6'b011010;
    assign _1345 = _1344 < _1334;
    assign _1342 = 6'b011011;
    assign _1343 = _1342 < _1334;
    assign _1340 = 6'b011100;
    assign _1341 = _1340 < _1334;
    assign _1338 = 6'b011101;
    assign _1339 = _1338 < _1334;
    assign _1336 = 6'b011110;
    assign _1337 = _1336 < _1334;
    assign _1332 = _183[28:26];
    assign _1333 = { _983,
                     _1332 };
    assign _1330 = _183[25:20];
    assign _1334 = set_write ? _1333 : _1330;
    assign _1329 = 6'b011111;
    assign _1335 = _1329 < _1334;
    assign _1398 = { _1335,
                     _1337,
                     _1339,
                     _1341,
                     _1343,
                     _1345,
                     _1347,
                     _1349,
                     _1351,
                     _1353,
                     _1355,
                     _1357,
                     _1359,
                     _1361,
                     _1363,
                     _1365,
                     _1367,
                     _1369,
                     _1371,
                     _1373,
                     _1375,
                     _1377,
                     _1379,
                     _1381,
                     _1383,
                     _1385,
                     _1387,
                     _1389,
                     _1391,
                     _1393,
                     _1395,
                     _1397 };
    assign _1328 = _1293[0:0];
    assign _1402 = _1328 ? _1401 : _1398;
    assign _1327 = _1293[1:1];
    assign _1406 = _1327 ? _1405 : _1402;
    assign _1326 = _1293[2:2];
    assign _1410 = _1326 ? _1409 : _1406;
    assign _1325 = _1293[3:3];
    assign _1414 = _1325 ? _1413 : _1410;
    assign _1292 = _183[9:5];
    assign set_write = set_pins | set_dirs;
    assign _1293 = set_write ? _1292 : _743;
    assign _1324 = _1293[4:4];
    assign pin_mask = _1324 ? _1417 : _1414;
    assign _1486 = pin_mask | _43;
    assign _1481 = { lvl_write_now,
                     lvl_write_now };
    assign _1482 = { _1481,
                     _1481 };
    assign _1483 = { _1482,
                     _1482 };
    assign _1484 = { _1483,
                     _1483 };
    assign _1485 = { _1484,
                     _1484 };
    assign lvl_new_mask = _1485 & _1486;
    assign _1488 = dir_write_now ? dir_new_mask : lvl_new_mask;
    assign _1489 = write_any ? _1488 : _44;
    assign _1490 = _119 ? _1462 : _1489;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            sticky_mask_q <= _1462;
        else
            sticky_mask_q <= _1490;
    end
    assign _44 = sticky_mask_q;
    assign _1493 = write_any ? dir_write_now : _45;
    assign _1494 = _119 ? gnd : _1493;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            sticky_isdir_q <= gnd;
        else
            sticky_isdir_q <= _1494;
    end
    assign _45 = sticky_isdir_q;
    assign _1505 = ~ _45;
    assign _1277 = _194[17:17];
    assign _1278 = _1277 & _82;
    assign _1506 = _1278 & _1505;
    assign _1507 = { _1506,
                     _1506 };
    assign _1508 = { _1507,
                     _1507 };
    assign _1509 = { _1508,
                     _1508 };
    assign _1510 = { _1509,
                     _1509 };
    assign _1511 = { _1510,
                     _1510 };
    assign _1512 = _1511 & _44;
    assign _1273 = _732 == _1070;
    assign set_dirs = _731 & _1273;
    assign _1270 = _475 == _1070;
    assign out_dirs = out_run & _1270;
    assign dir_write_now = out_dirs | set_dirs;
    assign _1266 = _732 == _983;
    assign set_pins = _731 & _1266;
    assign _1262 = _483 == _983;
    assign mov_pins = _482 & _1262;
    assign _1259 = _475 == _983;
    assign out_pins = out_run & _1259;
    assign _1264 = out_pins | mov_pins;
    assign lvl_write_now = _1264 | set_pins;
    assign write_any = lvl_write_now | dir_write_now;
    assign lvl_eff_mask = write_any ? lvl_new_mask : _1512;
    assign _1251 = _194[29:29];
    assign _1252 = { _1251,
                     _1251 };
    assign _1253 = { _1252,
                     _1252 };
    assign _1254 = { _1253,
                     _1253 };
    assign _1255 = { _1254,
                     _1254 };
    assign _1256 = { _1255,
                     _1255 };
    assign _1475 = ~ _1256;
    assign _1242 = _197[11:11];
    assign _1497 = attempt_latch ? stall : _46;
    assign latch_ss_next = clr_latch_scope ? gnd : _1497;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            latch_ss_q <= gnd;
        else
            latch_ss_q <= latch_ss_next;
    end
    assign _46 = latch_ss_q;
    assign _1237 = ~ page_chg;
    assign _1501 = attempt_imem ? stall : imem_ss_base;
    assign imem_ss_next = imem_clr ? gnd : _1501;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            imem_ss_q <= gnd;
        else
            imem_ss_q <= imem_ss_next;
    end
    assign _47 = imem_ss_q;
    assign imem_ss_base = _47 & _1237;
    assign ss_flag = _122 ? _46 : imem_ss_base;
    assign _1240 = ~ ss_flag;
    assign _1241 = attempt & _1240;
    assign ss_apply = _1241 & _1242;
    assign _1244 = { ss_apply,
                     ss_apply };
    assign _1245 = { _1244,
                     _1244 };
    assign _1246 = { _1245,
                     _1245 };
    assign _1247 = { _1246,
                     _1246 };
    assign _1248 = { _1247,
                     _1247 };
    assign _1234 = _1232[31:16];
    assign _1233 = _1232[15:0];
    assign _1235 = { _1233,
                     _1234 };
    assign _1230 = _1228[31:24];
    assign _1229 = _1228[23:0];
    assign _1231 = { _1229,
                     _1230 };
    assign _1226 = _1224[31:28];
    assign _1225 = _1224[27:0];
    assign _1227 = { _1225,
                     _1226 };
    assign _1222 = _1220[31:30];
    assign _1221 = _1220[29:0];
    assign _1223 = { _1221,
                     _1222 };
    assign _1218 = _1216[31:31];
    assign _1217 = _1216[30:0];
    assign _1219 = { _1217,
                     _1218 };
    assign _1215 = _1396 < ss_nbits;
    assign _1213 = _1394 < ss_nbits;
    assign _1211 = _1392 < ss_nbits;
    assign _1209 = _1390 < ss_nbits;
    assign _1207 = _1388 < ss_nbits;
    assign _1205 = _1386 < ss_nbits;
    assign _1203 = _1384 < ss_nbits;
    assign _1201 = _1382 < ss_nbits;
    assign _1199 = _1380 < ss_nbits;
    assign _1197 = _1378 < ss_nbits;
    assign _1195 = _1376 < ss_nbits;
    assign _1193 = _1374 < ss_nbits;
    assign _1191 = _1372 < ss_nbits;
    assign _1189 = _1370 < ss_nbits;
    assign _1187 = _1368 < ss_nbits;
    assign _1185 = _1366 < ss_nbits;
    assign _1183 = _1364 < ss_nbits;
    assign _1181 = _1362 < ss_nbits;
    assign _1179 = _1360 < ss_nbits;
    assign _1177 = _1358 < ss_nbits;
    assign _1175 = _1356 < ss_nbits;
    assign _1173 = _1354 < ss_nbits;
    assign _1171 = _1352 < ss_nbits;
    assign _1169 = _1350 < ss_nbits;
    assign _1167 = _1348 < ss_nbits;
    assign _1165 = _1346 < ss_nbits;
    assign _1163 = _1344 < ss_nbits;
    assign _1161 = _1342 < ss_nbits;
    assign _1159 = _1340 < ss_nbits;
    assign _1157 = _1338 < ss_nbits;
    assign _1155 = _1336 < ss_nbits;
    assign _1150 = 5'b00000;
    assign _1151 = { _1150,
                     _195 };
    assign _1149 = { _983,
                     _184 };
    assign ss_nbits = _1149 - _1151;
    assign _1153 = _1329 < ss_nbits;
    assign _1216 = { _1153,
                     _1155,
                     _1157,
                     _1159,
                     _1161,
                     _1163,
                     _1165,
                     _1167,
                     _1169,
                     _1171,
                     _1173,
                     _1175,
                     _1177,
                     _1179,
                     _1181,
                     _1183,
                     _1185,
                     _1187,
                     _1189,
                     _1191,
                     _1193,
                     _1195,
                     _1197,
                     _1199,
                     _1201,
                     _1203,
                     _1205,
                     _1207,
                     _1209,
                     _1211,
                     _1213,
                     _1215 };
    assign _1146 = _1113[0:0];
    assign _1220 = _1146 ? _1219 : _1216;
    assign _1145 = _1113[1:1];
    assign _1224 = _1145 ? _1223 : _1220;
    assign _1144 = _1113[2:2];
    assign _1228 = _1144 ? _1227 : _1224;
    assign _1143 = _1113[3:3];
    assign _1232 = _1143 ? _1231 : _1228;
    assign _1113 = _183[14:10];
    assign _1142 = _1113[4:4];
    assign _1236 = _1142 ? _1235 : _1232;
    assign ss_mask = _1236 & _1248;
    assign ss_lvl_mask = ss_mask & _1475;
    assign lvl_mask_out = ss_lvl_mask | lvl_eff_mask;
    assign _718 = word[4:0];
    assign _716 = out_data[4:0];
    assign _546 = mov_data[4:0];
    assign _717 = out_pc ? _716 : _546;
    assign pc_target = jmp_taken ? _718 : _717;
    assign _494 = _194[11:7];
    assign _492 = 5'b00001;
    assign _493 = _49 + _492;
    assign _490 = _194[16:12];
    assign _491 = _49 == _490;
    assign pc_adv = _491 ? _494 : _493;
    assign _49 = pc_q;
    assign _488 = ~ stall;
    assign imem_done = attempt_imem & _488;
    assign _496 = imem_done ? pc_adv : _49;
    assign _485 = _483 == _1067;
    assign mov_pc = _482 & _485;
    assign _477 = _475 == _1067;
    assign out_pc = out_run & _477;
    assign _470 = _86 < _230;
    assign _468 = in_sel_0[31:31];
    assign _467 = in_sel_0[30:30];
    assign _466 = in_sel_0[29:29];
    assign _465 = in_sel_0[28:28];
    assign _464 = in_sel_0[27:27];
    assign _463 = in_sel_0[26:26];
    assign _462 = in_sel_0[25:25];
    assign _461 = in_sel_0[24:24];
    assign _460 = in_sel_0[23:23];
    assign _459 = in_sel_0[22:22];
    assign _458 = in_sel_0[21:21];
    assign _457 = in_sel_0[20:20];
    assign _456 = in_sel_0[19:19];
    assign _455 = in_sel_0[18:18];
    assign _454 = in_sel_0[17:17];
    assign _453 = in_sel_0[16:16];
    assign _452 = in_sel_0[15:15];
    assign _451 = in_sel_0[14:14];
    assign _450 = in_sel_0[13:13];
    assign _449 = in_sel_0[12:12];
    assign _448 = in_sel_0[11:11];
    assign _447 = in_sel_0[10:10];
    assign _446 = in_sel_0[9:9];
    assign _445 = in_sel_0[8:8];
    assign _444 = in_sel_0[7:7];
    assign _443 = in_sel_0[6:6];
    assign _442 = in_sel_0[5:5];
    assign _441 = in_sel_0[4:4];
    assign _440 = in_sel_0[3:3];
    assign _439 = in_sel_0[2:2];
    assign _438 = in_sel_0[1:1];
    assign _437 = in_sel_0[0:0];
    assign _436 = _194[28:24];
    always @* begin
        case (_436)
        0:
            _469 <= _437;
        1:
            _469 <= _438;
        2:
            _469 <= _439;
        3:
            _469 <= _440;
        4:
            _469 <= _441;
        5:
            _469 <= _442;
        6:
            _469 <= _443;
        7:
            _469 <= _444;
        8:
            _469 <= _445;
        9:
            _469 <= _446;
        10:
            _469 <= _447;
        11:
            _469 <= _448;
        12:
            _469 <= _449;
        13:
            _469 <= _450;
        14:
            _469 <= _451;
        15:
            _469 <= _452;
        16:
            _469 <= _453;
        17:
            _469 <= _454;
        18:
            _469 <= _455;
        19:
            _469 <= _456;
        20:
            _469 <= _457;
        21:
            _469 <= _458;
        22:
            _469 <= _459;
        23:
            _469 <= _460;
        24:
            _469 <= _461;
        25:
            _469 <= _462;
        26:
            _469 <= _463;
        27:
            _469 <= _464;
        28:
            _469 <= _465;
        29:
            _469 <= _466;
        30:
            _469 <= _467;
        default:
            _469 <= _468;
        endcase
    end
    assign _434 = _73 == _72;
    assign _435 = ~ _434;
    assign _433 = ~ _432;
    assign _432 = _72 == _1462;
    assign _430 = ~ _429;
    assign _429 = _73 == _1462;
    always @* begin
        case (_427)
        0:
            jmp_cond_val <= vdd;
        1:
            jmp_cond_val <= _429;
        2:
            jmp_cond_val <= _430;
        3:
            jmp_cond_val <= _432;
        4:
            jmp_cond_val <= _433;
        5:
            jmp_cond_val <= _435;
        6:
            jmp_cond_val <= _469;
        default:
            jmp_cond_val <= _470;
        endcase
    end
    assign _425 = _197[1:1];
    assign _154 = ~ _50;
    assign _155 = _122 & _154;
    assign _166 = _155 & tick_en;
    assign _169 = _166 & delay_zero;
    assign _1515 = exec_set ? gnd : _50;
    assign latch_forced_next = _121 ? vdd : _1515;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            latch_forced_q <= gnd;
        else
            latch_forced_q <= latch_forced_next;
    end
    assign _50 = latch_forced_q;
    assign _1519 = attempt_latch ? irq_stall : _51;
    assign _1028 = _119 | _121;
    assign clr_latch_scope = _1028 | exec_set;
    assign latch_irqw_next = clr_latch_scope ? gnd : _1519;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            latch_irqw_q <= gnd;
        else
            latch_irqw_q <= latch_irqw_next;
    end
    assign _51 = latch_irqw_q;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            page_prev_q <= gnd;
        else
            page_prev_q <= _54;
    end
    assign _52 = page_prev_q;
    assign _54 = page;
    assign page_chg = _54 ^ _52;
    assign _409 = ~ page_chg;
    assign _1539 = _55 - _492;
    assign _1534 = _197[21:17];
    assign exec_form = out_exec | mov_exec;
    assign _1536 = exec_form ? _1150 : _1534;
    assign _1531 = ~ forced_act;
    assign _1529 = ~ stall;
    assign complete = attempt & _1529;
    assign _1532 = complete & _1531;
    assign _1537 = _1532 ? _1536 : _55;
    assign _1527 = ~ delay_zero;
    assign _1525 = ~ forced_act;
    assign _1526 = tick_en & _1525;
    assign dec_now = _1526 & _1527;
    assign delay_next = dec_now ? _1539 : _1537;
    assign _1542 = _119 ? _1150 : delay_next;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            delay_q <= _1150;
        else
            delay_q <= _1542;
    end
    assign _55 = delay_q;
    assign delay_zero = _55 == _1150;
    assign _171 = ~ _122;
    assign _172 = _171 & tick_en;
    assign attempt_imem = _172 & delay_zero;
    assign _1546 = attempt_imem ? irq_stall : imem_irqw_base;
    assign _57 = imem_abandon;
    assign pc_write_latch = latch_done & pc_write_now;
    assign _998 = _119 | pc_write_latch;
    assign imem_clr = _998 | _57;
    assign imem_irqw_next = imem_clr ? gnd : _1546;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            imem_irqw_q <= gnd;
        else
            imem_irqw_q <= imem_irqw_next;
    end
    assign _58 = imem_irqw_q;
    assign imem_irqw_base = _58 & _409;
    assign irq_state = _122 ? _51 : imem_irqw_base;
    assign _412 = ~ irq_state;
    assign _413 = _412 | flag_val;
    assign _406 = word[5:5];
    assign _403 = word[6:6];
    assign _404 = ~ _403;
    assign _401 = _197[8:8];
    assign _400 = attempt & ok;
    assign _402 = _400 & _401;
    assign irq_set_form = _402 & _404;
    assign irqw_form = irq_set_form & _406;
    assign irq_stall = irqw_form & _413;
    assign _395 = word[7:7];
    assign _392 = _60[7:7];
    assign _391 = _60[6:6];
    assign _390 = _60[5:5];
    assign _389 = _60[4:4];
    assign _388 = _60[3:3];
    assign _387 = _60[2:2];
    assign _386 = _60[1:1];
    assign _60 = irq_q;
    assign _385 = _60[0:0];
    assign _381 = _379[1:0];
    assign _382 = _381 + _104;
    assign _380 = _379[2:2];
    assign _383 = { _380,
                    _382 };
    assign _379 = word[2:0];
    assign _378 = word[4:4];
    assign flag_idx = _378 ? _383 : _379;
    always @* begin
        case (flag_idx)
        0:
            flag_val <= _385;
        1:
            flag_val <= _386;
        2:
            flag_val <= _387;
        3:
            flag_val <= _388;
        4:
            flag_val <= _389;
        5:
            flag_val <= _390;
        6:
            flag_val <= _391;
        default:
            flag_val <= _392;
        endcase
    end
    assign _376 = _344[31:31];
    assign _375 = _344[30:30];
    assign _374 = _344[29:29];
    assign _373 = _344[28:28];
    assign _372 = _344[27:27];
    assign _371 = _344[26:26];
    assign _370 = _344[25:25];
    assign _369 = _344[24:24];
    assign _368 = _344[23:23];
    assign _367 = _344[22:22];
    assign _366 = _344[21:21];
    assign _365 = _344[20:20];
    assign _364 = _344[19:19];
    assign _363 = _344[18:18];
    assign _362 = _344[17:17];
    assign _361 = _344[16:16];
    assign _360 = _344[15:15];
    assign _359 = _344[14:14];
    assign _358 = _344[13:13];
    assign _357 = _344[12:12];
    assign _356 = _344[11:11];
    assign _355 = _344[10:10];
    assign _354 = _344[9:9];
    assign _353 = _344[8:8];
    assign _352 = _344[7:7];
    assign _351 = _344[6:6];
    assign _350 = _344[5:5];
    assign _349 = _344[4:4];
    assign _348 = _344[3:3];
    assign _347 = _344[2:2];
    assign _346 = _344[1:1];
    assign _345 = _344[0:0];
    always @* begin
        case (_283)
        0:
            _377 <= _345;
        1:
            _377 <= _346;
        2:
            _377 <= _347;
        3:
            _377 <= _348;
        4:
            _377 <= _349;
        5:
            _377 <= _350;
        6:
            _377 <= _351;
        7:
            _377 <= _352;
        8:
            _377 <= _353;
        9:
            _377 <= _354;
        10:
            _377 <= _355;
        11:
            _377 <= _356;
        12:
            _377 <= _357;
        13:
            _377 <= _358;
        14:
            _377 <= _359;
        15:
            _377 <= _360;
        16:
            _377 <= _361;
        17:
            _377 <= _362;
        18:
            _377 <= _363;
        19:
            _377 <= _364;
        20:
            _377 <= _365;
        21:
            _377 <= _366;
        22:
            _377 <= _367;
        23:
            _377 <= _368;
        24:
            _377 <= _369;
        25:
            _377 <= _370;
        26:
            _377 <= _371;
        27:
            _377 <= _372;
        28:
            _377 <= _373;
        29:
            _377 <= _374;
        30:
            _377 <= _375;
        default:
            _377 <= _376;
        endcase
    end
    assign _317 = in_sel_0[31:31];
    assign _316 = in_sel_0[30:30];
    assign _315 = in_sel_0[29:29];
    assign _314 = in_sel_0[28:28];
    assign _313 = in_sel_0[27:27];
    assign _312 = in_sel_0[26:26];
    assign _311 = in_sel_0[25:25];
    assign _310 = in_sel_0[24:24];
    assign _309 = in_sel_0[23:23];
    assign _308 = in_sel_0[22:22];
    assign _307 = in_sel_0[21:21];
    assign _306 = in_sel_0[20:20];
    assign _305 = in_sel_0[19:19];
    assign _304 = in_sel_0[18:18];
    assign _303 = in_sel_0[17:17];
    assign _302 = in_sel_0[16:16];
    assign _301 = in_sel_0[15:15];
    assign _300 = in_sel_0[14:14];
    assign _299 = in_sel_0[13:13];
    assign _298 = in_sel_0[12:12];
    assign _297 = in_sel_0[11:11];
    assign _296 = in_sel_0[10:10];
    assign _295 = in_sel_0[9:9];
    assign _294 = in_sel_0[8:8];
    assign _293 = in_sel_0[7:7];
    assign _292 = in_sel_0[6:6];
    assign _291 = in_sel_0[5:5];
    assign _290 = in_sel_0[4:4];
    assign _289 = in_sel_0[3:3];
    assign _288 = in_sel_0[2:2];
    assign _287 = in_sel_0[1:1];
    assign _286 = in_sel_0[0:0];
    assign _283 = word[4:0];
    always @* begin
        case (_283)
        0:
            _318 <= _286;
        1:
            _318 <= _287;
        2:
            _318 <= _288;
        3:
            _318 <= _289;
        4:
            _318 <= _290;
        5:
            _318 <= _291;
        6:
            _318 <= _292;
        7:
            _318 <= _293;
        8:
            _318 <= _294;
        9:
            _318 <= _295;
        10:
            _318 <= _296;
        11:
            _318 <= _297;
        12:
            _318 <= _298;
        13:
            _318 <= _299;
        14:
            _318 <= _300;
        15:
            _318 <= _301;
        16:
            _318 <= _302;
        17:
            _318 <= _303;
        18:
            _318 <= _304;
        19:
            _318 <= _305;
        20:
            _318 <= _306;
        21:
            _318 <= _307;
        22:
            _318 <= _308;
        23:
            _318 <= _309;
        24:
            _318 <= _310;
        25:
            _318 <= _311;
        26:
            _318 <= _312;
        27:
            _318 <= _313;
        28:
            _318 <= _314;
        29:
            _318 <= _315;
        30:
            _318 <= _316;
        default:
            _318 <= _317;
        endcase
    end
    assign _282 = word[6:5];
    always @* begin
        case (_282)
        0:
            wait_bit <= _318;
        1:
            wait_bit <= _377;
        2:
            wait_bit <= flag_val;
        default:
            wait_bit <= vdd;
        endcase
    end
    assign wait_cond = wait_bit == _395;
    assign _397 = ~ wait_cond;
    assign _280 = _197[2:2];
    assign _279 = attempt & ok;
    assign _281 = _279 & _280;
    assign wait_stall = _281 & _397;
    assign _237 = pull_try & _84;
    assign pull_stall = _237 & _238;
    assign _215 = push_try & _214;
    assign push_stall = _215 & _88;
    assign _240 = push_stall | pull_stall;
    assign _267 = _240 | in_stall;
    assign _268 = _267 | lcu_short;
    assign _278 = _268 | out_hit;
    assign _399 = _278 | wait_stall;
    assign stall = _399 | irq_stall;
    assign _995 = ~ stall;
    assign latch_done = attempt_latch & _995;
    assign _1589 = latch_done ? gnd : _122;
    assign _1030 = _475 == _1061;
    assign _473 = ~ out_hit;
    assign _270 = _197[4:4];
    assign _195 = _194[30:30];
    assign _184 = _183[31:29];
    assign _62 = instr_data;
    assign _1582 = mov_data[15:0];
    assign _714 = _100 & _623;
    assign _711 = _679[31:31];
    assign _710 = _679[30:30];
    assign _709 = _679[29:29];
    assign _708 = _679[28:28];
    assign _707 = _679[27:27];
    assign _706 = _679[26:26];
    assign _705 = _679[25:25];
    assign _704 = _679[24:24];
    assign _703 = _679[23:23];
    assign _702 = _679[22:22];
    assign _701 = _679[21:21];
    assign _700 = _679[20:20];
    assign _699 = _679[19:19];
    assign _698 = _679[18:18];
    assign _697 = _679[17:17];
    assign _696 = _679[16:16];
    assign _695 = _679[15:15];
    assign _694 = _679[14:14];
    assign _693 = _679[13:13];
    assign _692 = _679[12:12];
    assign _691 = _679[11:11];
    assign _690 = _679[10:10];
    assign _689 = _679[9:9];
    assign _688 = _679[8:8];
    assign _687 = _679[7:7];
    assign _686 = _679[6:6];
    assign _685 = _679[5:5];
    assign _684 = _679[4:4];
    assign _683 = _679[3:3];
    assign _682 = _679[2:2];
    assign _681 = _679[1:1];
    assign _680 = _679[0:0];
    assign _712 = { _680,
                    _681,
                    _682,
                    _683,
                    _684,
                    _685,
                    _686,
                    _687,
                    _688,
                    _689,
                    _690,
                    _691,
                    _692,
                    _693,
                    _694,
                    _695,
                    _696,
                    _697,
                    _698,
                    _699,
                    _700,
                    _701,
                    _702,
                    _703,
                    _704,
                    _705,
                    _706,
                    _707,
                    _708,
                    _709,
                    _710,
                    _711 };
    assign _676 = _674[31:16];
    assign _677 = { _725,
                    _676 };
    assign _672 = _670[31:8];
    assign _671 = 8'b00000000;
    assign _673 = { _671,
                    _672 };
    assign _668 = _666[31:4];
    assign _669 = { _1026,
                    _668 };
    assign _664 = _662[31:2];
    assign _665 = { _985,
                    _664 };
    assign _660 = _658[31:1];
    assign _661 = { _136,
                    _660 };
    assign _656 = in_data[31:31];
    assign _655 = in_data[30:30];
    assign _654 = in_data[29:29];
    assign _653 = in_data[28:28];
    assign _652 = in_data[27:27];
    assign _651 = in_data[26:26];
    assign _650 = in_data[25:25];
    assign _649 = in_data[24:24];
    assign _648 = in_data[23:23];
    assign _647 = in_data[22:22];
    assign _646 = in_data[21:21];
    assign _645 = in_data[20:20];
    assign _644 = in_data[19:19];
    assign _643 = in_data[18:18];
    assign _642 = in_data[17:17];
    assign _641 = in_data[16:16];
    assign _640 = in_data[15:15];
    assign _639 = in_data[14:14];
    assign _638 = in_data[13:13];
    assign _637 = in_data[12:12];
    assign _636 = in_data[11:11];
    assign _635 = in_data[10:10];
    assign _634 = in_data[9:9];
    assign _633 = in_data[8:8];
    assign _632 = in_data[7:7];
    assign _631 = in_data[6:6];
    assign _630 = in_data[5:5];
    assign _629 = in_data[4:4];
    assign _628 = in_data[3:3];
    assign _627 = in_data[2:2];
    assign _626 = in_data[1:1];
    assign _625 = in_data[0:0];
    assign _657 = { _625,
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
                    _647,
                    _648,
                    _649,
                    _650,
                    _651,
                    _652,
                    _653,
                    _654,
                    _655,
                    _656 };
    assign _64 = tx_head;
    assign _543 = mov_src_val[31:31];
    assign _542 = mov_src_val[30:30];
    assign _541 = mov_src_val[29:29];
    assign _540 = mov_src_val[28:28];
    assign _539 = mov_src_val[27:27];
    assign _538 = mov_src_val[26:26];
    assign _537 = mov_src_val[25:25];
    assign _536 = mov_src_val[24:24];
    assign _535 = mov_src_val[23:23];
    assign _534 = mov_src_val[22:22];
    assign _533 = mov_src_val[21:21];
    assign _532 = mov_src_val[20:20];
    assign _531 = mov_src_val[19:19];
    assign _530 = mov_src_val[18:18];
    assign _529 = mov_src_val[17:17];
    assign _528 = mov_src_val[16:16];
    assign _527 = mov_src_val[15:15];
    assign _526 = mov_src_val[14:14];
    assign _525 = mov_src_val[13:13];
    assign _524 = mov_src_val[12:12];
    assign _523 = mov_src_val[11:11];
    assign _522 = mov_src_val[10:10];
    assign _521 = mov_src_val[9:9];
    assign _520 = mov_src_val[8:8];
    assign _519 = mov_src_val[7:7];
    assign _518 = mov_src_val[6:6];
    assign _517 = mov_src_val[5:5];
    assign _516 = mov_src_val[4:4];
    assign _515 = mov_src_val[3:3];
    assign _514 = mov_src_val[2:2];
    assign _513 = mov_src_val[1:1];
    assign _512 = mov_src_val[0:0];
    assign _544 = { _512,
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
                    _542,
                    _543 };
    assign _511 = ~ mov_src_val;
    assign _622 = _1396 < _253;
    assign _620 = _1394 < _253;
    assign _618 = _1392 < _253;
    assign _616 = _1390 < _253;
    assign _614 = _1388 < _253;
    assign _612 = _1386 < _253;
    assign _610 = _1384 < _253;
    assign _608 = _1382 < _253;
    assign _606 = _1380 < _253;
    assign _604 = _1378 < _253;
    assign _602 = _1376 < _253;
    assign _600 = _1374 < _253;
    assign _598 = _1372 < _253;
    assign _596 = _1370 < _253;
    assign _594 = _1368 < _253;
    assign _592 = _1366 < _253;
    assign _590 = _1364 < _253;
    assign _588 = _1362 < _253;
    assign _586 = _1360 < _253;
    assign _584 = _1358 < _253;
    assign _582 = _1356 < _253;
    assign _580 = _1354 < _253;
    assign _578 = _1352 < _253;
    assign _576 = _1350 < _253;
    assign _574 = _1348 < _253;
    assign _572 = _1346 < _253;
    assign _570 = _1344 < _253;
    assign _568 = _1342 < _253;
    assign _566 = _1340 < _253;
    assign _564 = _1338 < _253;
    assign _562 = _1336 < _253;
    assign _560 = _1329 < _253;
    assign _623 = { _560,
                    _562,
                    _564,
                    _566,
                    _568,
                    _570,
                    _572,
                    _574,
                    _576,
                    _578,
                    _580,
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
                    _622 };
    assign _1550 = _751[75:44];
    assign _65 = _1550;
    always @* begin
        case (_244)
        0:
            _558 <= _344;
        1:
            _558 <= _73;
        2:
            _558 <= _72;
        3:
            _558 <= _1462;
        4:
            _558 <= _65;
        5:
            _558 <= _1462;
        6:
            _558 <= _66;
        default:
            _558 <= _100;
        endcase
    end
    assign in_data = _558 & _623;
    assign _916 = _749 ? shift_b_out : in_data;
    assign _913 = _881[31:31];
    assign _912 = _881[30:30];
    assign _911 = _881[29:29];
    assign _910 = _881[28:28];
    assign _909 = _881[27:27];
    assign _908 = _881[26:26];
    assign _907 = _881[25:25];
    assign _906 = _881[24:24];
    assign _905 = _881[23:23];
    assign _904 = _881[22:22];
    assign _903 = _881[21:21];
    assign _902 = _881[20:20];
    assign _901 = _881[19:19];
    assign _900 = _881[18:18];
    assign _899 = _881[17:17];
    assign _898 = _881[16:16];
    assign _897 = _881[15:15];
    assign _896 = _881[14:14];
    assign _895 = _881[13:13];
    assign _894 = _881[12:12];
    assign _893 = _881[11:11];
    assign _892 = _881[10:10];
    assign _891 = _881[9:9];
    assign _890 = _881[8:8];
    assign _889 = _881[7:7];
    assign _888 = _881[6:6];
    assign _887 = _881[5:5];
    assign _886 = _881[4:4];
    assign _885 = _881[3:3];
    assign _884 = _881[2:2];
    assign _883 = _881[1:1];
    assign _882 = _881[0:0];
    assign _914 = { _882,
                    _883,
                    _884,
                    _885,
                    _886,
                    _887,
                    _888,
                    _889,
                    _890,
                    _891,
                    _892,
                    _893,
                    _894,
                    _895,
                    _896,
                    _897,
                    _898,
                    _899,
                    _900,
                    _901,
                    _902,
                    _903,
                    _904,
                    _905,
                    _906,
                    _907,
                    _908,
                    _909,
                    _910,
                    _911,
                    _912,
                    _913 };
    assign _878 = _876[31:16];
    assign _879 = { _725,
                    _878 };
    assign _874 = _872[31:8];
    assign _875 = { _671,
                    _874 };
    assign _870 = _868[31:4];
    assign _871 = { _1026,
                    _870 };
    assign _866 = _864[31:2];
    assign _867 = { _985,
                    _866 };
    assign _862 = _860[31:1];
    assign _863 = { _136,
                    _862 };
    assign _858 = _826[31:31];
    assign _857 = _826[30:30];
    assign _856 = _826[29:29];
    assign _855 = _826[28:28];
    assign _854 = _826[27:27];
    assign _853 = _826[26:26];
    assign _852 = _826[25:25];
    assign _851 = _826[24:24];
    assign _850 = _826[23:23];
    assign _849 = _826[22:22];
    assign _848 = _826[21:21];
    assign _847 = _826[20:20];
    assign _846 = _826[19:19];
    assign _845 = _826[18:18];
    assign _844 = _826[17:17];
    assign _843 = _826[16:16];
    assign _842 = _826[15:15];
    assign _841 = _826[14:14];
    assign _840 = _826[13:13];
    assign _839 = _826[12:12];
    assign _838 = _826[11:11];
    assign _837 = _826[10:10];
    assign _836 = _826[9:9];
    assign _835 = _826[8:8];
    assign _834 = _826[7:7];
    assign _833 = _826[6:6];
    assign _832 = _826[5:5];
    assign _831 = _826[4:4];
    assign _830 = _826[3:3];
    assign _829 = _826[2:2];
    assign _828 = _826[1:1];
    assign _827 = _826[0:0];
    assign _859 = { _827,
                    _828,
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
                    _858 };
    assign _826 = _242 ? _66 : _100;
    assign _860 = shift_a_left ? _859 : _826;
    assign _825 = _820[0:0];
    assign _864 = _825 ? _863 : _860;
    assign _824 = _820[1:1];
    assign _868 = _824 ? _867 : _864;
    assign _823 = _820[2:2];
    assign _872 = _823 ? _871 : _868;
    assign _822 = _820[3:3];
    assign _876 = _822 ? _875 : _872;
    assign _820 = _253[4:0];
    assign _821 = _820[4:4];
    assign _880 = _821 ? _879 : _876;
    assign _818 = 6'b100000;
    assign _819 = _253 == _818;
    assign _881 = _819 ? _1462 : _880;
    assign _816 = ~ _749;
    assign _815 = ~ _547;
    assign shift_a_left = _242 ? _816 : _815;
    assign osr_shifted = shift_a_left ? _914 : _881;
    assign isr_new_in = osr_shifted | _916;
    assign _918 = in_shift ? isr_new_in : _66;
    assign _812 = in_push | push_clr;
    assign _919 = _812 ? _1462 : _918;
    assign _920 = out_isr ? out_data : _919;
    assign isr_next = mov_isr ? mov_data : _920;
    assign _923 = _119 ? _1462 : isr_next;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            isr_q <= _1462;
        else
            isr_q <= _923;
    end
    assign _66 = isr_q;
    assign _68 = rx_level;
    assign _503 = _68 < _501;
    assign _501 = _194[3:0];
    assign _70 = tx_level;
    assign _502 = _70 < _501;
    assign _192 = _102 == _1015;
    assign _189 = _106 == _104;
    assign _190 = _108 & _189;
    assign _193 = _190 & _192;
    assign _187 = 32'b00000000000000011111000000000000;
    assign _185 = 32'b01111111111111111111111110011111;
    assign _186 = _114 & _185;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            _194 <= _187;
        else
            if (_193)
                _194 <= _186;
    end
    assign _500 = _194[4:4];
    assign status_bit = _500 ? _503 : _502;
    assign _505 = { status_bit,
                    status_bit };
    assign _506 = { _505,
                    _505 };
    assign _507 = { _506,
                    _506 };
    assign _508 = { _507,
                    _507 };
    assign _509 = { _508,
                    _508 };
    assign _1551 = _751[108:77];
    assign _71 = _1551;
    assign _792 = 32'b00000000000000000000000000000001;
    assign _793 = _72 - _792;
    assign _787 = _732 == _1076;
    assign set_y = _731 & _787;
    assign _789 = set_y ? _768 : _72;
    assign _784 = _475 == _1076;
    assign out_y = out_run & _784;
    assign _790 = out_y ? out_data : _789;
    assign _781 = _483 == _1076;
    assign mov_y = _482 & _781;
    assign _791 = mov_y ? mov_data : _790;
    assign _778 = _427 == _1070;
    assign y_dec = _426 & _778;
    assign y_next = y_dec ? _793 : _791;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            y_q <= _1462;
        else
            y_q <= y_next;
    end
    assign _72 = y_q;
    assign _773 = _73 - _792;
    assign _768 = { _423,
                    _736 };
    assign _765 = _732 == _1079;
    assign set_x = _731 & _765;
    assign _769 = set_x ? _768 : _73;
    assign _762 = _475 == _1079;
    assign out_x = out_run & _762;
    assign _770 = out_x ? out_data : _769;
    assign _759 = _483 == _1079;
    assign mov_x = _482 & _759;
    assign _771 = mov_x ? mov_data : _770;
    assign _427 = word[7:5];
    assign _756 = _427 == _1076;
    assign x_dec = _426 & _756;
    assign x_next = x_dec ? _773 : _771;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            x_q <= _1462;
        else
            x_q <= x_next;
    end
    assign _73 = x_q;
    assign _342 = _340[31:16];
    assign _341 = _340[15:0];
    assign _343 = { _341,
                    _342 };
    assign _338 = _336[31:8];
    assign _337 = _336[7:0];
    assign _339 = { _337,
                    _338 };
    assign _334 = _332[31:4];
    assign _333 = _332[3:0];
    assign _335 = { _333,
                    _334 };
    assign _330 = _328[31:2];
    assign _329 = _328[1:0];
    assign _331 = { _329,
                    _330 };
    assign _326 = in_sel_0[31:1];
    assign _325 = in_sel_0[0:0];
    assign _327 = { _325,
                    _326 };
    assign _284 = _92[23:0];
    assign _1552 = _751[7:0];
    assign _74 = _1552;
    assign in_sel_0 = { _74,
                        _284 };
    assign _324 = _319[0:0];
    assign _328 = _324 ? _327 : in_sel_0;
    assign _323 = _319[1:1];
    assign _332 = _323 ? _331 : _328;
    assign _322 = _319[2:2];
    assign _336 = _322 ? _335 : _332;
    assign _321 = _319[3:3];
    assign _340 = _321 ? _339 : _336;
    assign _319 = _183[19:15];
    assign _320 = _319[4:4];
    assign _344 = _320 ? _343 : _340;
    assign _498 = word[2:0];
    always @* begin
        case (_498)
        0:
            mov_src_val <= _344;
        1:
            mov_src_val <= _73;
        2:
            mov_src_val <= _72;
        3:
            mov_src_val <= _1462;
        4:
            mov_src_val <= _71;
        5:
            mov_src_val <= _509;
        6:
            mov_src_val <= _66;
        default:
            mov_src_val <= _100;
        endcase
    end
    assign _497 = word[4:3];
    always @* begin
        case (_497)
        0:
            mov_data <= mov_src_val;
        1:
            mov_data <= _511;
        2:
            mov_data <= _544;
        default:
            mov_data <= mov_src_val;
        endcase
    end
    assign _972 = mov_osr ? mov_data : _100;
    assign _973 = pull_nb_empty ? _73 : _972;
    assign _974 = out_shift ? osr_shifted : _973;
    assign _941 = ~ _84;
    assign _935 = _931[5:0];
    assign _932 = 7'b0100000;
    assign _930 = { gnd,
                    _253 };
    assign _1560 = out_refill_after ? _1396 : osr_cnt_after;
    assign _969 = ~ mov_osr;
    assign _964 = ~ pull_clr;
    assign _958 = ~ _84;
    assign _955 = _86 < _230;
    assign _956 = ~ _955;
    assign _952 = ~ _271;
    assign _953 = _952 | _85;
    assign _950 = ~ forced_act;
    assign _76 = step;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            step_q <= gnd;
        else
            step_q <= _76;
    end
    assign _78 = clkdiv_restart;
    assign _157 = _152[15:8];
    assign _150 = _102 == _1026;
    assign _147 = _106 == _104;
    assign _148 = _108 & _147;
    assign _151 = _148 & _150;
    assign _145 = 32'b00000000000000010000000000000000;
    assign _143 = 32'b11111111111111111111111100000000;
    assign _144 = _114 & _143;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            _152 <= _145;
        else
            if (_151)
                _152 <= _144;
    end
    assign _156 = _152[31:16];
    clkdiv_dbg
        clkdiv_dbg
        ( .clk(_112),
          .rst_n(_110),
          .int_(_156),
          .frac(_157),
          .restart(_78),
          .phase(_159[25:1]),
          .tick(_159[0:0]) );
    assign _160 = _159[0:0];
    assign _80 = halt;
    assign tick = _80 ? step_q : _160;
    assign _82 = enable;
    assign tick_en = _82 & tick;
    assign _949 = _220 & tick_en;
    assign _951 = _949 & _950;
    assign _954 = _951 & _953;
    assign _957 = _954 & _956;
    assign _959 = _957 & _958;
    assign _965 = _959 & _964;
    assign tx_pop_refill = _965 & _969;
    assign _967 = _483 == _1061;
    assign mov_osr = _482 & _967;
    assign _238 = word[5:5];
    assign _961 = ~ _238;
    assign _960 = pull_try & _84;
    assign pull_nb_empty = _960 & _961;
    assign _946 = ~ _84;
    assign _231 = _86 < _230;
    assign _224 = word[6:6];
    assign _232 = _224 & _231;
    assign _222 = _86 == _1396;
    assign _223 = _220 & _222;
    assign _233 = _223 | _232;
    assign pull_noop = _219 & _233;
    assign _235 = ~ pull_noop;
    assign _218 = _197[6:6];
    assign _217 = attempt & ok;
    assign _219 = _217 & _218;
    assign pull_try = _219 & _235;
    assign pull_data = pull_try & _946;
    assign pull_clr = pull_data | pull_nb_empty;
    assign _84 = tx_empty;
    assign _943 = ~ _84;
    assign _1553 = _751[8:8];
    assign _85 = _1553;
    assign _276 = ~ _85;
    assign _228 = { gnd,
                    _225 };
    assign _225 = _133[29:25];
    assign _227 = _225 == _1150;
    assign _230 = _227 ? _818 : _228;
    assign _272 = _86 < _230;
    assign _273 = ~ _272;
    assign autopull_hit = _220 & _273;
    assign _275 = _271 & autopull_hit;
    assign out_hit = _275 & _276;
    assign out_refill_stall = out_hit & _943;
    assign _1554 = out_refill_stall | pull_clr;
    assign _1555 = _1554 | mov_osr;
    assign _1556 = _1555 | tx_pop_refill;
    assign _1558 = _1556 ? _1396 : _86;
    assign osr_cnt_next = out_shift ? _1560 : _1558;
    assign _1563 = _119 ? _818 : osr_cnt_next;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            osr_cnt_q <= _818;
        else
            osr_cnt_q <= _1563;
    end
    assign _86 = osr_cnt_q;
    assign _929 = { gnd,
                    _86 };
    assign _931 = _929 + _930;
    assign _933 = _931 < _932;
    assign _934 = ~ _933;
    assign osr_cnt_after = _934 ? _818 : _935;
    assign _938 = osr_cnt_after < _230;
    assign _939 = ~ _938;
    assign _220 = _133[17:17];
    assign _749 = _133[18:18];
    assign _259 = _255[5:0];
    assign _254 = { gnd,
                    _253 };
    assign vdd = 1'b1;
    assign _813 = ~ in_thr_hit;
    assign in_shift = in_now & _813;
    assign _1568 = in_shift ? isr_cnt_new : _89;
    assign _809 = ~ _88;
    assign push_fire = push_try & _809;
    assign _214 = word[5:5];
    assign _806 = ~ _214;
    assign _207 = { gnd,
                    _204 };
    assign _204 = _133[24:20];
    assign _206 = _204 == _1150;
    assign _209 = _206 ? _818 : _207;
    assign _210 = _89 < _209;
    assign _202 = word[6:6];
    assign _203 = _201 & _202;
    assign push_noop = _203 & _210;
    assign _212 = ~ push_noop;
    assign _200 = _197[5:5];
    assign _199 = attempt & ok;
    assign _201 = _199 & _200;
    assign push_try = _201 & _212;
    assign _807 = push_try & _806;
    assign push_drop = _807 & _88;
    assign push_clr = push_drop | push_fire;
    assign _88 = rx_full;
    assign _804 = ~ _88;
    assign _803 = in_now & in_thr_hit;
    assign in_push = _803 & _804;
    assign _1567 = in_push | push_clr;
    assign _1570 = _1567 ? _1396 : _1568;
    assign _801 = _475 == _1064;
    assign out_isr = out_run & _801;
    assign _1571 = out_isr ? _253 : _1570;
    assign _798 = _483 == _1064;
    assign mov_isr = _482 & _798;
    assign isr_cnt_next = mov_isr ? _1396 : _1571;
    assign _1575 = _119 ? _1396 : isr_cnt_next;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            isr_cnt_q <= _1396;
        else
            isr_cnt_q <= _1575;
    end
    assign _89 = isr_cnt_q;
    assign gnd = 1'b0;
    assign _252 = { gnd,
                    _89 };
    assign _255 = _252 + _254;
    assign _257 = _255 < _932;
    assign _258 = ~ _257;
    assign isr_cnt_new = _258 ? _818 : _259;
    assign _262 = isr_cnt_new < _209;
    assign _263 = ~ _262;
    assign _251 = _133[16:16];
    assign in_thr_hit = _251 & _263;
    assign _249 = ~ lcu_short;
    assign in_now = _243 & _249;
    assign _265 = in_now & in_thr_hit;
    assign in_stall = _265 & _88;
    assign _747 = ~ in_stall;
    assign _1579 = _751[76:76];
    assign _90 = _1579;
    assign lcu_short = in_lcu & _90;
    assign _745 = ~ lcu_short;
    assign _244 = word[7:5];
    assign _246 = _244 == _1070;
    assign _241 = attempt & ok;
    assign _243 = _241 & _242;
    assign in_lcu = _243 & _246;
    assign _746 = in_lcu & _745;
    assign in_fire = _746 & _747;
    assign _744 = out_data[0:0];
    assign _181 = _102 == _1008;
    assign _178 = _106 == _104;
    assign _179 = _108 & _178;
    assign _182 = _179 & _181;
    assign _176 = 32'b00010100000000000000000000000000;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            _183 <= _176;
        else
            if (_182)
                _183 <= _114;
    end
    assign _743 = _183[4:0];
    assign _741 = _253 == _1394;
    assign _475 = word[7:5];
    assign _738 = _475 == _983;
    assign _739 = _271 & _738;
    assign out_pins1 = _739 & _741;
    assign _736 = word[4:0];
    assign _732 = word[7:5];
    assign _734 = _732 == _1073;
    assign _730 = _197[9:9];
    assign _729 = attempt & ok;
    assign _731 = _729 & _730;
    assign set_lcu_fire = _731 & _734;
    assign _92 = in_sel;
    assign _94 = lcu_wdata;
    assign _96 = lcu_reg;
    assign _98 = lcu_wr;
    lcu
        lcu
        ( .clk(_112),
          .rst_n(_110),
          .wr(_98),
          .wr_reg(_96),
          .wdata(_94),
          .pins(_92),
          .set_fire(set_lcu_fire),
          .set_imm(_736),
          .out_pins1(out_pins1),
          .out_proc(out_run),
          .out_base(_743),
          .out_data0(_744),
          .in_fire(in_fire),
          .in_n(_253),
          .in_right(_749),
          .dbg_i(_751[311:307]),
          .dbg_t(_751[306:290]),
          .dbg_p(_751[289:269]),
          .dbg_stage(_751[268:237]),
          .dbg_flags(_751[236:205]),
          .rxcfg_rd(_751[204:173]),
          .poly_rd(_751[172:141]),
          .cfg_rd(_751[140:109]),
          .crc(_751[108:77]),
          .in_short(_751[76:76]),
          .in_val(_751[75:44]),
          .dm(_751[43:12]),
          .level(_751[11:11]),
          .coded(_751[10:10]),
          .no_shift(_751[9:9]),
          .stuff_out(_751[8:8]),
          .vpins(_751[7:0]) );
    assign _1580 = _751[9:9];
    assign _99 = _1580;
    assign _926 = ~ _99;
    assign out_shift = out_run & _926;
    assign _928 = out_shift & _220;
    assign _940 = _928 & _939;
    assign out_refill_after = _940 & _941;
    assign _945 = out_refill_after | out_refill_stall;
    assign _948 = _945 | pull_data;
    assign _971 = _948 | tx_pop_refill;
    assign osr_next = _971 ? _64 : _974;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            osr_q <= _1462;
        else
            osr_q <= osr_next;
    end
    assign _100 = osr_q;
    assign _658 = _242 ? _657 : _100;
    assign _557 = _552[0:0];
    assign _662 = _557 ? _661 : _658;
    assign _556 = _552[1:1];
    assign _666 = _556 ? _665 : _662;
    assign _555 = _552[2:2];
    assign _670 = _555 ? _669 : _666;
    assign _554 = _552[3:3];
    assign _674 = _554 ? _673 : _670;
    assign _552 = _549[4:0];
    assign _553 = _552[4:4];
    assign _678 = _553 ? _677 : _674;
    assign _253 = _197[27:22];
    assign _549 = _818 - _253;
    assign _551 = _549 == _818;
    assign _679 = _551 ? _1462 : _678;
    assign _242 = _197[3:3];
    assign shift_b_out = _242 ? _712 : _679;
    assign _102 = dbg_sel;
    assign _131 = _102 == _1017;
    assign _104 = sm_num;
    assign _106 = cfg_smn;
    assign _128 = _106 == _104;
    assign _108 = cfg_wr;
    assign _129 = _108 & _128;
    assign _132 = _129 & _131;
    assign _126 = 32'b00000000000011000000000000000000;
    assign _110 = rst_n;
    assign _112 = clk;
    assign _124 = 32'b11111111111111110000000000000000;
    assign _114 = cfg_wd;
    assign _125 = _114 & _124;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            _133 <= _126;
        else
            if (_132)
                _133 <= _125;
    end
    assign _547 = _133[19:19];
    assign out_data = _547 ? _714 : shift_b_out;
    assign _1581 = out_data[15:0];
    assign _483 = word[7:5];
    assign _1033 = _483 == _1070;
    assign _481 = _197[7:7];
    assign _480 = attempt & ok;
    assign _482 = _480 & _481;
    assign mov_exec = _482 & _1033;
    assign exec_lo16 = mov_exec ? _1582 : _1581;
    assign _1584 = exec_set ? exec_lo16 : _115;
    assign latch_instr_next = _121 ? _62 : _1584;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            latch_instr_q <= _725;
        else
            latch_instr_q <= latch_instr_next;
    end
    assign _115 = latch_instr_q;
    assign _117 = imem_word;
    assign word = _122 ? _115 : _117;
    decode
        decode
        ( .instr(word),
          .sideset_count(_184),
          .side_en(_195),
          .bit_count(_197[27:22]),
          .delay(_197[21:17]),
          .side_value(_197[16:12]),
          .side_valid(_197[11:11]),
          .uses_lcu(_197[10:10]),
          .is_set(_197[9:9]),
          .is_irq(_197[8:8]),
          .is_mov(_197[7:7]),
          .is_pull(_197[6:6]),
          .is_push(_197[5:5]),
          .is_out(_197[4:4]),
          .is_in(_197[3:3]),
          .is_wait(_197[2:2]),
          .is_jmp(_197[1:1]),
          .legal(_197[0:0]) );
    assign ok = _197[0:0];
    assign _269 = attempt & ok;
    assign _271 = _269 & _270;
    assign out_run = _271 & _473;
    assign out_exec = out_run & _1030;
    assign exec_set = out_exec | mov_exec;
    assign _1590 = exec_set ? vdd : _1589;
    assign _119 = restart;
    assign _1591 = _119 ? gnd : _1590;
    assign _121 = instr_write;
    assign latch_valid_next = _121 ? vdd : _1591;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            latch_valid_q <= gnd;
        else
            latch_valid_q <= latch_valid_next;
    end
    assign _122 = latch_valid_q;
    assign forced_act = _122 & _50;
    assign attempt_latch = forced_act | _169;
    assign attempt = attempt_latch | attempt_imem;
    assign _424 = attempt & ok;
    assign _426 = _424 & _425;
    assign jmp_taken = _426 & jmp_cond_val;
    assign _479 = jmp_taken | out_pc;
    assign pc_write_now = _479 | mov_pc;
    assign pc_next = pc_write_now ? pc_target : _496;
    always @(posedge _112 or negedge _110) begin
        if (_110 == 0)
            pc_q <= _1150;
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
    assign phase = _994;
    assign lcu_cfg_rd = _752;
    assign lcu_poly_rd = _753;
    assign lcu_rxcfg_rd = _754;
    assign lcu_crc_rd = _71;
    assign lcu_flags = _993;
    assign lcu_stage = _992;
    assign lcu_p = _991;
    assign lcu_t = _990;
    assign lcu_i = _989;
    assign rb_word = _988;
    assign ext_q = _142;
    assign sh_fjoin = _134;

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
    fifo_flush,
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
    rxf_sel,
    cfg_ext_d,
    lcu_wdata,
    lcu_reg,
    lcu_write,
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
    cfg_wd,
    dbg_sel,
    cfg_smn,
    cfg_wr,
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
    input [3:0] fifo_flush;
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
    input [3:0] rxf_sel;
    input cfg_ext_d;
    input [31:0] lcu_wdata;
    input [1:0] lcu_reg;
    input [3:0] lcu_write;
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
    input [31:0] cfg_wd;
    input [3:0] dbg_sel;
    input [1:0] cfg_smn;
    input cfg_wr;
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

    wire [4:0] _242;
    wire [4:0] _241;
    wire [4:0] _243;
    wire [4:0] _398;
    wire [4:0] _414;
    wire [4:0] _430;
    wire [16:0] _432;
    wire [16:0] _431;
    wire [16:0] _433;
    wire [16:0] _434;
    wire [16:0] _435;
    wire [16:0] _436;
    wire [20:0] _438;
    wire [20:0] _437;
    wire [20:0] _439;
    wire [20:0] _440;
    wire [20:0] _441;
    wire [20:0] _442;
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
    wire [15:0] _456;
    wire [15:0] _455;
    wire [15:0] _457;
    wire [24:0] _459;
    wire [24:0] _458;
    wire [24:0] _460;
    wire [24:0] _461;
    wire [24:0] _462;
    wire [24:0] _463;
    wire _465;
    wire _464;
    wire _466;
    wire _467;
    wire _468;
    wire _469;
    wire [31:0] _470;
    wire [31:0] _471;
    wire [31:0] _472;
    wire [31:0] _473;
    wire [31:0] _474;
    wire [31:0] _475;
    wire [31:0] _476;
    wire [31:0] _477;
    wire [31:0] _478;
    wire [31:0] _479;
    wire [31:0] _480;
    wire [31:0] _481;
    wire [31:0] _482;
    wire [31:0] _483;
    wire [31:0] _484;
    wire [31:0] _485;
    wire [31:0] _486;
    wire [31:0] _487;
    wire [31:0] _488;
    wire [31:0] _489;
    wire [4:0] _491;
    wire [4:0] _490;
    wire [4:0] _492;
    wire _608;
    wire _607;
    wire _606;
    wire [4:0] _605;
    wire _604;
    wire _603;
    wire _602;
    wire _600;
    wire _599;
    wire _598;
    wire _596;
    wire _595;
    wire _594;
    wire _593;
    wire _592;
    wire [31:0] _62;
    wire _591;
    wire [31:0] _609;
    wire _588;
    wire _587;
    wire _586;
    wire _584;
    wire _583;
    wire _582;
    wire _580;
    wire _555;
    wire _530;
    wire _504;
    wire _503;
    wire _502;
    wire _501;
    wire _500;
    wire _499;
    wire gnd;
    wire [31:0] _589;
    wire [31:0] _64;
    wire [31:0] _496;
    wire [31:0] _65;
    wire [31:0] _497;
    wire [31:0] _590;
    wire [31:0] _610;
    reg [31:0] fdebug_q;
    wire _644;
    wire _643;
    wire _642;
    wire _641;
    wire _639;
    wire _638;
    wire _637;
    wire _636;
    wire _634;
    wire _633;
    wire _632;
    wire _631;
    wire _629;
    wire _628;
    wire _627;
    wire _626;
    wire _624;
    wire _623;
    wire _622;
    wire _621;
    wire _619;
    wire _618;
    wire _617;
    wire _616;
    wire [7:0] _614;
    wire [31:0] _645;
    wire _653;
    wire _652;
    wire _651;
    wire [31:0] _662;
    wire [31:0] _671;
    wire [31:0] _668;
    wire [31:0] _665;
    reg [31:0] rxf_data_0;
    wire [3:0] _71;
    wire [27:0] _238;
    wire [31:0] _239;
    wire _235;
    wire [30:0] _234;
    wire [31:0] _236;
    wire _230;
    wire _229;
    wire [1:0] _231;
    wire [29:0] _228;
    wire [31:0] _232;
    wire [31:0] _73;
    wire [31:0] _75;
    wire [31:0] _77;
    wire [31:0] _79;
    wire [31:0] _81;
    wire [31:0] _83;
    wire [31:0] _85;
    wire [31:0] _87;
    wire [31:0] _208;
    wire [31:0] _209;
    wire [31:0] _210;
    wire [31:0] _211;
    wire [31:0] _212;
    wire [31:0] _213;
    wire [31:0] _214;
    wire [31:0] _215;
    wire [31:0] _216;
    wire [31:0] _217;
    wire [31:0] _218;
    wire [31:0] _219;
    wire [31:0] _220;
    wire [31:0] _221;
    wire [31:0] _222;
    wire [31:0] _223;
    wire [31:0] _224;
    wire [31:0] _225;
    wire [31:0] _226;
    wire [31:0] _227;
    wire [31:0] _233;
    wire [31:0] _237;
    wire [31:0] _240;
    wire [31:0] _692;
    wire [7:0] _693;
    wire [7:0] _694;
    wire [31:0] _89;
    wire [31:0] _706;
    wire [31:0] _707;
    wire [31:0] _704;
    wire [31:0] _703;
    wire [31:0] _705;
    wire [31:0] _708;
    wire [31:0] _702;
    wire [31:0] _709;
    wire [31:0] _700;
    wire [31:0] _699;
    wire [31:0] _701;
    wire [31:0] _710;
    wire [31:0] _698;
    wire [31:0] _711;
    wire [31:0] _696;
    wire [31:0] _695;
    wire [31:0] _697;
    wire [31:0] _712;
    reg [31:0] pins_oe_q;
    wire [31:0] _91;
    wire [31:0] _727;
    wire [31:0] _728;
    wire [31:0] _725;
    wire [31:0] _724;
    wire [31:0] _726;
    wire [31:0] _729;
    wire [31:0] _723;
    wire [31:0] _730;
    wire [31:0] _721;
    wire [31:0] _720;
    wire [31:0] _722;
    wire [31:0] _731;
    wire [31:0] _719;
    wire [31:0] _732;
    wire [31:0] _717;
    wire [31:0] _669;
    wire _655;
    wire [31:0] _738;
    wire [31:0] _92;
    wire _395;
    wire _394;
    wire _393;
    wire _392;
    wire _740;
    wire _741;
    wire _93;
    wire [7:0] _95;
    wire [7:0] _685;
    wire [7:0] _683;
    wire [7:0] _682;
    wire [7:0] _684;
    wire [7:0] _686;
    wire [7:0] _97;
    wire [7:0] _677;
    wire [31:0] _666;
    wire _656;
    wire [31:0] _743;
    wire [31:0] _98;
    wire _411;
    wire _410;
    wire _409;
    wire _408;
    wire _745;
    wire _746;
    wire _99;
    wire [3:0] _625;
    wire [3:0] _100;
    wire _660;
    wire _101;
    wire [3:0] _630;
    wire [3:0] _102;
    wire _648;
    wire _103;
    wire [1:0] _550;
    wire _551;
    wire _552;
    wire [31:0] _549;
    wire _548;
    wire _547;
    wire _545;
    wire _546;
    wire [1:0] _540;
    wire _541;
    wire _542;
    wire [3:0] _537;
    wire _538;
    wire _535;
    wire _536;
    wire _539;
    wire _543;
    wire _533;
    wire [1:0] _531;
    wire _532;
    wire [77:0] _554;
    wire [31:0] _747;
    wire [31:0] _104;
    wire [4:0] _494;
    wire _748;
    wire _105;
    wire [5:0] _744;
    reg [15:0] _1133;
    wire [15:0] _106;
    wire _406;
    wire _407;
    wire [31:0] _108;
    wire [31:0] _110;
    wire [31:0] _112;
    wire [7:0] _404;
    wire [31:0] _114;
    wire [15:0] _403;
    wire _402;
    wire _401;
    wire _400;
    wire [641:0] _413;
    wire [7:0] _675;
    wire [31:0] _663;
    wire _657;
    wire [31:0] _1135;
    wire [31:0] _115;
    wire [3:0] _117;
    wire _427;
    wire _119;
    wire [31:0] _121;
    wire [1:0] _123;
    wire [3:0] _125;
    wire _426;
    wire [3:0] _127;
    wire _425;
    wire [3:0] _129;
    wire _424;
    wire _1137;
    wire _1138;
    wire _130;
    wire [3:0] _635;
    wire [3:0] _131;
    wire _661;
    wire _132;
    wire [3:0] _640;
    wire [3:0] _133;
    wire _649;
    wire _134;
    wire [1:0] _575;
    wire _576;
    wire _577;
    wire [31:0] _574;
    wire _573;
    wire _572;
    wire _570;
    wire _571;
    wire [1:0] _565;
    wire _566;
    wire _567;
    wire _563;
    wire _560;
    wire _561;
    wire _564;
    wire _568;
    wire _558;
    wire [1:0] _556;
    wire _557;
    wire [77:0] _579;
    wire [31:0] _1139;
    wire [31:0] _135;
    wire [4:0] _495;
    wire _1140;
    wire _136;
    wire [5:0] _1136;
    reg [15:0] _1141;
    wire [15:0] _137;
    wire _422;
    wire _423;
    wire [31:0] _139;
    wire [31:0] _141;
    wire [31:0] _143;
    wire [7:0] _420;
    wire [31:0] _145;
    wire [15:0] _419;
    wire _418;
    wire _417;
    wire _416;
    wire [641:0] _429;
    wire [7:0] _674;
    wire [7:0] _676;
    wire [7:0] _678;
    wire [7:0] _679;
    wire [7:0] _680;
    wire [7:0] _681;
    wire [7:0] _687;
    wire [7:0] _688;
    reg [7:0] irq_q;
    wire [7:0] _146;
    wire [3:0] _615;
    wire [3:0] _147;
    wire _659;
    wire _148;
    wire [3:0] _620;
    wire [3:0] _149;
    wire _647;
    wire _150;
    wire [1:0] _525;
    wire [1:0] _152;
    wire _526;
    wire _154;
    wire _527;
    wire [31:0] _524;
    wire _523;
    wire _522;
    wire [31:0] _156;
    wire [1:0] _158;
    wire _520;
    wire _160;
    wire _521;
    wire [31:0] _162;
    wire [1:0] _515;
    wire _516;
    wire _517;
    wire [3:0] _164;
    wire _513;
    wire [1:0] _166;
    wire _510;
    wire _168;
    wire _511;
    wire _514;
    wire _518;
    wire _508;
    wire [1:0] _506;
    wire _507;
    wire [77:0] _529;
    wire [31:0] _1142;
    wire [31:0] _169;
    wire _389;
    wire _388;
    wire _387;
    wire _390;
    wire _385;
    wire _384;
    wire _383;
    wire _386;
    wire _381;
    wire _380;
    wire _379;
    wire _382;
    wire _377;
    wire _376;
    wire _375;
    wire _378;
    wire _373;
    wire _372;
    wire _371;
    wire _374;
    wire _369;
    wire _368;
    wire _367;
    wire _370;
    wire _365;
    wire _364;
    wire _363;
    wire _366;
    wire _361;
    wire _360;
    wire _359;
    wire _362;
    wire _357;
    wire _356;
    wire _355;
    wire _358;
    wire _353;
    wire _352;
    wire _351;
    wire _354;
    wire _349;
    wire _348;
    wire _347;
    wire _350;
    wire _345;
    wire _344;
    wire _343;
    wire _346;
    wire _341;
    wire _340;
    wire _339;
    wire _342;
    wire _337;
    wire _336;
    wire _335;
    wire _338;
    wire _333;
    wire _332;
    wire _331;
    wire _334;
    wire _329;
    wire _328;
    wire _327;
    wire _330;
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
    wire vdd;
    wire [31:0] _171;
    reg [31:0] in_r1;
    reg [31:0] in_r2;
    reg [31:0] in_r3;
    wire _264;
    wire [31:0] _173;
    wire _253;
    wire _266;
    wire [31:0] in_sel;
    wire [5:0] _1129;
    wire _1130;
    wire _1131;
    wire [15:0] _1128;
    reg [15:0] imem_63;
    wire [5:0] _1123;
    wire _1124;
    wire _1125;
    reg [15:0] imem_62;
    wire [5:0] _1117;
    wire _1118;
    wire _1119;
    reg [15:0] imem_61;
    wire [5:0] _1111;
    wire _1112;
    wire _1113;
    reg [15:0] imem_60;
    wire [5:0] _1105;
    wire _1106;
    wire _1107;
    reg [15:0] imem_59;
    wire [5:0] _1099;
    wire _1100;
    wire _1101;
    reg [15:0] imem_58;
    wire [5:0] _1093;
    wire _1094;
    wire _1095;
    reg [15:0] imem_57;
    wire [5:0] _1087;
    wire _1088;
    wire _1089;
    reg [15:0] imem_56;
    wire [5:0] _1081;
    wire _1082;
    wire _1083;
    reg [15:0] imem_55;
    wire [5:0] _1075;
    wire _1076;
    wire _1077;
    reg [15:0] imem_54;
    wire [5:0] _1069;
    wire _1070;
    wire _1071;
    reg [15:0] imem_53;
    wire [5:0] _1063;
    wire _1064;
    wire _1065;
    reg [15:0] imem_52;
    wire [5:0] _1057;
    wire _1058;
    wire _1059;
    reg [15:0] imem_51;
    wire [5:0] _1051;
    wire _1052;
    wire _1053;
    reg [15:0] imem_50;
    wire [5:0] _1045;
    wire _1046;
    wire _1047;
    reg [15:0] imem_49;
    wire [5:0] _1039;
    wire _1040;
    wire _1041;
    reg [15:0] imem_48;
    wire [5:0] _1033;
    wire _1034;
    wire _1035;
    reg [15:0] imem_47;
    wire [5:0] _1027;
    wire _1028;
    wire _1029;
    reg [15:0] imem_46;
    wire [5:0] _1021;
    wire _1022;
    wire _1023;
    reg [15:0] imem_45;
    wire [5:0] _1015;
    wire _1016;
    wire _1017;
    reg [15:0] imem_44;
    wire [5:0] _1009;
    wire _1010;
    wire _1011;
    reg [15:0] imem_43;
    wire [5:0] _1003;
    wire _1004;
    wire _1005;
    reg [15:0] imem_42;
    wire [5:0] _997;
    wire _998;
    wire _999;
    reg [15:0] imem_41;
    wire [5:0] _991;
    wire _992;
    wire _993;
    reg [15:0] imem_40;
    wire [5:0] _985;
    wire _986;
    wire _987;
    reg [15:0] imem_39;
    wire [5:0] _979;
    wire _980;
    wire _981;
    reg [15:0] imem_38;
    wire [5:0] _973;
    wire _974;
    wire _975;
    reg [15:0] imem_37;
    wire [5:0] _967;
    wire _968;
    wire _969;
    reg [15:0] imem_36;
    wire [5:0] _961;
    wire _962;
    wire _963;
    reg [15:0] imem_35;
    wire [5:0] _955;
    wire _956;
    wire _957;
    reg [15:0] imem_34;
    wire [5:0] _949;
    wire _950;
    wire _951;
    reg [15:0] imem_33;
    wire [5:0] _943;
    wire _944;
    wire _945;
    reg [15:0] imem_32;
    wire [5:0] _937;
    wire _938;
    wire _939;
    reg [15:0] imem_31;
    wire [5:0] _931;
    wire _932;
    wire _933;
    reg [15:0] imem_30;
    wire [5:0] _925;
    wire _926;
    wire _927;
    reg [15:0] imem_29;
    wire [5:0] _919;
    wire _920;
    wire _921;
    reg [15:0] imem_28;
    wire [5:0] _913;
    wire _914;
    wire _915;
    reg [15:0] imem_27;
    wire [5:0] _907;
    wire _908;
    wire _909;
    reg [15:0] imem_26;
    wire [5:0] _901;
    wire _902;
    wire _903;
    reg [15:0] imem_25;
    wire [5:0] _895;
    wire _896;
    wire _897;
    reg [15:0] imem_24;
    wire [5:0] _889;
    wire _890;
    wire _891;
    reg [15:0] imem_23;
    wire [5:0] _883;
    wire _884;
    wire _885;
    reg [15:0] imem_22;
    wire [5:0] _877;
    wire _878;
    wire _879;
    reg [15:0] imem_21;
    wire [5:0] _871;
    wire _872;
    wire _873;
    reg [15:0] imem_20;
    wire [5:0] _865;
    wire _866;
    wire _867;
    reg [15:0] imem_19;
    wire [5:0] _859;
    wire _860;
    wire _861;
    reg [15:0] imem_18;
    wire [5:0] _853;
    wire _854;
    wire _855;
    reg [15:0] imem_17;
    wire [5:0] _847;
    wire _848;
    wire _849;
    reg [15:0] imem_16;
    wire [5:0] _841;
    wire _842;
    wire _843;
    reg [15:0] imem_15;
    wire [5:0] _835;
    wire _836;
    wire _837;
    reg [15:0] imem_14;
    wire [5:0] _829;
    wire _830;
    wire _831;
    reg [15:0] imem_13;
    wire [5:0] _823;
    wire _824;
    wire _825;
    reg [15:0] imem_12;
    wire [5:0] _817;
    wire _818;
    wire _819;
    reg [15:0] imem_11;
    wire [5:0] _811;
    wire _812;
    wire _813;
    reg [15:0] imem_10;
    wire [5:0] _805;
    wire _806;
    wire _807;
    reg [15:0] imem_9;
    wire [5:0] _799;
    wire _800;
    wire _801;
    reg [15:0] imem_8;
    wire [5:0] _793;
    wire _794;
    wire _795;
    reg [15:0] imem_7;
    wire [5:0] _787;
    wire _788;
    wire _789;
    reg [15:0] imem_6;
    wire [5:0] _781;
    wire _782;
    wire _783;
    reg [15:0] imem_5;
    wire [5:0] _775;
    wire _776;
    wire _777;
    reg [15:0] imem_4;
    wire [5:0] _769;
    wire _770;
    wire _771;
    reg [15:0] imem_3;
    wire [5:0] _763;
    wire _764;
    wire _765;
    reg [15:0] imem_2;
    wire [5:0] _757;
    wire _758;
    wire _759;
    reg [15:0] imem_1;
    wire [5:0] _751;
    wire [5:0] imem_write_idx;
    wire _752;
    wire _177;
    wire _753;
    wire [15:0] _179;
    reg [15:0] imem_0;
    wire [4:0] _493;
    wire _1143;
    wire _180;
    wire [5:0] _739;
    reg [15:0] _1144;
    wire [15:0] _181;
    wire [15:0] _183;
    wire [1:0] _185;
    wire _251;
    wire _187;
    wire _252;
    wire [31:0] _189;
    wire [31:0] _191;
    wire [31:0] _193;
    wire [7:0] _249;
    wire [31:0] _195;
    wire [15:0] _248;
    wire [3:0] _197;
    wire _247;
    wire [3:0] _199;
    wire _246;
    wire [3:0] _201;
    wire _245;
    wire _203;
    wire _205;
    wire [641:0] _397;
    wire [31:0] _716;
    wire [31:0] _718;
    wire [31:0] _733;
    reg [31:0] pins_out_q;
    assign _242 = _240[4:0];
    assign _241 = _240[4:0];
    assign _243 = _241 ^ _242;
    assign _398 = _397[606:602];
    assign _414 = _413[606:602];
    assign _430 = _429[606:602];
    assign _432 = _240[16:0];
    assign _431 = _240[16:0];
    assign _433 = _431 ^ _432;
    assign _434 = _397[601:585];
    assign _435 = _413[601:585];
    assign _436 = _429[601:585];
    assign _438 = _240[20:0];
    assign _437 = _240[20:0];
    assign _439 = _437 ^ _438;
    assign _440 = _397[584:564];
    assign _441 = _413[584:564];
    assign _442 = _429[584:564];
    assign _443 = _240 ^ _240;
    assign _444 = _397[563:532];
    assign _445 = _413[563:532];
    assign _446 = _429[563:532];
    assign _447 = _240 ^ _240;
    assign _448 = _397[531:500];
    assign _449 = _413[531:500];
    assign _450 = _429[531:500];
    assign _451 = 32'b00000000000000000000000000000000;
    assign _452 = _397[638:607];
    assign _453 = _413[638:607];
    assign _454 = _429[638:607];
    assign _456 = _240[15:0];
    assign _455 = _240[15:0];
    assign _457 = _455 ^ _456;
    assign _459 = _240[24:0];
    assign _458 = _240[24:0];
    assign _460 = _458 ^ _459;
    assign _461 = _397[371:347];
    assign _462 = _413[371:347];
    assign _463 = _429[371:347];
    assign _465 = _240[0:0];
    assign _464 = _240[0:0];
    assign _466 = _464 ^ _465;
    assign _467 = _397[346:346];
    assign _468 = _413[346:346];
    assign _469 = _429[346:346];
    assign _470 = _240 ^ _240;
    assign _471 = _397[345:314];
    assign _472 = _413[345:314];
    assign _473 = _429[345:314];
    assign _474 = _240 ^ _240;
    assign _475 = _397[313:282];
    assign _476 = _413[313:282];
    assign _477 = _429[313:282];
    assign _478 = _240 ^ _240;
    assign _479 = _397[281:250];
    assign _480 = _413[281:250];
    assign _481 = _429[281:250];
    assign _482 = _240 ^ _240;
    assign _483 = _397[249:218];
    assign _484 = _413[249:218];
    assign _485 = _429[249:218];
    assign _486 = _240 ^ _240;
    assign _487 = _397[217:186];
    assign _488 = _413[217:186];
    assign _489 = _429[217:186];
    assign _491 = _240[4:0];
    assign _490 = _240[4:0];
    assign _492 = _490 ^ _491;
    assign _608 = _62[0:0];
    assign _607 = _62[1:1];
    assign _606 = _62[2:2];
    assign _605 = 5'b00000;
    assign _604 = _62[8:8];
    assign _603 = _62[9:9];
    assign _602 = _62[10:10];
    assign _600 = _62[16:16];
    assign _599 = _62[17:17];
    assign _598 = _62[18:18];
    assign _596 = _62[24:24];
    assign _595 = _62[25:25];
    assign _594 = _62[26:26];
    assign _593 = _62[28:28];
    assign _592 = _62[29:29];
    assign _62 = fdebug_set;
    assign _591 = _62[30:30];
    assign _609 = { gnd,
                    _591,
                    _592,
                    _593,
                    gnd,
                    _594,
                    _595,
                    _596,
                    _605,
                    _598,
                    _599,
                    _600,
                    _605,
                    _602,
                    _603,
                    _604,
                    _605,
                    _606,
                    _607,
                    _608 };
    assign _588 = _429[184:184];
    assign _587 = _413[184:184];
    assign _586 = _397[184:184];
    assign _584 = _579[77:77];
    assign _583 = _554[77:77];
    assign _582 = _529[77:77];
    assign _580 = _579[38:38];
    assign _555 = _554[38:38];
    assign _530 = _529[38:38];
    assign _504 = _429[183:183];
    assign _503 = _413[183:183];
    assign _502 = _397[183:183];
    assign _501 = _429[185:185];
    assign _500 = _413[185:185];
    assign _499 = _397[185:185];
    assign gnd = 1'b0;
    assign _589 = { gnd,
                    _499,
                    _500,
                    _501,
                    gnd,
                    _502,
                    _503,
                    _504,
                    _605,
                    _530,
                    _555,
                    _580,
                    _605,
                    _582,
                    _583,
                    _584,
                    _605,
                    _586,
                    _587,
                    _588 };
    assign _64 = fdebug_clear;
    assign _496 = ~ _64;
    assign _65 = fdebug_q;
    assign _497 = _65 & _496;
    assign _590 = _497 | _589;
    assign _610 = _590 | _609;
    always @(posedge _205 or negedge _203) begin
        if (_203 == 0)
            fdebug_q <= _451;
        else
            fdebug_q <= _610;
    end
    assign _644 = _640[0:0];
    assign _643 = _640[1:1];
    assign _642 = _640[2:2];
    assign _641 = _640[3:3];
    assign _639 = _635[0:0];
    assign _638 = _635[1:1];
    assign _637 = _635[2:2];
    assign _636 = _635[3:3];
    assign _634 = _630[0:0];
    assign _633 = _630[1:1];
    assign _632 = _630[2:2];
    assign _631 = _630[3:3];
    assign _629 = _625[0:0];
    assign _628 = _625[1:1];
    assign _627 = _625[2:2];
    assign _626 = _625[3:3];
    assign _624 = _620[0:0];
    assign _623 = _620[1:1];
    assign _622 = _620[2:2];
    assign _621 = _620[3:3];
    assign _619 = _615[0:0];
    assign _618 = _615[1:1];
    assign _617 = _615[2:2];
    assign _616 = _615[3:3];
    assign _614 = 8'b00000000;
    assign _645 = { _614,
                    _616,
                    _617,
                    _618,
                    _619,
                    _621,
                    _622,
                    _623,
                    _624,
                    _626,
                    _627,
                    _628,
                    _629,
                    _631,
                    _632,
                    _633,
                    _634,
                    _636,
                    _637,
                    _638,
                    _639,
                    _641,
                    _642,
                    _643,
                    _644 };
    assign _653 = _579[36:36];
    assign _652 = _554[36:36];
    assign _651 = _529[36:36];
    assign _662 = { _605,
                    _647,
                    _648,
                    _649,
                    _605,
                    _651,
                    _652,
                    _653,
                    _605,
                    _655,
                    _656,
                    _657,
                    _605,
                    _659,
                    _660,
                    _661 };
    assign _671 = _655 ? _451 : _669;
    assign _668 = _656 ? _451 : _666;
    assign _665 = _657 ? _451 : _663;
    always @* begin
        case (_152)
        0:
            rxf_data_0 <= _665;
        1:
            rxf_data_0 <= _668;
        2:
            rxf_data_0 <= _671;
        default:
            rxf_data_0 <= _451;
        endcase
    end
    assign _71 = fifo_flush;
    assign _238 = 28'b0000000000000000000000000000;
    assign _239 = { _238,
                    _71 };
    assign _235 = _125[3:3];
    assign _234 = 31'b0000000000000000000000000000000;
    assign _236 = { _234,
                    _235 };
    assign _230 = _127[3:3];
    assign _229 = _129[3:3];
    assign _231 = { _229,
                    _230 };
    assign _228 = 30'b000000000000000000000000000000;
    assign _232 = { _228,
                    _231 };
    assign _73 = ext3;
    assign _75 = pinctrl3;
    assign _77 = shiftctrl3;
    assign _79 = execctrl3;
    assign _81 = clkdiv3;
    assign _83 = ext2;
    assign _85 = ext1;
    assign _87 = ext0;
    assign _208 = _451 ^ _145;
    assign _209 = _208 ^ _143;
    assign _210 = _209 ^ _141;
    assign _211 = _210 ^ _139;
    assign _212 = _211 ^ _87;
    assign _213 = _212 ^ _114;
    assign _214 = _213 ^ _112;
    assign _215 = _214 ^ _110;
    assign _216 = _215 ^ _108;
    assign _217 = _216 ^ _85;
    assign _218 = _217 ^ _195;
    assign _219 = _218 ^ _193;
    assign _220 = _219 ^ _191;
    assign _221 = _220 ^ _189;
    assign _222 = _221 ^ _83;
    assign _223 = _222 ^ _81;
    assign _224 = _223 ^ _79;
    assign _225 = _224 ^ _77;
    assign _226 = _225 ^ _75;
    assign _227 = _226 ^ _73;
    assign _233 = _227 ^ _232;
    assign _237 = _233 ^ _236;
    assign _240 = _237 ^ _239;
    assign _692 = _240 ^ _240;
    assign _693 = _692[7:0];
    assign _694 = irq_q | _693;
    assign _89 = pins_oe_q;
    assign _706 = ~ _703;
    assign _707 = _706 & _89;
    assign _704 = _429[132:101];
    assign _703 = _429[100:69];
    assign _705 = _703 & _704;
    assign _708 = _705 | _707;
    assign _702 = ~ _699;
    assign _709 = _702 & _708;
    assign _700 = _413[132:101];
    assign _699 = _413[100:69];
    assign _701 = _699 & _700;
    assign _710 = _701 | _709;
    assign _698 = ~ _695;
    assign _711 = _698 & _710;
    assign _696 = _397[132:101];
    assign _695 = _397[100:69];
    assign _697 = _695 & _696;
    assign _712 = _697 | _711;
    always @(posedge _205 or negedge _203) begin
        if (_203 == 0)
            pins_oe_q <= _451;
        else
            pins_oe_q <= _712;
    end
    assign _91 = pins_out_q;
    assign _727 = ~ _724;
    assign _728 = _727 & _91;
    assign _725 = _429[68:37];
    assign _724 = _429[36:5];
    assign _726 = _724 & _725;
    assign _729 = _726 | _728;
    assign _723 = ~ _720;
    assign _730 = _723 & _729;
    assign _721 = _413[68:37];
    assign _720 = _413[36:5];
    assign _722 = _720 & _721;
    assign _731 = _722 | _730;
    assign _719 = ~ _716;
    assign _732 = _719 & _731;
    assign _717 = _397[68:37];
    assign _669 = _529[70:39];
    assign _655 = _529[76:76];
    assign _738 = _655 ? _451 : _669;
    assign _92 = _738;
    assign _395 = _117[2:2];
    assign _394 = _125[2:2];
    assign _393 = _127[2:2];
    assign _392 = _129[2:2];
    assign _740 = imem_write_idx == _739;
    assign _741 = _177 & _740;
    assign _93 = _741;
    assign _95 = irq_force;
    assign _685 = _397[140:133];
    assign _683 = _413[140:133];
    assign _682 = _429[140:133];
    assign _684 = _682 | _683;
    assign _686 = _684 | _685;
    assign _97 = irq_clear;
    assign _677 = _397[148:141];
    assign _666 = _554[70:39];
    assign _656 = _554[76:76];
    assign _743 = _656 ? _451 : _666;
    assign _98 = _743;
    assign _411 = _117[1:1];
    assign _410 = _125[1:1];
    assign _409 = _127[1:1];
    assign _408 = _129[1:1];
    assign _745 = imem_write_idx == _744;
    assign _746 = _177 & _745;
    assign _99 = _746;
    assign _625 = _554[74:71];
    assign _100 = _625;
    assign _660 = _554[75:75];
    assign _101 = _660;
    assign _630 = _554[35:32];
    assign _102 = _630;
    assign _648 = _554[37:37];
    assign _103 = _648;
    assign _550 = 2'b01;
    assign _551 = _152 == _550;
    assign _552 = _154 & _551;
    assign _549 = _413[182:151];
    assign _548 = _413[150:150];
    assign _547 = _413[149:149];
    assign _545 = _158 == _550;
    assign _546 = _160 & _545;
    assign _540 = _162[31:30];
    assign _541 = _540 == _531;
    assign _542 = ~ _541;
    assign _537 = 4'b0010;
    assign _538 = _164 == _537;
    assign _535 = _166 == _550;
    assign _536 = _168 & _535;
    assign _539 = _536 & _538;
    assign _543 = _539 & _542;
    assign _533 = _531[1:1];
    assign _531 = _413[641:640];
    assign _532 = _531[0:0];
    fifo_join
        fifo_join_0
        ( .clk(_205),
          .rst_n(_203),
          .join_tx(_532),
          .join_rx(_533),
          .flush(_543),
          .host_tx_push(_546),
          .host_tx_data(_156),
          .sm_tx_pop(_547),
          .sm_rx_push(_548),
          .sm_rx_data(_549),
          .host_rx_pop(_552),
          .rx_underflow(_554[77:77]),
          .rx_empty(_554[76:76]),
          .rx_full(_554[75:75]),
          .rx_level(_554[74:71]),
          .rx_head(_554[70:39]),
          .tx_dropped(_554[38:38]),
          .tx_empty(_554[37:37]),
          .tx_full(_554[36:36]),
          .tx_level(_554[35:32]),
          .tx_head(_554[31:0]) );
    assign _747 = _554[31:0];
    assign _104 = _747;
    assign _494 = _413[4:0];
    assign _748 = _413[639:639];
    assign _105 = _748;
    assign _744 = { _105,
                    _494 };
    always @* begin
        case (_744)
        0:
            _1133 <= imem_0;
        1:
            _1133 <= imem_1;
        2:
            _1133 <= imem_2;
        3:
            _1133 <= imem_3;
        4:
            _1133 <= imem_4;
        5:
            _1133 <= imem_5;
        6:
            _1133 <= imem_6;
        7:
            _1133 <= imem_7;
        8:
            _1133 <= imem_8;
        9:
            _1133 <= imem_9;
        10:
            _1133 <= imem_10;
        11:
            _1133 <= imem_11;
        12:
            _1133 <= imem_12;
        13:
            _1133 <= imem_13;
        14:
            _1133 <= imem_14;
        15:
            _1133 <= imem_15;
        16:
            _1133 <= imem_16;
        17:
            _1133 <= imem_17;
        18:
            _1133 <= imem_18;
        19:
            _1133 <= imem_19;
        20:
            _1133 <= imem_20;
        21:
            _1133 <= imem_21;
        22:
            _1133 <= imem_22;
        23:
            _1133 <= imem_23;
        24:
            _1133 <= imem_24;
        25:
            _1133 <= imem_25;
        26:
            _1133 <= imem_26;
        27:
            _1133 <= imem_27;
        28:
            _1133 <= imem_28;
        29:
            _1133 <= imem_29;
        30:
            _1133 <= imem_30;
        31:
            _1133 <= imem_31;
        32:
            _1133 <= imem_32;
        33:
            _1133 <= imem_33;
        34:
            _1133 <= imem_34;
        35:
            _1133 <= imem_35;
        36:
            _1133 <= imem_36;
        37:
            _1133 <= imem_37;
        38:
            _1133 <= imem_38;
        39:
            _1133 <= imem_39;
        40:
            _1133 <= imem_40;
        41:
            _1133 <= imem_41;
        42:
            _1133 <= imem_42;
        43:
            _1133 <= imem_43;
        44:
            _1133 <= imem_44;
        45:
            _1133 <= imem_45;
        46:
            _1133 <= imem_46;
        47:
            _1133 <= imem_47;
        48:
            _1133 <= imem_48;
        49:
            _1133 <= imem_49;
        50:
            _1133 <= imem_50;
        51:
            _1133 <= imem_51;
        52:
            _1133 <= imem_52;
        53:
            _1133 <= imem_53;
        54:
            _1133 <= imem_54;
        55:
            _1133 <= imem_55;
        56:
            _1133 <= imem_56;
        57:
            _1133 <= imem_57;
        58:
            _1133 <= imem_58;
        59:
            _1133 <= imem_59;
        60:
            _1133 <= imem_60;
        61:
            _1133 <= imem_61;
        62:
            _1133 <= imem_62;
        default:
            _1133 <= imem_63;
        endcase
    end
    assign _106 = _1133;
    assign _406 = _185 == _550;
    assign _407 = _187 & _406;
    assign _108 = pinctrl1;
    assign _110 = shiftctrl1;
    assign _112 = execctrl1;
    assign _404 = _114[15:8];
    assign _114 = clkdiv1;
    assign _403 = _114[31:16];
    assign _402 = _197[1:1];
    assign _401 = _199[1:1];
    assign _400 = _201[1:1];
    sm
        sm_0
        ( .clk(_205),
          .rst_n(_203),
          .sm_num(_550),
          .enable(_400),
          .restart(_401),
          .clkdiv_restart(_402),
          .clkdiv_int(_403),
          .clkdiv_frac(_404),
          .execctrl(_112),
          .shiftctrl(_110),
          .pinctrl(_108),
          .instr_write(_407),
          .instr_data(_183),
          .imem_word(_106),
          .in_sel(in_sel),
          .tx_head(_104),
          .tx_empty(_103),
          .tx_level(_102),
          .rx_full(_101),
          .rx_level(_100),
          .irq_q(_146),
          .imem_abandon(_99),
          .page(_105),
          .halt(_408),
          .step(_409),
          .lcu_wr(_410),
          .lcu_reg(_123),
          .lcu_wdata(_121),
          .dbg_sel(_164),
          .cfg_wr(_168),
          .cfg_smn(_166),
          .cfg_wd(_162),
          .ext_d(_119),
          .rxf_sel(_411),
          .rx_head(_98),
          .sh_fjoin(_413[641:640]),
          .ext_q(_413[639:639]),
          .rb_word(_413[638:607]),
          .lcu_i(_413[606:602]),
          .lcu_t(_413[601:585]),
          .lcu_p(_413[584:564]),
          .lcu_stage(_413[563:532]),
          .lcu_flags(_413[531:500]),
          .lcu_crc_rd(_413[499:468]),
          .lcu_rxcfg_rd(_413[467:436]),
          .lcu_poly_rd(_413[435:404]),
          .lcu_cfg_rd(_413[403:372]),
          .phase(_413[371:347]),
          .exec_stalled(_413[346:346]),
          .dbg_cnt(_413[345:314]),
          .osr(_413[313:282]),
          .isr(_413[281:250]),
          .y(_413[249:218]),
          .x(_413[217:186]),
          .illegal(_413[185:185]),
          .rxstall(_413[184:184]),
          .txstall(_413[183:183]),
          .rx_push_data(_413[182:151]),
          .rx_push(_413[150:150]),
          .tx_pop(_413[149:149]),
          .irq_clr(_413[148:141]),
          .irq_set(_413[140:133]),
          .dir_val(_413[132:101]),
          .dir_mask(_413[100:69]),
          .lvl_val(_413[68:37]),
          .lvl_mask(_413[36:5]),
          .pc(_413[4:0]) );
    assign _675 = _413[148:141];
    assign _663 = _579[70:39];
    assign _657 = _579[76:76];
    assign _1135 = _657 ? _451 : _663;
    assign _115 = _1135;
    assign _117 = rxf_sel;
    assign _427 = _117[0:0];
    assign _119 = cfg_ext_d;
    assign _121 = lcu_wdata;
    assign _123 = lcu_reg;
    assign _125 = lcu_write;
    assign _426 = _125[0:0];
    assign _127 = step;
    assign _425 = _127[0:0];
    assign _129 = halt;
    assign _424 = _129[0:0];
    assign _1137 = imem_write_idx == _1136;
    assign _1138 = _177 & _1137;
    assign _130 = _1138;
    assign _635 = _579[74:71];
    assign _131 = _635;
    assign _661 = _579[75:75];
    assign _132 = _661;
    assign _640 = _579[35:32];
    assign _133 = _640;
    assign _649 = _579[37:37];
    assign _134 = _649;
    assign _575 = 2'b00;
    assign _576 = _152 == _575;
    assign _577 = _154 & _576;
    assign _574 = _429[182:151];
    assign _573 = _429[150:150];
    assign _572 = _429[149:149];
    assign _570 = _158 == _575;
    assign _571 = _160 & _570;
    assign _565 = _162[31:30];
    assign _566 = _565 == _556;
    assign _567 = ~ _566;
    assign _563 = _164 == _537;
    assign _560 = _166 == _575;
    assign _561 = _168 & _560;
    assign _564 = _561 & _563;
    assign _568 = _564 & _567;
    assign _558 = _556[1:1];
    assign _556 = _429[641:640];
    assign _557 = _556[0:0];
    fifo_join
        fifo_join
        ( .clk(_205),
          .rst_n(_203),
          .join_tx(_557),
          .join_rx(_558),
          .flush(_568),
          .host_tx_push(_571),
          .host_tx_data(_156),
          .sm_tx_pop(_572),
          .sm_rx_push(_573),
          .sm_rx_data(_574),
          .host_rx_pop(_577),
          .rx_underflow(_579[77:77]),
          .rx_empty(_579[76:76]),
          .rx_full(_579[75:75]),
          .rx_level(_579[74:71]),
          .rx_head(_579[70:39]),
          .tx_dropped(_579[38:38]),
          .tx_empty(_579[37:37]),
          .tx_full(_579[36:36]),
          .tx_level(_579[35:32]),
          .tx_head(_579[31:0]) );
    assign _1139 = _579[31:0];
    assign _135 = _1139;
    assign _495 = _429[4:0];
    assign _1140 = _429[639:639];
    assign _136 = _1140;
    assign _1136 = { _136,
                     _495 };
    always @* begin
        case (_1136)
        0:
            _1141 <= imem_0;
        1:
            _1141 <= imem_1;
        2:
            _1141 <= imem_2;
        3:
            _1141 <= imem_3;
        4:
            _1141 <= imem_4;
        5:
            _1141 <= imem_5;
        6:
            _1141 <= imem_6;
        7:
            _1141 <= imem_7;
        8:
            _1141 <= imem_8;
        9:
            _1141 <= imem_9;
        10:
            _1141 <= imem_10;
        11:
            _1141 <= imem_11;
        12:
            _1141 <= imem_12;
        13:
            _1141 <= imem_13;
        14:
            _1141 <= imem_14;
        15:
            _1141 <= imem_15;
        16:
            _1141 <= imem_16;
        17:
            _1141 <= imem_17;
        18:
            _1141 <= imem_18;
        19:
            _1141 <= imem_19;
        20:
            _1141 <= imem_20;
        21:
            _1141 <= imem_21;
        22:
            _1141 <= imem_22;
        23:
            _1141 <= imem_23;
        24:
            _1141 <= imem_24;
        25:
            _1141 <= imem_25;
        26:
            _1141 <= imem_26;
        27:
            _1141 <= imem_27;
        28:
            _1141 <= imem_28;
        29:
            _1141 <= imem_29;
        30:
            _1141 <= imem_30;
        31:
            _1141 <= imem_31;
        32:
            _1141 <= imem_32;
        33:
            _1141 <= imem_33;
        34:
            _1141 <= imem_34;
        35:
            _1141 <= imem_35;
        36:
            _1141 <= imem_36;
        37:
            _1141 <= imem_37;
        38:
            _1141 <= imem_38;
        39:
            _1141 <= imem_39;
        40:
            _1141 <= imem_40;
        41:
            _1141 <= imem_41;
        42:
            _1141 <= imem_42;
        43:
            _1141 <= imem_43;
        44:
            _1141 <= imem_44;
        45:
            _1141 <= imem_45;
        46:
            _1141 <= imem_46;
        47:
            _1141 <= imem_47;
        48:
            _1141 <= imem_48;
        49:
            _1141 <= imem_49;
        50:
            _1141 <= imem_50;
        51:
            _1141 <= imem_51;
        52:
            _1141 <= imem_52;
        53:
            _1141 <= imem_53;
        54:
            _1141 <= imem_54;
        55:
            _1141 <= imem_55;
        56:
            _1141 <= imem_56;
        57:
            _1141 <= imem_57;
        58:
            _1141 <= imem_58;
        59:
            _1141 <= imem_59;
        60:
            _1141 <= imem_60;
        61:
            _1141 <= imem_61;
        62:
            _1141 <= imem_62;
        default:
            _1141 <= imem_63;
        endcase
    end
    assign _137 = _1141;
    assign _422 = _185 == _575;
    assign _423 = _187 & _422;
    assign _139 = pinctrl0;
    assign _141 = shiftctrl0;
    assign _143 = execctrl0;
    assign _420 = _145[15:8];
    assign _145 = clkdiv0;
    assign _419 = _145[31:16];
    assign _418 = _197[0:0];
    assign _417 = _199[0:0];
    assign _416 = _201[0:0];
    sm
        sm
        ( .clk(_205),
          .rst_n(_203),
          .sm_num(_575),
          .enable(_416),
          .restart(_417),
          .clkdiv_restart(_418),
          .clkdiv_int(_419),
          .clkdiv_frac(_420),
          .execctrl(_143),
          .shiftctrl(_141),
          .pinctrl(_139),
          .instr_write(_423),
          .instr_data(_183),
          .imem_word(_137),
          .in_sel(in_sel),
          .tx_head(_135),
          .tx_empty(_134),
          .tx_level(_133),
          .rx_full(_132),
          .rx_level(_131),
          .irq_q(_146),
          .imem_abandon(_130),
          .page(_136),
          .halt(_424),
          .step(_425),
          .lcu_wr(_426),
          .lcu_reg(_123),
          .lcu_wdata(_121),
          .dbg_sel(_164),
          .cfg_wr(_168),
          .cfg_smn(_166),
          .cfg_wd(_162),
          .ext_d(_119),
          .rxf_sel(_427),
          .rx_head(_115),
          .sh_fjoin(_429[641:640]),
          .ext_q(_429[639:639]),
          .rb_word(_429[638:607]),
          .lcu_i(_429[606:602]),
          .lcu_t(_429[601:585]),
          .lcu_p(_429[584:564]),
          .lcu_stage(_429[563:532]),
          .lcu_flags(_429[531:500]),
          .lcu_crc_rd(_429[499:468]),
          .lcu_rxcfg_rd(_429[467:436]),
          .lcu_poly_rd(_429[435:404]),
          .lcu_cfg_rd(_429[403:372]),
          .phase(_429[371:347]),
          .exec_stalled(_429[346:346]),
          .dbg_cnt(_429[345:314]),
          .osr(_429[313:282]),
          .isr(_429[281:250]),
          .y(_429[249:218]),
          .x(_429[217:186]),
          .illegal(_429[185:185]),
          .rxstall(_429[184:184]),
          .txstall(_429[183:183]),
          .rx_push_data(_429[182:151]),
          .rx_push(_429[150:150]),
          .tx_pop(_429[149:149]),
          .irq_clr(_429[148:141]),
          .irq_set(_429[140:133]),
          .dir_val(_429[132:101]),
          .dir_mask(_429[100:69]),
          .lvl_val(_429[68:37]),
          .lvl_mask(_429[36:5]),
          .pc(_429[4:0]) );
    assign _674 = _429[148:141];
    assign _676 = _674 | _675;
    assign _678 = _676 | _677;
    assign _679 = _678 | _97;
    assign _680 = ~ _679;
    assign _681 = _146 & _680;
    assign _687 = _681 | _686;
    assign _688 = _687 | _95;
    always @(posedge _205 or negedge _203) begin
        if (_203 == 0)
            irq_q <= _614;
        else
            irq_q <= _688;
    end
    assign _146 = irq_q;
    assign _615 = _529[74:71];
    assign _147 = _615;
    assign _659 = _529[75:75];
    assign _148 = _659;
    assign _620 = _529[35:32];
    assign _149 = _620;
    assign _647 = _529[37:37];
    assign _150 = _647;
    assign _525 = 2'b10;
    assign _152 = rxf_sm;
    assign _526 = _152 == _525;
    assign _154 = rxf_pop;
    assign _527 = _154 & _526;
    assign _524 = _397[182:151];
    assign _523 = _397[150:150];
    assign _522 = _397[149:149];
    assign _156 = txf_data;
    assign _158 = txf_sm;
    assign _520 = _158 == _525;
    assign _160 = txf_push;
    assign _521 = _160 & _520;
    assign _162 = cfg_wd;
    assign _515 = _162[31:30];
    assign _516 = _515 == _506;
    assign _517 = ~ _516;
    assign _164 = dbg_sel;
    assign _513 = _164 == _537;
    assign _166 = cfg_smn;
    assign _510 = _166 == _525;
    assign _168 = cfg_wr;
    assign _511 = _168 & _510;
    assign _514 = _511 & _513;
    assign _518 = _514 & _517;
    assign _508 = _506[1:1];
    assign _506 = _397[641:640];
    assign _507 = _506[0:0];
    fifo_join
        fifo_join_1
        ( .clk(_205),
          .rst_n(_203),
          .join_tx(_507),
          .join_rx(_508),
          .flush(_518),
          .host_tx_push(_521),
          .host_tx_data(_156),
          .sm_tx_pop(_522),
          .sm_rx_push(_523),
          .sm_rx_data(_524),
          .host_rx_pop(_527),
          .rx_underflow(_529[77:77]),
          .rx_empty(_529[76:76]),
          .rx_full(_529[75:75]),
          .rx_level(_529[74:71]),
          .rx_head(_529[70:39]),
          .tx_dropped(_529[38:38]),
          .tx_empty(_529[37:37]),
          .tx_full(_529[36:36]),
          .tx_level(_529[35:32]),
          .tx_head(_529[31:0]) );
    assign _1142 = _529[31:0];
    assign _169 = _1142;
    assign _389 = in_r1[0:0];
    assign _388 = in_r3[0:0];
    assign _387 = _173[0:0];
    assign _390 = _387 ? _389 : _388;
    assign _385 = in_r1[1:1];
    assign _384 = in_r3[1:1];
    assign _383 = _173[1:1];
    assign _386 = _383 ? _385 : _384;
    assign _381 = in_r1[2:2];
    assign _380 = in_r3[2:2];
    assign _379 = _173[2:2];
    assign _382 = _379 ? _381 : _380;
    assign _377 = in_r1[3:3];
    assign _376 = in_r3[3:3];
    assign _375 = _173[3:3];
    assign _378 = _375 ? _377 : _376;
    assign _373 = in_r1[4:4];
    assign _372 = in_r3[4:4];
    assign _371 = _173[4:4];
    assign _374 = _371 ? _373 : _372;
    assign _369 = in_r1[5:5];
    assign _368 = in_r3[5:5];
    assign _367 = _173[5:5];
    assign _370 = _367 ? _369 : _368;
    assign _365 = in_r1[6:6];
    assign _364 = in_r3[6:6];
    assign _363 = _173[6:6];
    assign _366 = _363 ? _365 : _364;
    assign _361 = in_r1[7:7];
    assign _360 = in_r3[7:7];
    assign _359 = _173[7:7];
    assign _362 = _359 ? _361 : _360;
    assign _357 = in_r1[8:8];
    assign _356 = in_r3[8:8];
    assign _355 = _173[8:8];
    assign _358 = _355 ? _357 : _356;
    assign _353 = in_r1[9:9];
    assign _352 = in_r3[9:9];
    assign _351 = _173[9:9];
    assign _354 = _351 ? _353 : _352;
    assign _349 = in_r1[10:10];
    assign _348 = in_r3[10:10];
    assign _347 = _173[10:10];
    assign _350 = _347 ? _349 : _348;
    assign _345 = in_r1[11:11];
    assign _344 = in_r3[11:11];
    assign _343 = _173[11:11];
    assign _346 = _343 ? _345 : _344;
    assign _341 = in_r1[12:12];
    assign _340 = in_r3[12:12];
    assign _339 = _173[12:12];
    assign _342 = _339 ? _341 : _340;
    assign _337 = in_r1[13:13];
    assign _336 = in_r3[13:13];
    assign _335 = _173[13:13];
    assign _338 = _335 ? _337 : _336;
    assign _333 = in_r1[14:14];
    assign _332 = in_r3[14:14];
    assign _331 = _173[14:14];
    assign _334 = _331 ? _333 : _332;
    assign _329 = in_r1[15:15];
    assign _328 = in_r3[15:15];
    assign _327 = _173[15:15];
    assign _330 = _327 ? _329 : _328;
    assign _325 = in_r1[16:16];
    assign _324 = in_r3[16:16];
    assign _323 = _173[16:16];
    assign _326 = _323 ? _325 : _324;
    assign _321 = in_r1[17:17];
    assign _320 = in_r3[17:17];
    assign _319 = _173[17:17];
    assign _322 = _319 ? _321 : _320;
    assign _317 = in_r1[18:18];
    assign _316 = in_r3[18:18];
    assign _315 = _173[18:18];
    assign _318 = _315 ? _317 : _316;
    assign _313 = in_r1[19:19];
    assign _312 = in_r3[19:19];
    assign _311 = _173[19:19];
    assign _314 = _311 ? _313 : _312;
    assign _309 = in_r1[20:20];
    assign _308 = in_r3[20:20];
    assign _307 = _173[20:20];
    assign _310 = _307 ? _309 : _308;
    assign _305 = in_r1[21:21];
    assign _304 = in_r3[21:21];
    assign _303 = _173[21:21];
    assign _306 = _303 ? _305 : _304;
    assign _301 = in_r1[22:22];
    assign _300 = in_r3[22:22];
    assign _299 = _173[22:22];
    assign _302 = _299 ? _301 : _300;
    assign _297 = in_r1[23:23];
    assign _296 = in_r3[23:23];
    assign _295 = _173[23:23];
    assign _298 = _295 ? _297 : _296;
    assign _293 = in_r1[24:24];
    assign _292 = in_r3[24:24];
    assign _291 = _173[24:24];
    assign _294 = _291 ? _293 : _292;
    assign _289 = in_r1[25:25];
    assign _288 = in_r3[25:25];
    assign _287 = _173[25:25];
    assign _290 = _287 ? _289 : _288;
    assign _285 = in_r1[26:26];
    assign _284 = in_r3[26:26];
    assign _283 = _173[26:26];
    assign _286 = _283 ? _285 : _284;
    assign _281 = in_r1[27:27];
    assign _280 = in_r3[27:27];
    assign _279 = _173[27:27];
    assign _282 = _279 ? _281 : _280;
    assign _277 = in_r1[28:28];
    assign _276 = in_r3[28:28];
    assign _275 = _173[28:28];
    assign _278 = _275 ? _277 : _276;
    assign _273 = in_r1[29:29];
    assign _272 = in_r3[29:29];
    assign _271 = _173[29:29];
    assign _274 = _271 ? _273 : _272;
    assign _269 = in_r1[30:30];
    assign _268 = in_r3[30:30];
    assign _267 = _173[30:30];
    assign _270 = _267 ? _269 : _268;
    assign _265 = in_r1[31:31];
    assign vdd = 1'b1;
    assign _171 = pins_in;
    always @(posedge _205 or negedge _203) begin
        if (_203 == 0)
            in_r1 <= _451;
        else
            in_r1 <= _171;
    end
    always @(posedge _205 or negedge _203) begin
        if (_203 == 0)
            in_r2 <= _451;
        else
            in_r2 <= in_r1;
    end
    always @(posedge _205 or negedge _203) begin
        if (_203 == 0)
            in_r3 <= _451;
        else
            in_r3 <= in_r2;
    end
    assign _264 = in_r3[31:31];
    assign _173 = sync_bypass;
    assign _253 = _173[31:31];
    assign _266 = _253 ? _265 : _264;
    assign in_sel = { _266,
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
                      _326,
                      _330,
                      _334,
                      _338,
                      _342,
                      _346,
                      _350,
                      _354,
                      _358,
                      _362,
                      _366,
                      _370,
                      _374,
                      _378,
                      _382,
                      _386,
                      _390 };
    assign _1129 = 6'b111111;
    assign _1130 = imem_write_idx == _1129;
    assign _1131 = _177 & _1130;
    assign _1128 = 16'b0000000000000000;
    always @(posedge _205) begin
        if (_1131)
            imem_63 <= _179;
    end
    assign _1123 = 6'b111110;
    assign _1124 = imem_write_idx == _1123;
    assign _1125 = _177 & _1124;
    always @(posedge _205) begin
        if (_1125)
            imem_62 <= _179;
    end
    assign _1117 = 6'b111101;
    assign _1118 = imem_write_idx == _1117;
    assign _1119 = _177 & _1118;
    always @(posedge _205) begin
        if (_1119)
            imem_61 <= _179;
    end
    assign _1111 = 6'b111100;
    assign _1112 = imem_write_idx == _1111;
    assign _1113 = _177 & _1112;
    always @(posedge _205) begin
        if (_1113)
            imem_60 <= _179;
    end
    assign _1105 = 6'b111011;
    assign _1106 = imem_write_idx == _1105;
    assign _1107 = _177 & _1106;
    always @(posedge _205) begin
        if (_1107)
            imem_59 <= _179;
    end
    assign _1099 = 6'b111010;
    assign _1100 = imem_write_idx == _1099;
    assign _1101 = _177 & _1100;
    always @(posedge _205) begin
        if (_1101)
            imem_58 <= _179;
    end
    assign _1093 = 6'b111001;
    assign _1094 = imem_write_idx == _1093;
    assign _1095 = _177 & _1094;
    always @(posedge _205) begin
        if (_1095)
            imem_57 <= _179;
    end
    assign _1087 = 6'b111000;
    assign _1088 = imem_write_idx == _1087;
    assign _1089 = _177 & _1088;
    always @(posedge _205) begin
        if (_1089)
            imem_56 <= _179;
    end
    assign _1081 = 6'b110111;
    assign _1082 = imem_write_idx == _1081;
    assign _1083 = _177 & _1082;
    always @(posedge _205) begin
        if (_1083)
            imem_55 <= _179;
    end
    assign _1075 = 6'b110110;
    assign _1076 = imem_write_idx == _1075;
    assign _1077 = _177 & _1076;
    always @(posedge _205) begin
        if (_1077)
            imem_54 <= _179;
    end
    assign _1069 = 6'b110101;
    assign _1070 = imem_write_idx == _1069;
    assign _1071 = _177 & _1070;
    always @(posedge _205) begin
        if (_1071)
            imem_53 <= _179;
    end
    assign _1063 = 6'b110100;
    assign _1064 = imem_write_idx == _1063;
    assign _1065 = _177 & _1064;
    always @(posedge _205) begin
        if (_1065)
            imem_52 <= _179;
    end
    assign _1057 = 6'b110011;
    assign _1058 = imem_write_idx == _1057;
    assign _1059 = _177 & _1058;
    always @(posedge _205) begin
        if (_1059)
            imem_51 <= _179;
    end
    assign _1051 = 6'b110010;
    assign _1052 = imem_write_idx == _1051;
    assign _1053 = _177 & _1052;
    always @(posedge _205) begin
        if (_1053)
            imem_50 <= _179;
    end
    assign _1045 = 6'b110001;
    assign _1046 = imem_write_idx == _1045;
    assign _1047 = _177 & _1046;
    always @(posedge _205) begin
        if (_1047)
            imem_49 <= _179;
    end
    assign _1039 = 6'b110000;
    assign _1040 = imem_write_idx == _1039;
    assign _1041 = _177 & _1040;
    always @(posedge _205) begin
        if (_1041)
            imem_48 <= _179;
    end
    assign _1033 = 6'b101111;
    assign _1034 = imem_write_idx == _1033;
    assign _1035 = _177 & _1034;
    always @(posedge _205) begin
        if (_1035)
            imem_47 <= _179;
    end
    assign _1027 = 6'b101110;
    assign _1028 = imem_write_idx == _1027;
    assign _1029 = _177 & _1028;
    always @(posedge _205) begin
        if (_1029)
            imem_46 <= _179;
    end
    assign _1021 = 6'b101101;
    assign _1022 = imem_write_idx == _1021;
    assign _1023 = _177 & _1022;
    always @(posedge _205) begin
        if (_1023)
            imem_45 <= _179;
    end
    assign _1015 = 6'b101100;
    assign _1016 = imem_write_idx == _1015;
    assign _1017 = _177 & _1016;
    always @(posedge _205) begin
        if (_1017)
            imem_44 <= _179;
    end
    assign _1009 = 6'b101011;
    assign _1010 = imem_write_idx == _1009;
    assign _1011 = _177 & _1010;
    always @(posedge _205) begin
        if (_1011)
            imem_43 <= _179;
    end
    assign _1003 = 6'b101010;
    assign _1004 = imem_write_idx == _1003;
    assign _1005 = _177 & _1004;
    always @(posedge _205) begin
        if (_1005)
            imem_42 <= _179;
    end
    assign _997 = 6'b101001;
    assign _998 = imem_write_idx == _997;
    assign _999 = _177 & _998;
    always @(posedge _205) begin
        if (_999)
            imem_41 <= _179;
    end
    assign _991 = 6'b101000;
    assign _992 = imem_write_idx == _991;
    assign _993 = _177 & _992;
    always @(posedge _205) begin
        if (_993)
            imem_40 <= _179;
    end
    assign _985 = 6'b100111;
    assign _986 = imem_write_idx == _985;
    assign _987 = _177 & _986;
    always @(posedge _205) begin
        if (_987)
            imem_39 <= _179;
    end
    assign _979 = 6'b100110;
    assign _980 = imem_write_idx == _979;
    assign _981 = _177 & _980;
    always @(posedge _205) begin
        if (_981)
            imem_38 <= _179;
    end
    assign _973 = 6'b100101;
    assign _974 = imem_write_idx == _973;
    assign _975 = _177 & _974;
    always @(posedge _205) begin
        if (_975)
            imem_37 <= _179;
    end
    assign _967 = 6'b100100;
    assign _968 = imem_write_idx == _967;
    assign _969 = _177 & _968;
    always @(posedge _205) begin
        if (_969)
            imem_36 <= _179;
    end
    assign _961 = 6'b100011;
    assign _962 = imem_write_idx == _961;
    assign _963 = _177 & _962;
    always @(posedge _205) begin
        if (_963)
            imem_35 <= _179;
    end
    assign _955 = 6'b100010;
    assign _956 = imem_write_idx == _955;
    assign _957 = _177 & _956;
    always @(posedge _205) begin
        if (_957)
            imem_34 <= _179;
    end
    assign _949 = 6'b100001;
    assign _950 = imem_write_idx == _949;
    assign _951 = _177 & _950;
    always @(posedge _205) begin
        if (_951)
            imem_33 <= _179;
    end
    assign _943 = 6'b100000;
    assign _944 = imem_write_idx == _943;
    assign _945 = _177 & _944;
    always @(posedge _205) begin
        if (_945)
            imem_32 <= _179;
    end
    assign _937 = 6'b011111;
    assign _938 = imem_write_idx == _937;
    assign _939 = _177 & _938;
    always @(posedge _205) begin
        if (_939)
            imem_31 <= _179;
    end
    assign _931 = 6'b011110;
    assign _932 = imem_write_idx == _931;
    assign _933 = _177 & _932;
    always @(posedge _205) begin
        if (_933)
            imem_30 <= _179;
    end
    assign _925 = 6'b011101;
    assign _926 = imem_write_idx == _925;
    assign _927 = _177 & _926;
    always @(posedge _205) begin
        if (_927)
            imem_29 <= _179;
    end
    assign _919 = 6'b011100;
    assign _920 = imem_write_idx == _919;
    assign _921 = _177 & _920;
    always @(posedge _205) begin
        if (_921)
            imem_28 <= _179;
    end
    assign _913 = 6'b011011;
    assign _914 = imem_write_idx == _913;
    assign _915 = _177 & _914;
    always @(posedge _205) begin
        if (_915)
            imem_27 <= _179;
    end
    assign _907 = 6'b011010;
    assign _908 = imem_write_idx == _907;
    assign _909 = _177 & _908;
    always @(posedge _205) begin
        if (_909)
            imem_26 <= _179;
    end
    assign _901 = 6'b011001;
    assign _902 = imem_write_idx == _901;
    assign _903 = _177 & _902;
    always @(posedge _205) begin
        if (_903)
            imem_25 <= _179;
    end
    assign _895 = 6'b011000;
    assign _896 = imem_write_idx == _895;
    assign _897 = _177 & _896;
    always @(posedge _205) begin
        if (_897)
            imem_24 <= _179;
    end
    assign _889 = 6'b010111;
    assign _890 = imem_write_idx == _889;
    assign _891 = _177 & _890;
    always @(posedge _205) begin
        if (_891)
            imem_23 <= _179;
    end
    assign _883 = 6'b010110;
    assign _884 = imem_write_idx == _883;
    assign _885 = _177 & _884;
    always @(posedge _205) begin
        if (_885)
            imem_22 <= _179;
    end
    assign _877 = 6'b010101;
    assign _878 = imem_write_idx == _877;
    assign _879 = _177 & _878;
    always @(posedge _205) begin
        if (_879)
            imem_21 <= _179;
    end
    assign _871 = 6'b010100;
    assign _872 = imem_write_idx == _871;
    assign _873 = _177 & _872;
    always @(posedge _205) begin
        if (_873)
            imem_20 <= _179;
    end
    assign _865 = 6'b010011;
    assign _866 = imem_write_idx == _865;
    assign _867 = _177 & _866;
    always @(posedge _205) begin
        if (_867)
            imem_19 <= _179;
    end
    assign _859 = 6'b010010;
    assign _860 = imem_write_idx == _859;
    assign _861 = _177 & _860;
    always @(posedge _205) begin
        if (_861)
            imem_18 <= _179;
    end
    assign _853 = 6'b010001;
    assign _854 = imem_write_idx == _853;
    assign _855 = _177 & _854;
    always @(posedge _205) begin
        if (_855)
            imem_17 <= _179;
    end
    assign _847 = 6'b010000;
    assign _848 = imem_write_idx == _847;
    assign _849 = _177 & _848;
    always @(posedge _205) begin
        if (_849)
            imem_16 <= _179;
    end
    assign _841 = 6'b001111;
    assign _842 = imem_write_idx == _841;
    assign _843 = _177 & _842;
    always @(posedge _205) begin
        if (_843)
            imem_15 <= _179;
    end
    assign _835 = 6'b001110;
    assign _836 = imem_write_idx == _835;
    assign _837 = _177 & _836;
    always @(posedge _205) begin
        if (_837)
            imem_14 <= _179;
    end
    assign _829 = 6'b001101;
    assign _830 = imem_write_idx == _829;
    assign _831 = _177 & _830;
    always @(posedge _205) begin
        if (_831)
            imem_13 <= _179;
    end
    assign _823 = 6'b001100;
    assign _824 = imem_write_idx == _823;
    assign _825 = _177 & _824;
    always @(posedge _205) begin
        if (_825)
            imem_12 <= _179;
    end
    assign _817 = 6'b001011;
    assign _818 = imem_write_idx == _817;
    assign _819 = _177 & _818;
    always @(posedge _205) begin
        if (_819)
            imem_11 <= _179;
    end
    assign _811 = 6'b001010;
    assign _812 = imem_write_idx == _811;
    assign _813 = _177 & _812;
    always @(posedge _205) begin
        if (_813)
            imem_10 <= _179;
    end
    assign _805 = 6'b001001;
    assign _806 = imem_write_idx == _805;
    assign _807 = _177 & _806;
    always @(posedge _205) begin
        if (_807)
            imem_9 <= _179;
    end
    assign _799 = 6'b001000;
    assign _800 = imem_write_idx == _799;
    assign _801 = _177 & _800;
    always @(posedge _205) begin
        if (_801)
            imem_8 <= _179;
    end
    assign _793 = 6'b000111;
    assign _794 = imem_write_idx == _793;
    assign _795 = _177 & _794;
    always @(posedge _205) begin
        if (_795)
            imem_7 <= _179;
    end
    assign _787 = 6'b000110;
    assign _788 = imem_write_idx == _787;
    assign _789 = _177 & _788;
    always @(posedge _205) begin
        if (_789)
            imem_6 <= _179;
    end
    assign _781 = 6'b000101;
    assign _782 = imem_write_idx == _781;
    assign _783 = _177 & _782;
    always @(posedge _205) begin
        if (_783)
            imem_5 <= _179;
    end
    assign _775 = 6'b000100;
    assign _776 = imem_write_idx == _775;
    assign _777 = _177 & _776;
    always @(posedge _205) begin
        if (_777)
            imem_4 <= _179;
    end
    assign _769 = 6'b000011;
    assign _770 = imem_write_idx == _769;
    assign _771 = _177 & _770;
    always @(posedge _205) begin
        if (_771)
            imem_3 <= _179;
    end
    assign _763 = 6'b000010;
    assign _764 = imem_write_idx == _763;
    assign _765 = _177 & _764;
    always @(posedge _205) begin
        if (_765)
            imem_2 <= _179;
    end
    assign _757 = 6'b000001;
    assign _758 = imem_write_idx == _757;
    assign _759 = _177 & _758;
    always @(posedge _205) begin
        if (_759)
            imem_1 <= _179;
    end
    assign _751 = 6'b000000;
    assign imem_write_idx = imem_addr;
    assign _752 = imem_write_idx == _751;
    assign _177 = imem_write;
    assign _753 = _177 & _752;
    assign _179 = imem_data;
    always @(posedge _205) begin
        if (_753)
            imem_0 <= _179;
    end
    assign _493 = _397[4:0];
    assign _1143 = _397[639:639];
    assign _180 = _1143;
    assign _739 = { _180,
                    _493 };
    always @* begin
        case (_739)
        0:
            _1144 <= imem_0;
        1:
            _1144 <= imem_1;
        2:
            _1144 <= imem_2;
        3:
            _1144 <= imem_3;
        4:
            _1144 <= imem_4;
        5:
            _1144 <= imem_5;
        6:
            _1144 <= imem_6;
        7:
            _1144 <= imem_7;
        8:
            _1144 <= imem_8;
        9:
            _1144 <= imem_9;
        10:
            _1144 <= imem_10;
        11:
            _1144 <= imem_11;
        12:
            _1144 <= imem_12;
        13:
            _1144 <= imem_13;
        14:
            _1144 <= imem_14;
        15:
            _1144 <= imem_15;
        16:
            _1144 <= imem_16;
        17:
            _1144 <= imem_17;
        18:
            _1144 <= imem_18;
        19:
            _1144 <= imem_19;
        20:
            _1144 <= imem_20;
        21:
            _1144 <= imem_21;
        22:
            _1144 <= imem_22;
        23:
            _1144 <= imem_23;
        24:
            _1144 <= imem_24;
        25:
            _1144 <= imem_25;
        26:
            _1144 <= imem_26;
        27:
            _1144 <= imem_27;
        28:
            _1144 <= imem_28;
        29:
            _1144 <= imem_29;
        30:
            _1144 <= imem_30;
        31:
            _1144 <= imem_31;
        32:
            _1144 <= imem_32;
        33:
            _1144 <= imem_33;
        34:
            _1144 <= imem_34;
        35:
            _1144 <= imem_35;
        36:
            _1144 <= imem_36;
        37:
            _1144 <= imem_37;
        38:
            _1144 <= imem_38;
        39:
            _1144 <= imem_39;
        40:
            _1144 <= imem_40;
        41:
            _1144 <= imem_41;
        42:
            _1144 <= imem_42;
        43:
            _1144 <= imem_43;
        44:
            _1144 <= imem_44;
        45:
            _1144 <= imem_45;
        46:
            _1144 <= imem_46;
        47:
            _1144 <= imem_47;
        48:
            _1144 <= imem_48;
        49:
            _1144 <= imem_49;
        50:
            _1144 <= imem_50;
        51:
            _1144 <= imem_51;
        52:
            _1144 <= imem_52;
        53:
            _1144 <= imem_53;
        54:
            _1144 <= imem_54;
        55:
            _1144 <= imem_55;
        56:
            _1144 <= imem_56;
        57:
            _1144 <= imem_57;
        58:
            _1144 <= imem_58;
        59:
            _1144 <= imem_59;
        60:
            _1144 <= imem_60;
        61:
            _1144 <= imem_61;
        62:
            _1144 <= imem_62;
        default:
            _1144 <= imem_63;
        endcase
    end
    assign _181 = _1144;
    assign _183 = instr_data;
    assign _185 = instr_sm;
    assign _251 = _185 == _525;
    assign _187 = instr_write;
    assign _252 = _187 & _251;
    assign _189 = pinctrl2;
    assign _191 = shiftctrl2;
    assign _193 = execctrl2;
    assign _249 = _195[15:8];
    assign _195 = clkdiv2;
    assign _248 = _195[31:16];
    assign _197 = clkdiv_restart;
    assign _247 = _197[2:2];
    assign _199 = sm_restart;
    assign _246 = _199[2:2];
    assign _201 = sm_enable;
    assign _245 = _201[2:2];
    assign _203 = rst_n;
    assign _205 = clock;
    sm
        sm_1
        ( .clk(_205),
          .rst_n(_203),
          .sm_num(_525),
          .enable(_245),
          .restart(_246),
          .clkdiv_restart(_247),
          .clkdiv_int(_248),
          .clkdiv_frac(_249),
          .execctrl(_193),
          .shiftctrl(_191),
          .pinctrl(_189),
          .instr_write(_252),
          .instr_data(_183),
          .imem_word(_181),
          .in_sel(in_sel),
          .tx_head(_169),
          .tx_empty(_150),
          .tx_level(_149),
          .rx_full(_148),
          .rx_level(_147),
          .irq_q(_146),
          .imem_abandon(_93),
          .page(_180),
          .halt(_392),
          .step(_393),
          .lcu_wr(_394),
          .lcu_reg(_123),
          .lcu_wdata(_121),
          .dbg_sel(_164),
          .cfg_wr(_168),
          .cfg_smn(_166),
          .cfg_wd(_162),
          .ext_d(_119),
          .rxf_sel(_395),
          .rx_head(_92),
          .sh_fjoin(_397[641:640]),
          .ext_q(_397[639:639]),
          .rb_word(_397[638:607]),
          .lcu_i(_397[606:602]),
          .lcu_t(_397[601:585]),
          .lcu_p(_397[584:564]),
          .lcu_stage(_397[563:532]),
          .lcu_flags(_397[531:500]),
          .lcu_crc_rd(_397[499:468]),
          .lcu_rxcfg_rd(_397[467:436]),
          .lcu_poly_rd(_397[435:404]),
          .lcu_cfg_rd(_397[403:372]),
          .phase(_397[371:347]),
          .exec_stalled(_397[346:346]),
          .dbg_cnt(_397[345:314]),
          .osr(_397[313:282]),
          .isr(_397[281:250]),
          .y(_397[249:218]),
          .x(_397[217:186]),
          .illegal(_397[185:185]),
          .rxstall(_397[184:184]),
          .txstall(_397[183:183]),
          .rx_push_data(_397[182:151]),
          .rx_push(_397[150:150]),
          .tx_pop(_397[149:149]),
          .irq_clr(_397[148:141]),
          .irq_set(_397[140:133]),
          .dir_val(_397[132:101]),
          .dir_mask(_397[100:69]),
          .lvl_val(_397[68:37]),
          .lvl_mask(_397[36:5]),
          .pc(_397[4:0]) );
    assign _716 = _397[36:5];
    assign _718 = _716 & _717;
    assign _733 = _718 | _732;
    always @(posedge _205 or negedge _203) begin
        if (_203 == 0)
            pins_out_q <= _451;
        else
            pins_out_q <= _733;
    end
    assign pins_out = pins_out_q;
    assign pins_oe = pins_oe_q;
    assign irq = _694;
    assign rxf_data = rxf_data_0;
    assign fstat = _662;
    assign flevel = _645;
    assign fdebug = fdebug_q;
    assign dbg_pc0 = _495;
    assign dbg_pc1 = _494;
    assign dbg_pc2 = _493;
    assign dbg_pc3 = _492;
    assign dbg_x0 = _489;
    assign dbg_x1 = _488;
    assign dbg_x2 = _487;
    assign dbg_x3 = _486;
    assign dbg_y0 = _485;
    assign dbg_y1 = _484;
    assign dbg_y2 = _483;
    assign dbg_y3 = _482;
    assign dbg_isr0 = _481;
    assign dbg_isr1 = _480;
    assign dbg_isr2 = _479;
    assign dbg_isr3 = _478;
    assign dbg_osr0 = _477;
    assign dbg_osr1 = _476;
    assign dbg_osr2 = _475;
    assign dbg_osr3 = _474;
    assign dbg_cnt0 = _473;
    assign dbg_cnt1 = _472;
    assign dbg_cnt2 = _471;
    assign dbg_cnt3 = _470;
    assign dbg_exec_stalled0 = _469;
    assign dbg_exec_stalled1 = _468;
    assign dbg_exec_stalled2 = _467;
    assign dbg_exec_stalled3 = _466;
    assign dbg_phase0 = _463;
    assign dbg_phase1 = _462;
    assign dbg_phase2 = _461;
    assign dbg_phase3 = _460;
    assign dbg_instr0 = _137;
    assign dbg_instr1 = _106;
    assign dbg_instr2 = _181;
    assign dbg_instr3 = _457;
    assign dbg_word0 = _454;
    assign dbg_word1 = _453;
    assign dbg_word2 = _452;
    assign dbg_word3 = _451;
    assign dbg_lcu_flags0 = _450;
    assign dbg_lcu_flags1 = _449;
    assign dbg_lcu_flags2 = _448;
    assign dbg_lcu_flags3 = _447;
    assign dbg_lcu_stage0 = _446;
    assign dbg_lcu_stage1 = _445;
    assign dbg_lcu_stage2 = _444;
    assign dbg_lcu_stage3 = _443;
    assign dbg_lcu_p0 = _442;
    assign dbg_lcu_p1 = _441;
    assign dbg_lcu_p2 = _440;
    assign dbg_lcu_p3 = _439;
    assign dbg_lcu_t0 = _436;
    assign dbg_lcu_t1 = _435;
    assign dbg_lcu_t2 = _434;
    assign dbg_lcu_t3 = _433;
    assign dbg_lcu_i0 = _430;
    assign dbg_lcu_i1 = _414;
    assign dbg_lcu_i2 = _398;
    assign dbg_lcu_i3 = _243;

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

    wire [7:0] _160;
    wire [7:0] _161;
    wire [7:0] _146;
    wire [7:0] _29;
    wire [7:0] _147;
    wire [7:0] _162;
    wire [7:0] _163;
    wire [7:0] _159;
    wire [7:0] _164;
    wire [5:0] _243;
    wire [11:0] _239;
    wire _236;
    wire _235;
    wire _234;
    wire _233;
    wire [11:0] _237;
    wire [11:0] _238;
    wire _240;
    wire _241;
    wire [14:0] _157;
    wire [14:0] _156;
    wire [14:0] _158;
    wire _232;
    wire _230;
    wire _231;
    wire _242;
    wire [31:0] _218;
    wire [23:0] _214;
    wire _175;
    wire _176;
    wire _173;
    wire _174;
    wire _171;
    wire _172;
    wire _169;
    wire _170;
    wire _167;
    wire _168;
    wire _165;
    wire _166;
    wire [7:0] _177;
    wire [7:0] _3;
    wire [31:0] _215;
    wire [27:0] _505;
    wire [31:0] _506;
    wire [5:0] _142;
    wire _143;
    wire _140;
    wire _144;
    wire [23:0] _43;
    wire [23:0] _42;
    wire [23:0] _44;
    reg [23:0] _145;
    wire [7:0] _503;
    wire [31:0] _504;
    wire [5:0] _499;
    wire _500;
    wire _498;
    wire _501;
    reg [31:0] _502;
    wire [31:0] _469;
    wire [31:0] _4;
    wire [31:0] _470;
    wire [31:0] _5;
    wire [31:0] _6;
    wire [31:0] _495;
    wire [5:0] _152;
    wire _153;
    wire _151;
    wire _154;
    wire [7:0] _148;
    reg [7:0] _155;
    wire [31:0] _493;
    wire [5:0] _225;
    wire _226;
    wire _224;
    wire _227;
    wire [11:0] _221;
    reg [11:0] _228;
    wire [19:0] _490;
    wire [31:0] _491;
    wire [7:0] _471;
    wire [7:0] _7;
    wire [31:0] _489;
    wire [31:0] _472;
    wire [31:0] _8;
    wire [31:0] _473;
    wire [31:0] _9;
    wire [31:0] _487;
    wire [31:0] _485;
    wire [31:0] _484;
    reg [31:0] _507;
    wire [31:0] _474;
    wire [31:0] _10;
    wire [31:0] _475;
    wire [31:0] _11;
    wire [3:0] _464;
    wire [3:0] _465;
    wire [1:0] _466;
    wire [1:0] _460;
    wire _461;
    wire _459;
    wire _462;
    wire [1:0] _456;
    wire _457;
    wire _455;
    wire _458;
    wire [1:0] _452;
    wire _453;
    wire [3:0] _447;
    wire _448;
    wire _449;
    wire [3:0] _443;
    wire _444;
    wire _445;
    wire _446;
    wire _450;
    wire _451;
    wire _454;
    wire [3:0] _463;
    wire [5:0] _439;
    wire _440;
    wire _441;
    wire [5:0] _436;
    wire _437;
    wire _438;
    wire [5:0] _433;
    wire _434;
    wire _435;
    wire [3:0] _442;
    wire _432;
    wire _431;
    wire [3:0] _430;
    wire _427;
    wire [5:0] _424;
    wire _425;
    wire _423;
    wire _426;
    wire _428;
    wire _421;
    wire _419;
    wire _417;
    wire _420;
    wire _422;
    wire _415;
    wire _413;
    wire _411;
    wire _414;
    wire _416;
    wire [3:0] _429;
    wire _408;
    wire _406;
    wire _409;
    wire [3:0] _405;
    wire [3:0] _401;
    wire [3:0] _403;
    reg [3:0] _410;
    wire _397;
    wire _394;
    wire _395;
    wire _398;
    wire _392;
    wire _389;
    wire _390;
    wire _393;
    wire _387;
    wire _384;
    wire _385;
    wire _388;
    wire [1:0] _381;
    wire _382;
    wire _379;
    wire _380;
    wire _383;
    wire [31:0] _400;
    wire [15:0] _373;
    wire _370;
    wire _367;
    wire _368;
    wire _369;
    wire _371;
    wire _372;
    wire [15:0] _366;
    wire _364;
    wire [3:0] _360;
    wire _361;
    wire _359;
    wire _362;
    wire _365;
    wire _355;
    wire _352;
    wire _351;
    wire _350;
    wire [31:0] _476;
    wire [31:0] _12;
    wire _349;
    reg _353;
    reg _356;
    wire _357;
    wire _346;
    wire [3:0] _342;
    wire [3:0] _341;
    wire _343;
    wire _344;
    wire _347;
    wire [4:0] _338;
    wire _339;
    wire _336;
    wire _337;
    wire _340;
    wire _348;
    wire _358;
    wire [1:0] _332;
    wire _334;
    wire [3:0] _328;
    wire _330;
    wire _327;
    wire _331;
    wire _335;
    wire [5:0] _323;
    wire _324;
    wire _322;
    wire _325;
    wire [31:0] _326;
    wire [7:0] _320;
    wire [5:0] _316;
    wire _317;
    wire _315;
    wire _318;
    wire [7:0] _321;
    wire [7:0] _313;
    wire [5:0] _309;
    wire _310;
    wire _308;
    wire _311;
    wire [7:0] _314;
    wire [1:0] _302;
    wire _304;
    wire _305;
    wire [3:0] _299;
    wire _300;
    wire _297;
    wire _295;
    wire _298;
    wire _301;
    wire _306;
    wire [1:0] _290;
    wire _292;
    wire _293;
    wire _288;
    wire _285;
    wire _283;
    wire _286;
    wire _289;
    wire _294;
    wire [1:0] _278;
    wire _280;
    wire _281;
    wire [3:0] _274;
    wire _276;
    wire _272;
    wire _269;
    wire _273;
    wire _277;
    wire _282;
    wire [3:0] _307;
    wire _261;
    wire _262;
    wire _259;
    wire _260;
    wire _257;
    wire _258;
    wire [3:0] _263;
    wire _254;
    wire _255;
    wire _252;
    wire _253;
    wire _250;
    wire [5:0] _247;
    wire _248;
    wire _246;
    wire _249;
    wire _251;
    wire [3:0] _256;
    wire [7:0] _14;
    wire [31:0] _245;
    wire [5:0] _194;
    wire _195;
    wire _193;
    wire _196;
    wire [23:0] _190;
    reg [23:0] _197;
    wire [31:0] _198;
    wire [5:0] _141;
    wire _185;
    wire [4:0] _101;
    wire _102;
    wire _99;
    wire _77;
    wire _100;
    wire _103;
    wire _183;
    wire _186;
    wire [3:0] _178;
    wire [3:0] _180;
    reg [3:0] _187;
    wire [1583:0] _468;
    wire [31:0] _477;
    wire [31:0] _15;
    wire [1:0] _270;
    reg [31:0] _482;
    wire _266;
    wire _267;
    wire _264;
    wire _265;
    wire _268;
    wire [31:0] _483;
    wire _137;
    wire _138;
    wire _134;
    wire _135;
    wire [5:0] _132;
    wire [15:0] _129;
    wire [30:0] _480;
    wire [30:0] _478;
    reg [30:0] _481;
    wire [30:0] _16;
    wire [31:0] _41;
    wire [13:0] _124;
    wire [15:0] _126;
    wire [15:0] _121;
    wire [15:0] _122;
    wire [15:0] _17;
    wire [4:0] _115;
    wire _116;
    wire _113;
    wire _114;
    wire _117;
    reg _118;
    wire _119;
    wire _109;
    wire _107;
    wire _110;
    wire _105;
    wire _111;
    wire _120;
    wire [15:0] _123;
    wire _104;
    wire [15:0] _127;
    reg [15:0] _130;
    wire [5:0] _131;
    wire _133;
    wire _136;
    wire _139;
    wire [31:0] _508;
    wire [31:0] _18;
    wire [30:0] _207;
    wire [31:0] _209;
    wire [4:0] _204;
    wire _205;
    wire [4:0] _95;
    wire _96;
    wire _79;
    wire _80;
    wire _97;
    wire _30;
    reg _38;
    reg _40;
    reg _98;
    wire [4:0] _70;
    wire [4:0] _86;
    wire _83;
    wire _81;
    wire _84;
    wire [4:0] _88;
    wire [4:0] _89;
    wire [4:0] _91;
    reg [4:0] _94;
    wire [4:0] _19;
    wire _71;
    wire _72;
    wire _20;
    wire _73;
    wire _69;
    wire _74;
    reg _76;
    wire _202;
    wire _203;
    wire _206;
    wire [31:0] _210;
    wire [31:0] _21;
    wire _65;
    wire _61;
    reg _53;
    wire _54;
    wire _47;
    reg _49;
    reg _51;
    wire _55;
    wire _62;
    wire _66;
    wire [31:0] _211;
    wire _200;
    wire _201;
    wire [31:0] _213;
    reg _64;
    wire gnd;
    wire _23;
    wire vdd;
    reg rst_sync1;
    reg core_rst_n;
    wire _25;
    wire [7:0] _27;
    wire _56;
    reg _58;
    reg _60;
    wire _67;
    wire _68;
    wire [31:0] _216;
    reg [31:0] _219;
    wire _220;
    wire [7:0] _244;
    assign _160 = _155 & _159;
    assign _161 = ~ _160;
    assign _146 = _145[23:16];
    assign _29 = _4[7:0];
    assign _147 = _29 ^ _146;
    assign _162 = _147 & _161;
    assign _163 = ~ _155;
    assign _159 = _158[7:0];
    assign _164 = _159 & _163;
    assign _243 = _158[13:8];
    assign _239 = 12'b000000000000;
    assign _236 = _7[0:0];
    assign _235 = _7[1:1];
    assign _234 = _7[2:2];
    assign _233 = _7[3:3];
    assign _237 = { gnd,
                    _166,
                    _168,
                    _170,
                    gnd,
                    _172,
                    _174,
                    _176,
                    _233,
                    _234,
                    _235,
                    _236 };
    assign _238 = _228 & _237;
    assign _240 = _238 == _239;
    assign _241 = ~ _240;
    assign _157 = _145[14:0];
    assign _156 = _5[14:0];
    assign _158 = _156 ^ _157;
    assign _232 = _158[14:14];
    assign _230 = _228 == _239;
    assign _231 = ~ _230;
    assign _242 = _231 ? _241 : _232;
    assign _218 = 32'b00000000000000000000000000000000;
    assign _214 = 24'b000000000000000000000000;
    assign _175 = _12[8:8];
    assign _176 = ~ _175;
    assign _173 = _12[9:9];
    assign _174 = ~ _173;
    assign _171 = _12[10:10];
    assign _172 = ~ _171;
    assign _169 = _12[16:16];
    assign _170 = ~ _169;
    assign _167 = _12[17:17];
    assign _168 = ~ _167;
    assign _165 = _12[18:18];
    assign _166 = ~ _165;
    assign _177 = { gnd,
                    _166,
                    _168,
                    _170,
                    gnd,
                    _172,
                    _174,
                    _176 };
    assign _3 = _177;
    assign _215 = { _3,
                    _214 };
    assign _505 = 28'b0000000000000000000000000000;
    assign _506 = { _505,
                    _410 };
    assign _142 = 6'b001111;
    assign _143 = _141 == _142;
    assign _140 = _103 & _139;
    assign _144 = _140 & _143;
    assign _43 = 24'b111111110111111111111111;
    assign _42 = _41[23:0];
    assign _44 = _42 & _43;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _145 <= _214;
        else
            if (_144)
                _145 <= _44;
    end
    assign _503 = 8'b00000000;
    assign _504 = { _503,
                    _145 };
    assign _499 = 6'b001110;
    assign _500 = _141 == _499;
    assign _498 = _103 & _139;
    assign _501 = _498 & _500;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _502 <= _218;
        else
            if (_501)
                _502 <= _41;
    end
    assign _469 = _468[63:32];
    assign _4 = _469;
    assign _470 = _468[31:0];
    assign _5 = _470;
    assign _6 = _245;
    assign _495 = { _503,
                    _197 };
    assign _152 = 6'b001001;
    assign _153 = _141 == _152;
    assign _151 = _103 & _139;
    assign _154 = _151 & _153;
    assign _148 = _41[7:0];
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _155 <= _503;
        else
            if (_154)
                _155 <= _148;
    end
    assign _493 = { _214,
                    _155 };
    assign _225 = 6'b001000;
    assign _226 = _141 == _225;
    assign _224 = _103 & _139;
    assign _227 = _224 & _226;
    assign _221 = _41[11:0];
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _228 <= _239;
        else
            if (_227)
                _228 <= _221;
    end
    assign _490 = 20'b00000000000000000000;
    assign _491 = { _490,
                    _228 };
    assign _471 = _468[71:64];
    assign _7 = _471;
    assign _489 = { _214,
                    _7 };
    assign _472 = _468[167:136];
    assign _8 = _472;
    assign _473 = _468[199:168];
    assign _9 = _473;
    assign _487 = { _505,
                    _187 };
    assign _485 = 32'b00111101010000000000001100000100;
    assign _484 = 32'b01010000010011000100011101010100;
    always @* begin
        case (_141)
        0:
            _507 <= _484;
        1:
            _507 <= _485;
        2:
            _507 <= _487;
        3:
            _507 <= _12;
        4:
            _507 <= _9;
        5:
            _507 <= _8;
        6:
            _507 <= _489;
        7:
            _507 <= _218;
        8:
            _507 <= _491;
        9:
            _507 <= _493;
        10:
            _507 <= _495;
        11:
            _507 <= _6;
        12:
            _507 <= _5;
        13:
            _507 <= _4;
        14:
            _507 <= _502;
        15:
            _507 <= _504;
        16:
            _507 <= _218;
        17:
            _507 <= _218;
        18:
            _507 <= _218;
        19:
            _507 <= _218;
        20:
            _507 <= _15;
        21:
            _507 <= _11;
        22:
            _507 <= _10;
        23:
            _507 <= _218;
        24:
            _507 <= _506;
        25:
            _507 <= _218;
        26:
            _507 <= _218;
        27:
            _507 <= _218;
        28:
            _507 <= _218;
        29:
            _507 <= _218;
        30:
            _507 <= _218;
        31:
            _507 <= _218;
        32:
            _507 <= _218;
        33:
            _507 <= _218;
        34:
            _507 <= _218;
        35:
            _507 <= _218;
        36:
            _507 <= _218;
        37:
            _507 <= _218;
        38:
            _507 <= _218;
        39:
            _507 <= _218;
        40:
            _507 <= _218;
        41:
            _507 <= _218;
        42:
            _507 <= _218;
        43:
            _507 <= _218;
        44:
            _507 <= _218;
        45:
            _507 <= _218;
        46:
            _507 <= _218;
        47:
            _507 <= _218;
        48:
            _507 <= _218;
        49:
            _507 <= _218;
        50:
            _507 <= _218;
        51:
            _507 <= _218;
        52:
            _507 <= _218;
        53:
            _507 <= _218;
        54:
            _507 <= _218;
        55:
            _507 <= _218;
        56:
            _507 <= _218;
        57:
            _507 <= _218;
        58:
            _507 <= _218;
        59:
            _507 <= _218;
        60:
            _507 <= _218;
        61:
            _507 <= _218;
        62:
            _507 <= _218;
        default:
            _507 <= _218;
        endcase
    end
    assign _474 = _468[1123:1092];
    assign _10 = _474;
    assign _475 = _468[1091:1060];
    assign _11 = _475;
    assign _464 = 4'b0001;
    assign _465 = _274 + _464;
    assign _466 = _465[1:0];
    assign _460 = 2'b00;
    assign _461 = _270 == _460;
    assign _459 = _103 & _450;
    assign _462 = _459 & _461;
    assign _456 = 2'b01;
    assign _457 = _270 == _456;
    assign _455 = _103 & _450;
    assign _458 = _455 & _457;
    assign _452 = 2'b10;
    assign _453 = _270 == _452;
    assign _447 = 4'b1010;
    assign _448 = _447 < _274;
    assign _449 = ~ _448;
    assign _443 = 4'b0111;
    assign _444 = _274 < _443;
    assign _445 = ~ _444;
    assign _446 = _268 & _445;
    assign _450 = _446 & _449;
    assign _451 = _103 & _450;
    assign _454 = _451 & _453;
    assign _463 = { gnd,
                    _454,
                    _458,
                    _462 };
    assign _439 = 6'b010100;
    assign _440 = _141 == _439;
    assign _441 = _139 & _440;
    assign _436 = 6'b010101;
    assign _437 = _141 == _436;
    assign _438 = _139 & _437;
    assign _433 = 6'b010110;
    assign _434 = _141 == _433;
    assign _435 = _139 & _434;
    assign _442 = { gnd,
                    _435,
                    _438,
                    _441 };
    assign _432 = _41[0:0];
    assign _431 = _103 & _268;
    assign _430 = _130[5:2];
    assign _427 = _41[4:4];
    assign _424 = 6'b011000;
    assign _425 = _141 == _424;
    assign _423 = _103 & _139;
    assign _426 = _423 & _425;
    assign _428 = _426 & _427;
    assign _421 = _41[5:5];
    assign _419 = _141 == _424;
    assign _417 = _103 & _139;
    assign _420 = _417 & _419;
    assign _422 = _420 & _421;
    assign _415 = _41[6:6];
    assign _413 = _141 == _424;
    assign _411 = _103 & _139;
    assign _414 = _411 & _413;
    assign _416 = _414 & _415;
    assign _429 = { gnd,
                    _416,
                    _422,
                    _428 };
    assign _408 = _141 == _424;
    assign _406 = _103 & _139;
    assign _409 = _406 & _408;
    assign _405 = 4'b0000;
    assign _401 = _41[3:0];
    assign _403 = _401 & _443;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _410 <= _405;
        else
            if (_409)
                _410 <= _403;
    end
    assign _397 = _332 == _460;
    assign _394 = _340 & _347;
    assign _395 = _394 & _356;
    assign _398 = _395 & _397;
    assign _392 = _332 == _456;
    assign _389 = _340 & _347;
    assign _390 = _389 & _356;
    assign _393 = _390 & _392;
    assign _387 = _332 == _452;
    assign _384 = _340 & _347;
    assign _385 = _384 & _356;
    assign _388 = _385 & _387;
    assign _381 = 2'b11;
    assign _382 = _332 == _381;
    assign _379 = _340 & _347;
    assign _380 = _379 & _356;
    assign _383 = _380 & _382;
    assign _400 = { _490,
                    _383,
                    _388,
                    _393,
                    _398,
                    _503 };
    assign _373 = _41[15:0];
    assign _370 = _130[8:8];
    assign _367 = _130[9:9];
    assign _368 = ~ _367;
    assign _369 = _133 & _368;
    assign _371 = _369 & _370;
    assign _372 = _371 & _103;
    assign _366 = _41[15:0];
    assign _364 = _270 < _381;
    assign _360 = 4'b0100;
    assign _361 = _274 == _360;
    assign _359 = _103 & _268;
    assign _362 = _359 & _361;
    assign _365 = _362 & _364;
    assign _355 = 1'b0;
    assign _352 = _12[11:11];
    assign _351 = _12[10:10];
    assign _350 = _12[9:9];
    assign _476 = _468[135:104];
    assign _12 = _476;
    assign _349 = _12[8:8];
    always @* begin
        case (_332)
        0:
            _353 <= _349;
        1:
            _353 <= _350;
        2:
            _353 <= _351;
        default:
            _353 <= _352;
        endcase
    end
    always @(posedge _25) begin
        if (_206)
            _356 <= _353;
    end
    assign _357 = ~ _356;
    assign _346 = _332 < _381;
    assign _342 = 4'b0101;
    assign _341 = _141[5:2];
    assign _343 = _341 == _342;
    assign _344 = _139 & _343;
    assign _347 = _344 & _346;
    assign _338 = 5'b01000;
    assign _339 = _94 == _338;
    assign _336 = _66 & _76;
    assign _337 = _336 & _98;
    assign _340 = _337 & _339;
    assign _348 = _340 & _347;
    assign _358 = _348 & _357;
    assign _332 = _141[1:0];
    assign _334 = _332 < _381;
    assign _328 = _141[5:2];
    assign _330 = _328 == _360;
    assign _327 = _103 & _139;
    assign _331 = _327 & _330;
    assign _335 = _331 & _334;
    assign _323 = 6'b000100;
    assign _324 = _141 == _323;
    assign _322 = _103 & _139;
    assign _325 = _322 & _324;
    assign _326 = _325 ? _41 : _218;
    assign _320 = _41[7:0];
    assign _316 = 6'b000111;
    assign _317 = _141 == _316;
    assign _315 = _103 & _139;
    assign _318 = _315 & _317;
    assign _321 = _318 ? _320 : _503;
    assign _313 = _41[7:0];
    assign _309 = 6'b000110;
    assign _310 = _141 == _309;
    assign _308 = _103 & _139;
    assign _311 = _308 & _310;
    assign _314 = _311 ? _313 : _503;
    assign _302 = _41[31:30];
    assign _304 = _302 == _460;
    assign _305 = ~ _304;
    assign _299 = 4'b0010;
    assign _300 = _274 == _299;
    assign _297 = _270 == _460;
    assign _295 = _103 & _268;
    assign _298 = _295 & _297;
    assign _301 = _298 & _300;
    assign _306 = _301 & _305;
    assign _290 = _41[31:30];
    assign _292 = _290 == _460;
    assign _293 = ~ _292;
    assign _288 = _274 == _299;
    assign _285 = _270 == _456;
    assign _283 = _103 & _268;
    assign _286 = _283 & _285;
    assign _289 = _286 & _288;
    assign _294 = _289 & _293;
    assign _278 = _41[31:30];
    assign _280 = _278 == _460;
    assign _281 = ~ _280;
    assign _274 = _130[5:2];
    assign _276 = _274 == _299;
    assign _272 = _270 == _452;
    assign _269 = _103 & _268;
    assign _273 = _269 & _272;
    assign _277 = _273 & _276;
    assign _282 = _277 & _281;
    assign _307 = { gnd,
                    _282,
                    _294,
                    _306 };
    assign _261 = _41[8:8];
    assign _262 = _249 & _261;
    assign _259 = _41[9:9];
    assign _260 = _249 & _259;
    assign _257 = _41[10:10];
    assign _258 = _249 & _257;
    assign _263 = { gnd,
                    _258,
                    _260,
                    _262 };
    assign _254 = _41[4:4];
    assign _255 = _249 & _254;
    assign _252 = _41[5:5];
    assign _253 = _249 & _252;
    assign _250 = _41[6:6];
    assign _247 = 6'b000010;
    assign _248 = _141 == _247;
    assign _246 = _103 & _139;
    assign _249 = _246 & _248;
    assign _251 = _249 & _250;
    assign _256 = { gnd,
                    _251,
                    _253,
                    _255 };
    assign _14 = uio_in;
    assign _245 = { _503,
                    _27,
                    _244,
                    _14 };
    assign _194 = 6'b001010;
    assign _195 = _141 == _194;
    assign _193 = _103 & _139;
    assign _196 = _193 & _195;
    assign _190 = _41[23:0];
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _197 <= _214;
        else
            if (_196)
                _197 <= _190;
    end
    assign _198 = { _503,
                    _197 };
    assign _141 = _130[7:2];
    assign _185 = _141 == _247;
    assign _101 = 5'b11111;
    assign _102 = _94 == _101;
    assign _99 = ~ _98;
    assign _77 = _66 & _76;
    assign _100 = _77 & _99;
    assign _103 = _100 & _102;
    assign _183 = _103 & _139;
    assign _186 = _183 & _185;
    assign _178 = _41[3:0];
    assign _180 = _178 & _443;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _187 <= _405;
        else
            if (_186)
                _187 <= _180;
    end
    pio_block
        pio_block
        ( .clock(_25),
          .rst_n(core_rst_n),
          .sm_enable(_187),
          .clkdiv0(_218),
          .clkdiv1(_218),
          .clkdiv2(_218),
          .clkdiv3(_218),
          .execctrl0(_218),
          .execctrl1(_218),
          .execctrl2(_218),
          .execctrl3(_218),
          .shiftctrl0(_218),
          .shiftctrl1(_218),
          .shiftctrl2(_218),
          .shiftctrl3(_218),
          .pinctrl0(_218),
          .pinctrl1(_218),
          .pinctrl2(_218),
          .pinctrl3(_218),
          .sync_bypass(_198),
          .pins_in(_245),
          .sm_restart(_256),
          .clkdiv_restart(_263),
          .fifo_flush(_307),
          .irq_clear(_314),
          .irq_force(_321),
          .fdebug_clear(_326),
          .txf_push(_335),
          .txf_sm(_332),
          .txf_data(_41),
          .rxf_pop(_358),
          .rxf_sm(_332),
          .instr_write(_365),
          .instr_sm(_270),
          .instr_data(_366),
          .imem_write(_372),
          .imem_addr(_141),
          .imem_data(_373),
          .ext0(_218),
          .ext1(_218),
          .ext2(_218),
          .ext3(_218),
          .fdebug_set(_400),
          .halt(_410),
          .step(_429),
          .dbg_sel(_430),
          .cfg_wr(_431),
          .cfg_smn(_270),
          .cfg_wd(_41),
          .cfg_ext_d(_432),
          .rxf_sel(_442),
          .lcu_write(_463),
          .lcu_reg(_466),
          .lcu_wdata(_41),
          .dbg_lcu_i3(_468[1583:1579]),
          .dbg_lcu_i2(_468[1578:1574]),
          .dbg_lcu_i1(_468[1573:1569]),
          .dbg_lcu_i0(_468[1568:1564]),
          .dbg_lcu_t3(_468[1563:1547]),
          .dbg_lcu_t2(_468[1546:1530]),
          .dbg_lcu_t1(_468[1529:1513]),
          .dbg_lcu_t0(_468[1512:1496]),
          .dbg_lcu_p3(_468[1495:1475]),
          .dbg_lcu_p2(_468[1474:1454]),
          .dbg_lcu_p1(_468[1453:1433]),
          .dbg_lcu_p0(_468[1432:1412]),
          .dbg_lcu_stage3(_468[1411:1380]),
          .dbg_lcu_stage2(_468[1379:1348]),
          .dbg_lcu_stage1(_468[1347:1316]),
          .dbg_lcu_stage0(_468[1315:1284]),
          .dbg_lcu_flags3(_468[1283:1252]),
          .dbg_lcu_flags2(_468[1251:1220]),
          .dbg_lcu_flags1(_468[1219:1188]),
          .dbg_lcu_flags0(_468[1187:1156]),
          .dbg_word3(_468[1155:1124]),
          .dbg_word2(_468[1123:1092]),
          .dbg_word1(_468[1091:1060]),
          .dbg_word0(_468[1059:1028]),
          .dbg_instr3(_468[1027:1012]),
          .dbg_instr2(_468[1011:996]),
          .dbg_instr1(_468[995:980]),
          .dbg_instr0(_468[979:964]),
          .dbg_phase3(_468[963:939]),
          .dbg_phase2(_468[938:914]),
          .dbg_phase1(_468[913:889]),
          .dbg_phase0(_468[888:864]),
          .dbg_exec_stalled3(_468[863:863]),
          .dbg_exec_stalled2(_468[862:862]),
          .dbg_exec_stalled1(_468[861:861]),
          .dbg_exec_stalled0(_468[860:860]),
          .dbg_cnt3(_468[859:828]),
          .dbg_cnt2(_468[827:796]),
          .dbg_cnt1(_468[795:764]),
          .dbg_cnt0(_468[763:732]),
          .dbg_osr3(_468[731:700]),
          .dbg_osr2(_468[699:668]),
          .dbg_osr1(_468[667:636]),
          .dbg_osr0(_468[635:604]),
          .dbg_isr3(_468[603:572]),
          .dbg_isr2(_468[571:540]),
          .dbg_isr1(_468[539:508]),
          .dbg_isr0(_468[507:476]),
          .dbg_y3(_468[475:444]),
          .dbg_y2(_468[443:412]),
          .dbg_y1(_468[411:380]),
          .dbg_y0(_468[379:348]),
          .dbg_x3(_468[347:316]),
          .dbg_x2(_468[315:284]),
          .dbg_x1(_468[283:252]),
          .dbg_x0(_468[251:220]),
          .dbg_pc3(_468[219:215]),
          .dbg_pc2(_468[214:210]),
          .dbg_pc1(_468[209:205]),
          .dbg_pc0(_468[204:200]),
          .fdebug(_468[199:168]),
          .flevel(_468[167:136]),
          .fstat(_468[135:104]),
          .rxf_data(_468[103:72]),
          .irq(_468[71:64]),
          .pins_oe(_468[63:32]),
          .pins_out(_468[31:0]) );
    assign _477 = _468[1059:1028];
    assign _15 = _477;
    assign _270 = _130[7:6];
    always @* begin
        case (_270)
        0:
            _482 <= _15;
        1:
            _482 <= _11;
        2:
            _482 <= _10;
        default:
            _482 <= _218;
        endcase
    end
    assign _266 = _130[8:8];
    assign _267 = ~ _266;
    assign _264 = _130[9:9];
    assign _265 = _133 & _264;
    assign _268 = _265 & _267;
    assign _483 = _268 ? _482 : _218;
    assign _137 = _130[8:8];
    assign _138 = ~ _137;
    assign _134 = _130[9:9];
    assign _135 = ~ _134;
    assign _132 = 6'b000000;
    assign _129 = 16'b0000000000000000;
    assign _480 = 31'b0000000000000000000000000000000;
    assign _478 = _41[30:0];
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _481 <= _480;
        else
            if (_66)
                _481 <= _478;
    end
    assign _16 = _481;
    assign _41 = { _16,
                   _40 };
    assign _124 = _41[15:2];
    assign _126 = { _124,
                    _460 };
    assign _121 = 16'b0000000000000100;
    assign _122 = _17 + _121;
    assign _17 = _130;
    assign _115 = 5'b00001;
    assign _116 = _94 == _115;
    assign _113 = ~ _76;
    assign _114 = _66 & _113;
    assign _117 = _114 & _116;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _118 <= gnd;
        else
            if (_117)
                _118 <= _40;
    end
    assign _119 = ~ _118;
    assign _109 = _94 == _338;
    assign _107 = _94 == _101;
    assign _110 = _98 ? _109 : _107;
    assign _105 = _66 & _76;
    assign _111 = _105 & _110;
    assign _120 = _111 & _119;
    assign _123 = _120 ? _122 : _17;
    assign _104 = _66 & _84;
    assign _127 = _104 ? _126 : _123;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _130 <= _129;
        else
            _130 <= _127;
    end
    assign _131 = _130[15:10];
    assign _133 = _131 == _132;
    assign _136 = _133 & _135;
    assign _139 = _136 & _138;
    assign _508 = _139 ? _507 : _483;
    assign _18 = _508;
    assign _207 = _21[30:0];
    assign _209 = { _207,
                    _355 };
    assign _204 = 5'b00111;
    assign _205 = _94 == _204;
    assign _95 = 5'b00000;
    assign _96 = _94 == _95;
    assign _79 = ~ _76;
    assign _80 = _66 & _79;
    assign _97 = _80 & _96;
    assign _30 = _27[6:6];
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _38 <= gnd;
        else
            _38 <= _30;
    end
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _40 <= gnd;
        else
            _40 <= _38;
    end
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _98 <= gnd;
        else
            if (_97)
                _98 <= _40;
    end
    assign _70 = 5'b10111;
    assign _86 = _19 + _115;
    assign _83 = _19 == _70;
    assign _81 = ~ _20;
    assign _84 = _81 & _83;
    assign _88 = _84 ? _95 : _86;
    assign _89 = _66 ? _88 : _19;
    assign _91 = _68 ? _95 : _89;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _94 <= _95;
        else
            _94 <= _91;
    end
    assign _19 = _94;
    assign _71 = _19 == _70;
    assign _72 = _66 & _71;
    assign _20 = _76;
    assign _73 = _20 | _72;
    assign _69 = ~ _68;
    assign _74 = _69 & _73;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _76 <= gnd;
        else
            _76 <= _74;
    end
    assign _202 = _66 & _76;
    assign _203 = _202 & _98;
    assign _206 = _203 & _205;
    assign _210 = _206 ? _18 : _209;
    assign _21 = _219;
    assign _65 = ~ _64;
    assign _61 = ~ _60;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _53 <= gnd;
        else
            _53 <= _51;
    end
    assign _54 = ~ _53;
    assign _47 = _27[5:5];
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _49 <= gnd;
        else
            _49 <= _47;
    end
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _51 <= gnd;
        else
            _51 <= _49;
    end
    assign _55 = _51 & _54;
    assign _62 = _55 & _61;
    assign _66 = _62 & _65;
    assign _211 = _66 ? _210 : _21;
    assign _200 = ~ _64;
    assign _201 = _60 & _200;
    assign _213 = _201 ? _218 : _211;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _64 <= vdd;
        else
            _64 <= _60;
    end
    assign gnd = 1'b0;
    assign _23 = rst_n;
    assign vdd = 1'b1;
    always @(posedge _25 or negedge _23) begin
        if (_23 == 0)
            rst_sync1 <= gnd;
        else
            rst_sync1 <= vdd;
    end
    always @(posedge _25 or negedge _23) begin
        if (_23 == 0)
            core_rst_n <= gnd;
        else
            core_rst_n <= rst_sync1;
    end
    assign _25 = clk;
    assign _27 = ui_in;
    assign _56 = _27[7:7];
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _58 <= vdd;
        else
            _58 <= _56;
    end
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _60 <= vdd;
        else
            _60 <= _58;
    end
    assign _67 = ~ _60;
    assign _68 = _67 & _64;
    assign _216 = _68 ? _215 : _213;
    always @(posedge _25 or negedge core_rst_n) begin
        if (core_rst_n == 0)
            _219 <= _218;
        else
            _219 <= _216;
    end
    assign _220 = _219[31:31];
    assign _244 = { _220,
                    _242,
                    _243 };
    assign uo_out = _244;
    assign uio_out = _164;
    assign uio_oe = _162;

endmodule
