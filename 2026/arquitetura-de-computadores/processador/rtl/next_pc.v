// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  next_pc.v -- Cálculo de PC + 4 e seleção do próximo PC
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module next_pc (
    input  wire [31:0] pc,
    input  wire [31:0] imm,
    input  wire [31:0] alu_result,
    input  wire        branch,
    input  wire        take,
    input  wire        jal,
    input  wire        jalr,
    output wire [31:0] pc_plus4,
    output wire [31:0] next_pc
);
    assign pc_plus4 = pc + 32'd4;
    assign next_pc  = jalr                      ? {alu_result[31:1], 1'b0} :
                      (jal || (branch && take)) ? (pc + imm)               :
                                                  pc_plus4;
endmodule
`default_nettype wire
