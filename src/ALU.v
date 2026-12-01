// 74181-style ALU built around ONE shared 8-bit adder.
// Each S code picks two operands X and Y:
//   arithmetic (M=0): F = X + Y + Cn
//   logic      (M=1): F = ~(X ^ Y)
// This gives exactly the same results as the 16 separate cases of the
// 74181 function table, but synthesizes to one adder instead of sixteen.
module ALU (
    input  wire [7:0] A,
    input  wire [7:0] B,
    input  wire [3:0] S,
    input  wire       M,
    input  wire       Cn,
    output wire [7:0] F,
    output wire       Cout,
    output wire       Z
);

    wire [7:0] nB = ~B;
    reg  [7:0] X;
    reg  [7:0] Y;

    // X depends on S[1:0]
    always @(*) begin
        case (S[1:0])
            2'b00: X = A;
            2'b01: X = A | B;
            2'b10: X = A | nB;
            2'b11: X = 8'b11111111;
        endcase
    end

    // Y depends on S[3:2]
    always @(*) begin
        case (S[3:2])
            2'b00: Y = 8'b00000000;
            2'b01: Y = A & nB;
            2'b10: Y = A & B;
            2'b11: Y = A;
        endcase
    end

    wire [8:0] sum = {1'b0, X} + {1'b0, Y} + {8'b00000000, Cn};

    assign F    = M ? ~(X ^ Y) : sum[7:0];
    assign Cout = M ? 1'b0     : sum[8];
    assign Z    = (F == 8'b11111111);

endmodule
