module riscvsingle (
    input  logic        clk,
    reset,
    output logic [31:0] PC,
    input  logic [31:0] Instr,
    output logic        MemWrite,
    output logic [31:0] ALUResult,
    WriteData,
    input  logic [31:0] ReadData
);
  logic [1:0] PCSrc, ResultSrc, Jump;
  logic [2:0] ImmSrc;
  logic ALUSrc, RegWrite, Zero, Ecall, Ebreak;
  logic [3:0] ALUControl;
  controller c (
      Instr[6:0],
      Instr[14:12],
      Instr[30],
      Instr[25],
      Instr[31:20],
      Zero,
      ResultSrc,
      MemWrite,
      PCSrc,
      ALUSrc,
      RegWrite,
      Jump,
      ImmSrc,
      ALUControl,
      Ecall,
      Ebreak
  );
  datapath dp (
      clk,
      reset,
      ResultSrc,
      PCSrc,
      ALUSrc,
      RegWrite,
      ImmSrc,
      ALUControl,
      Zero,
      PC,
      Instr,
      ALUResult,
      WriteData,
      ReadData
  );
endmodule
