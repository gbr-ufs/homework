`timescale 1ns/1ps
`include "riscv_defs.vh"

module lsu (
    input  logic [31:0] addr_in,
    input  logic [ 2:0] funct3,
    input  logic        is_load,
    input  logic        is_store,
    input  logic [31:0] readdata,
    output logic [31:0] addr,
    output logic        fault,
    output logic        dmem_we,
    output logic [31:0] loaddata
);
  logic        active;
  logic        out_of_range;
  logic        misaligned;
  logic [ 7:0] selected_byte;
  logic [15:0] selected_half;

  assign addr         = addr_in;
  assign active       = is_load | is_store;
  assign out_of_range = (addr < `DATA_BASE) || (addr > `DATA_END);

  always_comb
    case (funct3[1:0])
      2'b00:   misaligned = 1'b0;              // lb, lbu, sb
      2'b01:   misaligned = addr[0];           // lh, lhu, sh
      2'b10:   misaligned = (addr[1:0] != 2'b00);  // lw, sw
      default: misaligned = 1'b0;
    endcase

  assign fault   = active & (out_of_range | misaligned);
  assign dmem_we = is_store & ~fault;

  always_comb
    case (addr[1:0])
      2'b00: selected_byte = readdata[7:0];
      2'b01: selected_byte = readdata[15:8];
      2'b10: selected_byte = readdata[23:16];
      2'b11: selected_byte = readdata[31:24];
    endcase

  assign selected_half = addr[1] ? readdata[31:16] : readdata[15:0];

  always_comb
    case (funct3)
      3'b000:  loaddata = {{24{selected_byte[7]}}, selected_byte};   // lb
      3'b001:  loaddata = {{16{selected_half[15]}}, selected_half};  // lh
      3'b010:  loaddata = readdata;                                  // lw
      3'b100:  loaddata = {24'b0, selected_byte};                    // lbu
      3'b101:  loaddata = {16'b0, selected_half};                    // lhu
      default: loaddata = 32'd0;
    endcase
endmodule
