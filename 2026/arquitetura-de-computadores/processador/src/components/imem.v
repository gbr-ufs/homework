`timescale 1ns/1ps
`include "riscv_defs.vh"

module imem (
    input  logic [31:0] a,
    output logic [31:0] rd,
    output logic        fault
);
  logic [31:0] mem[0:2047];

  assign fault = (a[1:0] != 2'b00) || (a > `TEXT_END);
  assign rd    = fault ? 32'd0 : mem[a[12:2]];
endmodule
