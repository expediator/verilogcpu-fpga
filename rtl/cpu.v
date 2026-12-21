// 8-bit single-cycle CPU — top-level integration
// ISA: 3-bit opcode, 8 instructions, 16-bit instruction word
// Datapath: PC → imem → decoder → control → regfile/alu/dmem → writeback
module cpu (
    input  wire       clk,
    input  wire       reset,
    output wire [7:0] leds       // expose r1 for Basys3 board check
);
    // --- Program Counter ---
    reg  [7:0] pc;
    wire [7:0] pc_next;
    wire [7:0] pc_branch;

    always @(posedge clk or posedge reset) begin
        if (reset) pc <= 8'h00;
        else       pc <= pc_next;
    end

    // --- Instruction Fetch ---
    wire [15:0] instruction;
    instruction_memory imem (.addr(pc), .instruction(instruction));

    // --- Decode ---
    wire [2:0] opcode, rd, rs, rt;
    wire [7:0] imm;
    decoder dec (
        .instruction(instruction),
        .opcode(opcode), .rd(rd), .rs(rs), .rt(rt), .imm(imm)
    );

    // --- Control ---
    wire       reg_write, alu_src, mem_read, mem_write, mem_to_reg, branch;
    wire [2:0] alu_op;
    control_unit cu (
        .opcode(opcode),
        .reg_write(reg_write), .alu_src(alu_src),
        .mem_read(mem_read),   .mem_write(mem_write),
        .mem_to_reg(mem_to_reg), .branch(branch),
        .alu_op(alu_op)
    );

    // --- Register File ---
    wire [7:0] rs_data, rt_data, wb_data;
    register_file reg_file (
        .clk(clk), .reg_write(reg_write),
        .rd(rd), .rs(rs), .rt(rt),
        .write_data(wb_data),
        .rs_data(rs_data), .rt_data(rt_data)
    );

    // --- ALU ---
    wire [7:0] alu_b;
    wire [7:0] alu_result;
    wire       zero;

    assign alu_b = alu_src ? imm : rt_data;   // Mux 1: ALUSrc

    alu alu_unit (
        .a(rs_data), .b(alu_b),
        .alu_op(alu_op),
        .result(alu_result), .zero(zero)
    );

    // --- Data Memory ---
    wire [7:0] mem_data;
    data_memory dmem (
        .clk(clk),
        .addr(alu_result), .write_data(rt_data),
        .mem_read(mem_read), .mem_write(mem_write),
        .read_data(mem_data)
    );

    // --- Write-back Mux ---
    assign wb_data = mem_to_reg ? mem_data : alu_result;   // Mux 2: MemToReg

    // --- Next-PC Logic ---
    assign pc_branch = pc + imm;                                      // signed wrap-around
    assign pc_next   = (branch && zero) ? pc_branch : pc + 8'h01;    // Mux 3: PCSrc

    // --- Output ---
    assign leds = reg_file.regs[1];
endmodule
