// 8-bit ALU — 6 operations, combinational zero flag
// alu_op encoding:
//   000  ADD (a + b)
//   001  SUB (a - b)   [zero flag used for BEQ]
//   010  AND
//   011  OR
//   100  ADD (address calc for LOAD/STORE, same as ADD)
//   101  PASS-B (LI passthrough: result = b = imm)
module alu (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [2:0] alu_op,
    output reg  [7:0] result,
    output wire       zero
);
    always @(*) begin
        case (alu_op)
            3'b000: result = a + b;
            3'b001: result = a - b;
            3'b010: result = a & b;
            3'b011: result = a | b;
            3'b100: result = a + b;
            3'b101: result = b;
            default: result = 8'h00;
        endcase
    end

    assign zero = (result == 8'h00);
endmodule
