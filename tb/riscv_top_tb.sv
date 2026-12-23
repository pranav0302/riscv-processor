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

    // task init_reg(
    //     input logic [4:0] addr,
    //     input logic [31:0] value
    // );
    // begin
    //     @(negedge clk);

    //     force dut.RF.rd = addr;
    //     force dut.RF.write_data = value;
    //     force dut.RF.reg_write = 1'b1;

    //     @(posedge clk);
    //     #1;

    //     release dut.RF.rd;
    //     release dut.RF.write_data;
    //     release dut.RF.reg_write;
    // end
    // endtask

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

        repeat(4) @(posedge clk);
        #1;

        $display("x1 = %h", dut.RF.registers[1]);
        $display("x2 = %h", dut.RF.registers[2]);
        $display("x3 = %h", dut.RF.registers[3]);

        if (dut.RF.registers[1] !== 32'd256)
            $error("ADDI x1 failed");

        if (dut.RF.registers[2] !== 32'd42)
            $error("ADDI x2 failed");

        if (dut.RF.registers[3] !== 32'd42)
            $error("LW write-back failed");

        if (dut.DMEM.mem[64] !== 32'd42)
            $error("SW memory write failed");

        $display("SELF-CONTAINED PROGRAM PASSED!");
        $finish;
    end

endmodule