
module control_unit_tb;

    logic [31:0] instr;

    logic reg_write;
    logic [2:0] imm_src;
    logic alu_src;
    logic mem_write;
    logic [1:0] result_src;
    logic branch;
    logic jump;
    logic [1:0] alu_op;
    logic valid;


    control_unit dut (

        .instr(instr),

        .reg_write(reg_write),
        .imm_src(imm_src),
        .alu_src(alu_src),
        .mem_write(mem_write),
        .result_src(result_src),
        .branch(branch),
        .jump(jump),
        .alu_op(alu_op),
        .valid(valid)

    );


    initial begin

        $dumpfile("control_unit.vcd");
        $dumpvars(0, control_unit_tb);


        // TEST 1: ADD x3, x1, x2

        instr = 32'h002081B3;
        #10;

        $display("ADD: RegWrite=%b ALUSrc=%b ALUOp=%b Valid=%b",
                 reg_write, alu_src, alu_op, valid);

        if (reg_write !== 1'b1 ||
            alu_src !== 1'b0 ||
            alu_op !== 2'b10 ||
            valid !== 1'b1)
            $fatal(1, "ADD CONTROL FAILED");


        // TEST 2: ADDI x3, x1, 5

        instr = 32'h00508193;
        #10;

        $display("ADDI: RegWrite=%b ALUSrc=%b ImmSrc=%b",
                 reg_write, alu_src, imm_src);

        if (reg_write !== 1'b1 ||
            alu_src !== 1'b1 ||
            imm_src !== 3'b000)
            $fatal(1, "ADDI CONTROL FAILED");


        // TEST 3: LW x3, 8(x1)

        instr = 32'h0080A183;
        #10;

        $display("LW: RegWrite=%b MemWrite=%b ResultSrc=%b",
                 reg_write, mem_write, result_src);

        if (reg_write !== 1'b1 ||
            mem_write !== 1'b0 ||
            result_src !== 2'b01)
            $fatal(1, "LW CONTROL FAILED");


        // TEST 4: SW x3, 8(x1)

        instr = 32'h0030A423;
        #10;

        $display("SW: RegWrite=%b MemWrite=%b ImmSrc=%b",
                 reg_write, mem_write, imm_src);

        if (reg_write !== 1'b0 ||
            mem_write !== 1'b1 ||
            imm_src !== 3'b001)
            $fatal(1, "SW CONTROL FAILED");


        // TEST 5: BEQ x1, x2, 8

        instr = 32'h00208463;
        #10;

        $display("BEQ: Branch=%b ALUOp=%b ImmSrc=%b",
                 branch, alu_op, imm_src);

        if (branch !== 1'b1 ||
            alu_op !== 2'b01 ||
            imm_src !== 3'b010)
            $fatal(1, "BEQ CONTROL FAILED");


        // TEST 6: JAL x1, 16

        instr = 32'h010000EF;
        #10;

        $display("JAL: Jump=%b RegWrite=%b ResultSrc=%b",
                 jump, reg_write, result_src);

        if (jump !== 1'b1 ||
            reg_write !== 1'b1 ||
            result_src !== 2'b10)
            $fatal(1, "JAL CONTROL FAILED");


        // TEST 7: UNSUPPORTED INSTRUCTION

        instr = 32'h00000000;
        #10;

        $display("INVALID: Valid=%b", valid);

        if (valid !== 1'b0)
            $fatal(1, "INVALID INSTRUCTION ");

        $finish;

    end

endmodule
