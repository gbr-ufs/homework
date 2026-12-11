// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  dmem.v -- Memória de dados e pilha (0x00002000 - 0x00003FFF)
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module dmem (
    input  wire        clk,
    input  wire        we,
    input  wire [3:0]  be,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    output wire [31:0] rdata
);
    reg [31:0] mem [0:2047];       // nome OBRIGATÓRIO; mem[i] = endereço 0x2000 + 4i
    wire [10:0] idx;

    // Para 0x2000..0x3FFF, (addr - 0x2000) >> 2 equivale exatamente a addr[12:2].
    assign idx   = addr[12:2];
    assign rdata = mem[idx];

    always @(posedge clk) begin
        if (we) begin
            if (be[0]) mem[idx][7:0]   <= wdata[7:0];
            if (be[1]) mem[idx][15:8]  <= wdata[15:8];
            if (be[2]) mem[idx][23:16] <= wdata[23:16];
            if (be[3]) mem[idx][31:24] <= wdata[31:24];
        end
    end
endmodule
`default_nettype wire
