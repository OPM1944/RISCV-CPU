
module imm_gen (
    input  logic [31:0] inst,
    output logic [31:0] imm
);

    // Opcode definitions
    localparam logic [6:0] OPCODE_I_TYPE = 7'b0010011;
    localparam logic [6:0] OPCODE_LOAD   = 7'b0000011;
    localparam logic [6:0] OPCODE_STORE  = 7'b0100011;
    localparam logic [6:0] OPCODE_BRANCH = 7'b1100011;
    localparam logic [6:0] OPCODE_JAL    = 7'b1101111;

    // Immediate generation
    always_comb begin

        // Default value
        imm = 32'b0;

        case (inst[6:0])

            // I-type: ADDI
            // I-type: LW
            OPCODE_I_TYPE,
            OPCODE_LOAD: begin

                imm = {
                    {20{inst[31]}},
                    inst[31:20]
                };

            end

            // S-type: SW
            OPCODE_STORE: begin

                imm = {
                    {20{inst[31]}},
                    inst[31:25],
                    inst[11:7]
                };

            end

            // B-type: BEQ, BNE
            OPCODE_BRANCH: begin

                imm = {
                    {19{inst[31]}},
                    inst[31],
                    inst[7],
                    inst[30:25],
                    inst[11:8],
                    1'b0
                };

            end

            // J-type: JAL
            OPCODE_JAL: begin

                imm = {
                    {11{inst[31]}},
                    inst[31],
                    inst[19:12],
                    inst[20],
                    inst[30:21],
                    1'b0
                };

            end

            // Unsupported instruction
            default: begin
                imm = 32'b0;
            end

        endcase

    end

endmodule
