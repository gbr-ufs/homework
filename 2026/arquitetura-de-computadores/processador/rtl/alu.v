// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  alu.v -- Unidade Lógica e Aritmética (RV32I)
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  alu_op,     // ALU_ADD, ALU_SUB, ... (riscv_defs.vh)
    output reg  [31:0] result
);
    wire signed [31:0] a_signed;
    wire signed [31:0] b_signed;

    assign a_signed = $signed(a);
    assign b_signed = $signed(b);

    always @(*) begin
        result = 32'd0;
        case (alu_op)
            `ALU_ADD:  result = a + b;
            `ALU_SUB:  result = a - b;
            `ALU_AND:  result = a & b;
            `ALU_OR:   result = a | b;
            `ALU_XOR:  result = a ^ b;
            `ALU_SLL:  result = a << b[4:0];
            `ALU_SRL:  result = a >> b[4:0];
            `ALU_SRA:  result = $unsigned(a_signed >>> b[4:0]);
            `ALU_SLT:  result = (a_signed < b_signed) ? 32'd1 : 32'd0;
            `ALU_SLTU: result = (a < b) ? 32'd1 : 32'd0;
            default:   result = 32'd0;
        endcase
    end
endmodule
`default_nettype wire
