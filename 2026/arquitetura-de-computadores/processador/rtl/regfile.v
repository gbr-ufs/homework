// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  regfile.v -- Banco de registradores (32 x 32 bits, x0 = 0)
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module regfile (
    input  wire        clk,
    input  wire        rst,        // síncrono, ativo em 1
    input  wire        we,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,
    input  wire [31:0] wd,
    output wire [31:0] rd1,
    output wire [31:0] rd2
);
    reg [31:0] x [0:31];           // nome OBRIGATÓRIO (lido pelo testbench do topo)
    integer i;

    // Leituras combinacionais; x0 retorna sempre 0.
    assign rd1 = (rs1 == 5'd0) ? 32'd0 : x[rs1];
    assign rd2 = (rs2 == 5'd0) ? 32'd0 : x[rs2];

    // Reset síncrono e escrita síncrona na borda de subida.
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1) begin
                if (i == 2)
                    x[i] <= `SP_INIT;
                else if (i == 3)
                    x[i] <= `GP_INIT;
                else
                    x[i] <= 32'd0;
            end
        end else if (we && (rd != 5'd0)) begin
            x[rd] <= wd;
        end
    end
endmodule
`default_nettype wire
