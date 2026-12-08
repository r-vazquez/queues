# Wave setup for the issue queues.

onerror {resume}
quietly WaveActivateNextPane {} 0

set TB /queues_tb

add wave -noupdate -divider {Clock / Reset}
add wave -noupdate $TB/clk
add wave -noupdate $TB/rst_n

add wave -noupdate -divider {Dispatch broadcast}
add wave -noupdate -radix hexadecimal $TB/rs1_data
add wave -noupdate -radix unsigned $TB/rs1_tag
add wave -noupdate $TB/rs1_val
add wave -noupdate -radix hexadecimal $TB/rs2_data
add wave -noupdate -radix unsigned $TB/rs2_tag
add wave -noupdate $TB/rs2_val
add wave -noupdate -radix unsigned $TB/rd_tag
add wave -noupdate -radix unsigned $TB/opcode
add wave -noupdate -radix hexadecimal $TB/address
add wave -noupdate $TB/ls_opcode
add wave -noupdate $TB/en_int
add wave -noupdate $TB/en_mul
add wave -noupdate $TB/en_div
add wave -noupdate $TB/en_ls

add wave -noupdate -divider {CDB}
add wave -noupdate $TB/cdb_valid
add wave -noupdate -radix unsigned $TB/cdb_tag
add wave -noupdate -radix hexadecimal $TB/cdb_data

add wave -noupdate -divider {Integer queue}
add wave -noupdate $TB/u_integer/q
add wave -noupdate -radix binary $TB/u_integer/ready
add wave -noupdate -radix unsigned $TB/u_integer/sel_idx
add wave -noupdate -radix unsigned $TB/u_integer/ins_idx
add wave -noupdate $TB/u_integer/do_issue
add wave -noupdate $TB/u_integer/do_write
add wave -noupdate $TB/full_int
add wave -noupdate $TB/rdy_int
add wave -noupdate $TB/done_int
add wave -noupdate -radix unsigned $TB/rdt_int
add wave -noupdate -radix hexadecimal $TB/rsd_int
add wave -noupdate -radix hexadecimal $TB/rtd_int
add wave -noupdate -radix unsigned $TB/opc_int

add wave -noupdate -divider {Multiply queue}
add wave -noupdate $TB/u_multiply/q
add wave -noupdate $TB/full_mul
add wave -noupdate $TB/rdy_mul
add wave -noupdate -radix unsigned $TB/rdt_mul

add wave -noupdate -divider {Divide queue}
add wave -noupdate $TB/u_divide/q
add wave -noupdate $TB/full_div
add wave -noupdate $TB/rdy_div
add wave -noupdate -radix unsigned $TB/rdt_div

add wave -noupdate -divider {Load store queue}
add wave -noupdate $TB/u_ld_st/q
add wave -noupdate -radix binary $TB/u_ld_st/ready
add wave -noupdate -radix unsigned $TB/u_ld_st/ins_idx
add wave -noupdate $TB/full_ls
add wave -noupdate $TB/rdy_ls
add wave -noupdate $TB/done_ls
add wave -noupdate -radix hexadecimal $TB/addr_ls
add wave -noupdate -radix hexadecimal $TB/data_ls
add wave -noupdate -radix unsigned $TB/rdt_ls
add wave -noupdate $TB/opc_ls

add wave -noupdate -divider {Scoreboard}
add wave -noupdate -radix unsigned $TB/checks
add wave -noupdate -radix unsigned $TB/errors

configure wave -namecolwidth 210
configure wave -valuecolwidth 150
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {600 ns}