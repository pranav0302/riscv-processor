module riscv_top(
    input logic clk,
    input logic reset
);

//fetching instruction

    logic [31:0] pc;
    logic [31:0] next_pc;
    logic [31:0] instr;
    logic instr_valid;

    assign next_pc=pc+32'd4;

    // Program Counter
    program_counter PC (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc)
    );

    // Instruction Memory
    instruction_memory IMEM (
        .addr(pc),
        .instr(instr),
        .valid(instr_valid)
    );    


    //instruction decoding

    logic reg_write;
    logic [2:0] imm_src;
    logic alu_src;
    logic mem_write;
    logic [1:0] result_src;
    logic branch;
    logic jump;
    logic jalr;
    logic [1:0] alu_op;
    logic control_valid;

    logic [4:0] rs1;
    logic [4:0] rs2;

    logic [4:0] rd;
    logic [31:0] write_data;


    logic [31:0] rs1_data;
    logic [31:0] rs2_data;   
    
    logic [31:0] imm_out;

    assign opcode = instr[6:0];
    assign rd     = instr[11:7];
    assign funct3 = instr[14:12];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign funct7 = instr[31:25];

    control_unit CU (
        .instr(instr),
        .reg_write(reg_write),
        .imm_src(imm_src),
        .alu_src(alu_src),
        .mem_write(mem_write),
        .result_src(result_src),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),
        .alu_op(alu_op),
        .valid(control_valid)
    );


    register_file RF (
        .clk(clk),
        .rs1(rs1),
        .rs2(rs2),
        .rd(5'd0),
        .write_data(32'd0),
        .reg_write(1'b0),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    immediate_gen IG (
        .instr(instr),
        .imm_src(imm_src),
        .imm_out(imm_out)
    );


endmodule