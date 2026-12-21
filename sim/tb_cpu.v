// Self-checking CPU integration testbench
// Runs the full CPU for 30 cycles, then checks register values
// Three-command flow from verilogcpu/ root:
//   iverilog -o sim_cpu sim/tb_cpu.v rtl/cpu.v rtl/alu.v rtl/register_file.v \
//            rtl/instruction_memory.v rtl/data_memory.v rtl/decoder.v rtl/control_unit.v
//   vvp sim_cpu
//   gtkwave sim_cpu.vcd   (optional)
`timescale 1ns/1ps

module tb_cpu;
    reg  clk, reset;
    wire [7:0] leds;

    integer pass_cnt, fail_cnt;

    cpu uut (.clk(clk), .reset(reset), .leds(leds));

    // 10 ns clock period
    always #5 clk = ~clk;

    task check_reg;
        input [2:0]  reg_num;
        input [7:0]  expected;
        input [63:0] name_hi;
        input [63:0] name_lo;
        begin
            if (uut.reg_file.regs[reg_num] === expected) begin
                $display("  [PASS] %s%s = 0x%02X", name_hi, name_lo,
                         uut.reg_file.regs[reg_num]);
                pass_cnt = pass_cnt + 1;
            end else begin
                $error("  [FAIL] %s%s = 0x%02X, expected 0x%02X",
                       name_hi, name_lo,
                       uut.reg_file.regs[reg_num], expected);
                fail_cnt = fail_cnt + 1;
            end
        end
    endtask

    initial begin
        // VCD for GTKWave
        $dumpfile("sim_cpu.vcd");
        $dumpvars(0, tb_cpu);

        clk = 0; reset = 1; pass_cnt = 0; fail_cnt = 0;
        #12 reset = 0;    // hold reset for >1 cycle

        // Run 30 cycles — enough for all 9 instructions to retire
        #300;

        $display("=== CPU Integration Test ===");
        $display("  Program: LI r1,8 / LI r2,7 / ADD r3,r1,r2 / ADD r4,r3,r2");
        $display("           SUB r5,r4,r1 / AND r6,r1,r2 / OR r7,r1,r2");
        $display("           NOP / BEQ r3,r2 (not taken)");
        $display("");

        check_reg(1, 8'h08, "r1 (LI  8)   ", "");
        check_reg(2, 8'h07, "r2 (LI  7)   ", "");
        check_reg(3, 8'h0F, "r3 (ADD 8+7) ", "");
        check_reg(4, 8'h16, "r4 (ADD 15+7)", "");
        check_reg(5, 8'h0E, "r5 (SUB 22-8)", "");
        check_reg(6, 8'h00, "r6 (AND 8&7) ", "");
        check_reg(7, 8'h0F, "r7 (OR  8|7) ", "");

        // r0 must remain 0 (hardwired zero)
        check_reg(0, 8'h00, "r0 (hardwired zero)", "");

        // BEQ check: r3=0x0F ≠ r2=0x07, so branch NOT taken → PC ≥ 9
        $display("  [INFO] PC after BEQ = 0x%02X (expected >= 9)", uut.pc);
        if (uut.pc >= 8'd9) begin
            $display("  [PASS] BEQ not taken (PC=0x%02X >= 9)", uut.pc);
            pass_cnt = pass_cnt + 1;
        end else begin
            $error("  [FAIL] BEQ should not branch; PC=0x%02X", uut.pc);
            fail_cnt = fail_cnt + 1;
        end

        $display("");
        $display("============================");
        $display("  %0d passed   %0d failed", pass_cnt, fail_cnt);
        $display("============================");

        if (fail_cnt != 0) $finish(1);
        else               $finish(0);
    end
endmodule
