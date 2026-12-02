# sim_alu.do - Simula el testbench de la ALU en ModelSim-Altera
# Uso (en el Transcript):  cd C:/proyectos/proyecto_microcomputador
#                          do sim_alu.do
if {[file exists work]} { vdel -lib work -all }
vlib work
vcom -93 comun/hex_7seg.vhd alu/alu.vhd alu/tb_alu.vhd
vsim tb_alu
add wave -radix hexadecimal *
run -all
wave zoom full
