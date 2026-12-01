// Program ROM with five built-in programs, picked by SEL (ui_in[2:0]).
// Change SEL, then pulse reset to start the new program.
//   0 = counter   1 = countdown   2 = running light   3 = multiply   4 = fibonacci
module PROGRAM_EEPROM (
    input wire [2:0] SEL,
    input wire [7:0] ADDRESS,
    output reg [11:0] DATA_OUT
);

    always @(*) begin
        DATA_OUT = 12'h000;
        case (SEL)
            3'd1: case (ADDRESS)   // Countdown
                8'h00: DATA_OUT = 12'b0000_00001010;  // LOAD 10
                8'h01: DATA_OUT = 12'b0100_00000001;  // SUBTRACT 1
                8'h02: DATA_OUT = 12'b1110_00000100;  // IFZERO 4
                8'h03: DATA_OUT = 12'b1100_00000001;  // GOTO 1
                8'h04: DATA_OUT = 12'b1100_00000100;  // GOTO 4 - stop
                default: DATA_OUT = 12'h000;
            endcase
            3'd2: case (ADDRESS)   // Running light
                8'h00: DATA_OUT = 12'b0000_00000001;  // LOAD 1
                8'h01: DATA_OUT = 12'b0110_00000000;  // STORETO 0
                8'h02: DATA_OUT = 12'b1000_00000000;  // READ 0
                8'h03: DATA_OUT = 12'b0011_00000000;  // ADD it - A = A * 2
                8'h04: DATA_OUT = 12'b1110_00000000;  // IFZERO 0 - overflowed, restart
                8'h05: DATA_OUT = 12'b1100_00000001;  // GOTO 1
                default: DATA_OUT = 12'h000;
            endcase
            3'd3: case (ADDRESS)   // Multiply 7 x 6
                8'h00: DATA_OUT = 12'b0000_00000000;  // LOAD 0
                8'h01: DATA_OUT = 12'b0110_00000000;  // STORETO 0 - result = 0 (RAM powers up random)
                8'h02: DATA_OUT = 12'b0000_00000111;  // LOAD 7
                8'h03: DATA_OUT = 12'b0110_00000001;  // STORETO 1 - count = 7
                8'h04: DATA_OUT = 12'b1000_00000000;  // READ 0
                8'h05: DATA_OUT = 12'b0001_00000000;  // LOAD it - A = result
                8'h06: DATA_OUT = 12'b0010_00000110;  // ADD 6
                8'h07: DATA_OUT = 12'b0110_00000000;  // STORETO 0 - result = A
                8'h08: DATA_OUT = 12'b1000_00000001;  // READ 1
                8'h09: DATA_OUT = 12'b0001_00000000;  // LOAD it - A = count
                8'h0A: DATA_OUT = 12'b0100_00000001;  // SUBTRACT 1
                8'h0B: DATA_OUT = 12'b0110_00000001;  // STORETO 1 - count = A
                8'h0C: DATA_OUT = 12'b1110_00001110;  // IFZERO 14 - done
                8'h0D: DATA_OUT = 12'b1100_00000100;  // GOTO 4 - add another 6
                8'h0E: DATA_OUT = 12'b1000_00000000;  // READ 0
                8'h0F: DATA_OUT = 12'b0001_00000000;  // LOAD it - show result
                8'h10: DATA_OUT = 12'b1100_00010000;  // GOTO 16 - stop
                default: DATA_OUT = 12'h000;
            endcase
            3'd4: case (ADDRESS)   // Fibonacci
                8'h00: DATA_OUT = 12'b0000_00000000;  // LOAD 0
                8'h01: DATA_OUT = 12'b0110_00000000;  // STORETO 0 - a = 0 (RAM powers up random)
                8'h02: DATA_OUT = 12'b0000_00000001;  // LOAD 1
                8'h03: DATA_OUT = 12'b0110_00000001;  // STORETO 1 - b = 1
                8'h04: DATA_OUT = 12'b1000_00000000;  // READ 0
                8'h05: DATA_OUT = 12'b0001_00000000;  // LOAD it - A = a
                8'h06: DATA_OUT = 12'b1000_00000001;  // READ 1
                8'h07: DATA_OUT = 12'b0011_00000000;  // ADD it - A = a + b
                8'h08: DATA_OUT = 12'b0110_00000010;  // STORETO 2 - next = A
                8'h09: DATA_OUT = 12'b1000_00000001;  // READ 1
                8'h0A: DATA_OUT = 12'b0001_00000000;  // LOAD it - A = b
                8'h0B: DATA_OUT = 12'b0110_00000000;  // STORETO 0 - a = b
                8'h0C: DATA_OUT = 12'b1000_00000010;  // READ 2
                8'h0D: DATA_OUT = 12'b0001_00000000;  // LOAD it - A = next
                8'h0E: DATA_OUT = 12'b0110_00000001;  // STORETO 1 - b = next
                8'h0F: DATA_OUT = 12'b1100_00000100;  // GOTO 4
                default: DATA_OUT = 12'h000;
            endcase
            default: case (ADDRESS)   // 0 (and 5-7): Counter
                8'h00: DATA_OUT = 12'b1000_00000000;  // READ 0
                8'h01: DATA_OUT = 12'b0000_00000000;  // LOAD 0
                8'h02: DATA_OUT = 12'b0010_00000001;  // ADD 1
                8'h03: DATA_OUT = 12'b0110_00000000;  // STORETO 0
                8'h04: DATA_OUT = 12'b1100_00000010;  // GOTO 2
                default: DATA_OUT = 12'h000;
            endcase
        endcase
    end

endmodule
