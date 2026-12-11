// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  muldiv.v -- Unidade combinacional de multiplicação e divisão (extensão RV32M)
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module muldiv (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  funct3,
    output reg  [31:0] result
);
    wire signed [31:0] a_signed;
    wire signed [31:0] b_signed;
    wire signed [63:0] prod_ss;
    wire signed [63:0] prod_su;
    wire        [63:0] prod_uu;

    assign a_signed = $signed(a);
    assign b_signed = $signed(b);

    // Produtos de 64 bits para mul, mulh, mulhsu e mulhu.
    assign prod_ss = $signed({{32{a[31]}}, a}) * $signed({{32{b[31]}}, b});
    assign prod_su = $signed({{32{a[31]}}, a}) * $signed({32'd0, b});
    assign prod_uu = {32'd0, a} * {32'd0, b};

    always @(*) begin
        result = 32'd0;
        case (funct3)
            3'b000: result = prod_uu[31:0];   // mul
            3'b001: result = prod_ss[63:32];  // mulh
            3'b010: result = prod_su[63:32];  // mulhsu
            3'b011: result = prod_uu[63:32];  // mulhu
            3'b100: begin                     // div (com sinal)
                if (b == 32'd0)
                    result = 32'hFFFF_FFFF;
                else if ((a == 32'h8000_0000) && (b == 32'hFFFF_FFFF))
                    result = 32'h8000_0000;
                else
                    result = $unsigned(a_signed / b_signed);
            end
            3'b101: begin                     // divu (sem sinal)
                if (b == 32'd0)
                    result = 32'hFFFF_FFFF;
                else
                    result = a / b;
            end
            3'b110: begin                     // rem (com sinal)
                if (b == 32'd0)
                    result = a;
                else if ((a == 32'h8000_0000) && (b == 32'hFFFF_FFFF))
                    result = 32'd0;
                else
                    result = $unsigned(a_signed % b_signed);
            end
            3'b111: begin                     // remu (sem sinal)
                if (b == 32'd0)
                    result = a;
                else
                    result = a % b;
            end
            default: result = 32'd0;
        endcase
    end
endmodule
`default_nettype wire
