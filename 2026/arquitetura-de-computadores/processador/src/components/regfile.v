`timescale 1ns/1ps
`include "riscv_defs.vh"

module regfile (
    input  logic        clk,
    input  logic        rst,
    input  logic        we3,
    input  logic [ 4:0] a1,
    a2,
    a3,
    input  logic [31:0] wd3,
    output logic [31:0] rd1,
    rd2
);
  logic [31:0] x[0:31];
  integer i;

  always_ff @(posedge clk) begin
    if (rst) begin
      for (i = 0; i < 32; i = i + 1) x[i] <= 32'd0;
      x[2] <= `SP_INIT;
      x[3] <= `GP_INIT;
    end else if (we3 && (a3 != 5'd0)) begin
      x[a3] <= wd3;
    end
  end

  assign rd1 = (a1 != 5'd0) ? x[a1] : 32'd0;
  assign rd2 = (a2 != 5'd0) ? x[a2] : 32'd0;
endmodule
