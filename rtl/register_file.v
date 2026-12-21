// 8 x 8-bit register file
// r0 is hardwired to zero (write to r0 is silently discarded)
// Synchronous write, combinational read
module register_file (
    input  wire       clk,
    input  wire       reg_write,
    input  wire [2:0] rd, rs, rt,
    input  wire [7:0] write_data,
    output wire [7:0] rs_data,
    output wire [7:0] rt_data
);
    reg [7:0] regs [0:7];
    integer i;

    initial begin
        for (i = 0; i < 8; i = i + 1)
            regs[i] = 8'h00;
    end

    // Synchronous write; r0 always reads as zero
    always @(posedge clk) begin
        if (reg_write && rd != 3'b000)
            regs[rd] <= write_data;
    end

    assign rs_data = (rs == 3'b000) ? 8'h00 : regs[rs];
    assign rt_data = (rt == 3'b000) ? 8'h00 : regs[rt];
endmodule
