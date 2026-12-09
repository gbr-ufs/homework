module datapath (
    input logic clk,
    reset,
    input logic [1:0] ResultSrc,
    input logic [1:0] PCSrc,
    input logic ALUSrc,
    input logic RegWrite,
    input logic [2:0] ImmSrc,
    input logic [4:0] ALUControl,
    output logic Zero,
    output logic [31:0] PC,
    input logic [31:0] Instr,
    output logic [31:0] ALUResult,
    WriteData,
    input logic [31:0] ReadData
);
  logic [31:0] PCNext, PCPlus4, PCTarget;
  logic [31:0] ImmExt;
  logic [31:0] SrcA, SrcB;
  logic [31:0] LoadData;
  logic [31:0] Result;

  // NextPC logic.
  flopr #(32) pcreg (
      clk,
      reset,
      PCNext,
      PC
  );
  adder pcadd4 (
      PC,
      32'd4,
      PCPlus4
  );
  adder pcaddbranch (
      PC,
      ImmExt,
      PCTarget
  );
  mux3 #(32) pcmux (
      PCPlus4,
      PCTarget,
      ALUResult,
      PCSrc,
      PCNext
  );

  // Register file logic.
  regfile rf (
      clk,
      RegWrite,
      Instr[19:15],
      Instr[24:20],
      Instr[11:7],
      Result,
      SrcA,
      WriteData
  );
  extend ext (
      Instr[31:7],
      ImmSrc,
      ImmExt
  );

  // ALU logic.
  mux2 #(32) srcbmux (
      WriteData,
      ImmExt,
      ALUSrc,
      SrcB
  );
  alu alu (
      SrcA,
      SrcB,
      ALUControl,
      ALUResult,
      Zero
  );
  loadext ldext (
      ReadData,
      ALUResult[1:0],
      Instr[14:12],
      LoadData
  );
  mux4 #(32) resultmux (
      ALUResult,
      LoadData,
      PCPlus4,
      PCTarget,
      ResultSrc,
      Result
  );
endmodule
