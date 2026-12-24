module riscv_top(
    input logic clk,
    input logic reset
);

//fetching instruction

    logic [31:0] pc;
    logic [31:0] next_pc;
    logic [31:0] instr;
    logic instr_valid;

    logic [31:0] pc_plus4;
    logic branch_condition;
    logic branch_valid;

    assign pc_plus4=pc+32'd4;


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


    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = instr[6:0];
    assign rd     = instr[11:7];
    assign funct3 = instr[14:12];
    assign rs1    = instr[19:15];
    assign rs2    = instr[24:20];
    assign funct7 = instr[31:25];

    logic [31:0] writeback_data;
    logic mem_read;

    logic writeback_valid;

    logic effective_reg_write;

    assign effective_reg_write=instr_valid && reg_write && control_valid && alu_valid && writeback_valid && (!mem_read || mem_valid);


    control_unit CU (
        .instr(instr),
        .reg_write(reg_write),
        .imm_src(imm_src),
        .alu_src(alu_src),
        .mem_write(mem_write),
        .mem_read(mem_read),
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
        .rd(rd),
        .write_data(writeback_data),
        .reg_write(effective_reg_write),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    immediate_gen IG (
        .instr(instr),
        .imm_src(imm_src),
        .imm_out(imm_out)
    );

    //===========================
    //EXECUTION STAGE
    //===========================

    logic [3:0] alu_control;
    logic [31:0] alu_operand_b;
    logic [31:0] alu_result;
    logic alu_zero;
    logic alu_valid;

    assign alu_operand_b = alu_src ? imm_out : rs2_data;


    alu_decoder ALU_DEC (
        .alu_op(alu_op),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .alu_control(alu_control),
        .valid(alu_valid)
    );

    alu ALU (
        .a(rs1_data),
        .b(alu_operand_b),
        .alu_control(alu_control),
        .alu_result(alu_result),
        .zero(alu_zero)
    );

    //================
    //MEMORY STAGE
    //================


    logic [31:0] mem_data;
    logic mem_valid;

    logic effective_mem_read;
    logic effective_mem_write;


    assign effective_mem_read = instr_valid && mem_read && control_valid && alu_valid;

    assign effective_mem_write = instr_valid && mem_write && control_valid && alu_valid;


    data_memory DMEM (
        .clk(clk),
        .addr(alu_result),
        .write_data(rs2_data),
        .mem_read(effective_mem_read),
        .mem_write(effective_mem_write),
        .funct3(funct3),
        .read_data(mem_data),
        .valid(mem_valid)
    );

    //write back mux
  
    write_back WB(
        .result_src(result_src),
        .alu_result(alu_result),
        .mem_data(mem_data),
        .pc_plus4(pc_plus4),
        .writeback_data(writeback_data),
        .valid(writeback_valid)
    );
    

    //pc selection

    branch_decision BR_DEC(
        .funct3(funct3),
        .alu_result(alu_result),
        .zero(alu_zero),
        .branch_condition(branch_condition),
        .valid(branch_valid)
    );

    pc_selection PC_SEL (
        .pc(pc),
        .rs1_data(rs1_data),
        .imm_out(imm_out),
        .jalr(jalr),
        .jump(jump),
        .branch(branch && branch_valid && control_valid && instr_valid),
        .branch_condition(branch_condition),
        .next_pc(next_pc)
    );    

endmodule