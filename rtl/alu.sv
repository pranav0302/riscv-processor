module alu(
    input logic [31:0] a,
    input logic [31:0] b,
    input logic [3:0] alu_control,

    output logic [31:0] alu_result,
    output logic zero
);
    always_comb begin
        case(alu_control)
            4'b0000: alu_result=a+b;
            4'b0001: alu_result=a-b;
            4'b0010:alu_result=a&b;
            4'b0011:alu_result=a|b;
            4'b0100:alu_result=a^b;
        

            4'b0101:
                alu_result=($signed(a)<$signed(b))? 32'd1:32'd0;
            
            4'b0110: begin
                alu_result = (a < b) ? 32'd1 : 32'd0;
            end

            // Shift Left Logical
            4'b0111: begin
                alu_result = a << b[4:0];
            end

            // Shift Right Logical
            4'b1000: begin
                alu_result = a >> b[4:0];
            end

            // Shift Right Arithmetic
            4'b1001: begin
                alu_result = $signed(a) >>> b[4:0];
            end



            default:alu_result=32'b0;


        endcase
    end

    assign zero=(alu_result==32'b0);


endmodule
