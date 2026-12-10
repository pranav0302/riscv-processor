
module immediate_gen_tb;

    logic [31:0] instr;
    logic [2:0] imm_src;

    logic [31:0] imm_out;

    localparam I_TYPE = 3'b000;
    localparam S_TYPE = 3'b001;
    localparam B_TYPE = 3'b010;
    localparam U_TYPE = 3'b011;
    localparam J_TYPE = 3'b100;

    immediate_gen dut (
        .instr(instr),
        .imm_src(imm_src),
        .imm_out(imm_out)
    );

    initial begin

        $dumpfile("immediate_gen.vcd");
        $dumpvars(0, immediate_gen_tb);

        instr = 32'b0;
        imm_src = I_TYPE;

        // TEST 1: I-TYPE, +100
        instr[31:20] = 12'd100;
        #10;

        $display("I-TYPE: %0d", $signed(imm_out));

        if (imm_out !== 32'd100)
            $fatal(1, "I-TYPE FAILED");


        // TEST 2: I-TYPE, -1
        instr = 32'b0;
        instr[31:20] = 12'hFFF;
        #10;

        $display("I-TYPE NEGATIVE: %0d", $signed(imm_out));

        if (imm_out !== 32'hFFFFFFFF)
            $fatal(1, "I-TYPE NEGATIVE FAILED");


        // TEST 3: S-TYPE, +8
        instr = 32'b0;
        imm_src = S_TYPE;

        instr[31:25] = 7'b0;
        instr[11:7] = 5'd8;
        #10;

        $display("S-TYPE: %0d", $signed(imm_out));

        if (imm_out !== 32'd8)
            $fatal(1, "S-TYPE FAILED");


        // TEST 4: S-TYPE, -8
        instr = 32'b0;

        instr[31:25] = 7'h7F;
        instr[11:7] = 5'h18;
        #10;

        $display("S-TYPE NEGATIVE: %0d", $signed(imm_out));

        if (imm_out !== -32'sd8)
            $fatal(1, "S-TYPE NEGATIVE FAILED");


        // TEST 5: B-TYPE, +10
        instr = 32'b0;
        imm_src = B_TYPE;

        instr[11:8] = 4'b0101;
        #10;

        $display("B-TYPE: %0d", $signed(imm_out));

        if (imm_out !== 32'd10)
            $fatal(1, "B-TYPE FAILED");


        // TEST 6: U-TYPE
        instr = 32'b0;
        imm_src = U_TYPE;

        instr[31:12] = 20'h12345;
        #10;

        $display("U-TYPE: %h", imm_out);

        if (imm_out !== 32'h12345000)
            $fatal(1, "U-TYPE FAILED");


        // TEST 7: J-TYPE, +12
        instr = 32'b0;
        imm_src = J_TYPE;

        instr[30:21] = 10'd6;
        #10;

        $display("J-TYPE: %0d", $signed(imm_out));

        if (imm_out !== 32'd12)
            $fatal(1, "J-TYPE FAILED");


        $display("ALL TESTS PASSED!");

        $finish;

    end

endmodule
