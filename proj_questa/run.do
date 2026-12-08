# Build and run the issue queue simulation.
# Launch from this directory:   do run.do

if {[file exists work]} { vdel -all }
vlib work

vlog -sv -quiet \
    ../src/issue_queue.sv \
    ../src/ld_st_queue.sv \
    ../src/tb/queues_tb.sv

vsim -voptargs=+acc work.queues_tb

do wave.do

run -all