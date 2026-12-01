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

  // TODO (Elliott): instantiate TOP here and wire it to the pins.
  //   clk   -> CPU clock (all flip-flops)      rst_n -> CPU reset
  //   ui_in[2:0] -> program select              ui_in[5:4] -> which bus goes to uo_out
  //   uo_out[7:0] -> ACCUM / PC / RAM_OUT / MUX_OUT (picked by ui_in[5:4])
  // Until then the template's example logic below is left in place.

  // All output pins must be assigned. If not used, assign to 0.
  assign uo_out  = ui_in + uio_in;  // Example: ou_out is the sum of ui_in and uio_in
  assign uio_out = 0;
  assign uio_oe  = 0;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, clk, rst_n, 1'b0};

endmodule
