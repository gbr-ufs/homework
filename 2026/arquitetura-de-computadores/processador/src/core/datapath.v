`timescale 1ns/1ps
module datapath (
    input  logic        clk,
    input  logic        rst,
    input  logic [ 1:0] ResultSrc,
    input  logic [ 1:0] PCSrc,
    input  logic        ALUSrc,
    input  logic [ 2:0] ImmSrc,
    input  logic [ 3:0] ALUControl,
    output logic        Zero,
    output logic [31:0] PC,
    input  logic [31:0] Instr,
    input  logic [31:0] SrcA,
    input  logic [31:0] WriteData,
    input  logic [31:0] LoadData,
    output logic [31:0] ALUResult,
    output logic [31:0] Result
);
  logic [31:0] PCNext, PCPlus4, PCTarget, JALRTarget;
  logic [31:0] ImmExt;
  logic [31:0] SrcB;

  // NextPC logic.
  flopr #(32) pcreg (
      clk,
      rst,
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
  assign JALRTarget = {ALUResult[31:1], 1'b0};
  mux3 #(32) pcmux (
      PCPlus4,
      PCTarget,
      JALRTarget,
      PCSrc,
      PCNext
  );

  // Immediate extension.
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

  // Writeback mux.
  mux4 #(32) resultmux (
      ALUResult,
      LoadData,
      PCPlus4,
      PCTarget,
      ResultSrc,
      Result
  );
endmodule
