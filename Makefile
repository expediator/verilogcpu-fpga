RTL = rtl/alu.v rtl/register_file.v rtl/instruction_memory.v \
      rtl/data_memory.v rtl/decoder.v rtl/control_unit.v rtl/cpu.v

.PHONY: alu cpu waves clean

alu:
	iverilog -o sim_alu sim/tb_alu.v rtl/alu.v
	vvp sim_alu

cpu:
	cp programs/test.mem program.mem
	iverilog -o sim_cpu sim/tb_cpu.v $(RTL)
	vvp sim_cpu

waves: cpu
	gtkwave sim_cpu.vcd

clean:
	rm -f sim_alu sim_cpu sim_cpu.vcd program.mem
