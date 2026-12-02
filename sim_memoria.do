# sim_memoria.do - Simula el testbench de la memoria en ModelSim-Altera
# Uso (en el Transcript):  cd C:/proyectos/proyecto_microcomputador
#                          do sim_memoria.do
if {[file exists work]} { vdel -lib work -all }
vlib work
vcom -93 memoria/rom_128x8_sync.vhd memoria/rw_96x8_sync.vhd memoria/memory.vhd memoria/tb_memory.vhd
vsim tb_memory
add wave -radix hexadecimal *
run -all
wave zoom full
