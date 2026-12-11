`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

// Description:    汉字点阵ROM (点、灯、游、戏)

//////////////////////////////////////////////////////////////////////////////////
module HzROM_Title(clk, addr, dout);
    input clk;
    input [6:0] addr;
    output reg [7:0] dout;
     
    always @(posedge clk)
        case (addr)
            // 点
            0:   dout = 8'h00;
            1:   dout = 8'h00;
            2:   dout = 8'h01;
            3:   dout = 8'h00;
            4:   dout = 8'h01;
            5:   dout = 8'h00;
            6:   dout = 8'h01;
            7:   dout = 8'hFC;
            8:   dout = 8'h01;
            9:   dout = 8'h00;
            10:  dout = 8'h01;
            11:  dout = 8'h00;
            12:  dout = 8'h1F;
            13:  dout = 8'hF8;
            14:  dout = 8'h10;
            15:  dout = 8'h08;
            16:  dout = 8'h10;
            17:  dout = 8'h08;
            18:  dout = 8'h10;
            19:  dout = 8'h08;
            20:  dout = 8'h1F;
            21:  dout = 8'hF8;
            22:  dout = 8'h00;
            23:  dout = 8'h00;
            24:  dout = 8'h34;
            25:  dout = 8'h4C;
            26:  dout = 8'h26;
            27:  dout = 8'h44;
            28:  dout = 8'h62;
            29:  dout = 8'h26;
            30:  dout = 8'h00;
            31:  dout = 8'h00;

            // 灯
            32:  dout = 8'h00;
            33:  dout = 8'h00;
            34:  dout = 8'h08;
            35:  dout = 8'h00;
            36:  dout = 8'h09;
            37:  dout = 8'hFE;
            38:  dout = 8'h08;
            39:  dout = 8'h10;
            40:  dout = 8'h48;
            41:  dout = 8'h10;
            42:  dout = 8'h4B;
            43:  dout = 8'h10;
            44:  dout = 8'h4C;
            45:  dout = 8'h10;
            46:  dout = 8'h48;
            47:  dout = 8'h10;
            48:  dout = 8'h48;
            49:  dout = 8'h10;
            50:  dout = 8'h18;
            51:  dout = 8'h10;
            52:  dout = 8'h1C;
            53:  dout = 8'h10;
            54:  dout = 8'h16;
            55:  dout = 8'h10;
            56:  dout = 8'h33;
            57:  dout = 8'h10;
            58:  dout = 8'h20;
            59:  dout = 8'h10;
            60:  dout = 8'h60;
            61:  dout = 8'h70;
            62:  dout = 8'h00;
            63:  dout = 8'h20;

            // 游
            64:  dout = 8'h00;
            65:  dout = 8'h00;
            66:  dout = 8'h06;
            67:  dout = 8'h10;
            68:  dout = 8'h62;
            69:  dout = 8'h10;
            70:  dout = 8'h10;
            71:  dout = 8'h3E;
            72:  dout = 8'h0F;
            73:  dout = 8'hA0;
            74:  dout = 8'h44;
            75:  dout = 8'h60;
            76:  dout = 8'h64;
            77:  dout = 8'h7E;
            78:  dout = 8'h17;
            79:  dout = 8'h84;
            80:  dout = 8'h04;
            81:  dout = 8'h88;
            82:  dout = 8'h24;
            83:  dout = 8'h88;
            84:  dout = 8'h34;
            85:  dout = 8'hBE;
            86:  dout = 8'h24;
            87:  dout = 8'h88;
            88:  dout = 8'h2C;
            89:  dout = 8'h88;
            90:  dout = 8'h68;
            91:  dout = 8'h88;
            92:  dout = 8'h5B;
            93:  dout = 8'h38;
            94:  dout = 8'h00;
            95:  dout = 8'h10;

            // 戏
            96:  dout = 8'h00;
            97:  dout = 8'h00;
            98:  dout = 8'h00;
            99:  dout = 8'hC0;
            100: dout = 8'h00;
            101: dout = 8'hD8;
            102: dout = 8'h7C;
            103: dout = 8'hCC;
            104: dout = 8'h04;
            105: dout = 8'hC0;
            106: dout = 8'h04;
            107: dout = 8'h5E;
            108: dout = 8'h67;
            109: dout = 8'hF0;
            110: dout = 8'h2E;
            111: dout = 8'h48;
            112: dout = 8'h18;
            113: dout = 8'h48;
            114: dout = 8'h18;
            115: dout = 8'h58;
            116: dout = 8'h1C;
            117: dout = 8'h70;
            118: dout = 8'h14;
            119: dout = 8'h30;
            120: dout = 8'h36;
            121: dout = 8'h70;
            122: dout = 8'h64;
            123: dout = 8'hDA;
            124: dout = 8'h43;
            125: dout = 8'h8E;
            126: dout = 8'h00;
            127: dout = 8'h04;

            default: dout = 8'h00;
        endcase
endmodule
