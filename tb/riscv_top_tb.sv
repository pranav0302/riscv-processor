module riscv_top_tb;

    logic clk;
    logic reset;

    riscv_top dut(
        .clk(clk),
        .reset(reset)
    );

    initial clk = 0;

    always #5 begin
        clk = ~clk;
        $display("[%0t] CLOCK = %b", $time, clk);
    end

    initial begin
        $display("[%0t] TESTBENCH STARTED", $time);

        $dumpfile("riscv_top.vcd");
        $dumpvars(0, riscv_top_tb);

        $display("[%0t] Waveform dumping started", $time);

        reset = 1;
        $display("[%0t] Reset asserted", $time);

        repeat(2) @(posedge clk);

        $display("[%0t] Reset cycles completed", $time);

        @(negedge clk);
        reset = 0;

        $display("[%0t] Reset released", $time);

        #1;
        $display("[%0t] PC = %h, INSTR = %h", $time, dut.pc, dut.instr);

        if (dut.instr !== 32'h003082B3)
            $error("Instruction 1 mismatch");
        
        if (dut.opcode !== 7'b0110011)
            $error("Incorrect opcode");

        if (dut.rd !== 5'd5)
            $error("Incorrect rd");

        if (dut.rs1 !== 5'd1)
            $error("Incorrect rs1");

        if (dut.rs2 !== 5'd3)
            $error("Incorrect rs2");

        if (dut.control_valid !== 1'b1)
            $error("Control Unit rejected ADD");

        // Advance to second instruction
        @(posedge clk);
        #1;
        if (dut.instr !== 32'h40228333)
            $error("Instruction 2 mismatch");

        // Advance to third instruction
        @(posedge clk);
        #1;
        if (dut.instr !== 32'h00A00393)
            $error("Instruction 3 mismatch");

        if (dut.imm_out !== 32'd10)
            $error("Incorrect immediate");

        $display("FETCH TEST PASSED!");
        $finish;
    end

endmodule