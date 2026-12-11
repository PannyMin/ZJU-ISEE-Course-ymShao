// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2025.2 (win64) Build 6299465 Fri Nov 14 19:35:11 GMT 2025
// Date        : Tue Jul 14 09:25:56 2026
// Host        : DESKTOP-O6CBHER running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim -rename_top decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix -prefix
//               decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix_ font_rom_sim_netlist.v
// Design      : font_rom
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7a200tfbg484-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "font_rom,dist_mem_gen_v8_0_17,{}" *) (* downgradeipidentifiedwarnings = "yes" *) (* x_core_info = "dist_mem_gen_v8_0_17,Vivado 2025.2" *) 
(* NotValidForBitStream *)
module decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix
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
  decalper_eb_ot_sdeen_pot_pi_dehcac_xnilix_dist_mem_gen_v8_0_17 U0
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
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 15280)
`pragma protect data_block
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
40X99g==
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
