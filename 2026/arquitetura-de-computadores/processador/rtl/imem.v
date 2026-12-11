// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  imem.v -- Memória de instruções (.text: 0x00000000 - 0x00001FFF)
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module imem (
    input  wire [31:0] addr,
    output wire [31:0] instr,
    output wire        fault
);
    /* verilator lint_off UNDRIVEN */
    reg [31:0] mem [0:2047];       // nome OBRIGATÓRIO (carregada pelo testbench)
    /* verilator lint_on UNDRIVEN */

    assign fault = (addr > `TEXT_LAST) || (addr[1:0] != 2'b00);
    assign instr = fault ? 32'd0 : mem[addr[12:2]];
endmodule
`default_nettype wire
