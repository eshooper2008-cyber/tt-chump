module ACCUM (
    input wire CLK,
    input wire rst_n,
    input wire ENB,
    input wire [7:0] INPUT,
    output reg [7:0] OUTPUT
);

always @(posedge CLK) begin
    if (!rst_n)
        OUTPUT <= 8'b00000000;
    else if (!ENB)
        OUTPUT <= INPUT;
end

endmodule
