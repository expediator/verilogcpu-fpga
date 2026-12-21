// Instruction memory — 256 x 16-bit ROM
// Loaded from program.mem at simulation start via $readmemh
// For FPGA synthesis: replace $readmemh with hardcoded initial block
module instruction_memory (
    input  wire [7:0]  addr,
    output wire [15:0] instruction
);
    reg [15:0] mem [0:255];

    integer idx;
    initial begin
        for (idx = 0; idx < 256; idx = idx + 1)
            mem[idx] = 16'h0000;   // NOP (ADD r0,r0,r0) for unloaded slots
        $readmemh("program.mem", mem);
    end

    assign instruction = mem[addr];
endmodule
