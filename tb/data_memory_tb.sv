
`timescale 1ns/1ps

module data_memory_tb;

    logic clk;
    logic [31:0] addr;
    logic [31:0] write_data;
    logic mem_read;
    logic mem_write;
    logic [2:0] funct3;

    logic [31:0] read_data;
    logic valid;

    integer passed = 0;

    // DUT
    data_memory dut (
        .clk(clk),
        .addr(addr),
        .write_data(write_data),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .funct3(funct3),
        .read_data(read_data),
        .valid(valid)
    );

    // Clock generation: 10 ns period
    initial clk = 0;
    always #5 clk = ~clk;


    // STORE TEST TASK
    task automatic store_test(
        input logic [31:0] test_addr,
        input logic [31:0] test_data,
        input logic [2:0] test_funct3
    );
        begin
            @(negedge clk);

            addr = test_addr;
            write_data = test_data;
            funct3 = test_funct3;
            mem_write = 1'b1;
            mem_read = 1'b0;

            #1;

            if (valid !== 1'b1)
                $fatal(1, "STORE VALIDATION FAILED at addr=%h", addr);

            @(posedge clk);
            #1;

            $display(
                "STORE PASS | addr=%h | data=%h | funct3=%b",
                addr, write_data, funct3
            );

            passed = passed + 1;

            @(negedge clk);
            mem_write = 1'b0;
        end
    endtask


    // LOAD TEST TASK
    task automatic load_test(
        input logic [31:0] test_addr,
        input logic [2:0] test_funct3,
        input logic [31:0] expected_data
    );
        begin
            $display("DEBUG: Entering load_test at %0t", $time);

            @(negedge clk);

            $display("DEBUG: Negedge detected at %0t", $time);

            addr = test_addr;
            funct3 = test_funct3;
            mem_read = 1'b1;
            mem_write = 1'b0;

            #1;

            $display("DEBUG: Checking load at %0t", $time);
            $display("DEBUG: valid=%b read_data=%h", valid, read_data);

            if ((valid === 1'b1) &&
                (read_data === expected_data)) begin

                $display("LOAD PASS | addr=%h | data=%h",
                        addr, read_data);

                passed = passed + 1;

            end else begin

                $fatal(1, "LOAD TEST FAILED");
            end

            mem_read = 1'b0;
        end
    endtask


    // INVALID ACCESS TEST
    task automatic invalid_test(
        input logic [31:0] test_addr,
        input logic [2:0] test_funct3,
        input logic test_read,
        input logic test_write
    );
        begin
            @(negedge clk);

            addr = test_addr;
            funct3 = test_funct3;
            mem_read = test_read;
            mem_write = test_write;

            #1;

            if (valid !== 1'b0) begin
                $fatal(1, "INVALID ACCESS ACCEPTED at addr=%h", addr);
            end

            if (read_data !== 32'b0) begin
                $fatal(1, "Invalid access produced nonzero read_data");
            end

            if (test_write) begin
                @(posedge clk);
                #1;
            end

            $display(
                "INVALID ACCESS PASS | addr=%h | funct3=%b",
                addr, funct3
            );

            passed = passed + 1;

            @(negedge clk);
            mem_read = 1'b0;
            mem_write = 1'b0;
        end
    endtask


    initial begin

        $dumpfile("data_memory.vcd");
        $dumpvars(0, data_memory_tb);

        addr = 0;
        write_data = 0;
        mem_read = 0;
        mem_write = 0;
        funct3 = 0;

        $display("\n===== DATA MEMORY TESTS STARTED =====\n");


        // =================================
        // 1. INITIALIZE MEMORY USING SW
        // =================================

        // mem[0] = 0xD4C3B2A1
        store_test(32'd0, 32'hD4C3B2A1, 3'b010);


        // =================================
        // 2. LOAD TESTS
        // =================================

        load_test(32'd0, 3'b000, 32'hFFFFFFA1); // LB
        load_test(32'd0, 3'b100, 32'h000000A1); // LBU

        load_test(32'd1, 3'b000, 32'hFFFFFFB2); // LB
        load_test(32'd2, 3'b000, 32'hFFFFFFC3); // LB
        load_test(32'd3, 3'b100, 32'h000000D4); // LBU

        load_test(32'd0, 3'b001, 32'hFFFFB2A1); // LH
        load_test(32'd2, 3'b101, 32'h0000D4C3); // LHU

        load_test(32'd0, 3'b010, 32'hD4C3B2A1); // LW


        // =================================
        // 3. BYTE STORE TESTS
        // =================================

        store_test(32'd0, 32'h00000011, 3'b000);
        load_test(32'd0, 3'b010, 32'hD4C3B211);

        store_test(32'd1, 32'h00000022, 3'b000);
        load_test(32'd0, 3'b010, 32'hD4C32211);

        store_test(32'd2, 32'h00000033, 3'b000);
        load_test(32'd0, 3'b010, 32'hD4332211);

        store_test(32'd3, 32'h00000044, 3'b000);
        load_test(32'd0, 3'b010, 32'h44332211);


        // =================================
        // 4. HALFWORD STORE TESTS
        // =================================

        store_test(32'd0, 32'h0000AABB, 3'b001);
        load_test(32'd0, 3'b010, 32'h4433AABB);

        store_test(32'd2, 32'h0000CCDD, 3'b001);
        load_test(32'd0, 3'b010, 32'hCCDDAABB);


        // =================================
        // 5. WORD STORE TEST
        // =================================

        store_test(32'd4, 32'h12345678, 3'b010);
        load_test(32'd4, 3'b010, 32'h12345678);


        // =================================
        // 6. INVALID ACCESS TESTS
        // =================================

        // Misaligned halfword load
        invalid_test(32'd1, 3'b001, 1'b1, 1'b0);

        // Misaligned word load
        invalid_test(32'd2, 3'b010, 1'b1, 1'b0);

        // Out-of-range load
        invalid_test(32'd1024, 3'b010, 1'b1, 1'b0);

        // Simultaneous read and write
        invalid_test(32'd0, 3'b010, 1'b1, 1'b1);

        // Unsupported store funct3
        invalid_test(32'd0, 3'b100, 1'b0, 1'b1);


        // =================================
        // 7. FINAL RESULT
        // =================================

        $display("\n==================================");
        $display("ALL TESTS PASSED!");
        $display("Total tests passed: %0d", passed);
        $display("==================================\n");

        $finish;

    end

endmodule
