
module alu_decoder (
    input  logic [1:0] alu_op,
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,

    output logic [3:0] alu_control,
    output logic       valid
);

    // ALU operation categories
    localparam ALU_ADD_CATEGORY = 2'b00;
    localparam ALU_SUB_CATEGORY = 2'b01;
    localparam ALU_DECODE       = 2'b10;

    // Instruction opcodes
    localparam OP_R_TYPE  = 7'b0110011;
    localparam OP_I_TYPE  = 7'b0010011;
    localparam OP_LOAD    = 7'b0000011;
    localparam OP_STORE   = 7'b0100011;
    localparam OP_BRANCH  = 7'b1100011;

    // ALU control encodings
    localparam ADD  = 4'b0000;
    localparam SUB  = 4'b0001;
    localparam AND_ = 4'b0010;
    localparam OR_  = 4'b0011;
    localparam XOR_ = 4'b0100;
    localparam SLT  = 4'b0101;
    localparam SLTU = 4'b0110;
    localparam SLL  = 4'b0111;
    localparam SRL  = 4'b1000;
    localparam SRA  = 4'b1001;

    always_comb begin

        // Safe defaults
        alu_control = ADD;
        valid = 1'b0;

        case (alu_op)

            // Load/store address calculation

            ALU_ADD_CATEGORY: begin

                case (opcode)

                    OP_LOAD: begin
                        case (funct3)
                            3'b000, // LB
                            3'b001, // LH
                            3'b010, // LW
                            3'b100, // LBU
                            3'b101: begin // LHU
                                alu_control = ADD;
                                valid = 1'b1;
                            end

                            default: valid = 1'b0;
                        endcase
                    end

                    OP_STORE: begin
                        case (funct3)
                            3'b000, // SB
                            3'b001, // SH
                            3'b010: begin // SW
                                alu_control = ADD;
                                valid = 1'b1;
                            end

                            default: valid = 1'b0;
                        endcase
                    end

                    default: begin
                        valid = 1'b0;
                    end

                endcase

            end


           

            // Branch instruction validation
            ALU_SUB_CATEGORY: begin

                if (opcode == OP_BRANCH) begin

                    case (funct3)

                        3'b000: begin // BEQ
                            valid = 1'b1;
                            alu_control = SUB;
                        end

                        3'b001: begin // BNE
                            valid = 1'b1;
                            alu_control = SUB;
                        end

                        3'b100: begin // BLT
                            valid = 1'b1;
                            alu_control = SLT;
                        end

                        3'b101: begin // BGE
                            valid = 1'b1;
                            alu_control = SLT;
                        end

                        3'b110: begin // BLTU
                            valid = 1'b1;
                            alu_control = SLTU;
                        end

                        3'b111: begin // BGEU
                            valid = 1'b1;
                            alu_control = SLTU;
                        end

                        default: begin
                            valid = 1'b0;
                            alu_control = ADD;
                        end

                    endcase
                end

            end

            // R-type and I-type arithmetic/logical instructions
            ALU_DECODE: begin


                if (opcode == OP_R_TYPE) begin

                    case (funct3)

                        // ADD / SUB
                        3'b000: begin
                            case (funct7)
                                7'b0000000: begin
                                    alu_control = ADD;
                                    valid = 1'b1;
                                end

                                7'b0100000: begin
                                    alu_control = SUB;
                                    valid = 1'b1;
                                end

                                default: valid = 1'b0;
                            endcase
                        end

                        // SLL
                        3'b001: begin
                            if (funct7 == 7'b0000000) begin
                                alu_control = SLL;
                                valid = 1'b1;
                            end
                        end

                        // SLT
                        3'b010: begin
                            if (funct7 == 7'b0000000) begin
                                alu_control = SLT;
                                valid = 1'b1;
                            end
                        end

                        // SLTU
                        3'b011: begin
                            if (funct7 == 7'b0000000) begin
                                alu_control = SLTU;
                                valid = 1'b1;
                            end
                        end

                        // XOR
                        3'b100: begin
                            if (funct7 == 7'b0000000) begin
                                alu_control = XOR_;
                                valid = 1'b1;
                            end
                        end

                        // SRL / SRA
                        3'b101: begin
                            case (funct7)
                                7'b0000000: begin
                                    alu_control = SRL;
                                    valid = 1'b1;
                                end

                                7'b0100000: begin
                                    alu_control = SRA;
                                    valid = 1'b1;
                                end

                                default: valid = 1'b0;
                            endcase
                        end

                        // OR
                        3'b110: begin
                            if (funct7 == 7'b0000000) begin
                                alu_control = OR_;
                                valid = 1'b1;
                            end
                        end

                        // AND
                        3'b111: begin
                            if (funct7 == 7'b0000000) begin
                                alu_control = AND_;
                                valid = 1'b1;
                            end
                        end

                        default: valid = 1'b0;

                    endcase
                end


                else if (opcode == OP_I_TYPE) begin

                    case (funct3)

                        3'b000: begin
                            alu_control = ADD;
                            valid = 1'b1;
                        end

                        3'b010: begin
                            alu_control = SLT;
                            valid = 1'b1;
                        end

                        3'b011: begin
                            alu_control = SLTU;
                            valid = 1'b1;
                        end

                        3'b100: begin
                            alu_control = XOR_;
                            valid = 1'b1;
                        end

                        3'b110: begin
                            alu_control = OR_;
                            valid = 1'b1;
                        end

                        3'b111: begin
                            alu_control = AND_;
                            valid = 1'b1;
                        end

                        3'b001: begin
                            if (funct7 == 7'b0000000) begin
                                alu_control = SLL;
                                valid = 1'b1;
                            end
                        end

                        3'b101: begin
                            case (funct7)
                                7'b0000000: begin
                                    alu_control = SRL;
                                    valid = 1'b1;
                                end

                                7'b0100000: begin
                                    alu_control = SRA;
                                    valid = 1'b1;
                                end

                                default: begin
                                    valid = 1'b0;
                                end
                            endcase
                        end

                    endcase

                end

            end

            default: begin
                alu_control = ADD;
                valid = 1'b0;
            end

        endcase

    end

endmodule
