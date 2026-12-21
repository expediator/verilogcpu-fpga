// Instruction decoder — purely combinational wire assignments
// 16-bit instruction format:
//   [15:13] = opcode (3 bits)
//   [12:10] = rd  (destination / STORE source when opcode=101)
//   [9:7]   = rs  (source reg 1 / base address)
//   [6:4]   = rt  (source reg 2)
//   [7:0]   = imm8 (8-bit immediate; overlaps rs[0]=bit7 and rt=[6:4])
module decoder (
    input  wire [15:0] instruction,
    output wire [2:0]  opcode,
    output wire [2:0]  rd,
    output wire [2:0]  rs,
    output wire [2:0]  rt,
    output wire [7:0]  imm
);
    assign opcode = instruction[15:13];
    assign rd     = instruction[12:10];
    assign rs     = instruction[9:7];
    assign rt     = instruction[6:4];
    assign imm    = instruction[7:0];
endmodule
