module register_file(
    input logic clk,
    
    input logic [4:0] rs1,
    input logic [4:0] rs2,

    input logic [4:0] rd,
    input logic [31:0] write_data,

    input logic reg_write,

    output logic [31:0] read_data1,
    output logic [31:0] read_data2
);

    logic [31:0] registers [31:0];

    always_comb begin
        if (rs1==5'd0)
            read_data1 = 32'b0;
        else
            read_data1=registers[rs1];

        if (rs2==5'd0)
            read_data2=32'b0;
        else
            read_data2=registers[rs2];

    end

    always_ff @(posedge clk) begin
        if(reg_write && rd != 5'd0)
            registers[rd] <= write_data;
            


    end        



endmodule