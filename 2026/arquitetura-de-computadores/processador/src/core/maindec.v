`timescale 1ns/1ps
`include "riscv_defs.vh"

module maindec (
    input  logic [6:0] op,
    output logic [1:0] ResultSrc,
    output logic       MemRead,
    output logic       MemWrite,
    output logic       Branch,
    output logic       ALUSrc,
    output logic       RegWrite,
    output logic [1:0] Jump,
    output logic [2:0] ImmSrc,
    output logic [1:0] ALUOp
);
  logic [13:0] controls;

  assign {RegWrite, ImmSrc, ALUSrc, MemRead, MemWrite, ResultSrc, Branch, ALUOp, Jump} = controls;

  always_comb
    case (op)
      `OP_LOAD:   controls = 14'b1_000_1_1_0_01_0_00_00;  // load
      `OP_STORE:  controls = 14'b0_001_1_0_1_00_0_00_00;  // store
      `OP_R:      controls = 14'b1_000_0_0_0_00_0_10_00;  // R-type
      `OP_BRANCH: controls = 14'b0_010_0_0_0_00_1_01_00;  // branch
      `OP_IMM:    controls = 14'b1_000_1_0_0_00_0_10_00;  // I-type ALU
      `OP_JAL:    controls = 14'b1_011_0_0_0_10_0_00_01;  // jal
      `OP_JALR:   controls = 14'b1_000_1_0_0_10_0_00_10;  // jalr
      `OP_LUI:    controls = 14'b1_100_1_0_0_00_0_11_00;  // lui
      `OP_AUIPC:  controls = 14'b1_100_0_0_0_11_0_00_00;  // auipc
      `OP_FENCE:  controls = 14'b0_000_0_0_0_00_0_00_00;  // fence (nop)
      `OP_SYSTEM: controls = 14'b0_000_0_0_0_00_0_00_00;  // ecall / ebreak
      default:    controls = 14'b0_000_0_0_0_00_0_00_00;  // illegal
    endcase
endmodule
