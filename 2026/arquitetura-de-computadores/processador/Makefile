TB   ?= rv32-ciclounico/tmp/tb_riscv_sim.v
PROG ?= programa.hex
DATA ?=
MAX  ?= 1000000

.PHONY: all sim clean

all: sim

sim:
	# "-g2012" é usado para suporte ao SystemVerilog.
	iverilog -g2012 -Wall -Isrc -s tb_riscv -o sim src/components/*.v src/core/*.v src/riscv_cpu.v $(TB)

run: sim
	vvp -n sim +PROG=$(PROG) $(if $(DATA),+DATA=$(DATA)) +MAX=$(MAX)

clean:
	rm -f sim
