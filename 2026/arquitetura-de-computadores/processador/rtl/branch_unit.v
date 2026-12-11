// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  branch_unit.v -- Unidade de decisão de desvios condicionais (tipo B)
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module branch_unit (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  funct3,
    output reg         take
);
    wire signed [31:0] a_signed;
    wire signed [31:0] b_signed;

    assign a_signed = $signed(a);
    assign b_signed = $signed(b);

    always @(*) begin
        take = 1'b0;
        case (funct3)
            3'b000:  take = (a == b);               // beq
            3'b001:  take = (a != b);               // bne
            3'b100:  take = (a_signed < b_signed);  // blt
            3'b101:  take = (a_signed >= b_signed); // bge
            3'b110:  take = (a < b);                // bltu
            3'b111:  take = (a >= b);               // bgeu
            default: take = 1'b0;
        endcase
    end
endmodule
`default_nettype wire
