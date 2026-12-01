module PC (
    input wire CLK,
    input wire rst_n,
    input wire [7:0] INPUT,
    input wire SET,
    output reg [7:0] OUTPUT
);

always @(posedge CLK) begin
    if (!rst_n) begin
        OUTPUT <= 8'b00000000;
    end else if (SET) begin
        OUTPUT <= INPUT;
    end else begin
        OUTPUT <= OUTPUT + 1;
    end
end

endmodule
