// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  lsu.v -- Unidade de Load/Store (faixa, alinhamento, byte enables e extensão)
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module lsu (
    input  wire [31:0] addr,       // nome OBRIGATÓRIO (lido pelo testbench do topo)
    input  wire [31:0] store_data,
    input  wire [2:0]  funct3,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] dmem_rdata,
    output wire        dmem_we,
    output reg  [3:0]  dmem_be,
    output reg  [31:0] dmem_wdata,
    output reg  [31:0] load_data,
    output wire        fault       // nome OBRIGATÓRIO
);
    wire mem_access;
    wire out_of_range;
    wire misaligned;
    wire invalid_f3;

    reg  [7:0]  sel_byte;
    reg  [15:0] sel_half;

    assign mem_access   = mem_read || mem_write;
    assign out_of_range = (addr < `DATA_BASE) || (addr > `DATA_END);
    assign misaligned   = ((funct3 == 3'b001) || (funct3 == 3'b101)) ? addr[0] :
                          (funct3 == 3'b010)                         ? (addr[1:0] != 2'b00) :
                                                                       1'b0;
    assign invalid_f3   = (mem_read  && !(funct3 == 3'b000 || funct3 == 3'b001 || funct3 == 3'b010 ||
                                          funct3 == 3'b100 || funct3 == 3'b101)) ||
                          (mem_write && !(funct3 == 3'b000 || funct3 == 3'b001 || funct3 == 3'b010));

    assign fault   = mem_access && (out_of_range || misaligned || invalid_f3);
    assign dmem_we = mem_write && !fault;

    // Geração de byte enables e posicionamento do dado para stores.
    always @(*) begin
        dmem_be    = 4'b0000;
        dmem_wdata = 32'd0;
        if (mem_write && !fault) begin
            case (funct3)
                3'b000: begin // sb
                    dmem_wdata = {4{store_data[7:0]}};
                    case (addr[1:0])
                        2'b00: dmem_be = 4'b0001;
                        2'b01: dmem_be = 4'b0010;
                        2'b10: dmem_be = 4'b0100;
                        2'b11: dmem_be = 4'b1000;
                    endcase
                end
                3'b001: begin // sh
                    dmem_wdata = {2{store_data[15:0]}};
                    dmem_be    = addr[1] ? 4'b1100 : 4'b0011;
                end
                3'b010: begin // sw
                    dmem_wdata = store_data;
                    dmem_be    = 4'b1111;
                end
                default: begin
                    dmem_be    = 4'b0000;
                    dmem_wdata = 32'd0;
                end
            endcase
        end
    end

    // Seleção de byte/meia-palavra (little-endian) e extensão para loads.
    always @(*) begin
        case (addr[1:0])
            2'b00: sel_byte = dmem_rdata[7:0];
            2'b01: sel_byte = dmem_rdata[15:8];
            2'b10: sel_byte = dmem_rdata[23:16];
            2'b11: sel_byte = dmem_rdata[31:24];
        endcase

        sel_half = addr[1] ? dmem_rdata[31:16] : dmem_rdata[15:0];

        load_data = 32'd0;
        case (funct3)
            3'b000:  load_data = {{24{sel_byte[7]}}, sel_byte};   // lb
            3'b001:  load_data = {{16{sel_half[15]}}, sel_half};  // lh
            3'b010:  load_data = dmem_rdata;                      // lw
            3'b100:  load_data = {24'd0, sel_byte};               // lbu
            3'b101:  load_data = {16'd0, sel_half};               // lhu
            default: load_data = 32'd0;
        endcase
    end
endmodule
`default_nettype wire
