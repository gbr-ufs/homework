`timescale 1ns/1ps
`include "riscv_defs.vh"

module controller (
    input  logic [31:0] Instr,
    input  logic        Zero,
    output logic [ 1:0] ResultSrc,
    output logic        MemRead,
    output logic        MemWrite,
    output logic [ 1:0] PCSrc,
    output logic        ALUSrc,
    output logic        RegWrite,
    output logic [ 2:0] ImmSrc,
    output logic [ 3:0] ALUControl,
    output logic        halt_ecall,
    output logic        halt_ebreak,
    output logic        illegal
);
  logic [6:0] op;
  logic [2:0] funct3;
  logic [6:0] funct7;
  logic [1:0] ALUOp, Jump;
  logic       Branch, TakeBranch;
  logic       raw_MemRead, raw_MemWrite, raw_RegWrite;

  assign op     = Instr[6:0];
  assign funct3 = Instr[14:12];
  assign funct7 = Instr[31:25];

  maindec md (
      op,
      ResultSrc,
      raw_MemRead,
      raw_MemWrite,
      Branch,
      ALUSrc,
      raw_RegWrite,
      Jump,
      ImmSrc,
      ALUOp
  );

  aludec ad (
      op[5],
      funct3,
      funct7[5],
      ALUOp,
      ALUControl
  );

  // Detecção de instruções ilegais (estritamente RV32I)
  always_comb begin
    illegal = 1'b0;
    case (op)
      `OP_LUI, `OP_AUIPC, `OP_JAL: illegal = 1'b0;
      `OP_JALR: illegal = (funct3 != 3'b000);
      `OP_BRANCH:
      case (funct3)
        3'b000, 3'b001, 3'b100, 3'b101, 3'b110, 3'b111: illegal = 1'b0;
        default: illegal = 1'b1;
      endcase
      `OP_LOAD:
      case (funct3)
        3'b000, 3'b001, 3'b010, 3'b100, 3'b101: illegal = 1'b0;
        default: illegal = 1'b1;
      endcase
      `OP_STORE:
      case (funct3)
        3'b000, 3'b001, 3'b010: illegal = 1'b0;
        default: illegal = 1'b1;
      endcase
      `OP_IMM:
      case (funct3)
        3'b001:  illegal = (funct7 != 7'b0000000);
        3'b101:  illegal = (funct7 != 7'b0000000) && (funct7 != 7'b0100000);
        default: illegal = 1'b0;
      endcase
      `OP_R:
      if (funct7 == 7'b0000000) illegal = 1'b0;
      else if (funct7 == 7'b0100000 && (funct3 == 3'b000 || funct3 == 3'b101)) illegal = 1'b0;
      else illegal = 1'b1;
      `OP_FENCE: illegal = (funct3 != 3'b000);
      `OP_SYSTEM: illegal = (Instr != `INSTR_ECALL) && (Instr != `INSTR_EBREAK);
      default: illegal = 1'b1;
    endcase
  end

  assign halt_ecall  = (Instr == `INSTR_ECALL);
  assign halt_ebreak = (Instr == `INSTR_EBREAK);

  assign MemRead  = raw_MemRead & ~illegal;
  assign MemWrite = raw_MemWrite & ~illegal;
  assign RegWrite = raw_RegWrite & ~illegal;

  always_comb
    case (funct3)
      3'b000:  TakeBranch = Zero;   // beq
      3'b001:  TakeBranch = ~Zero;  // bne
      3'b100:  TakeBranch = ~Zero;  // blt
      3'b101:  TakeBranch = Zero;   // bge
      3'b110:  TakeBranch = ~Zero;  // bltu
      3'b111:  TakeBranch = Zero;   // bgeu
      default: TakeBranch = 1'b0;
    endcase

  always_comb
    if (illegal) PCSrc = 2'b00;
    else if (Jump[1]) PCSrc = 2'b10;  // jalr (target = ALUResult & ~1)
    else if (Jump[0] | (Branch & TakeBranch))
      PCSrc = 2'b01;  // jal or taken branch (target = PCTarget)
    else PCSrc = 2'b00;  // PC + 4
endmodule
