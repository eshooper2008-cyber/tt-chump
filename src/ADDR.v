module ADDR (
    input wire CLK,
    input wire rst_n,
    input wire [8:0] INPUT,
    output reg [8:0] OUTPUT
);

// Bit 8 is WE_n for the RAM, so reset it to 1 (no write) and address 0.
always @(posedge CLK) begin
    if (!rst_n)
        OUTPUT <= 9'b100000000;
    else
        OUTPUT <= INPUT;
end

endmodule
