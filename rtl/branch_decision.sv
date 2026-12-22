
module branch_decision(
    input logic [2:0] funct3,
    input logic [31:0] alu_result,
    input logic zero,

    output logic branch_condition,
    output logic valid
);

    always @(*)  begin

        branch_condition = 1'b0;
        valid = 1'b0;

        case(funct3)

            3'b000: begin // BEQ
                branch_condition = zero;
                valid = 1'b1;
            end

            3'b001: begin // BNE
                branch_condition = ~zero;
                valid = 1'b1;
            end

            3'b100: begin // BLT
                branch_condition = alu_result[0];
                valid = 1'b1;
            end

            3'b101: begin // BGE
                branch_condition = ~alu_result[0];
                valid = 1'b1;
            end

            3'b110: begin // BLTU
                branch_condition = alu_result[0];
                valid = 1'b1;
            end

            3'b111: begin // BGEU
                branch_condition = ~alu_result[0];
                valid = 1'b1;
            end


        endcase

    end

endmodule
