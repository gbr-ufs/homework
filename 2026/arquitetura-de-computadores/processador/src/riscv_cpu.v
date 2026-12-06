`timescale 1ns/1ps
`include "riscv_defs.vh"

module riscv_cpu (
    input  logic        clk,
    input  logic        rst,
    output logic        halt_ecall,
    output logic        halt_ebreak,
    output logic        illegal,
    output logic        fault,
    output logic [31:0] dbg_pc,
    output logic [31:0] dbg_instr
);
  logic [31:0] PC, Instr, SrcA, WriteData, ALUResult, ReadData, LoadData, Result;
  logic [ 3:0] ALUControl;
  logic [ 2:0] ImmSrc;
  logic [ 1:0] ResultSrc, PCSrc;
  logic        ALUSrc, MemRead, MemWrite, RegWrite, Zero;
  logic        imem_fault, lsu_fault, dmem_we;
  logic        RegWriteEn, IsLoad, IsStore;
  logic [31:0] lsu_addr;

  assign dbg_pc    = PC;
  assign dbg_instr = Instr;
  assign fault     = imem_fault | lsu_fault;

  imem u_imem (
      PC,
      Instr,
      imem_fault
  );

  controller u_controller (
      Instr,
      Zero,
      ResultSrc,
      MemRead,
      MemWrite,
      PCSrc,
      ALUSrc,
      RegWrite,
      ImmSrc,
      ALUControl,
      halt_ecall,
      halt_ebreak,
      illegal
  );

  assign IsLoad     = MemRead & ~imem_fault;
  assign IsStore    = MemWrite & ~imem_fault;
  assign RegWriteEn = RegWrite & ~imem_fault & ~lsu_fault;

  regfile u_regfile (
      clk,
      rst,
      RegWriteEn,
      Instr[19:15],
      Instr[24:20],
      Instr[11:7],
      Result,
      SrcA,
      WriteData
  );

  datapath u_datapath (
      clk,
      rst,
      ResultSrc,
      PCSrc,
      ALUSrc,
      ImmSrc,
      ALUControl,
      Zero,
      PC,
      Instr,
      SrcA,
      WriteData,
      LoadData,
      ALUResult,
      Result
  );

  lsu u_lsu (
      ALUResult,
      Instr[14:12],
      IsLoad,
      IsStore,
      ReadData,
      lsu_addr,
      lsu_fault,
      dmem_we,
      LoadData
  );

  dmem u_dmem (
      clk,
      dmem_we,
      Instr[14:12],
      lsu_addr,
      WriteData,
      ReadData
  );
endmodule
