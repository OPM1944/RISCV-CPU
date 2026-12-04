module data_mem #(
    parameter integer DEPTH = 256
) (
    input  logic        clk,
    input  logic        mem_read, mem_write,
    input  logic [31:0] addr, write_data,
    output logic [31:0] read_data
);
    logic [31:0] words [0:DEPTH-1];
    logic [29:0] word_index;

    assign word_index = addr[31:2];
    assign read_data = mem_read ? words[word_index] : 32'd0;

    always_ff @(posedge clk) begin
        if (mem_write)
            words[word_index] <= write_data;
    end
endmodule