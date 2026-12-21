// Control unit — purely combinational, decodes opcode into 7 control signals
// Opcodes:
//   000  ADD   reg_write, alu_op=000
//   001  SUB   reg_write, alu_op=001
//   010  AND   reg_write, alu_op=010
//   011  OR    reg_write, alu_op=011
//   100  LOAD  reg_write, alu_src, mem_read, mem_to_reg, alu_op=100
//   101  STORE alu_src, mem_write, alu_op=100
//   110  BEQ   branch, alu_op=001  (SUB to generate zero flag)
//   111  LI    reg_write, alu_src, alu_op=101  (PASS-B passthrough)
module control_unit (
    input  wire [2:0] opcode,
    output reg        reg_write,
    output reg        alu_src,
    output reg        mem_read,
    output reg        mem_write,
    output reg        mem_to_reg,
    output reg        branch,
    output reg  [2:0] alu_op
);
    always @(*) begin
        // Safe defaults — no latches
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;
        branch     = 1'b0;
        alu_op     = 3'b000;

        case (opcode)
            3'b000: begin reg_write = 1'b1; alu_op = 3'b000; end // ADD
            3'b001: begin reg_write = 1'b1; alu_op = 3'b001; end // SUB
            3'b010: begin reg_write = 1'b1; alu_op = 3'b010; end // AND
            3'b011: begin reg_write = 1'b1; alu_op = 3'b011; end // OR
            3'b100: begin                                         // LOAD
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                mem_read   = 1'b1;
                mem_to_reg = 1'b1;
                alu_op     = 3'b100;
            end
            3'b101: begin                                         // STORE
                alu_src   = 1'b1;
                mem_write = 1'b1;
                alu_op    = 3'b100;
            end
            3'b110: begin branch = 1'b1; alu_op = 3'b001; end   // BEQ
            3'b111: begin                                         // LI
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 3'b101;
            end
        endcase
    end
endmodule
