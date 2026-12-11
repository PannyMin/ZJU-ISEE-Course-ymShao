// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2025.2 (win64) Build 6299465 Fri Nov 14 19:35:11 GMT 2025
// Date        : Tue Jul 14 09:25:57 2026
// Host        : DESKTOP-O6CBHER running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               d:/sym/DigitalSystem/lab26_LightGame/vivado1/lightgame.gen/sources_1/ip/font_rom/font_rom_sim_netlist.v
// Design      : font_rom
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7a200tfbg484-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "font_rom,dist_mem_gen_v8_0_17,{}" *) (* downgradeipidentifiedwarnings = "yes" *) (* x_core_info = "dist_mem_gen_v8_0_17,Vivado 2025.2" *) 
(* NotValidForBitStream *)
module font_rom
   (a,
    spo);
  input [10:0]a;
  output [7:0]spo;

  wire [10:0]a;
  wire [7:0]spo;
  wire [7:0]NLW_U0_dpo_UNCONNECTED;
  wire [7:0]NLW_U0_qdpo_UNCONNECTED;
  wire [7:0]NLW_U0_qspo_UNCONNECTED;

  (* C_FAMILY = "artix7" *) 
  (* C_HAS_D = "0" *) 
  (* C_HAS_DPO = "0" *) 
  (* C_HAS_DPRA = "0" *) 
  (* C_HAS_I_CE = "0" *) 
  (* C_HAS_QDPO = "0" *) 
  (* C_HAS_QDPO_CE = "0" *) 
  (* C_HAS_QDPO_CLK = "0" *) 
  (* C_HAS_QDPO_RST = "0" *) 
  (* C_HAS_QDPO_SRST = "0" *) 
  (* C_HAS_WE = "0" *) 
  (* C_MEM_TYPE = "0" *) 
  (* C_PIPELINE_STAGES = "0" *) 
  (* C_QCE_JOINED = "0" *) 
  (* C_QUALIFY_WE = "0" *) 
  (* C_REG_DPRA_INPUT = "0" *) 
  (* c_addr_width = "11" *) 
  (* c_default_data = "0" *) 
  (* c_depth = "2048" *) 
  (* c_elaboration_dir = "./" *) 
  (* c_has_clk = "0" *) 
  (* c_has_qspo = "0" *) 
  (* c_has_qspo_ce = "0" *) 
  (* c_has_qspo_rst = "0" *) 
  (* c_has_qspo_srst = "0" *) 
  (* c_has_spo = "1" *) 
  (* c_mem_init_file = "font_rom.mif" *) 
  (* c_parser_type = "1" *) 
  (* c_read_mif = "1" *) 
  (* c_reg_a_d_inputs = "0" *) 
  (* c_sync_enable = "1" *) 
  (* c_width = "8" *) 
  (* is_du_within_envelope = "true" *) 
  font_rom_dist_mem_gen_v8_0_17 U0
       (.a(a),
        .clk(1'b0),
        .d({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .dpo(NLW_U0_dpo_UNCONNECTED[7:0]),
        .dpra({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .i_ce(1'b1),
        .qdpo(NLW_U0_qdpo_UNCONNECTED[7:0]),
        .qdpo_ce(1'b1),
        .qdpo_clk(1'b0),
        .qdpo_rst(1'b0),
        .qdpo_srst(1'b0),
        .qspo(NLW_U0_qspo_UNCONNECTED[7:0]),
        .qspo_ce(1'b1),
        .qspo_rst(1'b0),
        .qspo_srst(1'b0),
        .spo(spo),
        .we(1'b0));
endmodule
`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "XILINX"
`pragma protect encrypt_agent_info = "Xilinx Encryption Tool 2025.2"
`pragma protect key_keyowner="Synopsys", key_keyname="SNPS-VCS-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
ucFC30e5vmQ8oT7umG3Y1D8Yf5e1cD8sjdBGUk30m4Msp+M3x9Jfhf5iTAerlLiDyp3QEkfqov3Y
YJq0CR7Sz3GY+nY+5RiwWa+uxdDUPnkBRwT4gTwFCNVGDXwwS5DGL6vZnCiOeDm+kJRjJa6/7uZa
k0A9XolySvAgOo3j1yQ=

`pragma protect key_keyowner="Aldec", key_keyname="ALDEC15_001", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
S+12WmwsTd8fioQZb2sFiLm1ThDeamghqcDKa1U/ehDWrSFOkixn/eg/POIy7VE5v2AdNLIy1s6r
hNWBUfGndqx9I8caB0ZpReTzabt5P5Ziaqv3ZtN+7P4YTwy3tRuH2lYlRmtzgZ4PtnddCUcNu+tx
8uODqSimbZVxO6YbkxVeA27NKrn5ErmD4xAuEGT0UPPIFRA3YUzIsZitNmkgCH9C7GuPnHiPqEvf
tknGzsX2eVLzN2CDDFE1URrTHTc71nECncAZ5eHNuQrdJUrACdcYOTVUvAHX9p26Nh6tymz292To
2E5Mhefra3H93CByMSickNWOsFY4yHS6qKlWyA==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VELOCE-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
OGEvdwKFMPAWmnpx1WZPCcSQQ2qQrh1fZuiLzgb88mhp8angXVmgXc3YhiqAtKMqKBg5NtgrWwHA
rpWNudvOEM/INlt4QOpNI3Ppikq80Qlipe1t3/sJ9G+2kkJ2LY0DpOxP66odtxMk1IT59oz/6NYC
Uo11QKeec5anOI0rog8=

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VERIF-SIM-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Y6i1ZuSETAM/aPTjnnuScDD/iJVrSETtQzMkOG/DuHCTT8e474a0cqw4N1b7r+wVyy564aT2zcvi
h5wwPIc22zvXRHDkNSb4H1RikdghWo0+agXqiMgBo7E3QSpEE+WTbLwuxquMPy9+MzfWhy9BoFB6
3U4Kna2Qio/eOIuHccRwgrFl7JA8Bgckoy5TO4yim071FDvMfsGlT78Ve/Y3OnCBjISFhLAMdXJy
gLRUSsm8EWukc0fMjEabyyrmfopwHmM5gQLNV73erxaAGs5deaMwy2wFczRmT2mjqZtLa+hdDKgP
NPMqrPU/Pblsk+gC1nbrPcWnYHMgPGUekhhdPg==

`pragma protect key_keyowner="Real Intent", key_keyname="RI-RSA-KEY-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
znHYjd0VJwRVyT8hEMYYFlL4e6XM8IN4b+IdEpWMEgH7/VgvYUGhq/HU/EXZmcv2K+U9rgBt5l7+
rEgiHyXflmVTYYDOsU9MQR2/iBsCMNQ3KQkG7OvAbpIyb3F0RyNwO/tQB1EzEWLSvhJIvk9vC7MT
uVTov/djK56ZUTocA8v4ZYiJI+4iQ7rkGE+z/zcMhABO0YGw6SrYQfujml6J7G8H3AsbwULQbgld
EbltU4BsDpB4ZgYkkHIkQ+uBiBLexnNtwXe9ELODzKZQEkDhyB9JTRtC6Q7Qy5nDKUsOzKT1ebeO
zz3qrnaNE5IvfIOvkArLbwfeJ41HA6flqo/+4Q==

`pragma protect key_keyowner="Xilinx", key_keyname="xilinxt_2025.1-2029.x", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
iCPGk8mJx8Dx2yHya1ZtUq6Fxx4fyMZ8jj3CDSrCKl1OIbOckEyqTxa/d2eodlRYyk1R3HtsYFca
fHdImbFibMWe9HKhpGCaBo4gB7SJGKis6YIJ5dJV/138lOGwI0/KHRKmfYMBQIgE3Ph4ScV/c/cI
vOu34MFDjS07rV83GKGYs4/R7KrEsoM6n9h+m33A1I6bVxzHQa/1AESsxh11yKRqI9GxYa6rm6DW
7icE60BEPiPxg2gqdBdfaWA8R+m6cgDO4mzbBOgr6h1YntqQ+WQoMVvs4hIBO5Af9Lncmv4jRIWQ
NcpdlzoOBlbfhGRlU7CM+fwczWWZ29W2NvGPbw==

`pragma protect key_keyowner="Metrics Technologies Inc.", key_keyname="DSim", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
nR00e06yXtTXePTzpCXLZ6h6cpQKxaytl+tmUHYMrYKI54i9FJbkvmPZo8QQBINyqhV0rYggxiC6
ZRIMpSvGIddhduMoJMncbT9T0pQwgZ3oI7K8tx4lysPp0banhV47XhR8yC0IpvI2zZQ5h+WR5Xzg
6weS/8Cbr3Drp7TbM2TEKUoCcPW/WmqJ7hdfHQR2Y2IM2G0Xt/tEOYQ7/sGIyX5/flLfKu1yP8/M
Zg68tboAarqnCYiHtosJYwOcBYnXbCMXuSE1VP+7XG5h0lZLER1m85pi5CPpnu52sXHTPRzYopNX
meyWo83j5hqMejdk9bRllOLgjs9DmRpOX4bppw==

`pragma protect key_keyowner="Atrenta", key_keyname="ATR-SG-RSA-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=384)
`pragma protect key_block
PNSkIJ852qBwC1XfxbU42ajBwUi5AfdUVcRVXY4zOaGqSRkM76JtRXf8GSAiKv6+XCxwdYYsw0lo
gL5kS7ybYNmzoMeqahTCmviCLHzF1VZpoqzVudzgsg58nqtlM+KRtP8xkYqYj/zfBOX8CHJLKK1o
A7HEvX4310AHmSHCiyn9142+egHlVPDqcRwdP2MbGKM0D77irnXGgcArbuLi4Ii1qtnFhTdJ9K/X
8eQtexFAF61I1neOOIlBDzXI7uRzK1MNPmBsad/mqz0KBsEzmjlTrHI4b4C8RrZ1B6Hx6nLu3sUU
RPed/B84EW6PFPPzYbqwOPyVOTTgq3YYhZdiVR0I4TMxSFxdm35PB4gFUKpPETh3oM/oyjSjnZY3
VgoU28LdHArC6fKCvHSQlA+oGNSDMhjw/yNfybSvHjN3bfyUuIwZJ4cBES+bRl53otFiHqotzcMw
upsJfXaZBhZYpQIztnTLlXj0DBBOGpKl3kRgRBDcOt7VdCOjFnZVaM22

`pragma protect key_keyowner="Cadence Design Systems.", key_keyname="CDS_RSA_KEY_VER_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
BqVxcaoDWqd+XbWvX4s/vXBF2RJH0EXUJifZcoTrOxrlDu+c5Q5ectL4zGt0j084tLGyfOwDXzEG
1pfyuKUvf4p907Wr+f8yuC6YbnzW3PdsSpR0AHb9Bd9EYKdScy1i+YD2d8OI5Rkgn9Sak5xAvbxZ
SVcRMQYbwOVC7DJXfYZN26acMboR3HGEhTVkIcZHsjteI79SO2qttsbrBTchzax5jcSgUtFI/DZM
yiWjLLVP+KXXvpV7FssH0er13NIH+BZHGcBhLH6rlAlcgeNEPVWhVA0bIuTQULJ1WbOaG7MbmWYZ
wmyTNhWycUIz5BXbLG2XkqBy1wQPv/mYf4MwXA==

`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 15248)
`pragma protect data_block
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
MF0KzY0ymSVJ6XN1ZCye9CKdYNK/kQWa6b2j/68=
`pragma protect end_protected
`ifndef GLBL
`define GLBL
`timescale  1 ps / 1 ps

module glbl ();

    parameter ROC_WIDTH = 100000;
    parameter TOC_WIDTH = 0;
    parameter GRES_WIDTH = 10000;
    parameter GRES_START = 10000;

//--------   STARTUP Globals --------------
    wire GSR;
    wire GTS;
    wire GWE;
    wire PRLD;
    wire GRESTORE;
    tri1 p_up_tmp;
    tri (weak1, strong0) PLL_LOCKG = p_up_tmp;

    wire PROGB_GLBL;
    wire CCLKO_GLBL;
    wire FCSBO_GLBL;
    wire [3:0] DO_GLBL;
    wire [3:0] DI_GLBL;
   
    reg GSR_int;
    reg GTS_int;
    reg PRLD_int;
    reg GRESTORE_int;

//--------   JTAG Globals --------------
    wire JTAG_TDO_GLBL;
    wire JTAG_TCK_GLBL;
    wire JTAG_TDI_GLBL;
    wire JTAG_TMS_GLBL;
    wire JTAG_TRST_GLBL;

    reg JTAG_CAPTURE_GLBL;
    reg JTAG_RESET_GLBL;
    reg JTAG_SHIFT_GLBL;
    reg JTAG_UPDATE_GLBL;
    reg JTAG_RUNTEST_GLBL;

    reg JTAG_SEL1_GLBL = 0;
    reg JTAG_SEL2_GLBL = 0 ;
    reg JTAG_SEL3_GLBL = 0;
    reg JTAG_SEL4_GLBL = 0;

    reg JTAG_USER_TDO1_GLBL = 1'bz;
    reg JTAG_USER_TDO2_GLBL = 1'bz;
    reg JTAG_USER_TDO3_GLBL = 1'bz;
    reg JTAG_USER_TDO4_GLBL = 1'bz;

    assign (strong1, weak0) GSR = GSR_int;
    assign (strong1, weak0) GTS = GTS_int;
    assign (weak1, weak0) PRLD = PRLD_int;
    assign (strong1, weak0) GRESTORE = GRESTORE_int;

    initial begin
	GSR_int = 1'b1;
	PRLD_int = 1'b1;
	#(ROC_WIDTH)
	GSR_int = 1'b0;
	PRLD_int = 1'b0;
    end

    initial begin
	GTS_int = 1'b1;
	#(TOC_WIDTH)
	GTS_int = 1'b0;
    end

    initial begin 
	GRESTORE_int = 1'b0;
	#(GRES_START);
	GRESTORE_int = 1'b1;
	#(GRES_WIDTH);
	GRESTORE_int = 1'b0;
    end

endmodule
`endif
