module control_unit(
    input logic [31:0] instr,

    output logic reg_write,
    output logic [2:0] imm_src,
    output logic alu_src,
    output logic mem_write,
    output logic mem_read,
    output logic [1:0] result_src,
    output logic branch,
    output logic jump,
    output logic jalr,
    output logic [1:0] alu_op,
    output logic valid

);
    logic [6:0] opcode;

    assign opcode=instr[6:0];

    // ALU operation categories
    localparam ALU_ADD  = 2'b00;
    localparam ALU_SUB  = 2'b01;
    localparam ALU_R    = 2'b10;


    // Immediate format encodings
    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_U = 3'b011;
    localparam IMM_JAL = 3'b100;
    localparam IMM_JALR = 3'b101;

    always @(*) begin

        reg_write=1'b0;
        imm_src=IMM_I;
        alu_src=1'b0;
        mem_write=1'b0;
        mem_read=1'b0;
        result_src=2'b00;
        branch=1'b0;
        jump=1'b0;
        jalr=1'b0;
        alu_op=ALU_ADD;
        valid=1'b0;

        case(opcode)
            //R-type
            7'b0110011:begin
                reg_write=1'b1;
                alu_src=1'b0;
                result_src=2'b00;
                alu_op=ALU_R;
                valid=1'b1;
            end

            //I-Type
            7'b0010011:begin
                reg_write=1'b1;
                alu_src=1'b1;
                result_src=2'b00;
                alu_op=ALU_R;
                valid=1'b1;
            end

            //LOAD:LW
            7'b0000011:begin
                reg_write=1'b1;
                imm_src=IMM_I;
                alu_src=1'b1;
                mem_read=1'b1;
                result_src=2'b01;
                alu_op=ALU_ADD;
                valid=1'b1;
            end

            //STORE:SW
            7'b0100011:begin
                imm_src = IMM_S;
                alu_src = 1'b1;
                mem_write=1'b1;
                alu_op=ALU_ADD;
                valid=1'b1;
            end

            //BRANCH:BEQ
            7'b1100011:begin
      
                imm_src=IMM_B;
                alu_src=1'b0;
                branch=1'b1;
                alu_op=ALU_SUB;
                valid=1'b1;

            end

            //JUMP:JAL
            7'b1101111:begin
                reg_write=1'b1;
                imm_src=IMM_JAL;
                result_src=2'b10;
                jump=1'b1;
                valid=1'b1;
            end

            //JALR
            7'b1100111: begin
                if(instr[14:12]==3'b000)begin
                    reg_write = 1'b1;
                    imm_src = IMM_JALR;
                    result_src = 2'b10;
                    jalr = 1'b1;
                    valid = 1'b1;
                end
            end

            default:valid=1'b0;





        endcase
    end


endmodule