`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

// Description:    汉字点阵ROM (普、通、无、尽、模、式)

//////////////////////////////////////////////////////////////////////////////////
module HzROM_Menu(clk, addr, dout);
    input clk;
    input [7:0] addr;
    output reg [7:0] dout;
     
    always @(posedge clk)
        case (addr)
            // 普
            0:   dout = 8'h00;
            1:   dout = 8'h00;
            2:   dout = 8'h08;
            3:   dout = 8'h10;
            4:   dout = 8'h08;
            5:   dout = 8'h10;
            6:   dout = 8'h7F;
            7:   dout = 8'hFE;
            8:   dout = 8'h04;
            9:   dout = 8'h40;
            10:  dout = 8'h24;
            11:  dout = 8'h44;
            12:  dout = 8'h14;
            13:  dout = 8'h48;
            14:  dout = 8'h14;
            15:  dout = 8'h48;
            16:  dout = 8'h7F;
            17:  dout = 8'hFE;
            18:  dout = 8'h00;
            19:  dout = 8'h00;
            20:  dout = 8'h1F;
            21:  dout = 8'hF8;
            22:  dout = 8'h20;
            23:  dout = 8'h08;
            24:  dout = 8'h3F;
            25:  dout = 8'hF8;
            26:  dout = 8'h20;
            27:  dout = 8'h08;
            28:  dout = 8'h20;
            29:  dout = 8'h08;
            30:  dout = 8'h1F;
            31:  dout = 8'hF8;

            // 通
            32:  dout = 8'h00;
            33:  dout = 8'h00;
            34:  dout = 8'h00;
            35:  dout = 8'h00;
            36:  dout = 8'h27;
            37:  dout = 8'hFC;
            38:  dout = 8'h23;
            39:  dout = 8'h08;
            40:  dout = 8'h10;
            41:  dout = 8'hF0;
            42:  dout = 8'h01;
            43:  dout = 8'hF8;
            44:  dout = 8'h06;
            45:  dout = 8'h46;
            46:  dout = 8'h74;
            47:  dout = 8'h42;
            48:  dout = 8'h17;
            49:  dout = 8'hFE;
            50:  dout = 8'h14;
            51:  dout = 8'h42;
            52:  dout = 8'h17;
            53:  dout = 8'hFE;
            54:  dout = 8'h14;
            55:  dout = 8'h42;
            56:  dout = 8'h14;
            57:  dout = 8'h42;
            58:  dout = 8'h14;
            59:  dout = 8'h12;
            60:  dout = 8'h28;
            61:  dout = 8'h0C;
            62:  dout = 8'h47;
            63:  dout = 8'hFE;

            // 无
            64:  dout = 8'h00;
            65:  dout = 8'h00;
            66:  dout = 8'h00;
            67:  dout = 8'h00;
            68:  dout = 8'h3F;
            69:  dout = 8'hFC;
            70:  dout = 8'h01;
            71:  dout = 8'h00;
            72:  dout = 8'h01;
            73:  dout = 8'h00;
            74:  dout = 8'h01;
            75:  dout = 8'h00;
            76:  dout = 8'h01;
            77:  dout = 8'h00;
            78:  dout = 8'h7F;
            79:  dout = 8'hFE;
            80:  dout = 8'h02;
            81:  dout = 8'h80;
            82:  dout = 8'h02;
            83:  dout = 8'h80;
            84:  dout = 8'h04;
            85:  dout = 8'h80;
            86:  dout = 8'h04;
            87:  dout = 8'h80;
            88:  dout = 8'h08;
            89:  dout = 8'h82;
            90:  dout = 8'h18;
            91:  dout = 8'h82;
            92:  dout = 8'h30;
            93:  dout = 8'h82;
            94:  dout = 8'h40;
            95:  dout = 8'h7E;

            // 尽
            96:  dout = 8'h00;
            97:  dout = 8'h00;
            98:  dout = 8'h00;
            99:  dout = 8'h00;
            100: dout = 8'h1F;
            101: dout = 8'hF8;
            102: dout = 8'h10;
            103: dout = 8'h08;
            104: dout = 8'h10;
            105: dout = 8'h08;
            106: dout = 8'h1F;
            107: dout = 8'hF8;
            108: dout = 8'h20;
            109: dout = 8'h80;
            110: dout = 8'h20;
            111: dout = 8'h40;
            112: dout = 8'h20;
            113: dout = 8'h20;
            114: dout = 8'h26;
            115: dout = 8'h10;
            116: dout = 8'h21;
            117: dout = 8'h88;
            118: dout = 8'h40;
            119: dout = 8'h46;
            120: dout = 8'h40;
            121: dout = 8'h00;
            122: dout = 8'h8C;
            123: dout = 8'h00;
            124: dout = 8'h03;
            125: dout = 8'h80;
            126: dout = 8'h00;
            127: dout = 8'h60;

            // 模
            128: dout = 8'h00;
            129: dout = 8'h00;
            130: dout = 8'h00;
            131: dout = 8'h00;
            132: dout = 8'h21;
            133: dout = 8'h10;
            134: dout = 8'h27;
            135: dout = 8'hFE;
            136: dout = 8'h21;
            137: dout = 8'h10;
            138: dout = 8'h7B;
            139: dout = 8'hFC;
            140: dout = 8'h32;
            141: dout = 8'h04;
            142: dout = 8'h32;
            143: dout = 8'h04;
            144: dout = 8'h2B;
            145: dout = 8'hFC;
            146: dout = 8'h6A;
            147: dout = 8'h04;
            148: dout = 8'h63;
            149: dout = 8'hFC;
            150: dout = 8'h20;
            151: dout = 8'h40;
            152: dout = 8'h27;
            153: dout = 8'hFE;
            154: dout = 8'h20;
            155: dout = 8'h50;
            156: dout = 8'h20;
            157: dout = 8'h88;
            158: dout = 8'h07;
            159: dout = 8'h06;

            // 式
            160: dout = 8'h00;
            161: dout = 8'h00;
            162: dout = 8'h00;
            163: dout = 8'h00;
            164: dout = 8'h00;
            165: dout = 8'h78;
            166: dout = 8'h00;
            167: dout = 8'h4C;
            168: dout = 8'h7F;
            169: dout = 8'hFE;
            170: dout = 8'h00;
            171: dout = 8'h40;
            172: dout = 8'h00;
            173: dout = 8'h40;
            174: dout = 8'h00;
            175: dout = 8'h40;
            176: dout = 8'h7F;
            177: dout = 8'hA0;
            178: dout = 8'h04;
            179: dout = 8'h20;
            180: dout = 8'h04;
            181: dout = 8'h20;
            182: dout = 8'h04;
            183: dout = 8'h20;
            184: dout = 8'h04;
            185: dout = 8'h12;
            186: dout = 8'h05;
            187: dout = 8'h92;
            188: dout = 8'h0E;
            189: dout = 8'h0A;
            190: dout = 8'h70;
            191: dout = 8'h06;

            default: dout = 8'h00;
        endcase
endmodule