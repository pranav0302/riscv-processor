module write_back(
    input logic [31:0] alu_result,
    input logic [31:0] mem_data,
    input logic [31:0] pc_plus4,
    input logic [1:0] result_src,

    output logic [31:0] writeback_data,
    output logic valid
);

    always @(*) begin
        writeback_data=32'b0;
        valid=1'b0;
        case(result_src)
            2'b00:begin
                writeback_data=alu_result;
                valid=1'b1;
            end

            2'b01:begin
                writeback_data=mem_data;
                valid=1'b1;
            end

            2'b10:begin
                writeback_data=pc_plus4;
                valid=1'b1;
            end
      
        endcase
    end


            

endmodule