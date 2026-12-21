// Self-checking ALU testbench
// Three-command flow: iverilog -o sim_alu sim/tb_alu.v rtl/alu.v && vvp sim_alu
`timescale 1ns/1ps

module tb_alu;
    reg  [7:0] a, b;
    reg  [2:0] alu_op;
    wire [7:0] result;
    wire       zero;

    integer pass_cnt, fail_cnt;

    alu uut (.a(a), .b(b), .alu_op(alu_op), .result(result), .zero(zero));

    task check_eq;
        input [7:0]  got;
        input [7:0]  expected;
        input [63:0] label_hi;
        input [63:0] label_lo;
        begin
            if (got === expected) begin
                $display("  [PASS] %s%s", label_hi, label_lo);
                pass_cnt = pass_cnt + 1;
            end else begin
                $error("  [FAIL] %s%s — got 0x%02X, expected 0x%02X",
                       label_hi, label_lo, got, expected);
                fail_cnt = fail_cnt + 1;
            end
        end
    endtask

    task check_bit;
        input       got;
        input       expected;
        input [127:0] label;
        begin
            if (got === expected) begin
                $display("  [PASS] %s", label);
                pass_cnt = pass_cnt + 1;
            end else begin
                $error("  [FAIL] %s — got %b, expected %b", label, got, expected);
                fail_cnt = fail_cnt + 1;
            end
        end
    endtask

    initial begin
        pass_cnt = 0; fail_cnt = 0;
        $display("=== ALU Testbench ===");

        // ADD
        a=8'd8;  b=8'd7;  alu_op=3'b000; #1;
        check_eq(result, 8'h0F, "ADD  8+7=15 ", "");
        check_bit(zero, 1'b0, "ADD  zero=0 (non-zero result)");

        // ADD overflow wrap-around (8-bit)
        a=8'hFF; b=8'h01; alu_op=3'b000; #1;
        check_eq(result, 8'h00, "ADD  0xFF+1=0x00 wrap", "");
        check_bit(zero, 1'b1, "ADD  zero=1 on wrap to zero");

        // SUB
        a=8'd22; b=8'd8;  alu_op=3'b001; #1;
        check_eq(result, 8'h0E, "SUB  22-8=14 ", "");
        check_bit(zero, 1'b0, "SUB  zero=0");

        // SUB equal → zero flag
        a=8'd15; b=8'd15; alu_op=3'b001; #1;
        check_eq(result, 8'h00, "SUB  15-15=0 ", "");
        check_bit(zero, 1'b1, "SUB  zero=1 on equal");

        // AND
        a=8'h08; b=8'h07; alu_op=3'b010; #1;
        check_eq(result, 8'h00, "AND  0x08&0x07=0x00", "");
        check_bit(zero, 1'b1, "AND  zero=1");

        a=8'hFF; b=8'hAA; alu_op=3'b010; #1;
        check_eq(result, 8'hAA, "AND  0xFF&0xAA=0xAA", "");

        // OR
        a=8'h08; b=8'h07; alu_op=3'b011; #1;
        check_eq(result, 8'h0F, "OR   0x08|0x07=0x0F", "");

        // ADDR (opcode 100 — same as ADD)
        a=8'h10; b=8'h04; alu_op=3'b100; #1;
        check_eq(result, 8'h14, "ADDR 0x10+0x04=0x14", "");

        // PASS-B (LI passthrough)
        a=8'h00; b=8'h2A; alu_op=3'b101; #1;
        check_eq(result, 8'h2A, "PASS b=0x2A passthrough", "");
        check_bit(zero, 1'b0, "PASS zero=0");

        b=8'h00; alu_op=3'b101; #1;
        check_bit(zero, 1'b1, "PASS b=0 → zero=1");

        $display("======================");
        $display("  %0d passed   %0d failed", pass_cnt, fail_cnt);
        $display("======================");
        if (fail_cnt != 0) $finish(1);
        else               $finish(0);
    end
endmodule
