module register_file_tb;
    logic clk;

    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;

    logic [31:0] write_data;

    logic reg_write;

    logic [31:0] read_data1,read_data2;

    register_file dut(
        .clk(clk),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(write_data),
        .reg_write(reg_write),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    initial clk=0;

    always #5 clk=~clk;

    initial begin
        $dumpfile("register_file.vcd");
        $dumpvars(0,register_file_tb);

        reg_write=0;
        rs1=0;
        rs2=0;
        rd=0;
        write_data=0;

        @(negedge clk);

        reg_write=1;
        rd=5'd1;
        write_data=32'd10;

        @(posedge clk);
        #1;

        @(negedge clk);

        rd=5'd2;
        write_data=32'd20;

        @(posedge clk);
        #1;

        @(negedge clk);

        reg_write=0;

        rs1=5'd1;
        rs2=5'd2;

        #1;

        $display("x1=%0d",read_data1);
        $display("x2=%0d",read_data2);

        @(negedge clk);

        reg_write=1;

        rd=5'd5;
        write_data=read_data1+read_data2;

        @(posedge clk);
        #1;

        @(negedge clk);
        reg_write=0;

        rs1=5'd5;

        #1;

        $display("x5=%0d",read_data1);

        @(negedge clk);

        reg_write = 1;
        rd = 5'd0;
        write_data = 32'd100;

        @(posedge clk);
        #1;


        reg_write = 0;
        rs1 = 5'd0;

        #1;

        $display("x0 = %0d", read_data1);


        $finish;

    end





endmodule