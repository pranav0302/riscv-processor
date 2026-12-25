module pc_selection(
    input logic [31:0] pc,
    input logic [31:0] imm_out,
    input logic [31:0] rs1_data,
    input logic branch,
    input logic branch_condition,
    input logic jump,
    input logic jalr,

    output logic [31:0] next_pc

);

    always @(*) begin
        if(jalr)begin
            next_pc=(rs1_data+imm_out)&32'hFFFFFFFE;
        end else if(jump) begin
            next_pc=pc+imm_out;
        end else if(branch && branch_condition) begin
            next_pc=pc+imm_out;
        end else begin
            next_pc=pc+32'd4;
        end
    end


endmodule