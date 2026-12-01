/*
 * Copyright (c) 2026 Elliott Hooper
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_eshooper_chump (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  wire [7:0]  accum;
  wire [7:0]  ram;
  wire [7:0]  pc;
  wire [11:0] prgm;
  wire [7:0]  mux;

  CHUMP cpu (
      .CLK(clk),
      .rst_n(rst_n),
      .PROG_SEL(ui_in[2:0]),
      .ACCUM_OUT(accum),
      .RAM_OUT(ram),
      .Prgmcounter_OUT(pc),
      .Program_OUT(prgm),
      .MUX_OUT(mux)
  );

  // ui_in[5:4] picks what the 8 output pins show
  reg [7:0] view;
  always @(*) begin
    case (ui_in[5:4])
      2'b00: view = accum;        // accumulator
      2'b01: view = ram;          // RAM data out
      2'b10: view = mux;          // MUX out (value / RAM operand)
      2'b11: view = prgm[11:4];   // opcode + top of the instruction
    endcase
  end

  assign uo_out  = view;
  assign uio_out = pc;            // program counter is always on the bidirectional pins
  assign uio_oe  = 8'hFF;         // all bidirectional pins are outputs

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, ui_in[7:6], ui_in[3], uio_in, prgm[3:0], 1'b0};

endmodule
