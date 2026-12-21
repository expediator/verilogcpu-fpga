// Data memory — 256 x 8-bit RAM
// Synchronous write, combinational read
module data_memory (
    input  wire       clk,
    input  wire [7:0] addr,
    input  wire [7:0] write_data,
    input  wire       mem_read,
    input  wire       mem_write,
    output wire [7:0] read_data
);
    reg [7:0] mem [0:255];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 8'h00;
    end

    always @(posedge clk) begin
        if (mem_write)
            mem[addr] <= write_data;
    end

    assign read_data = mem_read ? mem[addr] : 8'h00;
endmodule
