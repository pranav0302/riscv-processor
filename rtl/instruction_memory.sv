module instruction_memory #(
    parameter DEPTH=256,
    parameter INIT_FILE="programs/programs.hex"

)(
    input logic [31:0] addr,

    output logic [31:0] instr,
    output logic valid
);

    logic [31:0] mem [0:DEPTH-1];

    initial begin
        $readmemh(INIT_FILE,mem);
    end

    always_comb begin

        instr = 32'b0;
        valid=1'b0;
        
        if((addr[1:0]===2'b00)&&(addr[31:2]<DEPTH)) begin
            instr=mem[addr[31:2]];
            valid=1'b1;
        end

    end


endmodule