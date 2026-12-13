
module alu_decoder_tb;

    // Testbench inputs
    logic [1:0] alu_op;
    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    // DUT outputs
    logic [3:0] alu_control;
    logic valid;

    // ALU operation categories
    localparam ALU_ADD_CATEGORY = 2'b00;
    localparam ALU_SUB_CATEGORY = 2'b01;
    localparam ALU_DECODE       = 2'b10;

    // Opcodes
    localparam OP_R_TYPE = 7'b0110011;
    localparam OP_I_TYPE = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;

    // ALU control values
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

    integer passed = 0;
    integer failed = 0;

    // Instantiate Design Under Test
    alu_decoder dut (
        .alu_op(alu_op),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .alu_control(alu_control),
        .valid(valid)
    );

    // Reusable self-checking task
    task automatic check_case(
        input string test_name,
        input logic [1:0] test_alu_op,
        input logic [6:0] test_opcode,
        input logic [2:0] test_funct3,
        input logic [6:0] test_funct7,
        input logic [3:0] expected_control,
        input logic expected_valid
    );

        begin
            alu_op = test_alu_op;
            opcode = test_opcode;
            funct3 = test_funct3;
            funct7 = test_funct7;

            // Allow combinational logic to settle
            #1;

            if ((alu_control === expected_control) &&
                (valid === expected_valid)) begin

                $display("[PASS] %s", test_name);
                passed = passed + 1;

            end
            else begin

                $display("[FAIL] %s", test_name);

                $display("       Expected: control=%b valid=%b",
                         expected_control, expected_valid);

                $display("       Actual:   control=%b valid=%b",
                         alu_control, valid);

                failed = failed + 1;

            end
        end

    endtask


    initial begin

        $display("\n======================================");
        $display("       ALU DECODER TESTBENCH");
        $display("======================================\n");


        // ==================================
        // 1. R-TYPE INSTRUCTIONS
        // ==================================

        check_case("R-ADD", ALU_DECODE, OP_R_TYPE,
                   3'b000, 7'b0000000, ADD, 1'b1);

        check_case("R-SUB", ALU_DECODE, OP_R_TYPE,
                   3'b000, 7'b0100000, SUB, 1'b1);

        check_case("R-SLL", ALU_DECODE, OP_R_TYPE,
                   3'b001, 7'b0000000, SLL, 1'b1);

        check_case("R-SLT", ALU_DECODE, OP_R_TYPE,
                   3'b010, 7'b0000000, SLT, 1'b1);

        check_case("R-SLTU", ALU_DECODE, OP_R_TYPE,
                   3'b011, 7'b0000000, SLTU, 1'b1);

        check_case("R-XOR", ALU_DECODE, OP_R_TYPE,
                   3'b100, 7'b0000000, XOR_, 1'b1);

        check_case("R-SRL", ALU_DECODE, OP_R_TYPE,
                   3'b101, 7'b0000000, SRL, 1'b1);

        check_case("R-SRA", ALU_DECODE, OP_R_TYPE,
                   3'b101, 7'b0100000, SRA, 1'b1);

        check_case("R-OR", ALU_DECODE, OP_R_TYPE,
                   3'b110, 7'b0000000, OR_, 1'b1);

        check_case("R-AND", ALU_DECODE, OP_R_TYPE,
                   3'b111, 7'b0000000, AND_, 1'b1);


        // ==================================
        // 2. I-TYPE INSTRUCTIONS
        // ==================================

        check_case("I-ADDI", ALU_DECODE, OP_I_TYPE,
                   3'b000, 7'b0100000, ADD, 1'b1);

        check_case("I-SLLI", ALU_DECODE, OP_I_TYPE,
                   3'b001, 7'b0000000, SLL, 1'b1);

        check_case("I-SLTI", ALU_DECODE, OP_I_TYPE,
                   3'b010, 7'b1111111, SLT, 1'b1);

        check_case("I-SLTIU", ALU_DECODE, OP_I_TYPE,
                   3'b011, 7'b0000000, SLTU, 1'b1);

        check_case("I-XORI", ALU_DECODE, OP_I_TYPE,
                   3'b100, 7'b0000000, XOR_, 1'b1);

        check_case("I-SRLI", ALU_DECODE, OP_I_TYPE,
                   3'b101, 7'b0000000, SRL, 1'b1);

        check_case("I-SRAI", ALU_DECODE, OP_I_TYPE,
                   3'b101, 7'b0100000, SRA, 1'b1);

        check_case("I-ORI", ALU_DECODE, OP_I_TYPE,
                   3'b110, 7'b0000000, OR_, 1'b1);

        check_case("I-ANDI", ALU_DECODE, OP_I_TYPE,
                   3'b111, 7'b0000000, AND_, 1'b1);


        // ==================================
        // 3. LOAD INSTRUCTIONS
        // ==================================

        check_case("LB", ALU_ADD_CATEGORY, OP_LOAD,
                   3'b000, 7'b0000000, ADD, 1'b1);

        check_case("LH", ALU_ADD_CATEGORY, OP_LOAD,
                   3'b001, 7'b0000000, ADD, 1'b1);

        check_case("LW", ALU_ADD_CATEGORY, OP_LOAD,
                   3'b010, 7'b0000000, ADD, 1'b1);

        check_case("LBU", ALU_ADD_CATEGORY, OP_LOAD,
                   3'b100, 7'b0000000, ADD, 1'b1);

        check_case("LHU", ALU_ADD_CATEGORY, OP_LOAD,
                   3'b101, 7'b0000000, ADD, 1'b1);


        // ==================================
        // 4. STORE INSTRUCTIONS
        // ==================================

        check_case("SB", ALU_ADD_CATEGORY, OP_STORE,
                   3'b000, 7'b0000000, ADD, 1'b1);

        check_case("SH", ALU_ADD_CATEGORY, OP_STORE,
                   3'b001, 7'b0000000, ADD, 1'b1);

        check_case("SW", ALU_ADD_CATEGORY, OP_STORE,
                   3'b010, 7'b0000000, ADD, 1'b1);


        // ==================================
        // 5. BRANCH INSTRUCTIONS
        // ==================================

        check_case("BEQ", ALU_SUB_CATEGORY, OP_BRANCH,
                   3'b000, 7'b0000000, ADD, 1'b1);

        check_case("BNE", ALU_SUB_CATEGORY, OP_BRANCH,
                   3'b001, 7'b0000000, ADD, 1'b1);

        check_case("BLT", ALU_SUB_CATEGORY, OP_BRANCH,
                   3'b100, 7'b0000000, ADD, 1'b1);

        check_case("BGE", ALU_SUB_CATEGORY, OP_BRANCH,
                   3'b101, 7'b0000000, ADD, 1'b1);

        check_case("BLTU", ALU_SUB_CATEGORY, OP_BRANCH,
                   3'b110, 7'b0000000, ADD, 1'b1);

        check_case("BGEU", ALU_SUB_CATEGORY, OP_BRANCH,
                   3'b111, 7'b0000000, ADD, 1'b1);


        // ==================================
        // 6. INVALID INSTRUCTIONS
        // ==================================

        check_case("Invalid R funct7", ALU_DECODE, OP_R_TYPE,
                   3'b000, 7'b0000001, ADD, 1'b0);

        check_case("Invalid R shift", ALU_DECODE, OP_R_TYPE,
                   3'b001, 7'b0100000, ADD, 1'b0);

        check_case("Invalid I SLLI", ALU_DECODE, OP_I_TYPE,
                   3'b001, 7'b0100000, ADD, 1'b0);

        check_case("Invalid I shift", ALU_DECODE, OP_I_TYPE,
                   3'b101, 7'b0000001, ADD, 1'b0);

        check_case("Invalid load", ALU_ADD_CATEGORY, OP_LOAD,
                   3'b011, 7'b0000000, ADD, 1'b0);

        check_case("Invalid store", ALU_ADD_CATEGORY, OP_STORE,
                   3'b100, 7'b0000000, ADD, 1'b0);

        check_case("Invalid branch", ALU_SUB_CATEGORY, OP_BRANCH,
                   3'b010, 7'b0000000, ADD, 1'b0);

        check_case("Invalid opcode", ALU_DECODE, 7'b0000000,
                   3'b000, 7'b0000000, ADD, 1'b0);

        check_case("Invalid ALUOp", 2'b11, OP_R_TYPE,
                   3'b000, 7'b0000000, ADD, 1'b0);

        check_case("Wrong category", ALU_ADD_CATEGORY, OP_R_TYPE,
                   3'b000, 7'b0000000, ADD, 1'b0);


        // ==================================
        // FINAL REPORT
        // ==================================

        $display("\n======================================");
        $display("             TEST SUMMARY");
        $display("======================================");

        $display("Total tests : %0d", passed + failed);
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);

        if (failed == 0)
            $display("\nALL TESTS PASSED!");
        else
            $display("\nSOME TESTS FAILED!");

        $display("======================================\n");

        $finish;

    end

endmodule
