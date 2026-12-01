module RAM (
    input wire CLK,
    input wire [7:0] DATA_IN,
    input wire [3:0] ADDRESS,
    input wire WE_n,
    output reg [7:0] DATA_OUT
);

reg [7:0] MEMORY [0:15];

always @(*) begin
    DATA_OUT = MEMORY[ADDRESS];
end

always @(posedge CLK) begin
    if (!WE_n) begin
        MEMORY[ADDRESS] <= DATA_IN;
    end
end

endmodule
