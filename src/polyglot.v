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
    rxcfg_rd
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

    wire [31:0] cfg_rd_0;
    wire [31:0] _386;
    wire [31:0] _384;
    wire _381;
    wire [31:0] _382;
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
    wire [5:0] _286;
    wire _287;
    wire [5:0] _284;
    wire _285;
    wire [5:0] _282;
    wire _283;
    wire [4:0] _277;
    wire [5:0] _278;
    wire [5:0] _280;
    wire [5:0] _276;
    wire _281;
    wire [31:0] _344;
    wire _345;
    wire [31:0] _377;
    wire [31:0] crc_step;
    wire [31:0] wmask;
    wire [1:0] _72;
    wire _73;
    wire _74;
    reg [31:0] poly_q;
    wire _266;
    wire _265;
    wire fb;
    wire crc_bit;
    wire _268;
    wire [1:0] _269;
    wire [3:0] _270;
    wire [7:0] _271;
    wire [15:0] _272;
    wire [31:0] _273;
    wire [31:0] _274;
    wire [30:0] _244;
    wire _243;
    wire [31:0] _245;
    wire [30:0] _240;
    wire [31:0] _242;
    wire _239;
    wire [31:0] _246;
    wire [31:0] _275;
    wire [31:0] _379;
    wire _195;
    wire _194;
    wire _196;
    wire _197;
    wire _192;
    wire _175;
    wire _193;
    wire tx_crc_fire;
    wire _174;
    wire _237;
    wire _173;
    wire crc_fire;
    wire [31:0] _380;
    wire [31:0] _383;
    wire [1:0] _168;
    wire _169;
    wire _170;
    wire [31:0] _385;
    reg [31:0] _388;
    wire [31:0] _4;
    wire in_short_0;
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
    wire [31:0] _583;
    wire [31:0] _584;
    wire [15:0] _515;
    wire [15:0] _514;
    wire [31:0] _516;
    wire [23:0] _511;
    wire [7:0] _510;
    wire [31:0] _512;
    wire [27:0] _507;
    wire [3:0] _506;
    wire [31:0] _508;
    wire [29:0] _503;
    wire [1:0] _502;
    wire [31:0] _504;
    wire [30:0] _499;
    wire [31:0] _500;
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
    wire _474;
    wire _473;
    wire _472;
    wire _471;
    wire _470;
    wire _469;
    wire _468;
    wire _467;
    wire _466;
    wire [15:0] _446;
    wire [31:0] _448;
    wire [23:0] _442;
    wire [31:0] _444;
    wire [27:0] _438;
    wire [31:0] _440;
    wire [29:0] _434;
    wire [31:0] _436;
    wire [31:0] _432;
    wire [31:0] _431;
    wire _430;
    wire [31:0] _433;
    wire _429;
    wire [31:0] _437;
    wire _428;
    wire [31:0] _441;
    wire _427;
    wire [31:0] _445;
    wire [4:0] _425;
    wire _426;
    wire [31:0] _449;
    wire [31:0] _450;
    wire [15:0] _415;
    wire [31:0] _416;
    wire [23:0] _411;
    wire [31:0] _412;
    wire [27:0] _407;
    wire [31:0] _408;
    wire [29:0] _403;
    wire [31:0] _404;
    wire [30:0] _399;
    wire [31:0] _400;
    wire _397;
    wire [31:0] _401;
    wire _396;
    wire [31:0] _405;
    wire _395;
    wire [31:0] _409;
    wire _394;
    wire [31:0] _413;
    wire [4:0] _392;
    wire _393;
    wire [31:0] _417;
    wire [5:0] _390;
    wire _391;
    wire [31:0] _418;
    wire [31:0] _419;
    wire [31:0] _451;
    wire [31:0] _452;
    reg [31:0] _454;
    wire [31:0] _7;
    wire _465;
    wire [31:0] _497;
    wire _464;
    wire [31:0] _501;
    wire _463;
    wire [31:0] _505;
    wire _462;
    wire [31:0] _509;
    wire _461;
    wire [31:0] _513;
    wire [4:0] _459;
    wire _460;
    wire [31:0] _517;
    wire [5:0] _456;
    wire _458;
    wire [31:0] _518;
    wire _9;
    wire [31:0] in_val_0;
    wire [4:0] _657;
    wire _658;
    wire [4:0] _655;
    wire _656;
    wire [4:0] _653;
    wire _654;
    wire [4:0] _651;
    wire _652;
    wire [4:0] _649;
    wire _650;
    wire [4:0] _647;
    wire _648;
    wire [4:0] _645;
    wire _646;
    wire [4:0] _643;
    wire _644;
    wire [4:0] _641;
    wire _642;
    wire [4:0] _639;
    wire _640;
    wire [4:0] _637;
    wire _638;
    wire [4:0] _635;
    wire _636;
    wire [4:0] _633;
    wire _634;
    wire [4:0] _631;
    wire _632;
    wire [4:0] _629;
    wire _630;
    wire [4:0] _627;
    wire _628;
    wire [4:0] _625;
    wire _626;
    wire [4:0] _623;
    wire _624;
    wire [4:0] _621;
    wire _622;
    wire [4:0] _619;
    wire _620;
    wire [4:0] _617;
    wire _618;
    wire [4:0] _615;
    wire _616;
    wire [4:0] _613;
    wire _614;
    wire [4:0] _611;
    wire _612;
    wire [4:0] _609;
    wire _610;
    wire [4:0] _607;
    wire _608;
    wire [4:0] _605;
    wire _606;
    wire [4:0] _603;
    wire _604;
    wire [4:0] _601;
    wire _602;
    wire [4:0] _599;
    wire _600;
    wire [4:0] _597;
    wire _598;
    wire [4:0] _595;
    wire [4:0] _12;
    wire [4:0] _594;
    wire _596;
    wire [31:0] _659;
    wire _586;
    wire _587;
    wire [1:0] _588;
    wire [3:0] _589;
    wire [7:0] _590;
    wire [15:0] _591;
    wire [31:0] _592;
    wire [31:0] _660;
    wire _673;
    wire _674;
    wire _675;
    wire _666;
    wire _664;
    wire _668;
    wire _669;
    reg _671;
    wire _14;
    wire _665;
    wire tx_level_new;
    wire _663;
    wire _672;
    wire level_0;
    wire _677;
    wire _678;
    wire _679;
    wire no_shift_0;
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
    wire _142;
    wire _141;
    wire _140;
    wire [4:0] _139;
    reg s2;
    wire _165;
    wire _136;
    wire _109;
    wire _137;
    wire v24;
    wire _107;
    wire v25;
    wire [5:0] _20;
    wire [5:0] _420;
    wire _423;
    wire app;
    wire [5:0] _682;
    wire [5:0] _683;
    wire [5:0] _685;
    reg [5:0] _688;
    wire [5:0] _21;
    wire _23;
    wire [5:0] cnt_after;
    wire _765;
    wire _235;
    wire rx_data;
    wire ovf;
    wire _758;
    wire _759;
    wire _760;
    wire _761;
    wire [2:0] _725;
    wire [2:0] _718;
    wire [2:0] _719;
    wire [2:0] _714;
    wire _697;
    wire _695;
    wire _696;
    wire _698;
    wire _689;
    wire _699;
    wire _700;
    reg _702;
    wire _24;
    wire _693;
    wire _691;
    wire _692;
    wire _694;
    wire [2:0] _715;
    wire [2:0] _710;
    wire _261;
    wire _262;
    wire _703;
    wire _704;
    reg _706;
    wire _25;
    wire _257;
    wire _258;
    wire _256;
    wire _259;
    wire _255;
    wire _260;
    wire rx_bit;
    wire [2:0] _711;
    wire [2:0] _716;
    wire [2:0] _720;
    wire _707;
    wire [2:0] _721;
    wire [2:0] _723;
    reg [2:0] _726;
    wire [2:0] _26;
    wire _233;
    wire acc_g;
    wire [18:0] _212;
    wire [20:0] _213;
    wire _214;
    wire _215;
    wire _740;
    wire [20:0] _727;
    wire [20:0] _209;
    wire [20:0] _729;
    wire [20:0] _732;
    wire [20:0] _733;
    wire [20:0] _734;
    wire [20:0] _736;
    reg [20:0] _739;
    wire [20:0] _27;
    wire [20:0] _210;
    wire [20:0] _728;
    wire _730;
    wire _731;
    wire _741;
    wire _742;
    wire _743;
    reg _745;
    wire _28;
    wire _204;
    wire _206;
    wire _207;
    wire _208;
    wire sample;
    wire _202;
    wire dpll_on;
    wire sample_g;
    wire rx_del;
    wire _232;
    wire stuff_rx;
    wire rx_err_st;
    wire vio_g;
    wire _757;
    wire _763;
    wire _767;
    wire _768;
    reg _770;
    wire v26;
    wire [3:0] _94;
    wire [2:0] _92;
    wire [3:0] _93;
    wire [3:0] _95;
    wire [23:0] _97;
    wire [24:0] _98;
    wire [23:0] _99;
    wire [24:0] _101;
    wire [19:0] _782;
    wire [19:0] _776;
    wire [19:0] _774;
    wire [19:0] _771;
    wire _772;
    wire [19:0] _775;
    wire [19:0] _777;
    wire [19:0] _778;
    wire [19:0] _780;
    reg [19:0] _783;
    wire [19:0] _30;
    wire [23:0] _83;
    wire [24:0] _84;
    wire _102;
    wire idle_ge;
    wire _806;
    wire [21:0] _221;
    wire [22:0] _223;
    wire [22:0] _224;
    wire _227;
    wire [20:0] _749;
    wire [22:0] _751;
    wire [19:0] _96;
    wire [22:0] _220;
    wire [22:0] _752;
    wire [16:0] _796;
    wire [16:0] _790;
    wire [16:0] _787;
    wire [16:0] _784;
    wire _785;
    wire [16:0] _788;
    wire [16:0] _789;
    wire [16:0] _791;
    wire [16:0] _792;
    wire [16:0] _794;
    reg [16:0] _797;
    wire [16:0] _31;
    wire [22:0] _226;
    wire _753;
    wire _754;
    wire _747;
    wire _746;
    wire _748;
    wire vio_c;
    wire _798;
    wire _799;
    wire _800;
    wire _801;
    reg _803;
    wire _32;
    wire _228;
    reg _805;
    wire _33;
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
    wire _114;
    wire _113;
    wire _112;
    wire [31:0] _35;
    wire _111;
    wire [1:0] _67;
    wire _68;
    wire _69;
    wire [31:0] _63;
    wire [31:0] _64;
    reg [31:0] rxcfg_q;
    wire [4:0] _110;
    reg s;
    wire edge_0;
    wire acc;
    wire _807;
    wire [1:0] _199;
    wire _201;
    wire man_on;
    wire _808;
    wire _809;
    reg _811;
    wire _36;
    wire _104;
    wire _80;
    wire v27;
    wire _865;
    wire _864;
    wire _866;
    wire [2:0] _855;
    wire [2:0] _850;
    wire [2:0] _851;
    wire [2:0] _846;
    wire _815;
    reg _817;
    wire _37;
    wire _829;
    wire _825;
    wire _823;
    wire _824;
    wire _826;
    wire _827;
    wire _828;
    wire _830;
    wire _831;
    wire _832;
    reg _834;
    wire _38;
    wire _250;
    wire _251;
    wire _40;
    wire _252;
    wire _247;
    wire coded_m2;
    wire b;
    wire [2:0] _847;
    wire _249;
    wire [2:0] _852;
    wire _813;
    wire _812;
    wire man_first_proc;
    wire _835;
    reg _837;
    wire _41;
    wire _189;
    wire _190;
    wire stuff_out_0;
    wire [2:0] _856;
    wire vdd;
    wire gnd;
    wire _839;
    wire _838;
    wire _840;
    wire _841;
    reg _843;
    wire _42;
    wire [1:0] _178;
    wire _180;
    wire _818;
    wire _819;
    wire _44;
    wire _46;
    wire _176;
    wire coded_0;
    wire coded_proc;
    wire _820;
    wire tx_run_en;
    wire [2:0] _857;
    wire _171;
    wire clr;
    wire [2:0] _859;
    reg [2:0] _862;
    wire [2:0] _47;
    wire _187;
    wire [1:0] _49;
    wire _89;
    wire _51;
    wire _90;
    wire [23:0] _87;
    wire [31:0] _53;
    wire [23:0] _85;
    reg [23:0] cfg_q;
    wire [2:0] _182;
    wire _184;
    wire _185;
    wire _55;
    wire _57;
    wire _59;
    wire [4:0] _61;
    wire [3:0] _76;
    reg [3:0] en_q;
    wire _181;
    wire stuff_active;
    wire stuff_due_tx;
    wire v28;
    wire [7:0] vpins_0;
    assign cfg_rd_0 = { v27,
                        v26,
                        v25,
                        v24,
                        en_q,
                        cfg_q };
    assign _386 = 32'b00000000000000000000000000000000;
    assign _384 = _53 & crc_step;
    assign _381 = cfg_q[19:19];
    assign _382 = _381 ? crc_step : _386;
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
    assign _342 = 6'b000000;
    assign _343 = _342 < _280;
    assign _340 = 6'b000001;
    assign _341 = _340 < _280;
    assign _338 = 6'b000010;
    assign _339 = _338 < _280;
    assign _336 = 6'b000011;
    assign _337 = _336 < _280;
    assign _334 = 6'b000100;
    assign _335 = _334 < _280;
    assign _332 = 6'b000101;
    assign _333 = _332 < _280;
    assign _330 = 6'b000110;
    assign _331 = _330 < _280;
    assign _328 = 6'b000111;
    assign _329 = _328 < _280;
    assign _326 = 6'b001000;
    assign _327 = _326 < _280;
    assign _324 = 6'b001001;
    assign _325 = _324 < _280;
    assign _322 = 6'b001010;
    assign _323 = _322 < _280;
    assign _320 = 6'b001011;
    assign _321 = _320 < _280;
    assign _318 = 6'b001100;
    assign _319 = _318 < _280;
    assign _316 = 6'b001101;
    assign _317 = _316 < _280;
    assign _314 = 6'b001110;
    assign _315 = _314 < _280;
    assign _312 = 6'b001111;
    assign _313 = _312 < _280;
    assign _310 = 6'b010000;
    assign _311 = _310 < _280;
    assign _308 = 6'b010001;
    assign _309 = _308 < _280;
    assign _306 = 6'b010010;
    assign _307 = _306 < _280;
    assign _304 = 6'b010011;
    assign _305 = _304 < _280;
    assign _302 = 6'b010100;
    assign _303 = _302 < _280;
    assign _300 = 6'b010101;
    assign _301 = _300 < _280;
    assign _298 = 6'b010110;
    assign _299 = _298 < _280;
    assign _296 = 6'b010111;
    assign _297 = _296 < _280;
    assign _294 = 6'b011000;
    assign _295 = _294 < _280;
    assign _292 = 6'b011001;
    assign _293 = _292 < _280;
    assign _290 = 6'b011010;
    assign _291 = _290 < _280;
    assign _288 = 6'b011011;
    assign _289 = _288 < _280;
    assign _286 = 6'b011100;
    assign _287 = _286 < _280;
    assign _284 = 6'b011101;
    assign _285 = _284 < _280;
    assign _282 = 6'b011110;
    assign _283 = _282 < _280;
    assign _277 = cfg_q[17:13];
    assign _278 = { gnd,
                    _277 };
    assign _280 = _278 + _340;
    assign _276 = 6'b011111;
    assign _281 = _276 < _280;
    assign _344 = { _281,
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
                    _337,
                    _339,
                    _341,
                    _343 };
    assign _345 = _344[0:0];
    assign _377 = { _345,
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
                    _374,
                    _375,
                    _376 };
    assign crc_step = _239 ? _344 : _377;
    assign _72 = 2'b01;
    assign _73 = _49 == _72;
    assign _74 = _51 & _73;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            poly_q <= _386;
        else
            if (_74)
                poly_q <= _53;
    end
    assign _266 = _4[0:0];
    assign _265 = _4[31:31];
    assign fb = _239 ? _266 : _265;
    assign crc_bit = _174 ? rx_bit : b;
    assign _268 = crc_bit ^ fb;
    assign _269 = { _268,
                    _268 };
    assign _270 = { _269,
                    _269 };
    assign _271 = { _270,
                    _270 };
    assign _272 = { _271,
                    _271 };
    assign _273 = { _272,
                    _272 };
    assign _274 = _273 & poly_q;
    assign _244 = _4[31:1];
    assign _243 = 1'b0;
    assign _245 = { _243,
                    _244 };
    assign _240 = _4[30:0];
    assign _242 = { _240,
                    _243 };
    assign _239 = cfg_q[18:18];
    assign _246 = _239 ? _245 : _242;
    assign _275 = _246 ^ _274;
    assign _379 = _275 & crc_step;
    assign _195 = ~ _42;
    assign _194 = coded_0 & _180;
    assign _196 = _194 & _195;
    assign _197 = ~ _196;
    assign _192 = ~ stuff_out_0;
    assign _175 = _46 & _44;
    assign _193 = _175 & _192;
    assign tx_crc_fire = _193 & _197;
    assign _174 = cfg_q[12:12];
    assign _237 = _174 ? rx_data : tx_crc_fire;
    assign _173 = en_q[0:0];
    assign crc_fire = _173 & _237;
    assign _380 = crc_fire ? _379 : _4;
    assign _383 = clr ? _382 : _380;
    assign _168 = 2'b11;
    assign _169 = _49 == _168;
    assign _170 = _51 & _169;
    assign _385 = _170 ? _384 : _383;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _388 <= _386;
        else
            _388 <= _385;
    end
    assign _4 = _388;
    assign in_short_0 = _21 < _20;
    assign _582 = _342 < _20;
    assign _580 = _340 < _20;
    assign _578 = _338 < _20;
    assign _576 = _336 < _20;
    assign _574 = _334 < _20;
    assign _572 = _332 < _20;
    assign _570 = _330 < _20;
    assign _568 = _328 < _20;
    assign _566 = _326 < _20;
    assign _564 = _324 < _20;
    assign _562 = _322 < _20;
    assign _560 = _320 < _20;
    assign _558 = _318 < _20;
    assign _556 = _316 < _20;
    assign _554 = _314 < _20;
    assign _552 = _312 < _20;
    assign _550 = _310 < _20;
    assign _548 = _308 < _20;
    assign _546 = _306 < _20;
    assign _544 = _304 < _20;
    assign _542 = _302 < _20;
    assign _540 = _300 < _20;
    assign _538 = _298 < _20;
    assign _536 = _296 < _20;
    assign _534 = _294 < _20;
    assign _532 = _292 < _20;
    assign _530 = _290 < _20;
    assign _528 = _288 < _20;
    assign _526 = _286 < _20;
    assign _524 = _284 < _20;
    assign _522 = _282 < _20;
    assign _520 = _276 < _20;
    assign _583 = { _520,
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
                    _570,
                    _572,
                    _574,
                    _576,
                    _578,
                    _580,
                    _582 };
    assign _584 = _7 & _583;
    assign _515 = _513[31:16];
    assign _514 = 16'b0000000000000000;
    assign _516 = { _514,
                    _515 };
    assign _511 = _509[31:8];
    assign _510 = 8'b00000000;
    assign _512 = { _510,
                    _511 };
    assign _507 = _505[31:4];
    assign _506 = 4'b0000;
    assign _508 = { _506,
                    _507 };
    assign _503 = _501[31:2];
    assign _502 = 2'b00;
    assign _504 = { _502,
                    _503 };
    assign _499 = _497[31:1];
    assign _500 = { _243,
                    _499 };
    assign _496 = _7[31:31];
    assign _495 = _7[30:30];
    assign _494 = _7[29:29];
    assign _493 = _7[28:28];
    assign _492 = _7[27:27];
    assign _491 = _7[26:26];
    assign _490 = _7[25:25];
    assign _489 = _7[24:24];
    assign _488 = _7[23:23];
    assign _487 = _7[22:22];
    assign _486 = _7[21:21];
    assign _485 = _7[20:20];
    assign _484 = _7[19:19];
    assign _483 = _7[18:18];
    assign _482 = _7[17:17];
    assign _481 = _7[16:16];
    assign _480 = _7[15:15];
    assign _479 = _7[14:14];
    assign _478 = _7[13:13];
    assign _477 = _7[12:12];
    assign _476 = _7[11:11];
    assign _475 = _7[10:10];
    assign _474 = _7[9:9];
    assign _473 = _7[8:8];
    assign _472 = _7[7:7];
    assign _471 = _7[6:6];
    assign _470 = _7[5:5];
    assign _469 = _7[4:4];
    assign _468 = _7[3:3];
    assign _467 = _7[2:2];
    assign _466 = _7[1:1];
    assign _446 = _445[15:0];
    assign _448 = { _446,
                    _514 };
    assign _442 = _441[23:0];
    assign _444 = { _442,
                    _510 };
    assign _438 = _437[27:0];
    assign _440 = { _438,
                    _506 };
    assign _434 = _433[29:0];
    assign _436 = { _434,
                    _502 };
    assign _432 = 32'b00000000000000000000000000000010;
    assign _431 = 32'b00000000000000000000000000000001;
    assign _430 = _425[0:0];
    assign _433 = _430 ? _432 : _431;
    assign _429 = _425[1:1];
    assign _437 = _429 ? _436 : _433;
    assign _428 = _425[2:2];
    assign _441 = _428 ? _440 : _437;
    assign _427 = _425[3:3];
    assign _445 = _427 ? _444 : _441;
    assign _425 = cnt_after[4:0];
    assign _426 = _425[4:4];
    assign _449 = _426 ? _448 : _445;
    assign _450 = app ? _449 : _386;
    assign _415 = _413[31:16];
    assign _416 = { _514,
                    _415 };
    assign _411 = _409[31:8];
    assign _412 = { _510,
                    _411 };
    assign _407 = _405[31:4];
    assign _408 = { _506,
                    _407 };
    assign _403 = _401[31:2];
    assign _404 = { _502,
                    _403 };
    assign _399 = _7[31:1];
    assign _400 = { _243,
                    _399 };
    assign _397 = _392[0:0];
    assign _401 = _397 ? _400 : _7;
    assign _396 = _392[1:1];
    assign _405 = _396 ? _404 : _401;
    assign _395 = _392[2:2];
    assign _409 = _395 ? _408 : _405;
    assign _394 = _392[3:3];
    assign _413 = _394 ? _412 : _409;
    assign _392 = _20[4:0];
    assign _393 = _392[4:4];
    assign _417 = _393 ? _416 : _413;
    assign _390 = 6'b100000;
    assign _391 = _20 == _390;
    assign _418 = _391 ? _386 : _417;
    assign _419 = _23 ? _418 : _7;
    assign _451 = _419 | _450;
    assign _452 = clr ? _386 : _451;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _454 <= _386;
        else
            _454 <= _452;
    end
    assign _7 = _454;
    assign _465 = _7[0:0];
    assign _497 = { _465,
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
                    _491,
                    _492,
                    _493,
                    _494,
                    _495,
                    _496 };
    assign _464 = _459[0:0];
    assign _501 = _464 ? _500 : _497;
    assign _463 = _459[1:1];
    assign _505 = _463 ? _504 : _501;
    assign _462 = _459[2:2];
    assign _509 = _462 ? _508 : _505;
    assign _461 = _459[3:3];
    assign _513 = _461 ? _512 : _509;
    assign _459 = _456[4:0];
    assign _460 = _459[4:4];
    assign _517 = _460 ? _516 : _513;
    assign _456 = _390 - _20;
    assign _458 = _456 == _390;
    assign _518 = _458 ? _386 : _517;
    assign _9 = in_right;
    assign in_val_0 = _9 ? _584 : _518;
    assign _657 = 5'b00000;
    assign _658 = _594 == _657;
    assign _655 = 5'b00001;
    assign _656 = _594 == _655;
    assign _653 = 5'b00010;
    assign _654 = _594 == _653;
    assign _651 = 5'b00011;
    assign _652 = _594 == _651;
    assign _649 = 5'b00100;
    assign _650 = _594 == _649;
    assign _647 = 5'b00101;
    assign _648 = _594 == _647;
    assign _645 = 5'b00110;
    assign _646 = _594 == _645;
    assign _643 = 5'b00111;
    assign _644 = _594 == _643;
    assign _641 = 5'b01000;
    assign _642 = _594 == _641;
    assign _639 = 5'b01001;
    assign _640 = _594 == _639;
    assign _637 = 5'b01010;
    assign _638 = _594 == _637;
    assign _635 = 5'b01011;
    assign _636 = _594 == _635;
    assign _633 = 5'b01100;
    assign _634 = _594 == _633;
    assign _631 = 5'b01101;
    assign _632 = _594 == _631;
    assign _629 = 5'b01110;
    assign _630 = _594 == _629;
    assign _627 = 5'b01111;
    assign _628 = _594 == _627;
    assign _625 = 5'b10000;
    assign _626 = _594 == _625;
    assign _623 = 5'b10001;
    assign _624 = _594 == _623;
    assign _621 = 5'b10010;
    assign _622 = _594 == _621;
    assign _619 = 5'b10011;
    assign _620 = _594 == _619;
    assign _617 = 5'b10100;
    assign _618 = _594 == _617;
    assign _615 = 5'b10101;
    assign _616 = _594 == _615;
    assign _613 = 5'b10110;
    assign _614 = _594 == _613;
    assign _611 = 5'b10111;
    assign _612 = _594 == _611;
    assign _609 = 5'b11000;
    assign _610 = _594 == _609;
    assign _607 = 5'b11001;
    assign _608 = _594 == _607;
    assign _605 = 5'b11010;
    assign _606 = _594 == _605;
    assign _603 = 5'b11011;
    assign _604 = _594 == _603;
    assign _601 = 5'b11100;
    assign _602 = _594 == _601;
    assign _599 = 5'b11101;
    assign _600 = _594 == _599;
    assign _597 = 5'b11110;
    assign _598 = _594 == _597;
    assign _595 = 5'b11111;
    assign _12 = out_base;
    assign _594 = _12 + _655;
    assign _596 = _594 == _595;
    assign _659 = { _596,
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
                    _642,
                    _644,
                    _646,
                    _648,
                    _650,
                    _652,
                    _654,
                    _656,
                    _658 };
    assign _586 = cfg_q[4:4];
    assign _587 = coded_0 & _586;
    assign _588 = { _587,
                    _587 };
    assign _589 = { _588,
                    _588 };
    assign _590 = { _589,
                    _589 };
    assign _591 = { _590,
                    _590 };
    assign _592 = { _591,
                    _591 };
    assign _660 = _592 & _659;
    assign _673 = ~ b;
    assign _674 = _42 ? b : _673;
    assign _675 = _674 ^ _261;
    assign _666 = ~ _14;
    assign _664 = coded_proc & _663;
    assign _668 = _664 ? tx_level_new : _14;
    assign _669 = clr ? vdd : _668;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _671 <= vdd;
        else
            _671 <= _669;
    end
    assign _14 = _671;
    assign _665 = b == _256;
    assign tx_level_new = _665 ? _666 : _14;
    assign _663 = _178 == _72;
    assign _672 = _663 ? tx_level_new : b;
    assign level_0 = _180 ? _675 : _672;
    assign _677 = ~ _42;
    assign _678 = _180 & _677;
    assign _679 = stuff_out_0 | _678;
    assign no_shift_0 = coded_0 & _679;
    assign _163 = _35[23:23];
    assign _162 = _35[22:22];
    assign _161 = _35[21:21];
    assign _160 = _35[20:20];
    assign _159 = _35[19:19];
    assign _158 = _35[18:18];
    assign _157 = _35[17:17];
    assign _156 = _35[16:16];
    assign _155 = _35[15:15];
    assign _154 = _35[14:14];
    assign _153 = _35[13:13];
    assign _152 = _35[12:12];
    assign _151 = _35[11:11];
    assign _150 = _35[10:10];
    assign _149 = _35[9:9];
    assign _148 = _35[8:8];
    assign _147 = _35[7:7];
    assign _146 = _35[6:6];
    assign _145 = _35[5:5];
    assign _144 = _35[4:4];
    assign _143 = _35[3:3];
    assign _142 = _35[2:2];
    assign _141 = _35[1:1];
    assign _140 = _35[0:0];
    assign _139 = _110 + _655;
    always @* begin
        case (_139)
        0:
            s2 <= _140;
        1:
            s2 <= _141;
        2:
            s2 <= _142;
        3:
            s2 <= _143;
        4:
            s2 <= _144;
        5:
            s2 <= _145;
        6:
            s2 <= _146;
        7:
            s2 <= _147;
        8:
            s2 <= _148;
        9:
            s2 <= _149;
        10:
            s2 <= _150;
        11:
            s2 <= _151;
        12:
            s2 <= _152;
        13:
            s2 <= _153;
        14:
            s2 <= _154;
        15:
            s2 <= _155;
        16:
            s2 <= _156;
        17:
            s2 <= _157;
        18:
            s2 <= _158;
        19:
            s2 <= _159;
        20:
            s2 <= _160;
        21:
            s2 <= _161;
        22:
            s2 <= _162;
        23:
            s2 <= _163;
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
    assign _165 = ~ s2;
    assign _136 = ~ s;
    assign _109 = cfg_q[11:11];
    assign _137 = _109 & _136;
    assign v24 = _137 & _165;
    assign _107 = _21 == _342;
    assign v25 = ~ _107;
    assign _20 = in_n;
    assign _420 = _21 - _20;
    assign _423 = cnt_after < _390;
    assign app = rx_data & _423;
    assign _682 = { _657,
                    app };
    assign _683 = cnt_after + _682;
    assign _685 = clr ? _342 : _683;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _688 <= _342;
        else
            _688 <= _685;
    end
    assign _21 = _688;
    assign _23 = in_fire;
    assign cnt_after = _23 ? _420 : _21;
    assign _765 = cnt_after == _390;
    assign _235 = ~ stuff_rx;
    assign rx_data = rx_del & _235;
    assign ovf = rx_data & _765;
    assign _758 = ~ _24;
    assign _759 = _249 ? _758 : gnd;
    assign _760 = rx_bit == _759;
    assign _761 = ~ _760;
    assign _725 = 3'b000;
    assign _718 = 3'b001;
    assign _719 = _249 ? _718 : _725;
    assign _714 = _26 + _718;
    assign _697 = _249 ? rx_bit : _24;
    assign _695 = _694 ? _24 : rx_bit;
    assign _696 = _249 ? _695 : _24;
    assign _698 = stuff_rx ? _697 : _696;
    assign _689 = rx_del & stuff_active;
    assign _699 = _689 ? _698 : _24;
    assign _700 = clr ? _24 : _699;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _702 <= gnd;
        else
            _702 <= _700;
    end
    assign _24 = _702;
    assign _693 = rx_bit == _24;
    assign _691 = _26 == _725;
    assign _692 = ~ _691;
    assign _694 = _692 & _693;
    assign _715 = _694 ? _714 : _718;
    assign _710 = _26 + _718;
    assign _261 = cfg_q[3:3];
    assign _262 = s ^ _261;
    assign _703 = sample_g ? s : _25;
    assign _704 = clr ? vdd : _703;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _706 <= vdd;
        else
            _706 <= _704;
    end
    assign _25 = _706;
    assign _257 = s ^ _25;
    assign _258 = ~ _257;
    assign _256 = cfg_q[2:2];
    assign _259 = _256 ? _257 : _258;
    assign _255 = _199 == _72;
    assign _260 = _255 ? _259 : s;
    assign rx_bit = _201 ? _262 : _260;
    assign _711 = rx_bit ? _710 : _725;
    assign _716 = _249 ? _715 : _711;
    assign _720 = stuff_rx ? _719 : _716;
    assign _707 = rx_del & stuff_active;
    assign _721 = _707 ? _720 : _26;
    assign _723 = clr ? _725 : _721;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _726 <= _725;
        else
            _726 <= _723;
    end
    assign _26 = _726;
    assign _233 = _26 == _182;
    assign acc_g = man_on & acc;
    assign _212 = _96[19:1];
    assign _213 = { _502,
                    _212 };
    assign _214 = _210 < _213;
    assign _215 = ~ _214;
    assign _740 = _207 | _215;
    assign _727 = 21'b000000000000000010000;
    assign _209 = 21'b000000000000000000000;
    assign _729 = { gnd,
                    _96 };
    assign _732 = _728 - _729;
    assign _733 = _731 ? _732 : _728;
    assign _734 = dpll_on ? _733 : _27;
    assign _736 = clr ? _209 : _734;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _739 <= _209;
        else
            _739 <= _736;
    end
    assign _27 = _739;
    assign _210 = _206 ? _209 : _27;
    assign _728 = _210 + _727;
    assign _730 = _728 < _729;
    assign _731 = ~ _730;
    assign _741 = _731 ? gnd : _740;
    assign _742 = dpll_on ? _741 : _28;
    assign _743 = clr ? gnd : _742;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _745 <= gnd;
        else
            _745 <= _743;
    end
    assign _28 = _745;
    assign _204 = cfg_q[20:20];
    assign _206 = _204 & edge_0;
    assign _207 = _206 ? gnd : _28;
    assign _208 = ~ _207;
    assign sample = _208 & _215;
    assign _202 = ~ _201;
    assign dpll_on = _80 & _202;
    assign sample_g = dpll_on & sample;
    assign rx_del = sample_g | acc_g;
    assign _232 = rx_del & stuff_active;
    assign stuff_rx = _232 & _233;
    assign rx_err_st = stuff_rx & _761;
    assign vio_g = man_on & vio_c;
    assign _757 = v26 | vio_g;
    assign _763 = _757 | rx_err_st;
    assign _767 = _763 | ovf;
    assign _768 = clr ? gnd : _767;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _770 <= gnd;
        else
            _770 <= _768;
    end
    assign v26 = _770;
    assign _94 = 4'b0001;
    assign _92 = cfg_q[23:21];
    assign _93 = { gnd,
                   _92 };
    assign _95 = _93 + _94;
    assign _97 = _95 * _96;
    assign _98 = { gnd,
                   _97 };
    assign _99 = _98[23:0];
    assign _101 = { _99,
                    _243 };
    assign _782 = 20'b00000000000000000000;
    assign _776 = 20'b00000000000000000001;
    assign _774 = _30 + _776;
    assign _771 = 20'b11111111111111111111;
    assign _772 = _30 == _771;
    assign _775 = _772 ? _30 : _774;
    assign _777 = edge_0 ? _776 : _775;
    assign _778 = _80 ? _777 : _30;
    assign _780 = clr ? _782 : _778;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _783 <= _782;
        else
            _783 <= _780;
    end
    assign _30 = _783;
    assign _83 = { _30,
                   _506 };
    assign _84 = { gnd,
                   _83 };
    assign _102 = _84 < _101;
    assign idle_ge = ~ _102;
    assign _806 = vio_c ? vdd : _36;
    assign _221 = _220[21:0];
    assign _223 = { _221,
                    _243 };
    assign _224 = _220 + _223;
    assign _227 = _224 < _226;
    assign _749 = _220[20:0];
    assign _751 = { _749,
                    _502 };
    assign _96 = rxcfg_q[27:8];
    assign _220 = { _725,
                    _96 };
    assign _752 = _220 + _751;
    assign _796 = 17'b00000000000000000;
    assign _790 = 17'b00000000000000001;
    assign _787 = _31 + _790;
    assign _784 = 17'b11111111111111111;
    assign _785 = _31 == _784;
    assign _788 = _785 ? _31 : _787;
    assign _789 = vio_c ? _31 : _788;
    assign _791 = acc ? _790 : _789;
    assign _792 = man_on ? _791 : _31;
    assign _794 = clr ? _796 : _792;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _797 <= _796;
        else
            _797 <= _794;
    end
    assign _31 = _797;
    assign _226 = { _31,
                    _342 };
    assign _753 = _226 < _752;
    assign _754 = ~ _753;
    assign _747 = ~ _32;
    assign _746 = ~ acc;
    assign _748 = _746 & _747;
    assign vio_c = _748 & _754;
    assign _798 = vio_c ? vdd : _32;
    assign _799 = acc ? gnd : _798;
    assign _800 = man_on ? _799 : _32;
    assign _801 = clr ? vdd : _800;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _803 <= vdd;
        else
            _803 <= _801;
    end
    assign _32 = _803;
    assign _228 = _32 | _227;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _805 <= gnd;
        else
            _805 <= s;
    end
    assign _33 = _805;
    assign _134 = _35[23:23];
    assign _133 = _35[22:22];
    assign _132 = _35[21:21];
    assign _131 = _35[20:20];
    assign _130 = _35[19:19];
    assign _129 = _35[18:18];
    assign _128 = _35[17:17];
    assign _127 = _35[16:16];
    assign _126 = _35[15:15];
    assign _125 = _35[14:14];
    assign _124 = _35[13:13];
    assign _123 = _35[12:12];
    assign _122 = _35[11:11];
    assign _121 = _35[10:10];
    assign _120 = _35[9:9];
    assign _119 = _35[8:8];
    assign _118 = _35[7:7];
    assign _117 = _35[6:6];
    assign _116 = _35[5:5];
    assign _115 = _35[4:4];
    assign _114 = _35[3:3];
    assign _113 = _35[2:2];
    assign _112 = _35[1:1];
    assign _35 = pins;
    assign _111 = _35[0:0];
    assign _67 = 2'b10;
    assign _68 = _49 == _67;
    assign _69 = _51 & _68;
    assign _63 = 32'b00001111111111111111111100011111;
    assign _64 = _53 & _63;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            rxcfg_q <= _386;
        else
            if (_69)
                rxcfg_q <= _64;
    end
    assign _110 = rxcfg_q[4:0];
    always @* begin
        case (_110)
        0:
            s <= _111;
        1:
            s <= _112;
        2:
            s <= _113;
        3:
            s <= _114;
        4:
            s <= _115;
        5:
            s <= _116;
        6:
            s <= _117;
        7:
            s <= _118;
        8:
            s <= _119;
        9:
            s <= _120;
        10:
            s <= _121;
        11:
            s <= _122;
        12:
            s <= _123;
        13:
            s <= _124;
        14:
            s <= _125;
        15:
            s <= _126;
        16:
            s <= _127;
        17:
            s <= _128;
        18:
            s <= _129;
        19:
            s <= _130;
        20:
            s <= _131;
        21:
            s <= _132;
        22:
            s <= _133;
        23:
            s <= _134;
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
    assign edge_0 = s ^ _33;
    assign acc = edge_0 & _228;
    assign _807 = acc ? gnd : _806;
    assign _199 = cfg_q[10:9];
    assign _201 = _199 == _67;
    assign man_on = _80 & _201;
    assign _808 = man_on ? _807 : _36;
    assign _809 = clr ? gnd : _808;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _811 <= gnd;
        else
            _811 <= _809;
    end
    assign _36 = _811;
    assign _104 = _36 | idle_ge;
    assign _80 = en_q[3:3];
    assign v27 = _80 & _104;
    assign _865 = ~ _42;
    assign _864 = ~ _180;
    assign _866 = _864 | _865;
    assign _855 = _249 ? _718 : _725;
    assign _850 = _47 + _718;
    assign _851 = _826 ? _850 : _718;
    assign _846 = _47 + _718;
    assign _815 = man_first_proc ? b : _37;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _817 <= gnd;
        else
            _817 <= _815;
    end
    assign _37 = _817;
    assign _829 = _249 ? b : _38;
    assign _825 = b == _38;
    assign _823 = _47 == _725;
    assign _824 = ~ _823;
    assign _826 = _824 & _825;
    assign _827 = _826 ? _38 : b;
    assign _828 = _249 ? _827 : _38;
    assign _830 = stuff_out_0 ? _829 : _828;
    assign _831 = tx_run_en ? _830 : _38;
    assign _832 = clr ? _38 : _831;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _834 <= gnd;
        else
            _834 <= _832;
    end
    assign _38 = _834;
    assign _250 = ~ _38;
    assign _251 = _249 ? _250 : gnd;
    assign _40 = out_data0;
    assign _252 = stuff_out_0 ? _251 : _40;
    assign _247 = coded_0 & _180;
    assign coded_m2 = _247 & _42;
    assign b = coded_m2 ? _37 : _252;
    assign _847 = b ? _846 : _725;
    assign _249 = cfg_q[8:8];
    assign _852 = _249 ? _851 : _847;
    assign _813 = ~ _42;
    assign _812 = coded_proc & _180;
    assign man_first_proc = _812 & _813;
    assign _835 = man_first_proc ? stuff_out_0 : _41;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _837 <= gnd;
        else
            _837 <= _835;
    end
    assign _41 = _837;
    assign _189 = _42 ? _41 : stuff_due_tx;
    assign _190 = _180 ? _189 : stuff_due_tx;
    assign stuff_out_0 = coded_0 & _190;
    assign _856 = stuff_out_0 ? _855 : _852;
    assign vdd = 1'b1;
    assign gnd = 1'b0;
    assign _839 = ~ _42;
    assign _838 = coded_proc & _180;
    assign _840 = _838 ? _839 : _42;
    assign _841 = clr ? gnd : _840;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _843 <= gnd;
        else
            _843 <= _841;
    end
    assign _42 = _843;
    assign _178 = cfg_q[1:0];
    assign _180 = _178 == _67;
    assign _818 = ~ _180;
    assign _819 = _818 | _42;
    assign _44 = out_proc;
    assign _46 = out_pins1;
    assign _176 = en_q[2:2];
    assign coded_0 = _176 & _46;
    assign coded_proc = coded_0 & _44;
    assign _820 = coded_proc & _819;
    assign tx_run_en = _820 & stuff_active;
    assign _857 = tx_run_en ? _856 : _47;
    assign _171 = _61[4:4];
    assign clr = _55 & _171;
    assign _859 = clr ? _725 : _857;
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            _862 <= _725;
        else
            _862 <= _859;
    end
    assign _47 = _862;
    assign _187 = _47 == _182;
    assign _49 = wr_reg;
    assign _89 = _49 == _502;
    assign _51 = wr;
    assign _90 = _51 & _89;
    assign _87 = 24'b000000000000000000000000;
    assign _53 = wdata;
    assign _85 = _53[23:0];
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            cfg_q <= _87;
        else
            if (_90)
                cfg_q <= _85;
    end
    assign _182 = cfg_q[7:5];
    assign _184 = _182 == _725;
    assign _185 = ~ _184;
    assign _55 = set_fire;
    assign _57 = rst_n;
    assign _59 = clk;
    assign _61 = set_imm;
    assign _76 = _61[3:0];
    always @(posedge _59 or negedge _57) begin
        if (_57 == 0)
            en_q <= _506;
        else
            if (_55)
                en_q <= _76;
    end
    assign _181 = en_q[1:1];
    assign stuff_active = _181 & _185;
    assign stuff_due_tx = stuff_active & _187;
    assign v28 = stuff_due_tx & _866;
    assign vpins_0 = { _725,
                       v28,
                       v27,
                       v26,
                       v25,
                       v24 };
    assign wmask = crc_step;
    assign vpins = vpins_0;
    assign stuff_out = stuff_out_0;
    assign no_shift = no_shift_0;
    assign coded = coded_0;
    assign level = level_0;
    assign dm = _660;
    assign in_val = in_val_0;
    assign in_short = in_short_0;
    assign crc = _4;
    assign cfg_rd = cfg_rd_0;
    assign poly_rd = poly_q;
    assign rxcfg_rd = rxcfg_q;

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
    lcu_crc_rd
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

    wire [31:0] _411;
    wire [31:0] _412;
    wire [31:0] _413;
    wire [24:0] _414;
    wire _559;
    wire _6;
    wire _556;
    wire _557;
    wire exec_stalled_next;
    reg exec_stalled_q;
    wire [1:0] _677;
    wire [2:0] _675;
    wire [3:0] _653;
    wire [3:0] imem_stall_base;
    wire [3:0] _649;
    wire [3:0] imem_stall_next;
    reg [3:0] imem_stall_q;
    wire [3:0] _8;
    wire [3:0] _646;
    wire [3:0] _644;
    wire [3:0] _642;
    wire [3:0] _640;
    wire [3:0] _637;
    wire [3:0] _635;
    wire [3:0] _634;
    reg [3:0] _638;
    wire [3:0] _632;
    wire [3:0] _633;
    wire [3:0] _639;
    wire [3:0] _641;
    wire [3:0] _643;
    wire _630;
    wire [3:0] _645;
    wire [3:0] stall_code;
    wire [3:0] stall_reason_now;
    wire [3:0] _664;
    wire [3:0] latch_stall_next;
    reg [3:0] latch_stall_q;
    wire [3:0] _9;
    wire _672;
    wire _673;
    wire [3:0] stall_reason;
    wire [31:0] dbg_cnt_0;
    wire _950;
    wire illegal_0;
    wire _952;
    wire rxstall_0;
    wire out_empty_stall;
    wire txstall_0;
    wire [31:0] rx_push_data_0;
    wire rx_push_0;
    wire _958;
    wire _959;
    wire tx_pop_0;
    wire _990;
    wire _991;
    wire [2:0] _986;
    wire _987;
    wire _988;
    wire [2:0] _983;
    wire _984;
    wire _985;
    wire [2:0] _980;
    wire _981;
    wire _982;
    wire [2:0] _977;
    wire _978;
    wire _979;
    wire [2:0] _974;
    wire _975;
    wire _976;
    wire [2:0] _971;
    wire _972;
    wire _973;
    wire [2:0] _968;
    wire _969;
    wire [1:0] _963;
    wire _964;
    wire wait_done;
    wire _965;
    wire wait_irq_clr;
    wire irq_clr_now;
    wire _967;
    wire _970;
    wire [7:0] irq_clr_out;
    wire _1017;
    wire _1018;
    wire _1014;
    wire _1015;
    wire _1011;
    wire _1012;
    wire _1008;
    wire _1009;
    wire _1005;
    wire _1006;
    wire _1002;
    wire _1003;
    wire _999;
    wire _1000;
    wire _996;
    wire _993;
    wire irq_set_now;
    wire _997;
    wire [7:0] irq_set_out;
    wire [31:0] _1330;
    wire _1186;
    wire [1:0] _1187;
    wire [3:0] _1188;
    wire [7:0] _1189;
    wire [15:0] _1190;
    wire [31:0] _1191;
    wire [31:0] _1192;
    wire [31:0] dir_eff_val;
    wire [31:0] _1331;
    wire [31:0] ss_dir_val;
    wire [31:0] dir_val_out;
    wire _1333;
    wire [1:0] _1334;
    wire [3:0] _1335;
    wire [7:0] _1336;
    wire [15:0] _1337;
    wire [31:0] _1338;
    wire [31:0] _1339;
    wire [31:0] dir_eff_mask;
    wire [31:0] ss_dir_mask;
    wire [31:0] dir_mask_out;
    wire [31:0] _1384;
    wire [31:0] _1369;
    wire [1:0] _1193;
    wire [3:0] _1194;
    wire [7:0] _1195;
    wire [15:0] _1196;
    wire [31:0] _1197;
    wire [31:0] dir_new_val;
    wire _1357;
    wire [1:0] _1358;
    wire [3:0] _1359;
    wire [7:0] _1360;
    wire [15:0] _1361;
    wire [31:0] _1362;
    wire [31:0] _1363;
    wire [31:0] _1355;
    wire [15:0] _1228;
    wire [15:0] _1227;
    wire [31:0] _1229;
    wire [7:0] _1224;
    wire [23:0] _1223;
    wire [31:0] _1225;
    wire [3:0] _1220;
    wire [27:0] _1219;
    wire [31:0] _1221;
    wire [1:0] _1216;
    wire [29:0] _1215;
    wire [31:0] _1217;
    wire _1212;
    wire [30:0] _1211;
    wire [31:0] _1213;
    wire _1348;
    wire _25;
    wire [30:0] _1208;
    wire [31:0] _1209;
    wire [31:0] _1206;
    wire [31:0] _1207;
    wire _1349;
    wire _26;
    wire [31:0] pin_data;
    wire _1205;
    wire [31:0] _1214;
    wire _1204;
    wire [31:0] _1218;
    wire _1203;
    wire [31:0] _1222;
    wire _1202;
    wire [31:0] _1226;
    wire _1201;
    wire [31:0] _1230;
    wire [31:0] pin_val;
    wire [31:0] _1356;
    wire [31:0] _1364;
    wire [1:0] _1350;
    wire [3:0] _1351;
    wire [7:0] _1352;
    wire [15:0] _1353;
    wire [31:0] _1354;
    wire [31:0] lvl_new_val;
    wire [31:0] _1366;
    wire [31:0] _1367;
    wire [31:0] _1368;
    reg [31:0] sticky_val_q;
    wire [31:0] _27;
    wire _1373;
    wire _1374;
    wire [1:0] _1375;
    wire [3:0] _1376;
    wire [7:0] _1377;
    wire [15:0] _1378;
    wire [31:0] _1379;
    wire [31:0] _1380;
    wire [31:0] lvl_eff_val;
    wire [31:0] _1385;
    wire [31:0] _1371;
    wire [15:0] _1046;
    wire [15:0] _1045;
    wire [31:0] _1047;
    wire [7:0] _1042;
    wire [23:0] _1041;
    wire [31:0] _1043;
    wire [3:0] _1038;
    wire [27:0] _1037;
    wire [31:0] _1039;
    wire [1:0] _1034;
    wire [29:0] _1033;
    wire [31:0] _1035;
    wire _1030;
    wire [30:0] _1029;
    wire [31:0] _1031;
    wire [4:0] _1027;
    wire [26:0] _1026;
    wire [31:0] _1028;
    wire _1025;
    wire [31:0] _1032;
    wire _1024;
    wire [31:0] _1036;
    wire _1023;
    wire [31:0] _1040;
    wire _1022;
    wire [31:0] _1044;
    wire _1021;
    wire [31:0] _1048;
    wire [31:0] ss_val;
    wire [31:0] ss_lvl_val;
    wire [31:0] lvl_val_out;
    wire [1:0] _1340;
    wire [3:0] _1341;
    wire [7:0] _1342;
    wire [15:0] _1343;
    wire [31:0] _1344;
    wire [31:0] dir_new_mask;
    wire [31:0] _1387;
    wire [31:0] _29;
    wire [15:0] _1323;
    wire [15:0] _1322;
    wire [31:0] _1324;
    wire [7:0] _1319;
    wire [23:0] _1318;
    wire [31:0] _1320;
    wire [3:0] _1315;
    wire [27:0] _1314;
    wire [31:0] _1316;
    wire [1:0] _1311;
    wire [29:0] _1310;
    wire [31:0] _1312;
    wire _1307;
    wire [30:0] _1306;
    wire [31:0] _1308;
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
    wire [5:0] _1251;
    wire _1252;
    wire [5:0] _1249;
    wire _1250;
    wire [5:0] _1247;
    wire _1248;
    wire [5:0] _1245;
    wire _1246;
    wire [5:0] _1243;
    wire _1244;
    wire [2:0] _1239;
    wire [5:0] _1240;
    wire [5:0] _1237;
    wire [5:0] _1241;
    wire [5:0] _1236;
    wire _1242;
    wire [31:0] _1305;
    wire _1235;
    wire [31:0] _1309;
    wire _1234;
    wire [31:0] _1313;
    wire _1233;
    wire [31:0] _1317;
    wire _1232;
    wire [31:0] _1321;
    wire [4:0] _1199;
    wire set_write;
    wire [4:0] _1200;
    wire _1231;
    wire [31:0] pin_mask;
    wire [31:0] _1393;
    wire [1:0] _1388;
    wire [3:0] _1389;
    wire [7:0] _1390;
    wire [15:0] _1391;
    wire [31:0] _1392;
    wire [31:0] lvl_new_mask;
    wire [31:0] _1395;
    wire [31:0] _1396;
    wire [31:0] _1397;
    reg [31:0] sticky_mask_q;
    wire [31:0] _30;
    wire _1400;
    wire _1401;
    reg sticky_isdir_q;
    wire _31;
    wire _1412;
    wire _1184;
    wire _1185;
    wire _1413;
    wire [1:0] _1414;
    wire [3:0] _1415;
    wire [7:0] _1416;
    wire [15:0] _1417;
    wire [31:0] _1418;
    wire [31:0] _1419;
    wire _1180;
    wire set_dirs;
    wire _1177;
    wire out_dirs;
    wire dir_write_now;
    wire _1173;
    wire set_pins;
    wire _1169;
    wire mov_pins;
    wire _1166;
    wire out_pins;
    wire _1171;
    wire lvl_write_now;
    wire write_any;
    wire [31:0] lvl_eff_mask;
    wire _1158;
    wire [1:0] _1159;
    wire [3:0] _1160;
    wire [7:0] _1161;
    wire [15:0] _1162;
    wire [31:0] _1163;
    wire [31:0] _1382;
    wire _1149;
    wire _1404;
    wire latch_ss_next;
    reg latch_ss_q;
    wire _32;
    wire _1144;
    wire _1408;
    wire imem_ss_next;
    reg imem_ss_q;
    wire _33;
    wire imem_ss_base;
    wire ss_flag;
    wire _1147;
    wire _1148;
    wire ss_apply;
    wire [1:0] _1151;
    wire [3:0] _1152;
    wire [7:0] _1153;
    wire [15:0] _1154;
    wire [31:0] _1155;
    wire [15:0] _1141;
    wire [15:0] _1140;
    wire [31:0] _1142;
    wire [7:0] _1137;
    wire [23:0] _1136;
    wire [31:0] _1138;
    wire [3:0] _1133;
    wire [27:0] _1132;
    wire [31:0] _1134;
    wire [1:0] _1129;
    wire [29:0] _1128;
    wire [31:0] _1130;
    wire _1125;
    wire [30:0] _1124;
    wire [31:0] _1126;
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
    wire _1070;
    wire _1068;
    wire _1066;
    wire _1064;
    wire _1062;
    wire [4:0] _1057;
    wire [5:0] _1058;
    wire [5:0] _1056;
    wire [5:0] ss_nbits;
    wire _1060;
    wire [31:0] _1123;
    wire _1053;
    wire [31:0] _1127;
    wire _1052;
    wire [31:0] _1131;
    wire _1051;
    wire [31:0] _1135;
    wire _1050;
    wire [31:0] _1139;
    wire [4:0] _1020;
    wire _1049;
    wire [31:0] _1143;
    wire [31:0] ss_mask;
    wire [31:0] ss_lvl_mask;
    wire [31:0] lvl_mask_out;
    wire [4:0] _1434;
    wire [4:0] _1432;
    wire [4:0] _1431;
    wire [4:0] _1433;
    wire [4:0] pc_target;
    wire [4:0] _1428;
    wire [4:0] _1426;
    wire [4:0] _1427;
    wire [4:0] _1424;
    wire _1425;
    wire [4:0] pc_adv;
    wire [4:0] _35;
    wire _1422;
    wire imem_done;
    wire [4:0] _1430;
    wire _621;
    wire mov_pc;
    wire _613;
    wire out_pc;
    wire _609;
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
    wire [4:0] _575;
    reg _608;
    wire _573;
    wire _574;
    wire _572;
    wire _571;
    wire _569;
    wire _568;
    reg jmp_cond_val;
    wire _564;
    wire _113;
    wire _114;
    wire _124;
    wire _127;
    wire _1440;
    wire latch_forced_next;
    reg latch_forced_q;
    wire _36;
    wire _1444;
    wire _655;
    wire clr_latch_scope;
    wire latch_irqw_next;
    reg latch_irqw_q;
    wire _37;
    reg page_prev_q;
    wire _38;
    wire _40;
    wire page_chg;
    wire _549;
    wire [4:0] _1464;
    wire [4:0] _1459;
    wire exec_form;
    wire [4:0] _1461;
    wire _1456;
    wire _1454;
    wire complete;
    wire _1457;
    wire [4:0] _1462;
    wire _1452;
    wire _1450;
    wire _1451;
    wire dec_now;
    wire [4:0] delay_next;
    wire [4:0] _1467;
    reg [4:0] delay_q;
    wire [4:0] _41;
    wire delay_zero;
    wire _129;
    wire _130;
    wire attempt_imem;
    wire _1471;
    wire _43;
    wire pc_write_latch;
    wire _625;
    wire imem_clr;
    wire imem_irqw_next;
    reg imem_irqw_q;
    wire _44;
    wire imem_irqw_base;
    wire irq_state;
    wire _552;
    wire _553;
    wire _546;
    wire _543;
    wire _544;
    wire _541;
    wire _540;
    wire _542;
    wire irq_set_form;
    wire irqw_form;
    wire irq_stall;
    wire _535;
    wire _532;
    wire _531;
    wire _530;
    wire _529;
    wire _528;
    wire _527;
    wire _526;
    wire [7:0] _46;
    wire _525;
    wire [1:0] _48;
    wire [1:0] _521;
    wire [1:0] _522;
    wire _520;
    wire [2:0] _523;
    wire [2:0] _519;
    wire _518;
    wire [2:0] flag_idx;
    reg flag_val;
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
    wire _487;
    wire _486;
    wire _485;
    reg _517;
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
    wire _459;
    wire _458;
    wire _457;
    wire _456;
    wire _455;
    wire _454;
    wire _453;
    wire _452;
    wire [4:0] _451;
    reg _484;
    wire [1:0] _450;
    reg wait_bit;
    wire wait_cond;
    wire _537;
    wire _448;
    wire _447;
    wire _449;
    wire wait_stall;
    wire _440;
    wire pull_stall;
    wire _425;
    wire push_stall;
    wire _443;
    wire _444;
    wire _445;
    wire _446;
    wire _539;
    wire stall;
    wire _561;
    wire latch_done;
    wire _1514;
    wire _657;
    wire _171;
    wire _148;
    wire _135;
    wire [2:0] _134;
    wire [15:0] _1512;
    wire [15:0] _50;
    wire [15:0] _1507;
    wire [31:0] _372;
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
    wire _339;
    wire _338;
    wire [31:0] _370;
    wire [15:0] _334;
    wire [31:0] _335;
    wire [23:0] _330;
    wire [7:0] _329;
    wire [31:0] _331;
    wire [27:0] _326;
    wire [31:0] _327;
    wire [29:0] _322;
    wire [31:0] _323;
    wire [30:0] _318;
    wire [31:0] _319;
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
    wire _285;
    wire _284;
    wire _283;
    wire [31:0] _315;
    wire [31:0] _52;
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
    wire _748;
    wire _747;
    wire _746;
    wire _745;
    wire _744;
    wire _743;
    wire _742;
    wire _741;
    wire _740;
    wire _739;
    wire [31:0] _771;
    wire [31:0] _738;
    wire _280;
    wire _278;
    wire _276;
    wire _274;
    wire _272;
    wire _270;
    wire _268;
    wire _266;
    wire _264;
    wire _262;
    wire _260;
    wire _258;
    wire _256;
    wire _254;
    wire _252;
    wire _250;
    wire _248;
    wire _246;
    wire _244;
    wire _242;
    wire _240;
    wire _238;
    wire _236;
    wire _234;
    wire _232;
    wire _230;
    wire _228;
    wire _226;
    wire _224;
    wire _222;
    wire _220;
    wire _218;
    wire [31:0] _281;
    wire [31:0] _1475;
    wire [31:0] _53;
    reg [31:0] _216;
    wire [31:0] in_data;
    wire [31:0] _898;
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
    wire _846;
    wire _845;
    wire _844;
    wire _843;
    wire _842;
    wire [31:0] _874;
    wire [15:0] _838;
    wire [31:0] _839;
    wire [23:0] _834;
    wire [31:0] _835;
    wire [27:0] _830;
    wire [31:0] _831;
    wire [29:0] _826;
    wire [31:0] _827;
    wire [30:0] _822;
    wire [31:0] _823;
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
    wire _791;
    wire _790;
    wire _789;
    wire _788;
    wire _787;
    wire [31:0] _819;
    wire [31:0] _786;
    wire [31:0] _820;
    wire _785;
    wire [31:0] _824;
    wire _784;
    wire [31:0] _828;
    wire _783;
    wire [31:0] _832;
    wire _782;
    wire [31:0] _836;
    wire [4:0] _780;
    wire _781;
    wire [31:0] _840;
    wire [5:0] _778;
    wire _779;
    wire [31:0] _841;
    wire _776;
    wire _775;
    wire shift_a_left;
    wire [31:0] osr_shifted;
    wire [31:0] shift_a_out;
    wire [31:0] isr_new_in;
    wire [31:0] _900;
    wire _895;
    wire [31:0] _901;
    wire [31:0] _902;
    wire [31:0] isr_next;
    wire [31:0] _905;
    reg [31:0] isr_q;
    wire [31:0] _54;
    wire [3:0] _56;
    wire _730;
    wire [3:0] _728;
    wire [3:0] _58;
    wire _729;
    wire [31:0] _60;
    wire _727;
    wire status_bit;
    wire [1:0] _732;
    wire [3:0] _733;
    wire [7:0] _734;
    wire [15:0] _735;
    wire [31:0] _736;
    wire [31:0] _1476;
    wire [31:0] _61;
    wire [31:0] _925;
    wire [31:0] _926;
    wire _918;
    wire set_y;
    wire [31:0] _922;
    wire _915;
    wire out_y;
    wire [31:0] _923;
    wire _912;
    wire mov_y;
    wire [31:0] _924;
    wire _909;
    wire y_dec;
    wire [31:0] y_next;
    reg [31:0] y_q;
    wire [31:0] _62;
    wire [31:0] _946;
    wire [31:0] _921;
    wire _940;
    wire set_x;
    wire [31:0] _942;
    wire _937;
    wire out_x;
    wire [31:0] _943;
    wire _934;
    wire mov_x;
    wire [31:0] _944;
    wire [2:0] _566;
    wire _931;
    wire x_dec;
    wire [31:0] x_next;
    reg [31:0] x_q;
    wire [31:0] _63;
    wire [15:0] _212;
    wire [15:0] _211;
    wire [31:0] _213;
    wire [23:0] _208;
    wire [7:0] _207;
    wire [31:0] _209;
    wire [27:0] _204;
    wire [3:0] _203;
    wire [31:0] _205;
    wire [29:0] _200;
    wire [1:0] _199;
    wire [31:0] _201;
    wire [30:0] _196;
    wire _195;
    wire [31:0] _197;
    wire [23:0] _193;
    wire [7:0] _1477;
    wire [7:0] _64;
    wire [31:0] in_sel_0;
    wire _192;
    wire [31:0] _198;
    wire _191;
    wire [31:0] _202;
    wire _190;
    wire [31:0] _206;
    wire _189;
    wire [31:0] _210;
    wire [4:0] _187;
    wire _188;
    wire [31:0] _214;
    wire [2:0] _726;
    reg [31:0] mov_src_val;
    wire [1:0] _725;
    reg [31:0] mov_data;
    wire [31:0] _773;
    wire [31:0] _774;
    wire [31:0] _876;
    wire _694;
    wire [5:0] _688;
    wire [6:0] _685;
    wire [6:0] _683;
    wire [5:0] _1485;
    wire _722;
    wire _717;
    wire _711;
    wire _708;
    wire _709;
    wire _705;
    wire _706;
    wire _703;
    wire _66;
    reg step_q;
    wire _68;
    wire [7:0] _70;
    wire [15:0] _72;
    wire [25:0] _116;
    wire _117;
    wire _74;
    wire tick;
    wire _76;
    wire tick_en;
    wire _702;
    wire _704;
    wire _707;
    wire _710;
    wire _712;
    wire _718;
    wire tx_pop_refill;
    wire _720;
    wire mov_osr;
    wire _441;
    wire _714;
    wire _713;
    wire pull_nb_empty;
    wire _699;
    wire _434;
    wire _433;
    wire _435;
    wire _431;
    wire _432;
    wire _436;
    wire pull_noop;
    wire _438;
    wire _428;
    wire _427;
    wire _429;
    wire pull_try;
    wire pull_data;
    wire pull_clr;
    wire _78;
    wire _696;
    wire _1478;
    wire _79;
    wire _169;
    wire [5:0] _162;
    wire [4:0] _159;
    wire _161;
    wire [5:0] _164;
    wire _165;
    wire _166;
    wire autopull_hit;
    wire _168;
    wire out_hit;
    wire out_refill_stall;
    wire _1479;
    wire _1480;
    wire _1481;
    wire [5:0] _1483;
    wire [5:0] osr_cnt_next;
    wire [5:0] _1488;
    reg [5:0] osr_cnt_q;
    wire [5:0] _80;
    wire [6:0] _682;
    wire [6:0] _684;
    wire _686;
    wire _687;
    wire [5:0] osr_cnt_after;
    wire _691;
    wire _692;
    wire _158;
    wire _408;
    wire [5:0] _392;
    wire [6:0] _387;
    wire vdd;
    wire _896;
    wire in_shift;
    wire [5:0] _1493;
    wire _892;
    wire push_fire;
    wire _424;
    wire _889;
    wire [5:0] _398;
    wire [4:0] _395;
    wire _397;
    wire [5:0] _400;
    wire _420;
    wire _418;
    wire _419;
    wire push_noop;
    wire _422;
    wire _416;
    wire _415;
    wire _417;
    wire push_try;
    wire _890;
    wire push_drop;
    wire push_clr;
    wire _82;
    wire _887;
    wire _886;
    wire in_push;
    wire _1492;
    wire [5:0] _1495;
    wire _884;
    wire out_isr;
    wire [5:0] _1496;
    wire _881;
    wire mov_isr;
    wire [5:0] isr_cnt_next;
    wire [5:0] _1500;
    reg [5:0] isr_cnt_q;
    wire [5:0] _83;
    wire gnd;
    wire [6:0] _386;
    wire [6:0] _388;
    wire _390;
    wire _391;
    wire [5:0] isr_cnt_new;
    wire _401;
    wire _402;
    wire _385;
    wire in_thr_hit;
    wire _383;
    wire in_now;
    wire _404;
    wire in_stall;
    wire _406;
    wire _1504;
    wire _84;
    wire lcu_short;
    wire _381;
    wire [2:0] _186;
    wire _378;
    wire _375;
    wire _376;
    wire in_lcu;
    wire _382;
    wire in_fire;
    wire _374;
    wire [31:0] _86;
    wire [4:0] _173;
    wire _156;
    wire [2:0] _150;
    wire _152;
    wire _153;
    wire out_pins1;
    wire [4:0] _146;
    wire [2:0] _142;
    wire _144;
    wire _140;
    wire _139;
    wire _141;
    wire set_lcu_fire;
    wire [31:0] _88;
    wire [31:0] _90;
    wire [1:0] _92;
    wire _94;
    wire _96;
    wire _98;
    wire [204:0] _410;
    wire _1505;
    wire _99;
    wire _679;
    wire out_shift;
    wire _681;
    wire _693;
    wire out_refill_after;
    wire _698;
    wire _701;
    wire _724;
    wire [31:0] osr_next;
    reg [31:0] osr_q;
    wire [31:0] _100;
    wire [31:0] _316;
    wire _185;
    wire [31:0] _320;
    wire _184;
    wire [31:0] _324;
    wire _183;
    wire [31:0] _328;
    wire _182;
    wire [31:0] _332;
    wire [4:0] _180;
    wire _181;
    wire [31:0] _336;
    wire [5:0] _154;
    wire [5:0] _177;
    wire _179;
    wire [31:0] _337;
    wire _175;
    wire [31:0] shift_b_out;
    wire [31:0] _102;
    wire _174;
    wire [31:0] out_data;
    wire [15:0] _1506;
    wire [2:0] _619;
    wire _660;
    wire _617;
    wire _616;
    wire _618;
    wire mov_exec;
    wire [15:0] exec_lo16;
    wire [15:0] _1509;
    wire [15:0] latch_instr_next;
    reg [15:0] latch_instr_q;
    wire [15:0] _103;
    wire [15:0] _105;
    wire [15:0] word;
    wire [27:0] _137;
    wire ok;
    wire _147;
    wire _149;
    wire out_run;
    wire out_exec;
    wire exec_set;
    wire _1515;
    wire _107;
    wire _1516;
    wire _109;
    wire latch_valid_next;
    reg latch_valid_q;
    wire _110;
    wire forced_act;
    wire attempt_latch;
    wire attempt;
    wire _563;
    wire _565;
    wire jmp_taken;
    wire _615;
    wire pc_write_now;
    wire [4:0] pc_next;
    reg [4:0] pc_q;
    assign _411 = _410[204:173];
    assign _412 = _410[172:141];
    assign _413 = _410[140:109];
    assign _414 = _116[25:1];
    assign _559 = 1'b0;
    assign _6 = exec_stalled_q;
    assign _556 = forced_act ? stall : _6;
    assign _557 = _109 ? gnd : _556;
    assign exec_stalled_next = _107 ? gnd : _557;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            exec_stalled_q <= gnd;
        else
            exec_stalled_q <= exec_stalled_next;
    end
    assign _677 = 2'b00;
    assign _675 = 3'b000;
    assign _653 = 4'b0000;
    assign imem_stall_base = page_chg ? _653 : _8;
    assign _649 = attempt_imem ? stall_reason_now : imem_stall_base;
    assign imem_stall_next = imem_clr ? _653 : _649;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            imem_stall_q <= _653;
        else
            imem_stall_q <= imem_stall_next;
    end
    assign _8 = imem_stall_q;
    assign _646 = 4'b1000;
    assign _644 = 4'b0010;
    assign _642 = 4'b0001;
    assign _640 = 4'b0011;
    assign _637 = 4'b0110;
    assign _635 = 4'b0101;
    assign _634 = 4'b0100;
    always @* begin
        case (_450)
        0:
            _638 <= _634;
        1:
            _638 <= _635;
        2:
            _638 <= _637;
        default:
            _638 <= _637;
        endcase
    end
    assign _632 = 4'b0111;
    assign _633 = irq_stall ? _632 : _653;
    assign _639 = wait_stall ? _638 : _633;
    assign _641 = out_hit ? _640 : _639;
    assign _643 = pull_stall ? _642 : _641;
    assign _630 = push_stall | in_stall;
    assign _645 = _630 ? _644 : _643;
    assign stall_code = lcu_short ? _646 : _645;
    assign stall_reason_now = stall ? stall_code : _653;
    assign _664 = attempt_latch ? stall_reason_now : _9;
    assign latch_stall_next = clr_latch_scope ? _653 : _664;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            latch_stall_q <= _653;
        else
            latch_stall_q <= latch_stall_next;
    end
    assign _9 = latch_stall_q;
    assign _672 = _9 == _653;
    assign _673 = ~ _672;
    assign stall_reason = _673 ? _9 : _8;
    assign dbg_cnt_0 = { _653,
                         stall_reason,
                         _675,
                         _41,
                         _677,
                         _80,
                         _677,
                         _83 };
    assign _950 = ~ ok;
    assign illegal_0 = attempt & _950;
    assign _952 = push_stall | push_drop;
    assign rxstall_0 = _952 | in_stall;
    assign out_empty_stall = out_hit & _78;
    assign txstall_0 = pull_stall | out_empty_stall;
    assign rx_push_data_0 = in_push ? isr_new_in : _54;
    assign rx_push_0 = push_fire | in_push;
    assign _958 = pull_data | out_refill_stall;
    assign _959 = _958 | out_refill_after;
    assign tx_pop_0 = _959 | tx_pop_refill;
    assign _990 = flag_idx == _675;
    assign _991 = _967 & _990;
    assign _986 = 3'b001;
    assign _987 = flag_idx == _986;
    assign _988 = _967 & _987;
    assign _983 = 3'b010;
    assign _984 = flag_idx == _983;
    assign _985 = _967 & _984;
    assign _980 = 3'b011;
    assign _981 = flag_idx == _980;
    assign _982 = _967 & _981;
    assign _977 = 3'b100;
    assign _978 = flag_idx == _977;
    assign _979 = _967 & _978;
    assign _974 = 3'b101;
    assign _975 = flag_idx == _974;
    assign _976 = _967 & _975;
    assign _971 = 3'b110;
    assign _972 = flag_idx == _971;
    assign _973 = _967 & _972;
    assign _968 = 3'b111;
    assign _969 = flag_idx == _968;
    assign _963 = 2'b10;
    assign _964 = _450 == _963;
    assign wait_done = _449 & wait_cond;
    assign _965 = wait_done & _964;
    assign wait_irq_clr = _965 & _535;
    assign irq_clr_now = _542 & _543;
    assign _967 = irq_clr_now | wait_irq_clr;
    assign _970 = _967 & _969;
    assign irq_clr_out = { _970,
                           _973,
                           _976,
                           _979,
                           _982,
                           _985,
                           _988,
                           _991 };
    assign _1017 = flag_idx == _675;
    assign _1018 = irq_set_now & _1017;
    assign _1014 = flag_idx == _986;
    assign _1015 = irq_set_now & _1014;
    assign _1011 = flag_idx == _983;
    assign _1012 = irq_set_now & _1011;
    assign _1008 = flag_idx == _980;
    assign _1009 = irq_set_now & _1008;
    assign _1005 = flag_idx == _977;
    assign _1006 = irq_set_now & _1005;
    assign _1002 = flag_idx == _974;
    assign _1003 = irq_set_now & _1002;
    assign _999 = flag_idx == _971;
    assign _1000 = irq_set_now & _999;
    assign _996 = flag_idx == _968;
    assign _993 = ~ irq_state;
    assign irq_set_now = irq_set_form & _993;
    assign _997 = irq_set_now & _996;
    assign irq_set_out = { _997,
                           _1000,
                           _1003,
                           _1006,
                           _1009,
                           _1012,
                           _1015,
                           _1018 };
    assign _1330 = ~ ss_dir_mask;
    assign _1186 = _1185 & _31;
    assign _1187 = { _1186,
                     _1186 };
    assign _1188 = { _1187,
                     _1187 };
    assign _1189 = { _1188,
                     _1188 };
    assign _1190 = { _1189,
                     _1189 };
    assign _1191 = { _1190,
                     _1190 };
    assign _1192 = _1191 & _27;
    assign dir_eff_val = write_any ? dir_new_val : _1192;
    assign _1331 = dir_eff_val & _1330;
    assign ss_dir_val = ss_val & _1163;
    assign dir_val_out = ss_dir_val | _1331;
    assign _1333 = _1185 & _31;
    assign _1334 = { _1333,
                     _1333 };
    assign _1335 = { _1334,
                     _1334 };
    assign _1336 = { _1335,
                     _1335 };
    assign _1337 = { _1336,
                     _1336 };
    assign _1338 = { _1337,
                     _1337 };
    assign _1339 = _1338 & _30;
    assign dir_eff_mask = write_any ? dir_new_mask : _1339;
    assign ss_dir_mask = ss_mask & _1163;
    assign dir_mask_out = ss_dir_mask | dir_eff_mask;
    assign _1384 = ~ ss_lvl_mask;
    assign _1369 = 32'b00000000000000000000000000000000;
    assign _1193 = { dir_write_now,
                     dir_write_now };
    assign _1194 = { _1193,
                     _1193 };
    assign _1195 = { _1194,
                     _1194 };
    assign _1196 = { _1195,
                     _1195 };
    assign _1197 = { _1196,
                     _1196 };
    assign dir_new_val = _1197 & pin_val;
    assign _1357 = ~ _25;
    assign _1358 = { _1357,
                     _1357 };
    assign _1359 = { _1358,
                     _1358 };
    assign _1360 = { _1359,
                     _1359 };
    assign _1361 = { _1360,
                     _1360 };
    assign _1362 = { _1361,
                     _1361 };
    assign _1363 = _29 & _1362;
    assign _1355 = ~ _29;
    assign _1228 = _1226[31:16];
    assign _1227 = _1226[15:0];
    assign _1229 = { _1227,
                     _1228 };
    assign _1224 = _1222[31:24];
    assign _1223 = _1222[23:0];
    assign _1225 = { _1223,
                     _1224 };
    assign _1220 = _1218[31:28];
    assign _1219 = _1218[27:0];
    assign _1221 = { _1219,
                     _1220 };
    assign _1216 = _1214[31:30];
    assign _1215 = _1214[29:0];
    assign _1217 = { _1215,
                     _1216 };
    assign _1212 = pin_data[31:31];
    assign _1211 = pin_data[30:0];
    assign _1213 = { _1211,
                     _1212 };
    assign _1348 = _410[11:11];
    assign _25 = _1348;
    assign _1208 = 31'b0000000000000000000000000000000;
    assign _1209 = { _1208,
                     _25 };
    assign _1206 = set_write ? _921 : out_data;
    assign _1207 = mov_pins ? mov_data : _1206;
    assign _1349 = _410[10:10];
    assign _26 = _1349;
    assign pin_data = _26 ? _1209 : _1207;
    assign _1205 = _1200[0:0];
    assign _1214 = _1205 ? _1213 : pin_data;
    assign _1204 = _1200[1:1];
    assign _1218 = _1204 ? _1217 : _1214;
    assign _1203 = _1200[2:2];
    assign _1222 = _1203 ? _1221 : _1218;
    assign _1202 = _1200[3:3];
    assign _1226 = _1202 ? _1225 : _1222;
    assign _1201 = _1200[4:4];
    assign _1230 = _1201 ? _1229 : _1226;
    assign pin_val = _1230 & pin_mask;
    assign _1356 = pin_val & _1355;
    assign _1364 = _1356 | _1363;
    assign _1350 = { lvl_write_now,
                     lvl_write_now };
    assign _1351 = { _1350,
                     _1350 };
    assign _1352 = { _1351,
                     _1351 };
    assign _1353 = { _1352,
                     _1352 };
    assign _1354 = { _1353,
                     _1353 };
    assign lvl_new_val = _1354 & _1364;
    assign _1366 = dir_write_now ? dir_new_val : lvl_new_val;
    assign _1367 = write_any ? _1366 : _27;
    assign _1368 = _107 ? _1369 : _1367;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            sticky_val_q <= _1369;
        else
            sticky_val_q <= _1368;
    end
    assign _27 = sticky_val_q;
    assign _1373 = ~ _31;
    assign _1374 = _1185 & _1373;
    assign _1375 = { _1374,
                     _1374 };
    assign _1376 = { _1375,
                     _1375 };
    assign _1377 = { _1376,
                     _1376 };
    assign _1378 = { _1377,
                     _1377 };
    assign _1379 = { _1378,
                     _1378 };
    assign _1380 = _1379 & _27;
    assign lvl_eff_val = write_any ? lvl_new_val : _1380;
    assign _1385 = lvl_eff_val & _1384;
    assign _1371 = ~ _1163;
    assign _1046 = _1044[31:16];
    assign _1045 = _1044[15:0];
    assign _1047 = { _1045,
                     _1046 };
    assign _1042 = _1040[31:24];
    assign _1041 = _1040[23:0];
    assign _1043 = { _1041,
                     _1042 };
    assign _1038 = _1036[31:28];
    assign _1037 = _1036[27:0];
    assign _1039 = { _1037,
                     _1038 };
    assign _1034 = _1032[31:30];
    assign _1033 = _1032[29:0];
    assign _1035 = { _1033,
                     _1034 };
    assign _1030 = _1028[31:31];
    assign _1029 = _1028[30:0];
    assign _1031 = { _1029,
                     _1030 };
    assign _1027 = _137[16:12];
    assign _1026 = 27'b000000000000000000000000000;
    assign _1028 = { _1026,
                     _1027 };
    assign _1025 = _1020[0:0];
    assign _1032 = _1025 ? _1031 : _1028;
    assign _1024 = _1020[1:1];
    assign _1036 = _1024 ? _1035 : _1032;
    assign _1023 = _1020[2:2];
    assign _1040 = _1023 ? _1039 : _1036;
    assign _1022 = _1020[3:3];
    assign _1044 = _1022 ? _1043 : _1040;
    assign _1021 = _1020[4:4];
    assign _1048 = _1021 ? _1047 : _1044;
    assign ss_val = _1048 & ss_mask;
    assign ss_lvl_val = ss_val & _1371;
    assign lvl_val_out = ss_lvl_val | _1385;
    assign _1340 = { dir_write_now,
                     dir_write_now };
    assign _1341 = { _1340,
                     _1340 };
    assign _1342 = { _1341,
                     _1341 };
    assign _1343 = { _1342,
                     _1342 };
    assign _1344 = { _1343,
                     _1343 };
    assign dir_new_mask = _1344 & pin_mask;
    assign _1387 = _410[43:12];
    assign _29 = _1387;
    assign _1323 = _1321[31:16];
    assign _1322 = _1321[15:0];
    assign _1324 = { _1322,
                     _1323 };
    assign _1319 = _1317[31:24];
    assign _1318 = _1317[23:0];
    assign _1320 = { _1318,
                     _1319 };
    assign _1315 = _1313[31:28];
    assign _1314 = _1313[27:0];
    assign _1316 = { _1314,
                     _1315 };
    assign _1311 = _1309[31:30];
    assign _1310 = _1309[29:0];
    assign _1312 = { _1310,
                     _1311 };
    assign _1307 = _1305[31:31];
    assign _1306 = _1305[30:0];
    assign _1308 = { _1306,
                     _1307 };
    assign _1303 = 6'b000000;
    assign _1304 = _1303 < _1241;
    assign _1301 = 6'b000001;
    assign _1302 = _1301 < _1241;
    assign _1299 = 6'b000010;
    assign _1300 = _1299 < _1241;
    assign _1297 = 6'b000011;
    assign _1298 = _1297 < _1241;
    assign _1295 = 6'b000100;
    assign _1296 = _1295 < _1241;
    assign _1293 = 6'b000101;
    assign _1294 = _1293 < _1241;
    assign _1291 = 6'b000110;
    assign _1292 = _1291 < _1241;
    assign _1289 = 6'b000111;
    assign _1290 = _1289 < _1241;
    assign _1287 = 6'b001000;
    assign _1288 = _1287 < _1241;
    assign _1285 = 6'b001001;
    assign _1286 = _1285 < _1241;
    assign _1283 = 6'b001010;
    assign _1284 = _1283 < _1241;
    assign _1281 = 6'b001011;
    assign _1282 = _1281 < _1241;
    assign _1279 = 6'b001100;
    assign _1280 = _1279 < _1241;
    assign _1277 = 6'b001101;
    assign _1278 = _1277 < _1241;
    assign _1275 = 6'b001110;
    assign _1276 = _1275 < _1241;
    assign _1273 = 6'b001111;
    assign _1274 = _1273 < _1241;
    assign _1271 = 6'b010000;
    assign _1272 = _1271 < _1241;
    assign _1269 = 6'b010001;
    assign _1270 = _1269 < _1241;
    assign _1267 = 6'b010010;
    assign _1268 = _1267 < _1241;
    assign _1265 = 6'b010011;
    assign _1266 = _1265 < _1241;
    assign _1263 = 6'b010100;
    assign _1264 = _1263 < _1241;
    assign _1261 = 6'b010101;
    assign _1262 = _1261 < _1241;
    assign _1259 = 6'b010110;
    assign _1260 = _1259 < _1241;
    assign _1257 = 6'b010111;
    assign _1258 = _1257 < _1241;
    assign _1255 = 6'b011000;
    assign _1256 = _1255 < _1241;
    assign _1253 = 6'b011001;
    assign _1254 = _1253 < _1241;
    assign _1251 = 6'b011010;
    assign _1252 = _1251 < _1241;
    assign _1249 = 6'b011011;
    assign _1250 = _1249 < _1241;
    assign _1247 = 6'b011100;
    assign _1248 = _1247 < _1241;
    assign _1245 = 6'b011101;
    assign _1246 = _1245 < _1241;
    assign _1243 = 6'b011110;
    assign _1244 = _1243 < _1241;
    assign _1239 = _86[28:26];
    assign _1240 = { _675,
                     _1239 };
    assign _1237 = _86[25:20];
    assign _1241 = set_write ? _1240 : _1237;
    assign _1236 = 6'b011111;
    assign _1242 = _1236 < _1241;
    assign _1305 = { _1242,
                     _1244,
                     _1246,
                     _1248,
                     _1250,
                     _1252,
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
                     _1304 };
    assign _1235 = _1200[0:0];
    assign _1309 = _1235 ? _1308 : _1305;
    assign _1234 = _1200[1:1];
    assign _1313 = _1234 ? _1312 : _1309;
    assign _1233 = _1200[2:2];
    assign _1317 = _1233 ? _1316 : _1313;
    assign _1232 = _1200[3:3];
    assign _1321 = _1232 ? _1320 : _1317;
    assign _1199 = _86[9:5];
    assign set_write = set_pins | set_dirs;
    assign _1200 = set_write ? _1199 : _173;
    assign _1231 = _1200[4:4];
    assign pin_mask = _1231 ? _1324 : _1321;
    assign _1393 = pin_mask | _29;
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
    assign lvl_new_mask = _1392 & _1393;
    assign _1395 = dir_write_now ? dir_new_mask : lvl_new_mask;
    assign _1396 = write_any ? _1395 : _30;
    assign _1397 = _107 ? _1369 : _1396;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            sticky_mask_q <= _1369;
        else
            sticky_mask_q <= _1397;
    end
    assign _30 = sticky_mask_q;
    assign _1400 = write_any ? dir_write_now : _31;
    assign _1401 = _107 ? gnd : _1400;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            sticky_isdir_q <= gnd;
        else
            sticky_isdir_q <= _1401;
    end
    assign _31 = sticky_isdir_q;
    assign _1412 = ~ _31;
    assign _1184 = _60[17:17];
    assign _1185 = _1184 & _76;
    assign _1413 = _1185 & _1412;
    assign _1414 = { _1413,
                     _1413 };
    assign _1415 = { _1414,
                     _1414 };
    assign _1416 = { _1415,
                     _1415 };
    assign _1417 = { _1416,
                     _1416 };
    assign _1418 = { _1417,
                     _1417 };
    assign _1419 = _1418 & _30;
    assign _1180 = _142 == _977;
    assign set_dirs = _141 & _1180;
    assign _1177 = _150 == _977;
    assign out_dirs = out_run & _1177;
    assign dir_write_now = out_dirs | set_dirs;
    assign _1173 = _142 == _675;
    assign set_pins = _141 & _1173;
    assign _1169 = _619 == _675;
    assign mov_pins = _618 & _1169;
    assign _1166 = _150 == _675;
    assign out_pins = out_run & _1166;
    assign _1171 = out_pins | mov_pins;
    assign lvl_write_now = _1171 | set_pins;
    assign write_any = lvl_write_now | dir_write_now;
    assign lvl_eff_mask = write_any ? lvl_new_mask : _1419;
    assign _1158 = _60[29:29];
    assign _1159 = { _1158,
                     _1158 };
    assign _1160 = { _1159,
                     _1159 };
    assign _1161 = { _1160,
                     _1160 };
    assign _1162 = { _1161,
                     _1161 };
    assign _1163 = { _1162,
                     _1162 };
    assign _1382 = ~ _1163;
    assign _1149 = _137[11:11];
    assign _1404 = attempt_latch ? stall : _32;
    assign latch_ss_next = clr_latch_scope ? gnd : _1404;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            latch_ss_q <= gnd;
        else
            latch_ss_q <= latch_ss_next;
    end
    assign _32 = latch_ss_q;
    assign _1144 = ~ page_chg;
    assign _1408 = attempt_imem ? stall : imem_ss_base;
    assign imem_ss_next = imem_clr ? gnd : _1408;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            imem_ss_q <= gnd;
        else
            imem_ss_q <= imem_ss_next;
    end
    assign _33 = imem_ss_q;
    assign imem_ss_base = _33 & _1144;
    assign ss_flag = _110 ? _32 : imem_ss_base;
    assign _1147 = ~ ss_flag;
    assign _1148 = attempt & _1147;
    assign ss_apply = _1148 & _1149;
    assign _1151 = { ss_apply,
                     ss_apply };
    assign _1152 = { _1151,
                     _1151 };
    assign _1153 = { _1152,
                     _1152 };
    assign _1154 = { _1153,
                     _1153 };
    assign _1155 = { _1154,
                     _1154 };
    assign _1141 = _1139[31:16];
    assign _1140 = _1139[15:0];
    assign _1142 = { _1140,
                     _1141 };
    assign _1137 = _1135[31:24];
    assign _1136 = _1135[23:0];
    assign _1138 = { _1136,
                     _1137 };
    assign _1133 = _1131[31:28];
    assign _1132 = _1131[27:0];
    assign _1134 = { _1132,
                     _1133 };
    assign _1129 = _1127[31:30];
    assign _1128 = _1127[29:0];
    assign _1130 = { _1128,
                     _1129 };
    assign _1125 = _1123[31:31];
    assign _1124 = _1123[30:0];
    assign _1126 = { _1124,
                     _1125 };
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
    assign _1070 = _1251 < ss_nbits;
    assign _1068 = _1249 < ss_nbits;
    assign _1066 = _1247 < ss_nbits;
    assign _1064 = _1245 < ss_nbits;
    assign _1062 = _1243 < ss_nbits;
    assign _1057 = 5'b00000;
    assign _1058 = { _1057,
                     _135 };
    assign _1056 = { _675,
                     _134 };
    assign ss_nbits = _1056 - _1058;
    assign _1060 = _1236 < ss_nbits;
    assign _1123 = { _1060,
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
                     _1112,
                     _1114,
                     _1116,
                     _1118,
                     _1120,
                     _1122 };
    assign _1053 = _1020[0:0];
    assign _1127 = _1053 ? _1126 : _1123;
    assign _1052 = _1020[1:1];
    assign _1131 = _1052 ? _1130 : _1127;
    assign _1051 = _1020[2:2];
    assign _1135 = _1051 ? _1134 : _1131;
    assign _1050 = _1020[3:3];
    assign _1139 = _1050 ? _1138 : _1135;
    assign _1020 = _86[14:10];
    assign _1049 = _1020[4:4];
    assign _1143 = _1049 ? _1142 : _1139;
    assign ss_mask = _1143 & _1155;
    assign ss_lvl_mask = ss_mask & _1382;
    assign lvl_mask_out = ss_lvl_mask | lvl_eff_mask;
    assign _1434 = word[4:0];
    assign _1432 = out_data[4:0];
    assign _1431 = mov_data[4:0];
    assign _1433 = out_pc ? _1432 : _1431;
    assign pc_target = jmp_taken ? _1434 : _1433;
    assign _1428 = _60[11:7];
    assign _1426 = 5'b00001;
    assign _1427 = _35 + _1426;
    assign _1424 = _60[16:12];
    assign _1425 = _35 == _1424;
    assign pc_adv = _1425 ? _1428 : _1427;
    assign _35 = pc_q;
    assign _1422 = ~ stall;
    assign imem_done = attempt_imem & _1422;
    assign _1430 = imem_done ? pc_adv : _35;
    assign _621 = _619 == _974;
    assign mov_pc = _618 & _621;
    assign _613 = _150 == _974;
    assign out_pc = out_run & _613;
    assign _609 = _80 < _164;
    assign _607 = in_sel_0[31:31];
    assign _606 = in_sel_0[30:30];
    assign _605 = in_sel_0[29:29];
    assign _604 = in_sel_0[28:28];
    assign _603 = in_sel_0[27:27];
    assign _602 = in_sel_0[26:26];
    assign _601 = in_sel_0[25:25];
    assign _600 = in_sel_0[24:24];
    assign _599 = in_sel_0[23:23];
    assign _598 = in_sel_0[22:22];
    assign _597 = in_sel_0[21:21];
    assign _596 = in_sel_0[20:20];
    assign _595 = in_sel_0[19:19];
    assign _594 = in_sel_0[18:18];
    assign _593 = in_sel_0[17:17];
    assign _592 = in_sel_0[16:16];
    assign _591 = in_sel_0[15:15];
    assign _590 = in_sel_0[14:14];
    assign _589 = in_sel_0[13:13];
    assign _588 = in_sel_0[12:12];
    assign _587 = in_sel_0[11:11];
    assign _586 = in_sel_0[10:10];
    assign _585 = in_sel_0[9:9];
    assign _584 = in_sel_0[8:8];
    assign _583 = in_sel_0[7:7];
    assign _582 = in_sel_0[6:6];
    assign _581 = in_sel_0[5:5];
    assign _580 = in_sel_0[4:4];
    assign _579 = in_sel_0[3:3];
    assign _578 = in_sel_0[2:2];
    assign _577 = in_sel_0[1:1];
    assign _576 = in_sel_0[0:0];
    assign _575 = _60[28:24];
    always @* begin
        case (_575)
        0:
            _608 <= _576;
        1:
            _608 <= _577;
        2:
            _608 <= _578;
        3:
            _608 <= _579;
        4:
            _608 <= _580;
        5:
            _608 <= _581;
        6:
            _608 <= _582;
        7:
            _608 <= _583;
        8:
            _608 <= _584;
        9:
            _608 <= _585;
        10:
            _608 <= _586;
        11:
            _608 <= _587;
        12:
            _608 <= _588;
        13:
            _608 <= _589;
        14:
            _608 <= _590;
        15:
            _608 <= _591;
        16:
            _608 <= _592;
        17:
            _608 <= _593;
        18:
            _608 <= _594;
        19:
            _608 <= _595;
        20:
            _608 <= _596;
        21:
            _608 <= _597;
        22:
            _608 <= _598;
        23:
            _608 <= _599;
        24:
            _608 <= _600;
        25:
            _608 <= _601;
        26:
            _608 <= _602;
        27:
            _608 <= _603;
        28:
            _608 <= _604;
        29:
            _608 <= _605;
        30:
            _608 <= _606;
        default:
            _608 <= _607;
        endcase
    end
    assign _573 = _63 == _62;
    assign _574 = ~ _573;
    assign _572 = ~ _571;
    assign _571 = _62 == _1369;
    assign _569 = ~ _568;
    assign _568 = _63 == _1369;
    always @* begin
        case (_566)
        0:
            jmp_cond_val <= vdd;
        1:
            jmp_cond_val <= _568;
        2:
            jmp_cond_val <= _569;
        3:
            jmp_cond_val <= _571;
        4:
            jmp_cond_val <= _572;
        5:
            jmp_cond_val <= _574;
        6:
            jmp_cond_val <= _608;
        default:
            jmp_cond_val <= _609;
        endcase
    end
    assign _564 = _137[1:1];
    assign _113 = ~ _36;
    assign _114 = _110 & _113;
    assign _124 = _114 & tick_en;
    assign _127 = _124 & delay_zero;
    assign _1440 = exec_set ? gnd : _36;
    assign latch_forced_next = _109 ? vdd : _1440;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            latch_forced_q <= gnd;
        else
            latch_forced_q <= latch_forced_next;
    end
    assign _36 = latch_forced_q;
    assign _1444 = attempt_latch ? irq_stall : _37;
    assign _655 = _107 | _109;
    assign clr_latch_scope = _655 | exec_set;
    assign latch_irqw_next = clr_latch_scope ? gnd : _1444;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            latch_irqw_q <= gnd;
        else
            latch_irqw_q <= latch_irqw_next;
    end
    assign _37 = latch_irqw_q;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            page_prev_q <= gnd;
        else
            page_prev_q <= _40;
    end
    assign _38 = page_prev_q;
    assign _40 = page;
    assign page_chg = _40 ^ _38;
    assign _549 = ~ page_chg;
    assign _1464 = _41 - _1426;
    assign _1459 = _137[21:17];
    assign exec_form = out_exec | mov_exec;
    assign _1461 = exec_form ? _1057 : _1459;
    assign _1456 = ~ forced_act;
    assign _1454 = ~ stall;
    assign complete = attempt & _1454;
    assign _1457 = complete & _1456;
    assign _1462 = _1457 ? _1461 : _41;
    assign _1452 = ~ delay_zero;
    assign _1450 = ~ forced_act;
    assign _1451 = tick_en & _1450;
    assign dec_now = _1451 & _1452;
    assign delay_next = dec_now ? _1464 : _1462;
    assign _1467 = _107 ? _1057 : delay_next;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            delay_q <= _1057;
        else
            delay_q <= _1467;
    end
    assign _41 = delay_q;
    assign delay_zero = _41 == _1057;
    assign _129 = ~ _110;
    assign _130 = _129 & tick_en;
    assign attempt_imem = _130 & delay_zero;
    assign _1471 = attempt_imem ? irq_stall : imem_irqw_base;
    assign _43 = imem_abandon;
    assign pc_write_latch = latch_done & pc_write_now;
    assign _625 = _107 | pc_write_latch;
    assign imem_clr = _625 | _43;
    assign imem_irqw_next = imem_clr ? gnd : _1471;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            imem_irqw_q <= gnd;
        else
            imem_irqw_q <= imem_irqw_next;
    end
    assign _44 = imem_irqw_q;
    assign imem_irqw_base = _44 & _549;
    assign irq_state = _110 ? _37 : imem_irqw_base;
    assign _552 = ~ irq_state;
    assign _553 = _552 | flag_val;
    assign _546 = word[5:5];
    assign _543 = word[6:6];
    assign _544 = ~ _543;
    assign _541 = _137[8:8];
    assign _540 = attempt & ok;
    assign _542 = _540 & _541;
    assign irq_set_form = _542 & _544;
    assign irqw_form = irq_set_form & _546;
    assign irq_stall = irqw_form & _553;
    assign _535 = word[7:7];
    assign _532 = _46[7:7];
    assign _531 = _46[6:6];
    assign _530 = _46[5:5];
    assign _529 = _46[4:4];
    assign _528 = _46[3:3];
    assign _527 = _46[2:2];
    assign _526 = _46[1:1];
    assign _46 = irq_q;
    assign _525 = _46[0:0];
    assign _48 = sm_num;
    assign _521 = _519[1:0];
    assign _522 = _521 + _48;
    assign _520 = _519[2:2];
    assign _523 = { _520,
                    _522 };
    assign _519 = word[2:0];
    assign _518 = word[4:4];
    assign flag_idx = _518 ? _523 : _519;
    always @* begin
        case (flag_idx)
        0:
            flag_val <= _525;
        1:
            flag_val <= _526;
        2:
            flag_val <= _527;
        3:
            flag_val <= _528;
        4:
            flag_val <= _529;
        5:
            flag_val <= _530;
        6:
            flag_val <= _531;
        default:
            flag_val <= _532;
        endcase
    end
    assign _516 = _214[31:31];
    assign _515 = _214[30:30];
    assign _514 = _214[29:29];
    assign _513 = _214[28:28];
    assign _512 = _214[27:27];
    assign _511 = _214[26:26];
    assign _510 = _214[25:25];
    assign _509 = _214[24:24];
    assign _508 = _214[23:23];
    assign _507 = _214[22:22];
    assign _506 = _214[21:21];
    assign _505 = _214[20:20];
    assign _504 = _214[19:19];
    assign _503 = _214[18:18];
    assign _502 = _214[17:17];
    assign _501 = _214[16:16];
    assign _500 = _214[15:15];
    assign _499 = _214[14:14];
    assign _498 = _214[13:13];
    assign _497 = _214[12:12];
    assign _496 = _214[11:11];
    assign _495 = _214[10:10];
    assign _494 = _214[9:9];
    assign _493 = _214[8:8];
    assign _492 = _214[7:7];
    assign _491 = _214[6:6];
    assign _490 = _214[5:5];
    assign _489 = _214[4:4];
    assign _488 = _214[3:3];
    assign _487 = _214[2:2];
    assign _486 = _214[1:1];
    assign _485 = _214[0:0];
    always @* begin
        case (_451)
        0:
            _517 <= _485;
        1:
            _517 <= _486;
        2:
            _517 <= _487;
        3:
            _517 <= _488;
        4:
            _517 <= _489;
        5:
            _517 <= _490;
        6:
            _517 <= _491;
        7:
            _517 <= _492;
        8:
            _517 <= _493;
        9:
            _517 <= _494;
        10:
            _517 <= _495;
        11:
            _517 <= _496;
        12:
            _517 <= _497;
        13:
            _517 <= _498;
        14:
            _517 <= _499;
        15:
            _517 <= _500;
        16:
            _517 <= _501;
        17:
            _517 <= _502;
        18:
            _517 <= _503;
        19:
            _517 <= _504;
        20:
            _517 <= _505;
        21:
            _517 <= _506;
        22:
            _517 <= _507;
        23:
            _517 <= _508;
        24:
            _517 <= _509;
        25:
            _517 <= _510;
        26:
            _517 <= _511;
        27:
            _517 <= _512;
        28:
            _517 <= _513;
        29:
            _517 <= _514;
        30:
            _517 <= _515;
        default:
            _517 <= _516;
        endcase
    end
    assign _483 = in_sel_0[31:31];
    assign _482 = in_sel_0[30:30];
    assign _481 = in_sel_0[29:29];
    assign _480 = in_sel_0[28:28];
    assign _479 = in_sel_0[27:27];
    assign _478 = in_sel_0[26:26];
    assign _477 = in_sel_0[25:25];
    assign _476 = in_sel_0[24:24];
    assign _475 = in_sel_0[23:23];
    assign _474 = in_sel_0[22:22];
    assign _473 = in_sel_0[21:21];
    assign _472 = in_sel_0[20:20];
    assign _471 = in_sel_0[19:19];
    assign _470 = in_sel_0[18:18];
    assign _469 = in_sel_0[17:17];
    assign _468 = in_sel_0[16:16];
    assign _467 = in_sel_0[15:15];
    assign _466 = in_sel_0[14:14];
    assign _465 = in_sel_0[13:13];
    assign _464 = in_sel_0[12:12];
    assign _463 = in_sel_0[11:11];
    assign _462 = in_sel_0[10:10];
    assign _461 = in_sel_0[9:9];
    assign _460 = in_sel_0[8:8];
    assign _459 = in_sel_0[7:7];
    assign _458 = in_sel_0[6:6];
    assign _457 = in_sel_0[5:5];
    assign _456 = in_sel_0[4:4];
    assign _455 = in_sel_0[3:3];
    assign _454 = in_sel_0[2:2];
    assign _453 = in_sel_0[1:1];
    assign _452 = in_sel_0[0:0];
    assign _451 = word[4:0];
    always @* begin
        case (_451)
        0:
            _484 <= _452;
        1:
            _484 <= _453;
        2:
            _484 <= _454;
        3:
            _484 <= _455;
        4:
            _484 <= _456;
        5:
            _484 <= _457;
        6:
            _484 <= _458;
        7:
            _484 <= _459;
        8:
            _484 <= _460;
        9:
            _484 <= _461;
        10:
            _484 <= _462;
        11:
            _484 <= _463;
        12:
            _484 <= _464;
        13:
            _484 <= _465;
        14:
            _484 <= _466;
        15:
            _484 <= _467;
        16:
            _484 <= _468;
        17:
            _484 <= _469;
        18:
            _484 <= _470;
        19:
            _484 <= _471;
        20:
            _484 <= _472;
        21:
            _484 <= _473;
        22:
            _484 <= _474;
        23:
            _484 <= _475;
        24:
            _484 <= _476;
        25:
            _484 <= _477;
        26:
            _484 <= _478;
        27:
            _484 <= _479;
        28:
            _484 <= _480;
        29:
            _484 <= _481;
        30:
            _484 <= _482;
        default:
            _484 <= _483;
        endcase
    end
    assign _450 = word[6:5];
    always @* begin
        case (_450)
        0:
            wait_bit <= _484;
        1:
            wait_bit <= _517;
        2:
            wait_bit <= flag_val;
        default:
            wait_bit <= vdd;
        endcase
    end
    assign wait_cond = wait_bit == _535;
    assign _537 = ~ wait_cond;
    assign _448 = _137[2:2];
    assign _447 = attempt & ok;
    assign _449 = _447 & _448;
    assign wait_stall = _449 & _537;
    assign _440 = pull_try & _78;
    assign pull_stall = _440 & _441;
    assign _425 = push_try & _424;
    assign push_stall = _425 & _82;
    assign _443 = push_stall | pull_stall;
    assign _444 = _443 | in_stall;
    assign _445 = _444 | lcu_short;
    assign _446 = _445 | out_hit;
    assign _539 = _446 | wait_stall;
    assign stall = _539 | irq_stall;
    assign _561 = ~ stall;
    assign latch_done = attempt_latch & _561;
    assign _1514 = latch_done ? gnd : _110;
    assign _657 = _150 == _968;
    assign _171 = ~ out_hit;
    assign _148 = _137[4:4];
    assign _135 = _60[30:30];
    assign _134 = _86[31:29];
    assign _1512 = 16'b0000000000000000;
    assign _50 = instr_data;
    assign _1507 = mov_data[15:0];
    assign _372 = _100 & _281;
    assign _369 = _337[31:31];
    assign _368 = _337[30:30];
    assign _367 = _337[29:29];
    assign _366 = _337[28:28];
    assign _365 = _337[27:27];
    assign _364 = _337[26:26];
    assign _363 = _337[25:25];
    assign _362 = _337[24:24];
    assign _361 = _337[23:23];
    assign _360 = _337[22:22];
    assign _359 = _337[21:21];
    assign _358 = _337[20:20];
    assign _357 = _337[19:19];
    assign _356 = _337[18:18];
    assign _355 = _337[17:17];
    assign _354 = _337[16:16];
    assign _353 = _337[15:15];
    assign _352 = _337[14:14];
    assign _351 = _337[13:13];
    assign _350 = _337[12:12];
    assign _349 = _337[11:11];
    assign _348 = _337[10:10];
    assign _347 = _337[9:9];
    assign _346 = _337[8:8];
    assign _345 = _337[7:7];
    assign _344 = _337[6:6];
    assign _343 = _337[5:5];
    assign _342 = _337[4:4];
    assign _341 = _337[3:3];
    assign _340 = _337[2:2];
    assign _339 = _337[1:1];
    assign _338 = _337[0:0];
    assign _370 = { _338,
                    _339,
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
                    _369 };
    assign _334 = _332[31:16];
    assign _335 = { _1512,
                    _334 };
    assign _330 = _328[31:8];
    assign _329 = 8'b00000000;
    assign _331 = { _329,
                    _330 };
    assign _326 = _324[31:4];
    assign _327 = { _653,
                    _326 };
    assign _322 = _320[31:2];
    assign _323 = { _677,
                    _322 };
    assign _318 = _316[31:1];
    assign _319 = { _559,
                    _318 };
    assign _314 = in_data[31:31];
    assign _313 = in_data[30:30];
    assign _312 = in_data[29:29];
    assign _311 = in_data[28:28];
    assign _310 = in_data[27:27];
    assign _309 = in_data[26:26];
    assign _308 = in_data[25:25];
    assign _307 = in_data[24:24];
    assign _306 = in_data[23:23];
    assign _305 = in_data[22:22];
    assign _304 = in_data[21:21];
    assign _303 = in_data[20:20];
    assign _302 = in_data[19:19];
    assign _301 = in_data[18:18];
    assign _300 = in_data[17:17];
    assign _299 = in_data[16:16];
    assign _298 = in_data[15:15];
    assign _297 = in_data[14:14];
    assign _296 = in_data[13:13];
    assign _295 = in_data[12:12];
    assign _294 = in_data[11:11];
    assign _293 = in_data[10:10];
    assign _292 = in_data[9:9];
    assign _291 = in_data[8:8];
    assign _290 = in_data[7:7];
    assign _289 = in_data[6:6];
    assign _288 = in_data[5:5];
    assign _287 = in_data[4:4];
    assign _286 = in_data[3:3];
    assign _285 = in_data[2:2];
    assign _284 = in_data[1:1];
    assign _283 = in_data[0:0];
    assign _315 = { _283,
                    _284,
                    _285,
                    _286,
                    _287,
                    _288,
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
                    _314 };
    assign _52 = tx_head;
    assign _770 = mov_src_val[31:31];
    assign _769 = mov_src_val[30:30];
    assign _768 = mov_src_val[29:29];
    assign _767 = mov_src_val[28:28];
    assign _766 = mov_src_val[27:27];
    assign _765 = mov_src_val[26:26];
    assign _764 = mov_src_val[25:25];
    assign _763 = mov_src_val[24:24];
    assign _762 = mov_src_val[23:23];
    assign _761 = mov_src_val[22:22];
    assign _760 = mov_src_val[21:21];
    assign _759 = mov_src_val[20:20];
    assign _758 = mov_src_val[19:19];
    assign _757 = mov_src_val[18:18];
    assign _756 = mov_src_val[17:17];
    assign _755 = mov_src_val[16:16];
    assign _754 = mov_src_val[15:15];
    assign _753 = mov_src_val[14:14];
    assign _752 = mov_src_val[13:13];
    assign _751 = mov_src_val[12:12];
    assign _750 = mov_src_val[11:11];
    assign _749 = mov_src_val[10:10];
    assign _748 = mov_src_val[9:9];
    assign _747 = mov_src_val[8:8];
    assign _746 = mov_src_val[7:7];
    assign _745 = mov_src_val[6:6];
    assign _744 = mov_src_val[5:5];
    assign _743 = mov_src_val[4:4];
    assign _742 = mov_src_val[3:3];
    assign _741 = mov_src_val[2:2];
    assign _740 = mov_src_val[1:1];
    assign _739 = mov_src_val[0:0];
    assign _771 = { _739,
                    _740,
                    _741,
                    _742,
                    _743,
                    _744,
                    _745,
                    _746,
                    _747,
                    _748,
                    _749,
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
                    _770 };
    assign _738 = ~ mov_src_val;
    assign _280 = _1303 < _154;
    assign _278 = _1301 < _154;
    assign _276 = _1299 < _154;
    assign _274 = _1297 < _154;
    assign _272 = _1295 < _154;
    assign _270 = _1293 < _154;
    assign _268 = _1291 < _154;
    assign _266 = _1289 < _154;
    assign _264 = _1287 < _154;
    assign _262 = _1285 < _154;
    assign _260 = _1283 < _154;
    assign _258 = _1281 < _154;
    assign _256 = _1279 < _154;
    assign _254 = _1277 < _154;
    assign _252 = _1275 < _154;
    assign _250 = _1273 < _154;
    assign _248 = _1271 < _154;
    assign _246 = _1269 < _154;
    assign _244 = _1267 < _154;
    assign _242 = _1265 < _154;
    assign _240 = _1263 < _154;
    assign _238 = _1261 < _154;
    assign _236 = _1259 < _154;
    assign _234 = _1257 < _154;
    assign _232 = _1255 < _154;
    assign _230 = _1253 < _154;
    assign _228 = _1251 < _154;
    assign _226 = _1249 < _154;
    assign _224 = _1247 < _154;
    assign _222 = _1245 < _154;
    assign _220 = _1243 < _154;
    assign _218 = _1236 < _154;
    assign _281 = { _218,
                    _220,
                    _222,
                    _224,
                    _226,
                    _228,
                    _230,
                    _232,
                    _234,
                    _236,
                    _238,
                    _240,
                    _242,
                    _244,
                    _246,
                    _248,
                    _250,
                    _252,
                    _254,
                    _256,
                    _258,
                    _260,
                    _262,
                    _264,
                    _266,
                    _268,
                    _270,
                    _272,
                    _274,
                    _276,
                    _278,
                    _280 };
    assign _1475 = _410[75:44];
    assign _53 = _1475;
    always @* begin
        case (_186)
        0:
            _216 <= _214;
        1:
            _216 <= _63;
        2:
            _216 <= _62;
        3:
            _216 <= _1369;
        4:
            _216 <= _53;
        5:
            _216 <= _1369;
        6:
            _216 <= _54;
        default:
            _216 <= _100;
        endcase
    end
    assign in_data = _216 & _281;
    assign _898 = _408 ? shift_b_out : in_data;
    assign _873 = _841[31:31];
    assign _872 = _841[30:30];
    assign _871 = _841[29:29];
    assign _870 = _841[28:28];
    assign _869 = _841[27:27];
    assign _868 = _841[26:26];
    assign _867 = _841[25:25];
    assign _866 = _841[24:24];
    assign _865 = _841[23:23];
    assign _864 = _841[22:22];
    assign _863 = _841[21:21];
    assign _862 = _841[20:20];
    assign _861 = _841[19:19];
    assign _860 = _841[18:18];
    assign _859 = _841[17:17];
    assign _858 = _841[16:16];
    assign _857 = _841[15:15];
    assign _856 = _841[14:14];
    assign _855 = _841[13:13];
    assign _854 = _841[12:12];
    assign _853 = _841[11:11];
    assign _852 = _841[10:10];
    assign _851 = _841[9:9];
    assign _850 = _841[8:8];
    assign _849 = _841[7:7];
    assign _848 = _841[6:6];
    assign _847 = _841[5:5];
    assign _846 = _841[4:4];
    assign _845 = _841[3:3];
    assign _844 = _841[2:2];
    assign _843 = _841[1:1];
    assign _842 = _841[0:0];
    assign _874 = { _842,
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
                    _873 };
    assign _838 = _836[31:16];
    assign _839 = { _1512,
                    _838 };
    assign _834 = _832[31:8];
    assign _835 = { _329,
                    _834 };
    assign _830 = _828[31:4];
    assign _831 = { _653,
                    _830 };
    assign _826 = _824[31:2];
    assign _827 = { _677,
                    _826 };
    assign _822 = _820[31:1];
    assign _823 = { _559,
                    _822 };
    assign _818 = _786[31:31];
    assign _817 = _786[30:30];
    assign _816 = _786[29:29];
    assign _815 = _786[28:28];
    assign _814 = _786[27:27];
    assign _813 = _786[26:26];
    assign _812 = _786[25:25];
    assign _811 = _786[24:24];
    assign _810 = _786[23:23];
    assign _809 = _786[22:22];
    assign _808 = _786[21:21];
    assign _807 = _786[20:20];
    assign _806 = _786[19:19];
    assign _805 = _786[18:18];
    assign _804 = _786[17:17];
    assign _803 = _786[16:16];
    assign _802 = _786[15:15];
    assign _801 = _786[14:14];
    assign _800 = _786[13:13];
    assign _799 = _786[12:12];
    assign _798 = _786[11:11];
    assign _797 = _786[10:10];
    assign _796 = _786[9:9];
    assign _795 = _786[8:8];
    assign _794 = _786[7:7];
    assign _793 = _786[6:6];
    assign _792 = _786[5:5];
    assign _791 = _786[4:4];
    assign _790 = _786[3:3];
    assign _789 = _786[2:2];
    assign _788 = _786[1:1];
    assign _787 = _786[0:0];
    assign _819 = { _787,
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
                    _818 };
    assign _786 = _175 ? _54 : _100;
    assign _820 = shift_a_left ? _819 : _786;
    assign _785 = _780[0:0];
    assign _824 = _785 ? _823 : _820;
    assign _784 = _780[1:1];
    assign _828 = _784 ? _827 : _824;
    assign _783 = _780[2:2];
    assign _832 = _783 ? _831 : _828;
    assign _782 = _780[3:3];
    assign _836 = _782 ? _835 : _832;
    assign _780 = _154[4:0];
    assign _781 = _780[4:4];
    assign _840 = _781 ? _839 : _836;
    assign _778 = 6'b100000;
    assign _779 = _154 == _778;
    assign _841 = _779 ? _1369 : _840;
    assign _776 = ~ _408;
    assign _775 = ~ _174;
    assign shift_a_left = _175 ? _776 : _775;
    assign osr_shifted = shift_a_left ? _874 : _841;
    assign isr_new_in = osr_shifted | _898;
    assign _900 = in_shift ? isr_new_in : _54;
    assign _895 = in_push | push_clr;
    assign _901 = _895 ? _1369 : _900;
    assign _902 = out_isr ? out_data : _901;
    assign isr_next = mov_isr ? mov_data : _902;
    assign _905 = _107 ? _1369 : isr_next;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            isr_q <= _1369;
        else
            isr_q <= _905;
    end
    assign _54 = isr_q;
    assign _56 = rx_level;
    assign _730 = _56 < _728;
    assign _728 = _60[3:0];
    assign _58 = tx_level;
    assign _729 = _58 < _728;
    assign _60 = execctrl;
    assign _727 = _60[4:4];
    assign status_bit = _727 ? _730 : _729;
    assign _732 = { status_bit,
                    status_bit };
    assign _733 = { _732,
                    _732 };
    assign _734 = { _733,
                    _733 };
    assign _735 = { _734,
                    _734 };
    assign _736 = { _735,
                    _735 };
    assign _1476 = _410[108:77];
    assign _61 = _1476;
    assign _925 = 32'b00000000000000000000000000000001;
    assign _926 = _62 - _925;
    assign _918 = _142 == _983;
    assign set_y = _141 & _918;
    assign _922 = set_y ? _921 : _62;
    assign _915 = _150 == _983;
    assign out_y = out_run & _915;
    assign _923 = out_y ? out_data : _922;
    assign _912 = _619 == _983;
    assign mov_y = _618 & _912;
    assign _924 = mov_y ? mov_data : _923;
    assign _909 = _566 == _977;
    assign y_dec = _565 & _909;
    assign y_next = y_dec ? _926 : _924;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            y_q <= _1369;
        else
            y_q <= y_next;
    end
    assign _62 = y_q;
    assign _946 = _63 - _925;
    assign _921 = { _1026,
                    _146 };
    assign _940 = _142 == _986;
    assign set_x = _141 & _940;
    assign _942 = set_x ? _921 : _63;
    assign _937 = _150 == _986;
    assign out_x = out_run & _937;
    assign _943 = out_x ? out_data : _942;
    assign _934 = _619 == _986;
    assign mov_x = _618 & _934;
    assign _944 = mov_x ? mov_data : _943;
    assign _566 = word[7:5];
    assign _931 = _566 == _983;
    assign x_dec = _565 & _931;
    assign x_next = x_dec ? _946 : _944;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            x_q <= _1369;
        else
            x_q <= x_next;
    end
    assign _63 = x_q;
    assign _212 = _210[31:16];
    assign _211 = _210[15:0];
    assign _213 = { _211,
                    _212 };
    assign _208 = _206[31:8];
    assign _207 = _206[7:0];
    assign _209 = { _207,
                    _208 };
    assign _204 = _202[31:4];
    assign _203 = _202[3:0];
    assign _205 = { _203,
                    _204 };
    assign _200 = _198[31:2];
    assign _199 = _198[1:0];
    assign _201 = { _199,
                    _200 };
    assign _196 = in_sel_0[31:1];
    assign _195 = in_sel_0[0:0];
    assign _197 = { _195,
                    _196 };
    assign _193 = _88[23:0];
    assign _1477 = _410[7:0];
    assign _64 = _1477;
    assign in_sel_0 = { _64,
                        _193 };
    assign _192 = _187[0:0];
    assign _198 = _192 ? _197 : in_sel_0;
    assign _191 = _187[1:1];
    assign _202 = _191 ? _201 : _198;
    assign _190 = _187[2:2];
    assign _206 = _190 ? _205 : _202;
    assign _189 = _187[3:3];
    assign _210 = _189 ? _209 : _206;
    assign _187 = _86[19:15];
    assign _188 = _187[4:4];
    assign _214 = _188 ? _213 : _210;
    assign _726 = word[2:0];
    always @* begin
        case (_726)
        0:
            mov_src_val <= _214;
        1:
            mov_src_val <= _63;
        2:
            mov_src_val <= _62;
        3:
            mov_src_val <= _1369;
        4:
            mov_src_val <= _61;
        5:
            mov_src_val <= _736;
        6:
            mov_src_val <= _54;
        default:
            mov_src_val <= _100;
        endcase
    end
    assign _725 = word[4:3];
    always @* begin
        case (_725)
        0:
            mov_data <= mov_src_val;
        1:
            mov_data <= _738;
        2:
            mov_data <= _771;
        default:
            mov_data <= mov_src_val;
        endcase
    end
    assign _773 = mov_osr ? mov_data : _100;
    assign _774 = pull_nb_empty ? _63 : _773;
    assign _876 = out_shift ? osr_shifted : _774;
    assign _694 = ~ _78;
    assign _688 = _684[5:0];
    assign _685 = 7'b0100000;
    assign _683 = { gnd,
                    _154 };
    assign _1485 = out_refill_after ? _1303 : osr_cnt_after;
    assign _722 = ~ mov_osr;
    assign _717 = ~ pull_clr;
    assign _711 = ~ _78;
    assign _708 = _80 < _164;
    assign _709 = ~ _708;
    assign _705 = ~ _149;
    assign _706 = _705 | _79;
    assign _703 = ~ forced_act;
    assign _66 = step;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            step_q <= gnd;
        else
            step_q <= _66;
    end
    assign _68 = clkdiv_restart;
    assign _70 = clkdiv_frac;
    assign _72 = clkdiv_int;
    clkdiv_dbg
        clkdiv_dbg
        ( .clk(_98),
          .rst_n(_96),
          .int_(_72),
          .frac(_70),
          .restart(_68),
          .phase(_116[25:1]),
          .tick(_116[0:0]) );
    assign _117 = _116[0:0];
    assign _74 = halt;
    assign tick = _74 ? step_q : _117;
    assign _76 = enable;
    assign tick_en = _76 & tick;
    assign _702 = _158 & tick_en;
    assign _704 = _702 & _703;
    assign _707 = _704 & _706;
    assign _710 = _707 & _709;
    assign _712 = _710 & _711;
    assign _718 = _712 & _717;
    assign tx_pop_refill = _718 & _722;
    assign _720 = _619 == _968;
    assign mov_osr = _618 & _720;
    assign _441 = word[5:5];
    assign _714 = ~ _441;
    assign _713 = pull_try & _78;
    assign pull_nb_empty = _713 & _714;
    assign _699 = ~ _78;
    assign _434 = _80 < _164;
    assign _433 = word[6:6];
    assign _435 = _433 & _434;
    assign _431 = _80 == _1303;
    assign _432 = _158 & _431;
    assign _436 = _432 | _435;
    assign pull_noop = _429 & _436;
    assign _438 = ~ pull_noop;
    assign _428 = _137[6:6];
    assign _427 = attempt & ok;
    assign _429 = _427 & _428;
    assign pull_try = _429 & _438;
    assign pull_data = pull_try & _699;
    assign pull_clr = pull_data | pull_nb_empty;
    assign _78 = tx_empty;
    assign _696 = ~ _78;
    assign _1478 = _410[8:8];
    assign _79 = _1478;
    assign _169 = ~ _79;
    assign _162 = { gnd,
                    _159 };
    assign _159 = _102[29:25];
    assign _161 = _159 == _1057;
    assign _164 = _161 ? _778 : _162;
    assign _165 = _80 < _164;
    assign _166 = ~ _165;
    assign autopull_hit = _158 & _166;
    assign _168 = _149 & autopull_hit;
    assign out_hit = _168 & _169;
    assign out_refill_stall = out_hit & _696;
    assign _1479 = out_refill_stall | pull_clr;
    assign _1480 = _1479 | mov_osr;
    assign _1481 = _1480 | tx_pop_refill;
    assign _1483 = _1481 ? _1303 : _80;
    assign osr_cnt_next = out_shift ? _1485 : _1483;
    assign _1488 = _107 ? _778 : osr_cnt_next;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            osr_cnt_q <= _778;
        else
            osr_cnt_q <= _1488;
    end
    assign _80 = osr_cnt_q;
    assign _682 = { gnd,
                    _80 };
    assign _684 = _682 + _683;
    assign _686 = _684 < _685;
    assign _687 = ~ _686;
    assign osr_cnt_after = _687 ? _778 : _688;
    assign _691 = osr_cnt_after < _164;
    assign _692 = ~ _691;
    assign _158 = _102[17:17];
    assign _408 = _102[18:18];
    assign _392 = _388[5:0];
    assign _387 = { gnd,
                    _154 };
    assign vdd = 1'b1;
    assign _896 = ~ in_thr_hit;
    assign in_shift = in_now & _896;
    assign _1493 = in_shift ? isr_cnt_new : _83;
    assign _892 = ~ _82;
    assign push_fire = push_try & _892;
    assign _424 = word[5:5];
    assign _889 = ~ _424;
    assign _398 = { gnd,
                    _395 };
    assign _395 = _102[24:20];
    assign _397 = _395 == _1057;
    assign _400 = _397 ? _778 : _398;
    assign _420 = _83 < _400;
    assign _418 = word[6:6];
    assign _419 = _417 & _418;
    assign push_noop = _419 & _420;
    assign _422 = ~ push_noop;
    assign _416 = _137[5:5];
    assign _415 = attempt & ok;
    assign _417 = _415 & _416;
    assign push_try = _417 & _422;
    assign _890 = push_try & _889;
    assign push_drop = _890 & _82;
    assign push_clr = push_drop | push_fire;
    assign _82 = rx_full;
    assign _887 = ~ _82;
    assign _886 = in_now & in_thr_hit;
    assign in_push = _886 & _887;
    assign _1492 = in_push | push_clr;
    assign _1495 = _1492 ? _1303 : _1493;
    assign _884 = _150 == _971;
    assign out_isr = out_run & _884;
    assign _1496 = out_isr ? _154 : _1495;
    assign _881 = _619 == _971;
    assign mov_isr = _618 & _881;
    assign isr_cnt_next = mov_isr ? _1303 : _1496;
    assign _1500 = _107 ? _1303 : isr_cnt_next;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            isr_cnt_q <= _1303;
        else
            isr_cnt_q <= _1500;
    end
    assign _83 = isr_cnt_q;
    assign gnd = 1'b0;
    assign _386 = { gnd,
                    _83 };
    assign _388 = _386 + _387;
    assign _390 = _388 < _685;
    assign _391 = ~ _390;
    assign isr_cnt_new = _391 ? _778 : _392;
    assign _401 = isr_cnt_new < _400;
    assign _402 = ~ _401;
    assign _385 = _102[16:16];
    assign in_thr_hit = _385 & _402;
    assign _383 = ~ lcu_short;
    assign in_now = _376 & _383;
    assign _404 = in_now & in_thr_hit;
    assign in_stall = _404 & _82;
    assign _406 = ~ in_stall;
    assign _1504 = _410[76:76];
    assign _84 = _1504;
    assign lcu_short = in_lcu & _84;
    assign _381 = ~ lcu_short;
    assign _186 = word[7:5];
    assign _378 = _186 == _977;
    assign _375 = attempt & ok;
    assign _376 = _375 & _175;
    assign in_lcu = _376 & _378;
    assign _382 = in_lcu & _381;
    assign in_fire = _382 & _406;
    assign _374 = out_data[0:0];
    assign _86 = pinctrl;
    assign _173 = _86[4:0];
    assign _156 = _154 == _1301;
    assign _150 = word[7:5];
    assign _152 = _150 == _675;
    assign _153 = _149 & _152;
    assign out_pins1 = _153 & _156;
    assign _146 = word[4:0];
    assign _142 = word[7:5];
    assign _144 = _142 == _980;
    assign _140 = _137[9:9];
    assign _139 = attempt & ok;
    assign _141 = _139 & _140;
    assign set_lcu_fire = _141 & _144;
    assign _88 = in_sel;
    assign _90 = lcu_wdata;
    assign _92 = lcu_reg;
    assign _94 = lcu_wr;
    assign _96 = rst_n;
    assign _98 = clk;
    lcu
        lcu
        ( .clk(_98),
          .rst_n(_96),
          .wr(_94),
          .wr_reg(_92),
          .wdata(_90),
          .pins(_88),
          .set_fire(set_lcu_fire),
          .set_imm(_146),
          .out_pins1(out_pins1),
          .out_proc(out_run),
          .out_base(_173),
          .out_data0(_374),
          .in_fire(in_fire),
          .in_n(_154),
          .in_right(_408),
          .rxcfg_rd(_410[204:173]),
          .poly_rd(_410[172:141]),
          .cfg_rd(_410[140:109]),
          .crc(_410[108:77]),
          .in_short(_410[76:76]),
          .in_val(_410[75:44]),
          .dm(_410[43:12]),
          .level(_410[11:11]),
          .coded(_410[10:10]),
          .no_shift(_410[9:9]),
          .stuff_out(_410[8:8]),
          .vpins(_410[7:0]) );
    assign _1505 = _410[9:9];
    assign _99 = _1505;
    assign _679 = ~ _99;
    assign out_shift = out_run & _679;
    assign _681 = out_shift & _158;
    assign _693 = _681 & _692;
    assign out_refill_after = _693 & _694;
    assign _698 = out_refill_after | out_refill_stall;
    assign _701 = _698 | pull_data;
    assign _724 = _701 | tx_pop_refill;
    assign osr_next = _724 ? _52 : _876;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            osr_q <= _1369;
        else
            osr_q <= osr_next;
    end
    assign _100 = osr_q;
    assign _316 = _175 ? _315 : _100;
    assign _185 = _180[0:0];
    assign _320 = _185 ? _319 : _316;
    assign _184 = _180[1:1];
    assign _324 = _184 ? _323 : _320;
    assign _183 = _180[2:2];
    assign _328 = _183 ? _327 : _324;
    assign _182 = _180[3:3];
    assign _332 = _182 ? _331 : _328;
    assign _180 = _177[4:0];
    assign _181 = _180[4:4];
    assign _336 = _181 ? _335 : _332;
    assign _154 = _137[27:22];
    assign _177 = _778 - _154;
    assign _179 = _177 == _778;
    assign _337 = _179 ? _1369 : _336;
    assign _175 = _137[3:3];
    assign shift_b_out = _175 ? _370 : _337;
    assign _102 = shiftctrl;
    assign _174 = _102[19:19];
    assign out_data = _174 ? _372 : shift_b_out;
    assign _1506 = out_data[15:0];
    assign _619 = word[7:5];
    assign _660 = _619 == _977;
    assign _617 = _137[7:7];
    assign _616 = attempt & ok;
    assign _618 = _616 & _617;
    assign mov_exec = _618 & _660;
    assign exec_lo16 = mov_exec ? _1507 : _1506;
    assign _1509 = exec_set ? exec_lo16 : _103;
    assign latch_instr_next = _109 ? _50 : _1509;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            latch_instr_q <= _1512;
        else
            latch_instr_q <= latch_instr_next;
    end
    assign _103 = latch_instr_q;
    assign _105 = imem_word;
    assign word = _110 ? _103 : _105;
    decode
        decode
        ( .instr(word),
          .sideset_count(_134),
          .side_en(_135),
          .bit_count(_137[27:22]),
          .delay(_137[21:17]),
          .side_value(_137[16:12]),
          .side_valid(_137[11:11]),
          .uses_lcu(_137[10:10]),
          .is_set(_137[9:9]),
          .is_irq(_137[8:8]),
          .is_mov(_137[7:7]),
          .is_pull(_137[6:6]),
          .is_push(_137[5:5]),
          .is_out(_137[4:4]),
          .is_in(_137[3:3]),
          .is_wait(_137[2:2]),
          .is_jmp(_137[1:1]),
          .legal(_137[0:0]) );
    assign ok = _137[0:0];
    assign _147 = attempt & ok;
    assign _149 = _147 & _148;
    assign out_run = _149 & _171;
    assign out_exec = out_run & _657;
    assign exec_set = out_exec | mov_exec;
    assign _1515 = exec_set ? vdd : _1514;
    assign _107 = restart;
    assign _1516 = _107 ? gnd : _1515;
    assign _109 = instr_write;
    assign latch_valid_next = _109 ? vdd : _1516;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            latch_valid_q <= gnd;
        else
            latch_valid_q <= latch_valid_next;
    end
    assign _110 = latch_valid_q;
    assign forced_act = _110 & _36;
    assign attempt_latch = forced_act | _127;
    assign attempt = attempt_latch | attempt_imem;
    assign _563 = attempt & ok;
    assign _565 = _563 & _564;
    assign jmp_taken = _565 & jmp_cond_val;
    assign _615 = jmp_taken | out_pc;
    assign pc_write_now = _615 | mov_pc;
    assign pc_next = pc_write_now ? pc_target : _1430;
    always @(posedge _98 or negedge _96) begin
        if (_96 == 0)
            pc_q <= _1057;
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
    assign phase = _414;
    assign lcu_cfg_rd = _413;
    assign lcu_poly_rd = _412;
    assign lcu_rxcfg_rd = _411;
    assign lcu_crc_rd = _61;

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

    wire [31:0] _171;
    wire [31:0] _338;
    wire [31:0] _337;
    wire [31:0] _336;
    wire [31:0] _335;
    wire [15:0] _333;
    wire [31:0] _334;
    wire [26:0] _330;
    wire [31:0] _332;
    wire [30:0] _328;
    wire [31:0] _329;
    reg [31:0] _344;
    wire [31:0] _372;
    wire [31:0] _371;
    wire [31:0] _370;
    wire [31:0] _369;
    wire [31:0] _368;
    wire [31:0] _366;
    wire [31:0] _363;
    reg [31:0] _378;
    wire [31:0] _406;
    wire [31:0] _405;
    wire [31:0] _404;
    wire [31:0] _403;
    wire [31:0] _402;
    wire [31:0] _400;
    wire [31:0] _397;
    wire [3:0] _5;
    reg [31:0] _412;
    wire [15:0] _430;
    wire [15:0] _429;
    wire [15:0] _431;
    wire [24:0] _433;
    wire [24:0] _432;
    wire [24:0] _434;
    wire [24:0] _435;
    wire [24:0] _436;
    wire [24:0] _437;
    wire _439;
    wire _438;
    wire _440;
    wire _327;
    wire _361;
    wire _395;
    wire [31:0] _441;
    wire [31:0] _343;
    wire [31:0] _377;
    wire [31:0] _411;
    wire [31:0] _442;
    wire [31:0] _342;
    wire [31:0] _376;
    wire [31:0] _410;
    wire [31:0] _443;
    wire [31:0] _341;
    wire [31:0] _375;
    wire [31:0] _409;
    wire [31:0] _444;
    wire [31:0] _340;
    wire [31:0] _374;
    wire [31:0] _408;
    wire [31:0] _445;
    wire [31:0] _339;
    wire [31:0] _373;
    wire [31:0] _407;
    wire [4:0] _447;
    wire [4:0] _446;
    wire [4:0] _448;
    wire _531;
    wire _530;
    wire _529;
    wire [4:0] _528;
    wire _527;
    wire _526;
    wire _525;
    wire _523;
    wire _522;
    wire _521;
    wire _519;
    wire _518;
    wire _517;
    wire _516;
    wire _515;
    wire [31:0] _44;
    wire _514;
    wire [31:0] _532;
    wire _511;
    wire _510;
    wire _509;
    wire _507;
    wire _506;
    wire _505;
    wire _503;
    wire _488;
    wire _473;
    wire _457;
    wire _456;
    wire _455;
    wire _454;
    wire _453;
    wire _452;
    wire gnd;
    wire [31:0] _512;
    wire [31:0] _46;
    wire [31:0] _449;
    wire [31:0] _47;
    wire [31:0] _450;
    wire [31:0] _513;
    wire [31:0] _533;
    reg [31:0] fdebug_q;
    wire _567;
    wire _566;
    wire _565;
    wire _564;
    wire _562;
    wire _561;
    wire _560;
    wire _559;
    wire _557;
    wire _556;
    wire _555;
    wire _554;
    wire _552;
    wire _551;
    wire _550;
    wire _549;
    wire _547;
    wire _546;
    wire _545;
    wire _544;
    wire _542;
    wire _541;
    wire _540;
    wire _539;
    wire [7:0] _537;
    wire [31:0] _568;
    wire _576;
    wire _575;
    wire _574;
    wire [31:0] _585;
    wire [31:0] _592;
    wire _578;
    wire [31:0] _594;
    wire [31:0] _589;
    wire _579;
    wire [31:0] _591;
    wire [31:0] _586;
    wire _580;
    wire [31:0] _588;
    reg [31:0] rxf_data_0;
    wire _426;
    wire [31:0] _427;
    wire _421;
    wire _420;
    wire [1:0] _422;
    wire [29:0] _419;
    wire [31:0] _423;
    wire [31:0] _53;
    wire [31:0] _55;
    wire [31:0] _57;
    wire [31:0] _59;
    wire [31:0] _61;
    wire [31:0] _414;
    wire [31:0] _415;
    wire [31:0] _416;
    wire [31:0] _417;
    wire [31:0] _418;
    wire [31:0] _424;
    wire [31:0] _428;
    wire [31:0] _615;
    wire [7:0] _616;
    wire [7:0] _617;
    wire [31:0] _63;
    wire [31:0] _629;
    wire [31:0] _630;
    wire [31:0] _627;
    wire [31:0] _626;
    wire [31:0] _628;
    wire [31:0] _631;
    wire [31:0] _625;
    wire [31:0] _632;
    wire [31:0] _623;
    wire [31:0] _622;
    wire [31:0] _624;
    wire [31:0] _633;
    wire [31:0] _621;
    wire [31:0] _634;
    wire [31:0] _619;
    wire [31:0] _618;
    wire [31:0] _620;
    wire [31:0] _635;
    reg [31:0] pins_oe_q;
    wire [31:0] _65;
    wire [31:0] _650;
    wire [31:0] _651;
    wire [31:0] _648;
    wire [31:0] _647;
    wire [31:0] _649;
    wire [31:0] _652;
    wire [31:0] _646;
    wire [31:0] _653;
    wire [31:0] _644;
    wire [31:0] _643;
    wire [31:0] _645;
    wire [31:0] _654;
    wire [31:0] _642;
    wire [31:0] _655;
    wire [31:0] _640;
    wire _324;
    wire _323;
    wire _322;
    wire _321;
    wire _662;
    wire _663;
    wire _66;
    wire [7:0] _68;
    wire [7:0] _608;
    wire [7:0] _606;
    wire [7:0] _605;
    wire [7:0] _607;
    wire [7:0] _609;
    wire [7:0] _70;
    wire [7:0] _600;
    wire _358;
    wire _357;
    wire _356;
    wire _355;
    wire _666;
    wire _667;
    wire _71;
    wire [3:0] _548;
    wire [3:0] _72;
    wire _583;
    wire _73;
    wire [3:0] _553;
    wire [3:0] _74;
    wire _571;
    wire _75;
    wire [1:0] _483;
    wire _484;
    wire _485;
    wire [31:0] _482;
    wire _481;
    wire _480;
    wire _478;
    wire _479;
    wire _476;
    wire _475;
    wire _474;
    wire [77:0] _487;
    wire [31:0] _668;
    wire [31:0] _76;
    wire [4:0] _365;
    wire [31:0] _78;
    wire _664;
    wire [5:0] _665;
    reg [15:0] _1053;
    wire [15:0] _79;
    wire _353;
    wire _354;
    wire [31:0] _81;
    wire [31:0] _83;
    wire [31:0] _85;
    wire [7:0] _351;
    wire [31:0] _87;
    wire [15:0] _350;
    wire _349;
    wire _348;
    wire _347;
    wire [499:0] _360;
    wire [7:0] _598;
    wire [31:0] _89;
    wire [1:0] _91;
    wire [3:0] _93;
    wire _392;
    wire [3:0] _95;
    wire _391;
    wire [3:0] _97;
    wire _390;
    wire _389;
    wire _1056;
    wire _1057;
    wire _98;
    wire [3:0] _558;
    wire [3:0] _99;
    wire _584;
    wire _100;
    wire [3:0] _563;
    wire [3:0] _101;
    wire _572;
    wire _102;
    wire [1:0] _498;
    wire _499;
    wire _500;
    wire [31:0] _497;
    wire _496;
    wire _495;
    wire _493;
    wire _494;
    wire _491;
    wire _490;
    wire _489;
    wire [77:0] _502;
    wire [31:0] _1058;
    wire [31:0] _103;
    wire [4:0] _399;
    wire [31:0] _105;
    wire _1054;
    wire [5:0] _1055;
    reg [15:0] _1059;
    wire [15:0] _106;
    wire _387;
    wire _388;
    wire [31:0] _108;
    wire [31:0] _110;
    wire [31:0] _112;
    wire [7:0] _385;
    wire [31:0] _114;
    wire [15:0] _384;
    wire _383;
    wire _382;
    wire _381;
    wire [499:0] _394;
    wire [7:0] _597;
    wire [7:0] _599;
    wire [7:0] _601;
    wire [7:0] _602;
    wire [7:0] _603;
    wire [7:0] _604;
    wire [7:0] _610;
    wire [7:0] _611;
    reg [7:0] irq_q;
    wire [7:0] _115;
    wire [3:0] _538;
    wire [3:0] _116;
    wire _582;
    wire _117;
    wire [3:0] _543;
    wire [3:0] _118;
    wire _570;
    wire _119;
    wire [1:0] _468;
    wire [1:0] _121;
    wire _469;
    wire _123;
    wire _470;
    wire [31:0] _467;
    wire _466;
    wire _465;
    wire [31:0] _125;
    wire [1:0] _127;
    wire _463;
    wire _129;
    wire _464;
    wire [3:0] _131;
    wire _461;
    wire _460;
    wire _459;
    wire [77:0] _472;
    wire [31:0] _1060;
    wire [31:0] _132;
    wire _318;
    wire _317;
    wire _316;
    wire _319;
    wire _314;
    wire _313;
    wire _312;
    wire _315;
    wire _310;
    wire _309;
    wire _308;
    wire _311;
    wire _306;
    wire _305;
    wire _304;
    wire _307;
    wire _302;
    wire _301;
    wire _300;
    wire _303;
    wire _298;
    wire _297;
    wire _296;
    wire _299;
    wire _294;
    wire _293;
    wire _292;
    wire _295;
    wire _290;
    wire _289;
    wire _288;
    wire _291;
    wire _286;
    wire _285;
    wire _284;
    wire _287;
    wire _282;
    wire _281;
    wire _280;
    wire _283;
    wire _278;
    wire _277;
    wire _276;
    wire _279;
    wire _274;
    wire _273;
    wire _272;
    wire _275;
    wire _270;
    wire _269;
    wire _268;
    wire _271;
    wire _266;
    wire _265;
    wire _264;
    wire _267;
    wire _262;
    wire _261;
    wire _260;
    wire _263;
    wire _258;
    wire _257;
    wire _256;
    wire _259;
    wire _254;
    wire _253;
    wire _252;
    wire _255;
    wire _250;
    wire _249;
    wire _248;
    wire _251;
    wire _246;
    wire _245;
    wire _244;
    wire _247;
    wire _242;
    wire _241;
    wire _240;
    wire _243;
    wire _238;
    wire _237;
    wire _236;
    wire _239;
    wire _234;
    wire _233;
    wire _232;
    wire _235;
    wire _230;
    wire _229;
    wire _228;
    wire _231;
    wire _226;
    wire _225;
    wire _224;
    wire _227;
    wire _222;
    wire _221;
    wire _220;
    wire _223;
    wire _218;
    wire _217;
    wire _216;
    wire _219;
    wire _214;
    wire _213;
    wire _212;
    wire _215;
    wire _210;
    wire _209;
    wire _208;
    wire _211;
    wire _206;
    wire _205;
    wire _204;
    wire _207;
    wire _202;
    wire _201;
    wire _200;
    wire _203;
    wire _198;
    wire _197;
    wire _196;
    wire _199;
    wire _194;
    wire vdd;
    wire [31:0] _134;
    reg [31:0] in_r1;
    reg [31:0] in_r2;
    reg [31:0] in_r3;
    wire _193;
    wire [31:0] _136;
    wire _182;
    wire _195;
    wire [31:0] in_sel;
    wire [5:0] _1049;
    wire _1050;
    wire _1051;
    reg [15:0] imem_63;
    wire [5:0] _1043;
    wire _1044;
    wire _1045;
    reg [15:0] imem_62;
    wire [5:0] _1037;
    wire _1038;
    wire _1039;
    reg [15:0] imem_61;
    wire [5:0] _1031;
    wire _1032;
    wire _1033;
    reg [15:0] imem_60;
    wire [5:0] _1025;
    wire _1026;
    wire _1027;
    reg [15:0] imem_59;
    wire [5:0] _1019;
    wire _1020;
    wire _1021;
    reg [15:0] imem_58;
    wire [5:0] _1013;
    wire _1014;
    wire _1015;
    reg [15:0] imem_57;
    wire [5:0] _1007;
    wire _1008;
    wire _1009;
    reg [15:0] imem_56;
    wire [5:0] _1001;
    wire _1002;
    wire _1003;
    reg [15:0] imem_55;
    wire [5:0] _995;
    wire _996;
    wire _997;
    reg [15:0] imem_54;
    wire [5:0] _989;
    wire _990;
    wire _991;
    reg [15:0] imem_53;
    wire [5:0] _983;
    wire _984;
    wire _985;
    reg [15:0] imem_52;
    wire [5:0] _977;
    wire _978;
    wire _979;
    reg [15:0] imem_51;
    wire [5:0] _971;
    wire _972;
    wire _973;
    reg [15:0] imem_50;
    wire [5:0] _965;
    wire _966;
    wire _967;
    reg [15:0] imem_49;
    wire [5:0] _959;
    wire _960;
    wire _961;
    reg [15:0] imem_48;
    wire [5:0] _953;
    wire _954;
    wire _955;
    reg [15:0] imem_47;
    wire [5:0] _947;
    wire _948;
    wire _949;
    reg [15:0] imem_46;
    wire [5:0] _941;
    wire _942;
    wire _943;
    reg [15:0] imem_45;
    wire [5:0] _935;
    wire _936;
    wire _937;
    reg [15:0] imem_44;
    wire [5:0] _929;
    wire _930;
    wire _931;
    reg [15:0] imem_43;
    wire [5:0] _923;
    wire _924;
    wire _925;
    reg [15:0] imem_42;
    wire [5:0] _917;
    wire _918;
    wire _919;
    reg [15:0] imem_41;
    wire [5:0] _911;
    wire _912;
    wire _913;
    reg [15:0] imem_40;
    wire [5:0] _905;
    wire _906;
    wire _907;
    reg [15:0] imem_39;
    wire [5:0] _899;
    wire _900;
    wire _901;
    reg [15:0] imem_38;
    wire [5:0] _893;
    wire _894;
    wire _895;
    reg [15:0] imem_37;
    wire [5:0] _887;
    wire _888;
    wire _889;
    reg [15:0] imem_36;
    wire [5:0] _881;
    wire _882;
    wire _883;
    reg [15:0] imem_35;
    wire [5:0] _875;
    wire _876;
    wire _877;
    reg [15:0] imem_34;
    wire [5:0] _869;
    wire _870;
    wire _871;
    reg [15:0] imem_33;
    wire [5:0] _863;
    wire _864;
    wire _865;
    reg [15:0] imem_32;
    wire [5:0] _857;
    wire _858;
    wire _859;
    reg [15:0] imem_31;
    wire [5:0] _851;
    wire _852;
    wire _853;
    reg [15:0] imem_30;
    wire [5:0] _845;
    wire _846;
    wire _847;
    reg [15:0] imem_29;
    wire [5:0] _839;
    wire _840;
    wire _841;
    reg [15:0] imem_28;
    wire [5:0] _833;
    wire _834;
    wire _835;
    reg [15:0] imem_27;
    wire [5:0] _827;
    wire _828;
    wire _829;
    reg [15:0] imem_26;
    wire [5:0] _821;
    wire _822;
    wire _823;
    reg [15:0] imem_25;
    wire [5:0] _815;
    wire _816;
    wire _817;
    reg [15:0] imem_24;
    wire [5:0] _809;
    wire _810;
    wire _811;
    reg [15:0] imem_23;
    wire [5:0] _803;
    wire _804;
    wire _805;
    reg [15:0] imem_22;
    wire [5:0] _797;
    wire _798;
    wire _799;
    reg [15:0] imem_21;
    wire [5:0] _791;
    wire _792;
    wire _793;
    reg [15:0] imem_20;
    wire [5:0] _785;
    wire _786;
    wire _787;
    reg [15:0] imem_19;
    wire [5:0] _779;
    wire _780;
    wire _781;
    reg [15:0] imem_18;
    wire [5:0] _773;
    wire _774;
    wire _775;
    reg [15:0] imem_17;
    wire [5:0] _767;
    wire _768;
    wire _769;
    reg [15:0] imem_16;
    wire [5:0] _761;
    wire _762;
    wire _763;
    reg [15:0] imem_15;
    wire [5:0] _755;
    wire _756;
    wire _757;
    reg [15:0] imem_14;
    wire [5:0] _749;
    wire _750;
    wire _751;
    reg [15:0] imem_13;
    wire [5:0] _743;
    wire _744;
    wire _745;
    reg [15:0] imem_12;
    wire [5:0] _737;
    wire _738;
    wire _739;
    reg [15:0] imem_11;
    wire [5:0] _731;
    wire _732;
    wire _733;
    reg [15:0] imem_10;
    wire [5:0] _725;
    wire _726;
    wire _727;
    reg [15:0] imem_9;
    wire [5:0] _719;
    wire _720;
    wire _721;
    reg [15:0] imem_8;
    wire [5:0] _713;
    wire _714;
    wire _715;
    reg [15:0] imem_7;
    wire [5:0] _707;
    wire _708;
    wire _709;
    reg [15:0] imem_6;
    wire [5:0] _701;
    wire _702;
    wire _703;
    reg [15:0] imem_5;
    wire [5:0] _695;
    wire _696;
    wire _697;
    reg [15:0] imem_4;
    wire [5:0] _689;
    wire _690;
    wire _691;
    reg [15:0] imem_3;
    wire [5:0] _683;
    wire _684;
    wire _685;
    reg [15:0] imem_2;
    wire [5:0] _677;
    wire _678;
    wire _679;
    reg [15:0] imem_1;
    wire [5:0] _671;
    wire [5:0] imem_write_idx;
    wire _672;
    wire _140;
    wire _673;
    wire [15:0] _142;
    reg [15:0] imem_0;
    wire [4:0] _331;
    wire [31:0] _144;
    wire _660;
    wire [5:0] _661;
    reg [15:0] _1061;
    wire [15:0] _145;
    wire [15:0] _147;
    wire [1:0] _149;
    wire _180;
    wire _151;
    wire _181;
    wire [31:0] _153;
    wire [31:0] _155;
    wire [31:0] _157;
    wire [7:0] _178;
    wire [31:0] _159;
    wire [15:0] _177;
    wire [3:0] _161;
    wire _176;
    wire [3:0] _163;
    wire _175;
    wire [3:0] _165;
    wire _174;
    wire _167;
    wire _169;
    wire [499:0] _326;
    wire [31:0] _639;
    wire [31:0] _641;
    wire [31:0] _656;
    reg [31:0] pins_out_q;
    assign _171 = 32'b00000000000000000000000000000000;
    assign _338 = _326[499:468];
    assign _337 = _326[467:436];
    assign _336 = _326[435:404];
    assign _335 = _326[403:372];
    assign _333 = 16'b0000000000000000;
    assign _334 = { _333,
                    _145 };
    assign _330 = 27'b000000000000000000000000000;
    assign _332 = { _330,
                    _331 };
    assign _328 = 31'b0000000000000000000000000000000;
    assign _329 = { _327,
                    _328 };
    always @* begin
        case (_5)
        0:
            _344 <= _171;
        1:
            _344 <= _329;
        2:
            _344 <= _171;
        3:
            _344 <= _332;
        4:
            _344 <= _334;
        5:
            _344 <= _171;
        6:
            _344 <= _171;
        7:
            _344 <= _335;
        8:
            _344 <= _336;
        9:
            _344 <= _337;
        10:
            _344 <= _338;
        11:
            _344 <= _339;
        12:
            _344 <= _340;
        13:
            _344 <= _341;
        14:
            _344 <= _342;
        default:
            _344 <= _343;
        endcase
    end
    assign _372 = _360[499:468];
    assign _371 = _360[467:436];
    assign _370 = _360[435:404];
    assign _369 = _360[403:372];
    assign _368 = { _333,
                    _79 };
    assign _366 = { _330,
                    _365 };
    assign _363 = { _361,
                    _328 };
    always @* begin
        case (_5)
        0:
            _378 <= _171;
        1:
            _378 <= _363;
        2:
            _378 <= _171;
        3:
            _378 <= _366;
        4:
            _378 <= _368;
        5:
            _378 <= _171;
        6:
            _378 <= _171;
        7:
            _378 <= _369;
        8:
            _378 <= _370;
        9:
            _378 <= _371;
        10:
            _378 <= _372;
        11:
            _378 <= _373;
        12:
            _378 <= _374;
        13:
            _378 <= _375;
        14:
            _378 <= _376;
        default:
            _378 <= _377;
        endcase
    end
    assign _406 = _394[499:468];
    assign _405 = _394[467:436];
    assign _404 = _394[435:404];
    assign _403 = _394[403:372];
    assign _402 = { _333,
                    _106 };
    assign _400 = { _330,
                    _399 };
    assign _397 = { _395,
                    _328 };
    assign _5 = dbg_sel;
    always @* begin
        case (_5)
        0:
            _412 <= _171;
        1:
            _412 <= _397;
        2:
            _412 <= _171;
        3:
            _412 <= _400;
        4:
            _412 <= _402;
        5:
            _412 <= _171;
        6:
            _412 <= _171;
        7:
            _412 <= _403;
        8:
            _412 <= _404;
        9:
            _412 <= _405;
        10:
            _412 <= _406;
        11:
            _412 <= _407;
        12:
            _412 <= _408;
        13:
            _412 <= _409;
        14:
            _412 <= _410;
        default:
            _412 <= _411;
        endcase
    end
    assign _430 = _428[15:0];
    assign _429 = _428[15:0];
    assign _431 = _429 ^ _430;
    assign _433 = _428[24:0];
    assign _432 = _428[24:0];
    assign _434 = _432 ^ _433;
    assign _435 = _326[371:347];
    assign _436 = _360[371:347];
    assign _437 = _394[371:347];
    assign _439 = _428[0:0];
    assign _438 = _428[0:0];
    assign _440 = _438 ^ _439;
    assign _327 = _326[346:346];
    assign _361 = _360[346:346];
    assign _395 = _394[346:346];
    assign _441 = _428 ^ _428;
    assign _343 = _326[345:314];
    assign _377 = _360[345:314];
    assign _411 = _394[345:314];
    assign _442 = _428 ^ _428;
    assign _342 = _326[313:282];
    assign _376 = _360[313:282];
    assign _410 = _394[313:282];
    assign _443 = _428 ^ _428;
    assign _341 = _326[281:250];
    assign _375 = _360[281:250];
    assign _409 = _394[281:250];
    assign _444 = _428 ^ _428;
    assign _340 = _326[249:218];
    assign _374 = _360[249:218];
    assign _408 = _394[249:218];
    assign _445 = _428 ^ _428;
    assign _339 = _326[217:186];
    assign _373 = _360[217:186];
    assign _407 = _394[217:186];
    assign _447 = _428[4:0];
    assign _446 = _428[4:0];
    assign _448 = _446 ^ _447;
    assign _531 = _44[0:0];
    assign _530 = _44[1:1];
    assign _529 = _44[2:2];
    assign _528 = 5'b00000;
    assign _527 = _44[8:8];
    assign _526 = _44[9:9];
    assign _525 = _44[10:10];
    assign _523 = _44[16:16];
    assign _522 = _44[17:17];
    assign _521 = _44[18:18];
    assign _519 = _44[24:24];
    assign _518 = _44[25:25];
    assign _517 = _44[26:26];
    assign _516 = _44[28:28];
    assign _515 = _44[29:29];
    assign _44 = fdebug_set;
    assign _514 = _44[30:30];
    assign _532 = { gnd,
                    _514,
                    _515,
                    _516,
                    gnd,
                    _517,
                    _518,
                    _519,
                    _528,
                    _521,
                    _522,
                    _523,
                    _528,
                    _525,
                    _526,
                    _527,
                    _528,
                    _529,
                    _530,
                    _531 };
    assign _511 = _394[184:184];
    assign _510 = _360[184:184];
    assign _509 = _326[184:184];
    assign _507 = _502[77:77];
    assign _506 = _487[77:77];
    assign _505 = _472[77:77];
    assign _503 = _502[38:38];
    assign _488 = _487[38:38];
    assign _473 = _472[38:38];
    assign _457 = _394[183:183];
    assign _456 = _360[183:183];
    assign _455 = _326[183:183];
    assign _454 = _394[185:185];
    assign _453 = _360[185:185];
    assign _452 = _326[185:185];
    assign gnd = 1'b0;
    assign _512 = { gnd,
                    _452,
                    _453,
                    _454,
                    gnd,
                    _455,
                    _456,
                    _457,
                    _528,
                    _473,
                    _488,
                    _503,
                    _528,
                    _505,
                    _506,
                    _507,
                    _528,
                    _509,
                    _510,
                    _511 };
    assign _46 = fdebug_clear;
    assign _449 = ~ _46;
    assign _47 = fdebug_q;
    assign _450 = _47 & _449;
    assign _513 = _450 | _512;
    assign _533 = _513 | _532;
    always @(posedge _169 or negedge _167) begin
        if (_167 == 0)
            fdebug_q <= _171;
        else
            fdebug_q <= _533;
    end
    assign _567 = _563[0:0];
    assign _566 = _563[1:1];
    assign _565 = _563[2:2];
    assign _564 = _563[3:3];
    assign _562 = _558[0:0];
    assign _561 = _558[1:1];
    assign _560 = _558[2:2];
    assign _559 = _558[3:3];
    assign _557 = _553[0:0];
    assign _556 = _553[1:1];
    assign _555 = _553[2:2];
    assign _554 = _553[3:3];
    assign _552 = _548[0:0];
    assign _551 = _548[1:1];
    assign _550 = _548[2:2];
    assign _549 = _548[3:3];
    assign _547 = _543[0:0];
    assign _546 = _543[1:1];
    assign _545 = _543[2:2];
    assign _544 = _543[3:3];
    assign _542 = _538[0:0];
    assign _541 = _538[1:1];
    assign _540 = _538[2:2];
    assign _539 = _538[3:3];
    assign _537 = 8'b00000000;
    assign _568 = { _537,
                    _539,
                    _540,
                    _541,
                    _542,
                    _544,
                    _545,
                    _546,
                    _547,
                    _549,
                    _550,
                    _551,
                    _552,
                    _554,
                    _555,
                    _556,
                    _557,
                    _559,
                    _560,
                    _561,
                    _562,
                    _564,
                    _565,
                    _566,
                    _567 };
    assign _576 = _502[36:36];
    assign _575 = _487[36:36];
    assign _574 = _472[36:36];
    assign _585 = { _528,
                    _570,
                    _571,
                    _572,
                    _528,
                    _574,
                    _575,
                    _576,
                    _528,
                    _578,
                    _579,
                    _580,
                    _528,
                    _582,
                    _583,
                    _584 };
    assign _592 = _472[70:39];
    assign _578 = _472[76:76];
    assign _594 = _578 ? _171 : _592;
    assign _589 = _487[70:39];
    assign _579 = _487[76:76];
    assign _591 = _579 ? _171 : _589;
    assign _586 = _502[70:39];
    assign _580 = _502[76:76];
    assign _588 = _580 ? _171 : _586;
    always @* begin
        case (_121)
        0:
            rxf_data_0 <= _588;
        1:
            rxf_data_0 <= _591;
        2:
            rxf_data_0 <= _594;
        default:
            rxf_data_0 <= _171;
        endcase
    end
    assign _426 = _93[3:3];
    assign _427 = { _328,
                    _426 };
    assign _421 = _95[3:3];
    assign _420 = _97[3:3];
    assign _422 = { _420,
                    _421 };
    assign _419 = 30'b000000000000000000000000000000;
    assign _423 = { _419,
                    _422 };
    assign _53 = ext3;
    assign _55 = pinctrl3;
    assign _57 = shiftctrl3;
    assign _59 = execctrl3;
    assign _61 = clkdiv3;
    assign _414 = _171 ^ _61;
    assign _415 = _414 ^ _59;
    assign _416 = _415 ^ _57;
    assign _417 = _416 ^ _55;
    assign _418 = _417 ^ _53;
    assign _424 = _418 ^ _423;
    assign _428 = _424 ^ _427;
    assign _615 = _428 ^ _428;
    assign _616 = _615[7:0];
    assign _617 = irq_q | _616;
    assign _63 = pins_oe_q;
    assign _629 = ~ _626;
    assign _630 = _629 & _63;
    assign _627 = _394[132:101];
    assign _626 = _394[100:69];
    assign _628 = _626 & _627;
    assign _631 = _628 | _630;
    assign _625 = ~ _622;
    assign _632 = _625 & _631;
    assign _623 = _360[132:101];
    assign _622 = _360[100:69];
    assign _624 = _622 & _623;
    assign _633 = _624 | _632;
    assign _621 = ~ _618;
    assign _634 = _621 & _633;
    assign _619 = _326[132:101];
    assign _618 = _326[100:69];
    assign _620 = _618 & _619;
    assign _635 = _620 | _634;
    always @(posedge _169 or negedge _167) begin
        if (_167 == 0)
            pins_oe_q <= _171;
        else
            pins_oe_q <= _635;
    end
    assign _65 = pins_out_q;
    assign _650 = ~ _647;
    assign _651 = _650 & _65;
    assign _648 = _394[68:37];
    assign _647 = _394[36:5];
    assign _649 = _647 & _648;
    assign _652 = _649 | _651;
    assign _646 = ~ _643;
    assign _653 = _646 & _652;
    assign _644 = _360[68:37];
    assign _643 = _360[36:5];
    assign _645 = _643 & _644;
    assign _654 = _645 | _653;
    assign _642 = ~ _639;
    assign _655 = _642 & _654;
    assign _640 = _326[68:37];
    assign _324 = _93[2:2];
    assign _323 = _95[2:2];
    assign _322 = _97[2:2];
    assign _321 = _144[0:0];
    assign _662 = imem_write_idx == _661;
    assign _663 = _140 & _662;
    assign _66 = _663;
    assign _68 = irq_force;
    assign _608 = _326[140:133];
    assign _606 = _360[140:133];
    assign _605 = _394[140:133];
    assign _607 = _605 | _606;
    assign _609 = _607 | _608;
    assign _70 = irq_clear;
    assign _600 = _326[148:141];
    assign _358 = _93[1:1];
    assign _357 = _95[1:1];
    assign _356 = _97[1:1];
    assign _355 = _78[0:0];
    assign _666 = imem_write_idx == _665;
    assign _667 = _140 & _666;
    assign _71 = _667;
    assign _548 = _487[74:71];
    assign _72 = _548;
    assign _583 = _487[75:75];
    assign _73 = _583;
    assign _553 = _487[35:32];
    assign _74 = _553;
    assign _571 = _487[37:37];
    assign _75 = _571;
    assign _483 = 2'b01;
    assign _484 = _121 == _483;
    assign _485 = _123 & _484;
    assign _482 = _360[182:151];
    assign _481 = _360[150:150];
    assign _480 = _360[149:149];
    assign _478 = _127 == _483;
    assign _479 = _129 & _478;
    assign _476 = _131[1:1];
    assign _475 = _83[31:31];
    assign _474 = _83[30:30];
    fifo_join
        fifo_join_0
        ( .clk(_169),
          .rst_n(_167),
          .join_tx(_474),
          .join_rx(_475),
          .flush(_476),
          .host_tx_push(_479),
          .host_tx_data(_125),
          .sm_tx_pop(_480),
          .sm_rx_push(_481),
          .sm_rx_data(_482),
          .host_rx_pop(_485),
          .rx_underflow(_487[77:77]),
          .rx_empty(_487[76:76]),
          .rx_full(_487[75:75]),
          .rx_level(_487[74:71]),
          .rx_head(_487[70:39]),
          .tx_dropped(_487[38:38]),
          .tx_empty(_487[37:37]),
          .tx_full(_487[36:36]),
          .tx_level(_487[35:32]),
          .tx_head(_487[31:0]) );
    assign _668 = _487[31:0];
    assign _76 = _668;
    assign _365 = _360[4:0];
    assign _78 = ext1;
    assign _664 = _78[0:0];
    assign _665 = { _664,
                    _365 };
    always @* begin
        case (_665)
        0:
            _1053 <= imem_0;
        1:
            _1053 <= imem_1;
        2:
            _1053 <= imem_2;
        3:
            _1053 <= imem_3;
        4:
            _1053 <= imem_4;
        5:
            _1053 <= imem_5;
        6:
            _1053 <= imem_6;
        7:
            _1053 <= imem_7;
        8:
            _1053 <= imem_8;
        9:
            _1053 <= imem_9;
        10:
            _1053 <= imem_10;
        11:
            _1053 <= imem_11;
        12:
            _1053 <= imem_12;
        13:
            _1053 <= imem_13;
        14:
            _1053 <= imem_14;
        15:
            _1053 <= imem_15;
        16:
            _1053 <= imem_16;
        17:
            _1053 <= imem_17;
        18:
            _1053 <= imem_18;
        19:
            _1053 <= imem_19;
        20:
            _1053 <= imem_20;
        21:
            _1053 <= imem_21;
        22:
            _1053 <= imem_22;
        23:
            _1053 <= imem_23;
        24:
            _1053 <= imem_24;
        25:
            _1053 <= imem_25;
        26:
            _1053 <= imem_26;
        27:
            _1053 <= imem_27;
        28:
            _1053 <= imem_28;
        29:
            _1053 <= imem_29;
        30:
            _1053 <= imem_30;
        31:
            _1053 <= imem_31;
        32:
            _1053 <= imem_32;
        33:
            _1053 <= imem_33;
        34:
            _1053 <= imem_34;
        35:
            _1053 <= imem_35;
        36:
            _1053 <= imem_36;
        37:
            _1053 <= imem_37;
        38:
            _1053 <= imem_38;
        39:
            _1053 <= imem_39;
        40:
            _1053 <= imem_40;
        41:
            _1053 <= imem_41;
        42:
            _1053 <= imem_42;
        43:
            _1053 <= imem_43;
        44:
            _1053 <= imem_44;
        45:
            _1053 <= imem_45;
        46:
            _1053 <= imem_46;
        47:
            _1053 <= imem_47;
        48:
            _1053 <= imem_48;
        49:
            _1053 <= imem_49;
        50:
            _1053 <= imem_50;
        51:
            _1053 <= imem_51;
        52:
            _1053 <= imem_52;
        53:
            _1053 <= imem_53;
        54:
            _1053 <= imem_54;
        55:
            _1053 <= imem_55;
        56:
            _1053 <= imem_56;
        57:
            _1053 <= imem_57;
        58:
            _1053 <= imem_58;
        59:
            _1053 <= imem_59;
        60:
            _1053 <= imem_60;
        61:
            _1053 <= imem_61;
        62:
            _1053 <= imem_62;
        default:
            _1053 <= imem_63;
        endcase
    end
    assign _79 = _1053;
    assign _353 = _149 == _483;
    assign _354 = _151 & _353;
    assign _81 = pinctrl1;
    assign _83 = shiftctrl1;
    assign _85 = execctrl1;
    assign _351 = _87[15:8];
    assign _87 = clkdiv1;
    assign _350 = _87[31:16];
    assign _349 = _161[1:1];
    assign _348 = _163[1:1];
    assign _347 = _165[1:1];
    sm
        sm_0
        ( .clk(_169),
          .rst_n(_167),
          .sm_num(_483),
          .enable(_347),
          .restart(_348),
          .clkdiv_restart(_349),
          .clkdiv_int(_350),
          .clkdiv_frac(_351),
          .execctrl(_85),
          .shiftctrl(_83),
          .pinctrl(_81),
          .instr_write(_354),
          .instr_data(_147),
          .imem_word(_79),
          .in_sel(in_sel),
          .tx_head(_76),
          .tx_empty(_75),
          .tx_level(_74),
          .rx_full(_73),
          .rx_level(_72),
          .irq_q(_115),
          .imem_abandon(_71),
          .page(_355),
          .halt(_356),
          .step(_357),
          .lcu_wr(_358),
          .lcu_reg(_91),
          .lcu_wdata(_89),
          .lcu_crc_rd(_360[499:468]),
          .lcu_rxcfg_rd(_360[467:436]),
          .lcu_poly_rd(_360[435:404]),
          .lcu_cfg_rd(_360[403:372]),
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
    assign _598 = _360[148:141];
    assign _89 = lcu_wdata;
    assign _91 = lcu_reg;
    assign _93 = lcu_write;
    assign _392 = _93[0:0];
    assign _95 = step;
    assign _391 = _95[0:0];
    assign _97 = halt;
    assign _390 = _97[0:0];
    assign _389 = _105[0:0];
    assign _1056 = imem_write_idx == _1055;
    assign _1057 = _140 & _1056;
    assign _98 = _1057;
    assign _558 = _502[74:71];
    assign _99 = _558;
    assign _584 = _502[75:75];
    assign _100 = _584;
    assign _563 = _502[35:32];
    assign _101 = _563;
    assign _572 = _502[37:37];
    assign _102 = _572;
    assign _498 = 2'b00;
    assign _499 = _121 == _498;
    assign _500 = _123 & _499;
    assign _497 = _394[182:151];
    assign _496 = _394[150:150];
    assign _495 = _394[149:149];
    assign _493 = _127 == _498;
    assign _494 = _129 & _493;
    assign _491 = _131[0:0];
    assign _490 = _110[31:31];
    assign _489 = _110[30:30];
    fifo_join
        fifo_join
        ( .clk(_169),
          .rst_n(_167),
          .join_tx(_489),
          .join_rx(_490),
          .flush(_491),
          .host_tx_push(_494),
          .host_tx_data(_125),
          .sm_tx_pop(_495),
          .sm_rx_push(_496),
          .sm_rx_data(_497),
          .host_rx_pop(_500),
          .rx_underflow(_502[77:77]),
          .rx_empty(_502[76:76]),
          .rx_full(_502[75:75]),
          .rx_level(_502[74:71]),
          .rx_head(_502[70:39]),
          .tx_dropped(_502[38:38]),
          .tx_empty(_502[37:37]),
          .tx_full(_502[36:36]),
          .tx_level(_502[35:32]),
          .tx_head(_502[31:0]) );
    assign _1058 = _502[31:0];
    assign _103 = _1058;
    assign _399 = _394[4:0];
    assign _105 = ext0;
    assign _1054 = _105[0:0];
    assign _1055 = { _1054,
                     _399 };
    always @* begin
        case (_1055)
        0:
            _1059 <= imem_0;
        1:
            _1059 <= imem_1;
        2:
            _1059 <= imem_2;
        3:
            _1059 <= imem_3;
        4:
            _1059 <= imem_4;
        5:
            _1059 <= imem_5;
        6:
            _1059 <= imem_6;
        7:
            _1059 <= imem_7;
        8:
            _1059 <= imem_8;
        9:
            _1059 <= imem_9;
        10:
            _1059 <= imem_10;
        11:
            _1059 <= imem_11;
        12:
            _1059 <= imem_12;
        13:
            _1059 <= imem_13;
        14:
            _1059 <= imem_14;
        15:
            _1059 <= imem_15;
        16:
            _1059 <= imem_16;
        17:
            _1059 <= imem_17;
        18:
            _1059 <= imem_18;
        19:
            _1059 <= imem_19;
        20:
            _1059 <= imem_20;
        21:
            _1059 <= imem_21;
        22:
            _1059 <= imem_22;
        23:
            _1059 <= imem_23;
        24:
            _1059 <= imem_24;
        25:
            _1059 <= imem_25;
        26:
            _1059 <= imem_26;
        27:
            _1059 <= imem_27;
        28:
            _1059 <= imem_28;
        29:
            _1059 <= imem_29;
        30:
            _1059 <= imem_30;
        31:
            _1059 <= imem_31;
        32:
            _1059 <= imem_32;
        33:
            _1059 <= imem_33;
        34:
            _1059 <= imem_34;
        35:
            _1059 <= imem_35;
        36:
            _1059 <= imem_36;
        37:
            _1059 <= imem_37;
        38:
            _1059 <= imem_38;
        39:
            _1059 <= imem_39;
        40:
            _1059 <= imem_40;
        41:
            _1059 <= imem_41;
        42:
            _1059 <= imem_42;
        43:
            _1059 <= imem_43;
        44:
            _1059 <= imem_44;
        45:
            _1059 <= imem_45;
        46:
            _1059 <= imem_46;
        47:
            _1059 <= imem_47;
        48:
            _1059 <= imem_48;
        49:
            _1059 <= imem_49;
        50:
            _1059 <= imem_50;
        51:
            _1059 <= imem_51;
        52:
            _1059 <= imem_52;
        53:
            _1059 <= imem_53;
        54:
            _1059 <= imem_54;
        55:
            _1059 <= imem_55;
        56:
            _1059 <= imem_56;
        57:
            _1059 <= imem_57;
        58:
            _1059 <= imem_58;
        59:
            _1059 <= imem_59;
        60:
            _1059 <= imem_60;
        61:
            _1059 <= imem_61;
        62:
            _1059 <= imem_62;
        default:
            _1059 <= imem_63;
        endcase
    end
    assign _106 = _1059;
    assign _387 = _149 == _498;
    assign _388 = _151 & _387;
    assign _108 = pinctrl0;
    assign _110 = shiftctrl0;
    assign _112 = execctrl0;
    assign _385 = _114[15:8];
    assign _114 = clkdiv0;
    assign _384 = _114[31:16];
    assign _383 = _161[0:0];
    assign _382 = _163[0:0];
    assign _381 = _165[0:0];
    sm
        sm
        ( .clk(_169),
          .rst_n(_167),
          .sm_num(_498),
          .enable(_381),
          .restart(_382),
          .clkdiv_restart(_383),
          .clkdiv_int(_384),
          .clkdiv_frac(_385),
          .execctrl(_112),
          .shiftctrl(_110),
          .pinctrl(_108),
          .instr_write(_388),
          .instr_data(_147),
          .imem_word(_106),
          .in_sel(in_sel),
          .tx_head(_103),
          .tx_empty(_102),
          .tx_level(_101),
          .rx_full(_100),
          .rx_level(_99),
          .irq_q(_115),
          .imem_abandon(_98),
          .page(_389),
          .halt(_390),
          .step(_391),
          .lcu_wr(_392),
          .lcu_reg(_91),
          .lcu_wdata(_89),
          .lcu_crc_rd(_394[499:468]),
          .lcu_rxcfg_rd(_394[467:436]),
          .lcu_poly_rd(_394[435:404]),
          .lcu_cfg_rd(_394[403:372]),
          .phase(_394[371:347]),
          .exec_stalled(_394[346:346]),
          .dbg_cnt(_394[345:314]),
          .osr(_394[313:282]),
          .isr(_394[281:250]),
          .y(_394[249:218]),
          .x(_394[217:186]),
          .illegal(_394[185:185]),
          .rxstall(_394[184:184]),
          .txstall(_394[183:183]),
          .rx_push_data(_394[182:151]),
          .rx_push(_394[150:150]),
          .tx_pop(_394[149:149]),
          .irq_clr(_394[148:141]),
          .irq_set(_394[140:133]),
          .dir_val(_394[132:101]),
          .dir_mask(_394[100:69]),
          .lvl_val(_394[68:37]),
          .lvl_mask(_394[36:5]),
          .pc(_394[4:0]) );
    assign _597 = _394[148:141];
    assign _599 = _597 | _598;
    assign _601 = _599 | _600;
    assign _602 = _601 | _70;
    assign _603 = ~ _602;
    assign _604 = _115 & _603;
    assign _610 = _604 | _609;
    assign _611 = _610 | _68;
    always @(posedge _169 or negedge _167) begin
        if (_167 == 0)
            irq_q <= _537;
        else
            irq_q <= _611;
    end
    assign _115 = irq_q;
    assign _538 = _472[74:71];
    assign _116 = _538;
    assign _582 = _472[75:75];
    assign _117 = _582;
    assign _543 = _472[35:32];
    assign _118 = _543;
    assign _570 = _472[37:37];
    assign _119 = _570;
    assign _468 = 2'b10;
    assign _121 = rxf_sm;
    assign _469 = _121 == _468;
    assign _123 = rxf_pop;
    assign _470 = _123 & _469;
    assign _467 = _326[182:151];
    assign _466 = _326[150:150];
    assign _465 = _326[149:149];
    assign _125 = txf_data;
    assign _127 = txf_sm;
    assign _463 = _127 == _468;
    assign _129 = txf_push;
    assign _464 = _129 & _463;
    assign _131 = fifo_flush;
    assign _461 = _131[2:2];
    assign _460 = _155[31:31];
    assign _459 = _155[30:30];
    fifo_join
        fifo_join_1
        ( .clk(_169),
          .rst_n(_167),
          .join_tx(_459),
          .join_rx(_460),
          .flush(_461),
          .host_tx_push(_464),
          .host_tx_data(_125),
          .sm_tx_pop(_465),
          .sm_rx_push(_466),
          .sm_rx_data(_467),
          .host_rx_pop(_470),
          .rx_underflow(_472[77:77]),
          .rx_empty(_472[76:76]),
          .rx_full(_472[75:75]),
          .rx_level(_472[74:71]),
          .rx_head(_472[70:39]),
          .tx_dropped(_472[38:38]),
          .tx_empty(_472[37:37]),
          .tx_full(_472[36:36]),
          .tx_level(_472[35:32]),
          .tx_head(_472[31:0]) );
    assign _1060 = _472[31:0];
    assign _132 = _1060;
    assign _318 = in_r1[0:0];
    assign _317 = in_r3[0:0];
    assign _316 = _136[0:0];
    assign _319 = _316 ? _318 : _317;
    assign _314 = in_r1[1:1];
    assign _313 = in_r3[1:1];
    assign _312 = _136[1:1];
    assign _315 = _312 ? _314 : _313;
    assign _310 = in_r1[2:2];
    assign _309 = in_r3[2:2];
    assign _308 = _136[2:2];
    assign _311 = _308 ? _310 : _309;
    assign _306 = in_r1[3:3];
    assign _305 = in_r3[3:3];
    assign _304 = _136[3:3];
    assign _307 = _304 ? _306 : _305;
    assign _302 = in_r1[4:4];
    assign _301 = in_r3[4:4];
    assign _300 = _136[4:4];
    assign _303 = _300 ? _302 : _301;
    assign _298 = in_r1[5:5];
    assign _297 = in_r3[5:5];
    assign _296 = _136[5:5];
    assign _299 = _296 ? _298 : _297;
    assign _294 = in_r1[6:6];
    assign _293 = in_r3[6:6];
    assign _292 = _136[6:6];
    assign _295 = _292 ? _294 : _293;
    assign _290 = in_r1[7:7];
    assign _289 = in_r3[7:7];
    assign _288 = _136[7:7];
    assign _291 = _288 ? _290 : _289;
    assign _286 = in_r1[8:8];
    assign _285 = in_r3[8:8];
    assign _284 = _136[8:8];
    assign _287 = _284 ? _286 : _285;
    assign _282 = in_r1[9:9];
    assign _281 = in_r3[9:9];
    assign _280 = _136[9:9];
    assign _283 = _280 ? _282 : _281;
    assign _278 = in_r1[10:10];
    assign _277 = in_r3[10:10];
    assign _276 = _136[10:10];
    assign _279 = _276 ? _278 : _277;
    assign _274 = in_r1[11:11];
    assign _273 = in_r3[11:11];
    assign _272 = _136[11:11];
    assign _275 = _272 ? _274 : _273;
    assign _270 = in_r1[12:12];
    assign _269 = in_r3[12:12];
    assign _268 = _136[12:12];
    assign _271 = _268 ? _270 : _269;
    assign _266 = in_r1[13:13];
    assign _265 = in_r3[13:13];
    assign _264 = _136[13:13];
    assign _267 = _264 ? _266 : _265;
    assign _262 = in_r1[14:14];
    assign _261 = in_r3[14:14];
    assign _260 = _136[14:14];
    assign _263 = _260 ? _262 : _261;
    assign _258 = in_r1[15:15];
    assign _257 = in_r3[15:15];
    assign _256 = _136[15:15];
    assign _259 = _256 ? _258 : _257;
    assign _254 = in_r1[16:16];
    assign _253 = in_r3[16:16];
    assign _252 = _136[16:16];
    assign _255 = _252 ? _254 : _253;
    assign _250 = in_r1[17:17];
    assign _249 = in_r3[17:17];
    assign _248 = _136[17:17];
    assign _251 = _248 ? _250 : _249;
    assign _246 = in_r1[18:18];
    assign _245 = in_r3[18:18];
    assign _244 = _136[18:18];
    assign _247 = _244 ? _246 : _245;
    assign _242 = in_r1[19:19];
    assign _241 = in_r3[19:19];
    assign _240 = _136[19:19];
    assign _243 = _240 ? _242 : _241;
    assign _238 = in_r1[20:20];
    assign _237 = in_r3[20:20];
    assign _236 = _136[20:20];
    assign _239 = _236 ? _238 : _237;
    assign _234 = in_r1[21:21];
    assign _233 = in_r3[21:21];
    assign _232 = _136[21:21];
    assign _235 = _232 ? _234 : _233;
    assign _230 = in_r1[22:22];
    assign _229 = in_r3[22:22];
    assign _228 = _136[22:22];
    assign _231 = _228 ? _230 : _229;
    assign _226 = in_r1[23:23];
    assign _225 = in_r3[23:23];
    assign _224 = _136[23:23];
    assign _227 = _224 ? _226 : _225;
    assign _222 = in_r1[24:24];
    assign _221 = in_r3[24:24];
    assign _220 = _136[24:24];
    assign _223 = _220 ? _222 : _221;
    assign _218 = in_r1[25:25];
    assign _217 = in_r3[25:25];
    assign _216 = _136[25:25];
    assign _219 = _216 ? _218 : _217;
    assign _214 = in_r1[26:26];
    assign _213 = in_r3[26:26];
    assign _212 = _136[26:26];
    assign _215 = _212 ? _214 : _213;
    assign _210 = in_r1[27:27];
    assign _209 = in_r3[27:27];
    assign _208 = _136[27:27];
    assign _211 = _208 ? _210 : _209;
    assign _206 = in_r1[28:28];
    assign _205 = in_r3[28:28];
    assign _204 = _136[28:28];
    assign _207 = _204 ? _206 : _205;
    assign _202 = in_r1[29:29];
    assign _201 = in_r3[29:29];
    assign _200 = _136[29:29];
    assign _203 = _200 ? _202 : _201;
    assign _198 = in_r1[30:30];
    assign _197 = in_r3[30:30];
    assign _196 = _136[30:30];
    assign _199 = _196 ? _198 : _197;
    assign _194 = in_r1[31:31];
    assign vdd = 1'b1;
    assign _134 = pins_in;
    always @(posedge _169 or negedge _167) begin
        if (_167 == 0)
            in_r1 <= _171;
        else
            in_r1 <= _134;
    end
    always @(posedge _169 or negedge _167) begin
        if (_167 == 0)
            in_r2 <= _171;
        else
            in_r2 <= in_r1;
    end
    always @(posedge _169 or negedge _167) begin
        if (_167 == 0)
            in_r3 <= _171;
        else
            in_r3 <= in_r2;
    end
    assign _193 = in_r3[31:31];
    assign _136 = sync_bypass;
    assign _182 = _136[31:31];
    assign _195 = _182 ? _194 : _193;
    assign in_sel = { _195,
                      _199,
                      _203,
                      _207,
                      _211,
                      _215,
                      _219,
                      _223,
                      _227,
                      _231,
                      _235,
                      _239,
                      _243,
                      _247,
                      _251,
                      _255,
                      _259,
                      _263,
                      _267,
                      _271,
                      _275,
                      _279,
                      _283,
                      _287,
                      _291,
                      _295,
                      _299,
                      _303,
                      _307,
                      _311,
                      _315,
                      _319 };
    assign _1049 = 6'b111111;
    assign _1050 = imem_write_idx == _1049;
    assign _1051 = _140 & _1050;
    always @(posedge _169) begin
        if (_1051)
            imem_63 <= _142;
    end
    assign _1043 = 6'b111110;
    assign _1044 = imem_write_idx == _1043;
    assign _1045 = _140 & _1044;
    always @(posedge _169) begin
        if (_1045)
            imem_62 <= _142;
    end
    assign _1037 = 6'b111101;
    assign _1038 = imem_write_idx == _1037;
    assign _1039 = _140 & _1038;
    always @(posedge _169) begin
        if (_1039)
            imem_61 <= _142;
    end
    assign _1031 = 6'b111100;
    assign _1032 = imem_write_idx == _1031;
    assign _1033 = _140 & _1032;
    always @(posedge _169) begin
        if (_1033)
            imem_60 <= _142;
    end
    assign _1025 = 6'b111011;
    assign _1026 = imem_write_idx == _1025;
    assign _1027 = _140 & _1026;
    always @(posedge _169) begin
        if (_1027)
            imem_59 <= _142;
    end
    assign _1019 = 6'b111010;
    assign _1020 = imem_write_idx == _1019;
    assign _1021 = _140 & _1020;
    always @(posedge _169) begin
        if (_1021)
            imem_58 <= _142;
    end
    assign _1013 = 6'b111001;
    assign _1014 = imem_write_idx == _1013;
    assign _1015 = _140 & _1014;
    always @(posedge _169) begin
        if (_1015)
            imem_57 <= _142;
    end
    assign _1007 = 6'b111000;
    assign _1008 = imem_write_idx == _1007;
    assign _1009 = _140 & _1008;
    always @(posedge _169) begin
        if (_1009)
            imem_56 <= _142;
    end
    assign _1001 = 6'b110111;
    assign _1002 = imem_write_idx == _1001;
    assign _1003 = _140 & _1002;
    always @(posedge _169) begin
        if (_1003)
            imem_55 <= _142;
    end
    assign _995 = 6'b110110;
    assign _996 = imem_write_idx == _995;
    assign _997 = _140 & _996;
    always @(posedge _169) begin
        if (_997)
            imem_54 <= _142;
    end
    assign _989 = 6'b110101;
    assign _990 = imem_write_idx == _989;
    assign _991 = _140 & _990;
    always @(posedge _169) begin
        if (_991)
            imem_53 <= _142;
    end
    assign _983 = 6'b110100;
    assign _984 = imem_write_idx == _983;
    assign _985 = _140 & _984;
    always @(posedge _169) begin
        if (_985)
            imem_52 <= _142;
    end
    assign _977 = 6'b110011;
    assign _978 = imem_write_idx == _977;
    assign _979 = _140 & _978;
    always @(posedge _169) begin
        if (_979)
            imem_51 <= _142;
    end
    assign _971 = 6'b110010;
    assign _972 = imem_write_idx == _971;
    assign _973 = _140 & _972;
    always @(posedge _169) begin
        if (_973)
            imem_50 <= _142;
    end
    assign _965 = 6'b110001;
    assign _966 = imem_write_idx == _965;
    assign _967 = _140 & _966;
    always @(posedge _169) begin
        if (_967)
            imem_49 <= _142;
    end
    assign _959 = 6'b110000;
    assign _960 = imem_write_idx == _959;
    assign _961 = _140 & _960;
    always @(posedge _169) begin
        if (_961)
            imem_48 <= _142;
    end
    assign _953 = 6'b101111;
    assign _954 = imem_write_idx == _953;
    assign _955 = _140 & _954;
    always @(posedge _169) begin
        if (_955)
            imem_47 <= _142;
    end
    assign _947 = 6'b101110;
    assign _948 = imem_write_idx == _947;
    assign _949 = _140 & _948;
    always @(posedge _169) begin
        if (_949)
            imem_46 <= _142;
    end
    assign _941 = 6'b101101;
    assign _942 = imem_write_idx == _941;
    assign _943 = _140 & _942;
    always @(posedge _169) begin
        if (_943)
            imem_45 <= _142;
    end
    assign _935 = 6'b101100;
    assign _936 = imem_write_idx == _935;
    assign _937 = _140 & _936;
    always @(posedge _169) begin
        if (_937)
            imem_44 <= _142;
    end
    assign _929 = 6'b101011;
    assign _930 = imem_write_idx == _929;
    assign _931 = _140 & _930;
    always @(posedge _169) begin
        if (_931)
            imem_43 <= _142;
    end
    assign _923 = 6'b101010;
    assign _924 = imem_write_idx == _923;
    assign _925 = _140 & _924;
    always @(posedge _169) begin
        if (_925)
            imem_42 <= _142;
    end
    assign _917 = 6'b101001;
    assign _918 = imem_write_idx == _917;
    assign _919 = _140 & _918;
    always @(posedge _169) begin
        if (_919)
            imem_41 <= _142;
    end
    assign _911 = 6'b101000;
    assign _912 = imem_write_idx == _911;
    assign _913 = _140 & _912;
    always @(posedge _169) begin
        if (_913)
            imem_40 <= _142;
    end
    assign _905 = 6'b100111;
    assign _906 = imem_write_idx == _905;
    assign _907 = _140 & _906;
    always @(posedge _169) begin
        if (_907)
            imem_39 <= _142;
    end
    assign _899 = 6'b100110;
    assign _900 = imem_write_idx == _899;
    assign _901 = _140 & _900;
    always @(posedge _169) begin
        if (_901)
            imem_38 <= _142;
    end
    assign _893 = 6'b100101;
    assign _894 = imem_write_idx == _893;
    assign _895 = _140 & _894;
    always @(posedge _169) begin
        if (_895)
            imem_37 <= _142;
    end
    assign _887 = 6'b100100;
    assign _888 = imem_write_idx == _887;
    assign _889 = _140 & _888;
    always @(posedge _169) begin
        if (_889)
            imem_36 <= _142;
    end
    assign _881 = 6'b100011;
    assign _882 = imem_write_idx == _881;
    assign _883 = _140 & _882;
    always @(posedge _169) begin
        if (_883)
            imem_35 <= _142;
    end
    assign _875 = 6'b100010;
    assign _876 = imem_write_idx == _875;
    assign _877 = _140 & _876;
    always @(posedge _169) begin
        if (_877)
            imem_34 <= _142;
    end
    assign _869 = 6'b100001;
    assign _870 = imem_write_idx == _869;
    assign _871 = _140 & _870;
    always @(posedge _169) begin
        if (_871)
            imem_33 <= _142;
    end
    assign _863 = 6'b100000;
    assign _864 = imem_write_idx == _863;
    assign _865 = _140 & _864;
    always @(posedge _169) begin
        if (_865)
            imem_32 <= _142;
    end
    assign _857 = 6'b011111;
    assign _858 = imem_write_idx == _857;
    assign _859 = _140 & _858;
    always @(posedge _169) begin
        if (_859)
            imem_31 <= _142;
    end
    assign _851 = 6'b011110;
    assign _852 = imem_write_idx == _851;
    assign _853 = _140 & _852;
    always @(posedge _169) begin
        if (_853)
            imem_30 <= _142;
    end
    assign _845 = 6'b011101;
    assign _846 = imem_write_idx == _845;
    assign _847 = _140 & _846;
    always @(posedge _169) begin
        if (_847)
            imem_29 <= _142;
    end
    assign _839 = 6'b011100;
    assign _840 = imem_write_idx == _839;
    assign _841 = _140 & _840;
    always @(posedge _169) begin
        if (_841)
            imem_28 <= _142;
    end
    assign _833 = 6'b011011;
    assign _834 = imem_write_idx == _833;
    assign _835 = _140 & _834;
    always @(posedge _169) begin
        if (_835)
            imem_27 <= _142;
    end
    assign _827 = 6'b011010;
    assign _828 = imem_write_idx == _827;
    assign _829 = _140 & _828;
    always @(posedge _169) begin
        if (_829)
            imem_26 <= _142;
    end
    assign _821 = 6'b011001;
    assign _822 = imem_write_idx == _821;
    assign _823 = _140 & _822;
    always @(posedge _169) begin
        if (_823)
            imem_25 <= _142;
    end
    assign _815 = 6'b011000;
    assign _816 = imem_write_idx == _815;
    assign _817 = _140 & _816;
    always @(posedge _169) begin
        if (_817)
            imem_24 <= _142;
    end
    assign _809 = 6'b010111;
    assign _810 = imem_write_idx == _809;
    assign _811 = _140 & _810;
    always @(posedge _169) begin
        if (_811)
            imem_23 <= _142;
    end
    assign _803 = 6'b010110;
    assign _804 = imem_write_idx == _803;
    assign _805 = _140 & _804;
    always @(posedge _169) begin
        if (_805)
            imem_22 <= _142;
    end
    assign _797 = 6'b010101;
    assign _798 = imem_write_idx == _797;
    assign _799 = _140 & _798;
    always @(posedge _169) begin
        if (_799)
            imem_21 <= _142;
    end
    assign _791 = 6'b010100;
    assign _792 = imem_write_idx == _791;
    assign _793 = _140 & _792;
    always @(posedge _169) begin
        if (_793)
            imem_20 <= _142;
    end
    assign _785 = 6'b010011;
    assign _786 = imem_write_idx == _785;
    assign _787 = _140 & _786;
    always @(posedge _169) begin
        if (_787)
            imem_19 <= _142;
    end
    assign _779 = 6'b010010;
    assign _780 = imem_write_idx == _779;
    assign _781 = _140 & _780;
    always @(posedge _169) begin
        if (_781)
            imem_18 <= _142;
    end
    assign _773 = 6'b010001;
    assign _774 = imem_write_idx == _773;
    assign _775 = _140 & _774;
    always @(posedge _169) begin
        if (_775)
            imem_17 <= _142;
    end
    assign _767 = 6'b010000;
    assign _768 = imem_write_idx == _767;
    assign _769 = _140 & _768;
    always @(posedge _169) begin
        if (_769)
            imem_16 <= _142;
    end
    assign _761 = 6'b001111;
    assign _762 = imem_write_idx == _761;
    assign _763 = _140 & _762;
    always @(posedge _169) begin
        if (_763)
            imem_15 <= _142;
    end
    assign _755 = 6'b001110;
    assign _756 = imem_write_idx == _755;
    assign _757 = _140 & _756;
    always @(posedge _169) begin
        if (_757)
            imem_14 <= _142;
    end
    assign _749 = 6'b001101;
    assign _750 = imem_write_idx == _749;
    assign _751 = _140 & _750;
    always @(posedge _169) begin
        if (_751)
            imem_13 <= _142;
    end
    assign _743 = 6'b001100;
    assign _744 = imem_write_idx == _743;
    assign _745 = _140 & _744;
    always @(posedge _169) begin
        if (_745)
            imem_12 <= _142;
    end
    assign _737 = 6'b001011;
    assign _738 = imem_write_idx == _737;
    assign _739 = _140 & _738;
    always @(posedge _169) begin
        if (_739)
            imem_11 <= _142;
    end
    assign _731 = 6'b001010;
    assign _732 = imem_write_idx == _731;
    assign _733 = _140 & _732;
    always @(posedge _169) begin
        if (_733)
            imem_10 <= _142;
    end
    assign _725 = 6'b001001;
    assign _726 = imem_write_idx == _725;
    assign _727 = _140 & _726;
    always @(posedge _169) begin
        if (_727)
            imem_9 <= _142;
    end
    assign _719 = 6'b001000;
    assign _720 = imem_write_idx == _719;
    assign _721 = _140 & _720;
    always @(posedge _169) begin
        if (_721)
            imem_8 <= _142;
    end
    assign _713 = 6'b000111;
    assign _714 = imem_write_idx == _713;
    assign _715 = _140 & _714;
    always @(posedge _169) begin
        if (_715)
            imem_7 <= _142;
    end
    assign _707 = 6'b000110;
    assign _708 = imem_write_idx == _707;
    assign _709 = _140 & _708;
    always @(posedge _169) begin
        if (_709)
            imem_6 <= _142;
    end
    assign _701 = 6'b000101;
    assign _702 = imem_write_idx == _701;
    assign _703 = _140 & _702;
    always @(posedge _169) begin
        if (_703)
            imem_5 <= _142;
    end
    assign _695 = 6'b000100;
    assign _696 = imem_write_idx == _695;
    assign _697 = _140 & _696;
    always @(posedge _169) begin
        if (_697)
            imem_4 <= _142;
    end
    assign _689 = 6'b000011;
    assign _690 = imem_write_idx == _689;
    assign _691 = _140 & _690;
    always @(posedge _169) begin
        if (_691)
            imem_3 <= _142;
    end
    assign _683 = 6'b000010;
    assign _684 = imem_write_idx == _683;
    assign _685 = _140 & _684;
    always @(posedge _169) begin
        if (_685)
            imem_2 <= _142;
    end
    assign _677 = 6'b000001;
    assign _678 = imem_write_idx == _677;
    assign _679 = _140 & _678;
    always @(posedge _169) begin
        if (_679)
            imem_1 <= _142;
    end
    assign _671 = 6'b000000;
    assign imem_write_idx = imem_addr;
    assign _672 = imem_write_idx == _671;
    assign _140 = imem_write;
    assign _673 = _140 & _672;
    assign _142 = imem_data;
    always @(posedge _169) begin
        if (_673)
            imem_0 <= _142;
    end
    assign _331 = _326[4:0];
    assign _144 = ext2;
    assign _660 = _144[0:0];
    assign _661 = { _660,
                    _331 };
    always @* begin
        case (_661)
        0:
            _1061 <= imem_0;
        1:
            _1061 <= imem_1;
        2:
            _1061 <= imem_2;
        3:
            _1061 <= imem_3;
        4:
            _1061 <= imem_4;
        5:
            _1061 <= imem_5;
        6:
            _1061 <= imem_6;
        7:
            _1061 <= imem_7;
        8:
            _1061 <= imem_8;
        9:
            _1061 <= imem_9;
        10:
            _1061 <= imem_10;
        11:
            _1061 <= imem_11;
        12:
            _1061 <= imem_12;
        13:
            _1061 <= imem_13;
        14:
            _1061 <= imem_14;
        15:
            _1061 <= imem_15;
        16:
            _1061 <= imem_16;
        17:
            _1061 <= imem_17;
        18:
            _1061 <= imem_18;
        19:
            _1061 <= imem_19;
        20:
            _1061 <= imem_20;
        21:
            _1061 <= imem_21;
        22:
            _1061 <= imem_22;
        23:
            _1061 <= imem_23;
        24:
            _1061 <= imem_24;
        25:
            _1061 <= imem_25;
        26:
            _1061 <= imem_26;
        27:
            _1061 <= imem_27;
        28:
            _1061 <= imem_28;
        29:
            _1061 <= imem_29;
        30:
            _1061 <= imem_30;
        31:
            _1061 <= imem_31;
        32:
            _1061 <= imem_32;
        33:
            _1061 <= imem_33;
        34:
            _1061 <= imem_34;
        35:
            _1061 <= imem_35;
        36:
            _1061 <= imem_36;
        37:
            _1061 <= imem_37;
        38:
            _1061 <= imem_38;
        39:
            _1061 <= imem_39;
        40:
            _1061 <= imem_40;
        41:
            _1061 <= imem_41;
        42:
            _1061 <= imem_42;
        43:
            _1061 <= imem_43;
        44:
            _1061 <= imem_44;
        45:
            _1061 <= imem_45;
        46:
            _1061 <= imem_46;
        47:
            _1061 <= imem_47;
        48:
            _1061 <= imem_48;
        49:
            _1061 <= imem_49;
        50:
            _1061 <= imem_50;
        51:
            _1061 <= imem_51;
        52:
            _1061 <= imem_52;
        53:
            _1061 <= imem_53;
        54:
            _1061 <= imem_54;
        55:
            _1061 <= imem_55;
        56:
            _1061 <= imem_56;
        57:
            _1061 <= imem_57;
        58:
            _1061 <= imem_58;
        59:
            _1061 <= imem_59;
        60:
            _1061 <= imem_60;
        61:
            _1061 <= imem_61;
        62:
            _1061 <= imem_62;
        default:
            _1061 <= imem_63;
        endcase
    end
    assign _145 = _1061;
    assign _147 = instr_data;
    assign _149 = instr_sm;
    assign _180 = _149 == _468;
    assign _151 = instr_write;
    assign _181 = _151 & _180;
    assign _153 = pinctrl2;
    assign _155 = shiftctrl2;
    assign _157 = execctrl2;
    assign _178 = _159[15:8];
    assign _159 = clkdiv2;
    assign _177 = _159[31:16];
    assign _161 = clkdiv_restart;
    assign _176 = _161[2:2];
    assign _163 = sm_restart;
    assign _175 = _163[2:2];
    assign _165 = sm_enable;
    assign _174 = _165[2:2];
    assign _167 = rst_n;
    assign _169 = clock;
    sm
        sm_1
        ( .clk(_169),
          .rst_n(_167),
          .sm_num(_468),
          .enable(_174),
          .restart(_175),
          .clkdiv_restart(_176),
          .clkdiv_int(_177),
          .clkdiv_frac(_178),
          .execctrl(_157),
          .shiftctrl(_155),
          .pinctrl(_153),
          .instr_write(_181),
          .instr_data(_147),
          .imem_word(_145),
          .in_sel(in_sel),
          .tx_head(_132),
          .tx_empty(_119),
          .tx_level(_118),
          .rx_full(_117),
          .rx_level(_116),
          .irq_q(_115),
          .imem_abandon(_66),
          .page(_321),
          .halt(_322),
          .step(_323),
          .lcu_wr(_324),
          .lcu_reg(_91),
          .lcu_wdata(_89),
          .lcu_crc_rd(_326[499:468]),
          .lcu_rxcfg_rd(_326[467:436]),
          .lcu_poly_rd(_326[435:404]),
          .lcu_cfg_rd(_326[403:372]),
          .phase(_326[371:347]),
          .exec_stalled(_326[346:346]),
          .dbg_cnt(_326[345:314]),
          .osr(_326[313:282]),
          .isr(_326[281:250]),
          .y(_326[249:218]),
          .x(_326[217:186]),
          .illegal(_326[185:185]),
          .rxstall(_326[184:184]),
          .txstall(_326[183:183]),
          .rx_push_data(_326[182:151]),
          .rx_push(_326[150:150]),
          .tx_pop(_326[149:149]),
          .irq_clr(_326[148:141]),
          .irq_set(_326[140:133]),
          .dir_val(_326[132:101]),
          .dir_mask(_326[100:69]),
          .lvl_val(_326[68:37]),
          .lvl_mask(_326[36:5]),
          .pc(_326[4:0]) );
    assign _639 = _326[36:5];
    assign _641 = _639 & _640;
    assign _656 = _641 | _655;
    always @(posedge _169 or negedge _167) begin
        if (_167 == 0)
            pins_out_q <= _171;
        else
            pins_out_q <= _656;
    end
    assign pins_out = pins_out_q;
    assign pins_oe = pins_oe_q;
    assign irq = _617;
    assign rxf_data = rxf_data_0;
    assign fstat = _585;
    assign flevel = _568;
    assign fdebug = fdebug_q;
    assign dbg_pc0 = _399;
    assign dbg_pc1 = _365;
    assign dbg_pc2 = _331;
    assign dbg_pc3 = _448;
    assign dbg_x0 = _407;
    assign dbg_x1 = _373;
    assign dbg_x2 = _339;
    assign dbg_x3 = _445;
    assign dbg_y0 = _408;
    assign dbg_y1 = _374;
    assign dbg_y2 = _340;
    assign dbg_y3 = _444;
    assign dbg_isr0 = _409;
    assign dbg_isr1 = _375;
    assign dbg_isr2 = _341;
    assign dbg_isr3 = _443;
    assign dbg_osr0 = _410;
    assign dbg_osr1 = _376;
    assign dbg_osr2 = _342;
    assign dbg_osr3 = _442;
    assign dbg_cnt0 = _411;
    assign dbg_cnt1 = _377;
    assign dbg_cnt2 = _343;
    assign dbg_cnt3 = _441;
    assign dbg_exec_stalled0 = _395;
    assign dbg_exec_stalled1 = _361;
    assign dbg_exec_stalled2 = _327;
    assign dbg_exec_stalled3 = _440;
    assign dbg_phase0 = _437;
    assign dbg_phase1 = _436;
    assign dbg_phase2 = _435;
    assign dbg_phase3 = _434;
    assign dbg_instr0 = _106;
    assign dbg_instr1 = _79;
    assign dbg_instr2 = _145;
    assign dbg_instr3 = _431;
    assign dbg_word0 = _412;
    assign dbg_word1 = _378;
    assign dbg_word2 = _344;
    assign dbg_word3 = _171;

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
    wire [1155:0] _631;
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
