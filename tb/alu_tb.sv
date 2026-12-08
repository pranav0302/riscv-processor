module alu_tb;
    logic [31:0] a,b;
    logic [3:0] alu_control;

    logic[31:0] result;
    logic zero;

    alu dut(
        .a(a),
        .b(b),
        .alu_control(alu_control),
        .result(result),
        .zero(zero)
    );

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0,alu_tb);

        a=32'd10;
        b=32'd20;

        //ADD
        alu_control=4'b0000;
        #10;
        $display("ADD:%0d",result);

        //SUB
        alu_control=4'b0001;
        #10;
        $display("SUB:%0d",$signed(result));

        // AND
        alu_control = 4'b0010;
        #10;
        $display("AND: %0d", result);

        // OR
        alu_control = 4'b0011;
        #10;
        $display("OR: %0d", result);

        // XOR
        alu_control = 4'b0100;
        #10;
        $display("XOR: %0d", result);

        // SLT
        a = 32'd10;
        b = 32'd20;
        alu_control = 4'b0101;
        #10;
        $display("SLT: %0d", result);

        // ZERO FLAG
        a = 32'd15;
        b = 32'd15;
        alu_control = 4'b0001;
        #10;
        $display("ZERO FLAG: %b", zero);

        $finish;
    end 
endmodule       

