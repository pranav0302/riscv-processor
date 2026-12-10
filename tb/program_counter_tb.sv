
module program_counter_tb;

    logic clk;
    logic reset;

    logic [31:0] next_pc;
    logic [31:0] pc;



    program_counter dut (

        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc(pc)

    );



    initial clk = 0;

    always #5 clk = ~clk;


    initial begin

        $dumpfile("program_counter.vcd");
        $dumpvars(0, program_counter_tb);


        // TEST 1: RESET

        reset = 1;
        next_pc = 32'd100;

        @(posedge clk);
        #1;

        $display("RESET PC: %h", pc);

        if (pc !== 32'd0)
            $fatal(1, "RESET FAILED");


        // TEST 2: NORMAL SEQUENTIAL UPDATE

        @(negedge clk);

        reset = 0;
        next_pc = 32'h00000004;

        @(posedge clk);
        #1;

        $display("PC UPDATE 1: %h", pc);

        if (pc !== 32'h00000004)
            $fatal(1, "PC UPDATE 1 FAILED");


        // TEST 3: NEXT INSTRUCTION

        @(negedge clk);

        next_pc = 32'h00000008;

        @(posedge clk);
        #1;

        $display("PC UPDATE 2: %h", pc);

        if (pc !== 32'h00000008)
            $fatal(1, "PC UPDATE 2 FAILED");


        // TEST 4: BRANCH/JUMP TARGET

        @(negedge clk);

        next_pc = 32'h00000020;

        @(posedge clk);
        #1;

        $display("BRANCH TARGET: %h", pc);

        if (pc !== 32'h00000020)
            $fatal(1, "BRANCH TARGET FAILED");


        $display("ALL PC TESTS PASSED!");

        $finish;

    end

endmodule
