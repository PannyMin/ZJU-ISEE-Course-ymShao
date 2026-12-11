`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

// Description:    汉字点阵ROM (按、H、键、提、示 - 宋体)

//////////////////////////////////////////////////////////////////////////////////
module HzROM_Hint(clk, addr, dout);
    input clk;
    input [7:0] addr;
    output reg [7:0] dout;
     
    always @(posedge clk)
        case (addr)
            // 按
            0:   dout = 8'h10;
            1:   dout = 8'h40;
            2:   dout = 8'h10;
            3:   dout = 8'h20;
            4:   dout = 8'h10;
            5:   dout = 8'h20;
            6:   dout = 8'h13;
            7:   dout = 8'hFE;
            8:   dout = 8'hFA;
            9:   dout = 8'h02;
            10:  dout = 8'h14;
            11:  dout = 8'h44;
            12:  dout = 8'h10;
            13:  dout = 8'h40;
            14:  dout = 8'h1B;
            15:  dout = 8'hFE;
            16:  dout = 8'h30;
            17:  dout = 8'h88;
            18:  dout = 8'hD0;
            19:  dout = 8'h88;
            20:  dout = 8'h11;
            21:  dout = 8'h08;
            22:  dout = 8'h10;
            23:  dout = 8'hD0;
            24:  dout = 8'h10;
            25:  dout = 8'h20;
            26:  dout = 8'h10;
            27:  dout = 8'h50;
            28:  dout = 8'h50;
            29:  dout = 8'h88;
            30:  dout = 8'h23;
            31:  dout = 8'h04;

            // H
            32:  dout = 8'h00;
            33:  dout = 8'h00;
            34:  dout = 8'h00;
            35:  dout = 8'h00;
            36:  dout = 8'h00;
            37:  dout = 8'h00;
            38:  dout = 8'hE7;
            39:  dout = 8'h00;
            40:  dout = 8'h42;
            41:  dout = 8'h00;
            42:  dout = 8'h42;
            43:  dout = 8'h00;
            44:  dout = 8'h42;
            45:  dout = 8'h00;
            46:  dout = 8'h42;
            47:  dout = 8'h00;
            48:  dout = 8'h7E;
            49:  dout = 8'h00;
            50:  dout = 8'h42;
            51:  dout = 8'h00;
            52:  dout = 8'h42;
            53:  dout = 8'h00;
            54:  dout = 8'h42;
            55:  dout = 8'h00;
            56:  dout = 8'h42;
            57:  dout = 8'h00;
            58:  dout = 8'hE7;
            59:  dout = 8'h00;
            60:  dout = 8'h00;
            61:  dout = 8'h00;
            62:  dout = 8'h00;
            63:  dout = 8'h00;

            // 键
            64:  dout = 8'h20;
            65:  dout = 8'h10;
            66:  dout = 8'h20;
            67:  dout = 8'h10;
            68:  dout = 8'h3B;
            69:  dout = 8'h7C;
            70:  dout = 8'h21;
            71:  dout = 8'h14;
            72:  dout = 8'h41;
            73:  dout = 8'hFE;
            74:  dout = 8'h7A;
            75:  dout = 8'h14;
            76:  dout = 8'hA2;
            77:  dout = 8'h7C;
            78:  dout = 8'h27;
            79:  dout = 8'h10;
            80:  dout = 8'hF9;
            81:  dout = 8'h7C;
            82:  dout = 8'h25;
            83:  dout = 8'h10;
            84:  dout = 8'h25;
            85:  dout = 8'hFE;
            86:  dout = 8'h22;
            87:  dout = 8'h10;
            88:  dout = 8'h2A;
            89:  dout = 8'h10;
            90:  dout = 8'h35;
            91:  dout = 8'h00;
            92:  dout = 8'h28;
            93:  dout = 8'hFE;
            94:  dout = 8'h00;
            95:  dout = 8'h00;

            // 提
            96:  dout = 8'h10;
            97:  dout = 8'h00;
            98:  dout = 8'h11;
            99:  dout = 8'hFC;
            100: dout = 8'h11;
            101: dout = 8'h04;
            102: dout = 8'h11;
            103: dout = 8'h04;
            104: dout = 8'hFD;
            105: dout = 8'hFC;
            106: dout = 8'h11;
            107: dout = 8'h04;
            108: dout = 8'h11;
            109: dout = 8'h04;
            110: dout = 8'h15;
            111: dout = 8'hFC;
            112: dout = 8'h18;
            113: dout = 8'h00;
            114: dout = 8'h33;
            115: dout = 8'hFE;
            116: dout = 8'hD0;
            117: dout = 8'h20;
            118: dout = 8'h11;
            119: dout = 8'h20;
            120: dout = 8'h11;
            121: dout = 8'h3C;
            122: dout = 8'h11;
            123: dout = 8'h20;
            124: dout = 8'h52;
            125: dout = 8'hA0;
            126: dout = 8'h24;
            127: dout = 8'h7E;

            // 示
            128: dout = 8'h00;
            129: dout = 8'h00;
            130: dout = 8'h3F;
            131: dout = 8'hF8;
            132: dout = 8'h00;
            133: dout = 8'h00;
            134: dout = 8'h00;
            135: dout = 8'h00;
            136: dout = 8'h00;
            137: dout = 8'h00;
            138: dout = 8'h00;
            139: dout = 8'h00;
            140: dout = 8'hFF;
            141: dout = 8'hFE;
            142: dout = 8'h01;
            143: dout = 8'h00;
            144: dout = 8'h01;
            145: dout = 8'h00;
            146: dout = 8'h11;
            147: dout = 8'h10;
            148: dout = 8'h11;
            149: dout = 8'h08;
            150: dout = 8'h21;
            151: dout = 8'h04;
            152: dout = 8'h41;
            153: dout = 8'h02;
            154: dout = 8'h81;
            155: dout = 8'h02;
            156: dout = 8'h05;
            157: dout = 8'h00;
            158: dout = 8'h02;
            159: dout = 8'h00;

            default: dout = 8'h00;
        endcase
endmodule