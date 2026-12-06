`timescale 1ns/1ps
`include "riscv_defs.vh"

module dmem (
    input  logic        clk,
    input  logic        we,
    input  logic [ 2:0] funct3,
    input  logic [31:0] a,
    input  logic [31:0] wd,
    output logic [31:0] rd
);
  logic [31:0] mem[0:2047];
  logic [10:0] word_addr;

  assign word_addr = a[12:2];
  assign rd        = mem[word_addr];

  always_ff @(posedge clk)
    if (we) begin
      case (funct3)
        3'b000:  // sb
        case (a[1:0])
          2'b00: mem[word_addr] <= {mem[word_addr][31:8], wd[7:0]};
          2'b01: mem[word_addr] <= {mem[word_addr][31:16], wd[7:0], mem[word_addr][7:0]};
          2'b10: mem[word_addr] <= {mem[word_addr][31:24], wd[7:0], mem[word_addr][15:0]};
          2'b11: mem[word_addr] <= {wd[7:0], mem[word_addr][23:0]};
        endcase
        3'b001:  // sh
        case (a[1])
          1'b0: mem[word_addr] <= {mem[word_addr][31:16], wd[15:0]};
          1'b1: mem[word_addr] <= {wd[15:0], mem[word_addr][15:0]};
        endcase
        3'b010:  // sw
        mem[word_addr] <= wd;
        default: ;
      endcase
    end
endmodule
