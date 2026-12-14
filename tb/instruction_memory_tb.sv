
`timescale 1ns/1ps

module instruction_memory_tb;

    logic [31:0] addr;
    logic [31:0] instr;
    logic valid;

    instruction_memory dut (
        .addr(addr),
        .instr(instr),
        .valid(valid)
    );

    task automatic check_fetch(
        input logic [31:0] test_addr,
        input logic [31:0] expected_instruction,
        input logic expected_valid
    );
        begin
            addr = test_addr;
            #10;

            if ((valid === expected_valid) &&
                (instr=== expected_instruction)) begin

                $display(
                    "PASS | addr=%h | instruction=%h | valid=%b",
                    addr, instr, valid
                );

            end else begin

                $display(
                    "FAIL | addr=%h | got instruction=%h valid=%b | expected instruction=%h valid=%b",
                    addr, instr ,valid,
                    expected_instruction, expected_valid
                );

                $fatal(1, "Instruction memory test failed!");
            end
        end
    endtask

    initial begin

        $dumpfile("instruction_memory.vcd");
        $dumpvars(0, instruction_memory_tb);

        $display("Starting Instruction Memory Tests...");

        check_fetch(32'd0,  32'h003082B3, 1'b1);
        check_fetch(32'd4,  32'h40228333, 1'b1);
        check_fetch(32'd8,  32'h00A00393, 1'b1);

        // Unused but valid memory location
        check_fetch(32'd12, 32'hxxxxxxxx, 1'b1);

        // Unaligned address
        check_fetch(32'd2, 32'h00000000, 1'b0);

        // Address outside the memory range
        check_fetch(32'd1024, 32'h00000000, 1'b0);

        $display("ALL TESTS PASSED!");
        $finish;

    end

endmodule
