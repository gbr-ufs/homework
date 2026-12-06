`ifndef RISCV_DEFS_VH
`define RISCV_DEFS_VH

// Opcodes RV32I
`define OP_LUI    7'b0110111
`define OP_AUIPC  7'b0010111
`define OP_JAL    7'b1101111
`define OP_JALR   7'b1100111
`define OP_BRANCH 7'b1100011
`define OP_LOAD   7'b0000011
`define OP_STORE  7'b0100011
`define OP_IMM    7'b0010011
`define OP_R      7'b0110011
`define OP_FENCE  7'b0001111
`define OP_SYSTEM 7'b1110011

// Instruções de sistema
`define INSTR_ECALL  32'h00000073
`define INSTR_EBREAK 32'h00100073

// Mapa de memória (8 KB .text + 8 KB .data/pilha)
`define TEXT_BASE 32'h00000000
`define TEXT_END  32'h00001fff
`define DATA_BASE 32'h00002000
`define DATA_END  32'h00003fff

// Valores iniciais de registradores após reset
`define SP_INIT 32'h00003ffc
`define GP_INIT 32'h00001800

`endif
