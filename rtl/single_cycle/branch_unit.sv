
module branch_unit (

    input  logic       branch,
    input  logic [2:0] funct3,

    input  logic [31:0] rs1_data,
    input  logic [31:0] rs2_data,

    output logic       branch_taken

);

    always_comb begin

        // Default: no branch
        branch_taken = 1'b0;

        if (branch) begin

            case (funct3)

                // BEQ: Branch if Equal
                3'b000: begin
                    branch_taken = (rs1_data == rs2_data);
                end

                // BNE: Branch if Not Equal
                3'b001: begin
                    branch_taken = (rs1_data != rs2_data);
                end

                default: begin
                    branch_taken = 1'b0;
                end

            endcase

        end

    end

endmodule
