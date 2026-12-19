set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -period 8.000 -name sys_clk_pin -waveform {0.000 4.000} -add [get_ports clk]

set_property -dict {PACKAGE_PIN D20 IOSTANDARD LVCMOS33} [get_ports start_count_0]




create_debug_core u_ila_0 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_0]
set_property ALL_PROBE_SAME_MU_CNT 1 [get_debug_cores u_ila_0]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_0]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_0]
set_property C_EN_STRG_QUAL false [get_debug_cores u_ila_0]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_0]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_0]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_0]
set_property port_width 1 [get_debug_ports u_ila_0/clk]
connect_debug_port u_ila_0/clk [get_nets [list clk_IBUF_BUFG]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe0]
set_property port_width 128 [get_debug_ports u_ila_0/probe0]
connect_debug_port u_ila_0/probe0 [get_nets [list {puf_id[0]} {puf_id[1]} {puf_id[2]} {puf_id[3]} {puf_id[4]} {puf_id[5]} {puf_id[6]} {puf_id[7]} {puf_id[8]} {puf_id[9]} {puf_id[10]} {puf_id[11]} {puf_id[12]} {puf_id[13]} {puf_id[14]} {puf_id[15]} {puf_id[16]} {puf_id[17]} {puf_id[18]} {puf_id[19]} {puf_id[20]} {puf_id[21]} {puf_id[22]} {puf_id[23]} {puf_id[24]} {puf_id[25]} {puf_id[26]} {puf_id[27]} {puf_id[28]} {puf_id[29]} {puf_id[30]} {puf_id[31]} {puf_id[32]} {puf_id[33]} {puf_id[34]} {puf_id[35]} {puf_id[36]} {puf_id[37]} {puf_id[38]} {puf_id[39]} {puf_id[40]} {puf_id[41]} {puf_id[42]} {puf_id[43]} {puf_id[44]} {puf_id[45]} {puf_id[46]} {puf_id[47]} {puf_id[48]} {puf_id[49]} {puf_id[50]} {puf_id[51]} {puf_id[52]} {puf_id[53]} {puf_id[54]} {puf_id[55]} {puf_id[56]} {puf_id[57]} {puf_id[58]} {puf_id[59]} {puf_id[60]} {puf_id[61]} {puf_id[62]} {puf_id[63]} {puf_id[64]} {puf_id[65]} {puf_id[66]} {puf_id[67]} {puf_id[68]} {puf_id[69]} {puf_id[70]} {puf_id[71]} {puf_id[72]} {puf_id[73]} {puf_id[74]} {puf_id[75]} {puf_id[76]} {puf_id[77]} {puf_id[78]} {puf_id[79]} {puf_id[80]} {puf_id[81]} {puf_id[82]} {puf_id[83]} {puf_id[84]} {puf_id[85]} {puf_id[86]} {puf_id[87]} {puf_id[88]} {puf_id[89]} {puf_id[90]} {puf_id[91]} {puf_id[92]} {puf_id[93]} {puf_id[94]} {puf_id[95]} {puf_id[96]} {puf_id[97]} {puf_id[98]} {puf_id[99]} {puf_id[100]} {puf_id[101]} {puf_id[102]} {puf_id[103]} {puf_id[104]} {puf_id[105]} {puf_id[106]} {puf_id[107]} {puf_id[108]} {puf_id[109]} {puf_id[110]} {puf_id[111]} {puf_id[112]} {puf_id[113]} {puf_id[114]} {puf_id[115]} {puf_id[116]} {puf_id[117]} {puf_id[118]} {puf_id[119]} {puf_id[120]} {puf_id[121]} {puf_id[122]} {puf_id[123]} {puf_id[124]} {puf_id[125]} {puf_id[126]} {puf_id[127]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe1]
set_property port_width 1 [get_debug_ports u_ila_0/probe1]
connect_debug_port u_ila_0/probe1 [get_nets [list done]]
set_property C_CLK_INPUT_FREQ_HZ 300000000 [get_debug_cores dbg_hub]
set_property C_ENABLE_CLK_DIVIDER false [get_debug_cores dbg_hub]
set_property C_USER_SCAN_CHAIN 1 [get_debug_cores dbg_hub]
connect_debug_port dbg_hub/clk [get_nets clk_IBUF_BUFG]
