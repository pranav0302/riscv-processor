module data_memory #(
    parameter DEPTH = 256
)(
    input logic clk,
    input logic [31:0] addr,
    input logic [31:0] write_data,
    input logic mem_read,
    input logic mem_write,
    input logic [2:0] funct3,

    output logic [31:0] read_data,
    output logic valid
);
    logic [31:0] mem [0:DEPTH-1];

    logic [1:0] byte_offset;
    logic [ 29:0] word_index;

    logic [7:0]  selected_byte;
    logic [15:0] selected_halfword;

    assign byte_offset=addr[1:0];
    assign word_index=addr[31:2];


    always_comb begin

        valid = 1'b0;

        if ((mem_read ^ mem_write) &&
            (word_index < DEPTH)) begin

            case (funct3)

                // Byte access: any offset
                3'b000: valid = 1'b1;

                // Halfword access: offsets 0 or 2
                3'b001: valid = (byte_offset[0] == 1'b0);

                // Word access: offset 0 only
                3'b010: valid = (byte_offset == 2'b00);

                // Unsigned byte load
                3'b100: valid = mem_read;

                // Unsigned halfword load
                3'b101: valid = mem_read &&
                                (byte_offset[0] == 1'b0);

                default: valid = 1'b0;

            endcase
        end
    end


    always_ff @(posedge clk) begin
        if (mem_write && valid) begin

            case(funct3)

                //SB:store one byte
                3'b000: begin
                    case(byte_offset)
                        2'b00:mem[word_index][7:0] <= write_data[7:0];
                        2'b01:mem[word_index][15:8] <= write_data[7:0];
                        2'b10:mem[word_index][23:16] <= write_data[7:0];
                        2'b11:mem[word_index][31:24] <= write_data[7:0];
                    endcase
                end

                //SH:store half word
                3'b001:begin
                    if(byte_offset==2'b00)
                        mem[word_index][15:0] <= write_data[15:0];

                    else if(byte_offset==2'b10)
                        mem[word_index][31:16] <= write_data[15:0];

                end

                //SW:store word

                3'b010:begin
                    if(byte_offset==2'b00)
                        mem[word_index] <= write_data;

                end
            endcase

        end
    end


    always @(*) begin

        read_data = 32'b0;
        selected_byte = 8'b0;
        selected_halfword = 16'b0;

        if (mem_read && valid) begin

            // Select the byte
            selected_byte = mem[word_index][byte_offset * 8 +: 8];

            // Select the halfword
            if (byte_offset == 2'b00)
                selected_halfword = mem[word_index][15:0];

            else if (byte_offset == 2'b10)
                selected_halfword = mem[word_index][31:16];

            case (funct3)

                // LB: Load byte, sign extend
                3'b000: begin
                    read_data = {{24{selected_byte[7]}},
                                selected_byte};
                end

                // LH: Load halfword, sign extend
                3'b001: begin
                    if (byte_offset[0] == 1'b0)
                        read_data = {{16{selected_halfword[15]}},
                                    selected_halfword};
                end

                // LW: Load word
                3'b010: begin
                    if (byte_offset == 2'b00)
                        read_data = mem[word_index];
                end

                // LBU: Load byte, zero extend
                3'b100: begin
                    read_data = {24'b0, selected_byte};
                end

                // LHU: Load halfword, zero extend
                3'b101: begin
                    if (byte_offset[0] == 1'b0)
                        read_data = {16'b0, selected_halfword};
                end

                default: read_data = 32'b0;

            endcase
        end
    end



endmodule