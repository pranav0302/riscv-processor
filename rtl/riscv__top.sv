module riscv_top(
    input logic clk,
    input logic reset
);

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

endmodule