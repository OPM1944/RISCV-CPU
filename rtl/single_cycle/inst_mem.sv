module inst_mem #(
    parameter integer DEPTH = 256,
    parameter INIT_FILE = ""
) (
    input  logic [31:0] addr,
    output logic [31:0] inst
);
    logic [31:0] words [0:DEPTH-1];

    initial begin
        if (INIT_FILE != "")
            $readmemh(INIT_FILE, words);
    end

    assign inst = words[addr[31:2]];
endmodule