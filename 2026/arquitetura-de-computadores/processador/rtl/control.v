// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  control.v -- Unidade de controle principal (RV32I + extensão RV32M)
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module control (
    input  wire [31:0] instr,
    output reg         reg_write,
    output reg  [1:0]  asel,       // ASEL_RS1, ASEL_PC, ASEL_ZERO
    output reg         bsel,       // BSEL_RS2, BSEL_IMM
    output reg  [3:0]  alu_op,
    output reg  [2:0]  imm_sel,
    output reg         mem_read,
    output reg         mem_write,
    output reg  [1:0]  wb_sel,     // WB_ALU, WB_MEM, WB_PC4, WB_MULDIV (2'd3)
    output reg         branch,
    output reg         jal,
    output reg         jalr,
    output reg         is_ecall,
    output reg         is_ebreak,
    output reg         illegal
);
    localparam [1:0] WB_MULDIV = 2'd3;

    wire [6:0] opcode = instr[6:0];
    wire [2:0] funct3 = instr[14:12];
    wire [6:0] funct7 = instr[31:25];

    always @(*) begin
        // Valores padrão seguros (nenhuma escrita; instrução inválida por padrão).
        reg_write = 1'b0;
        asel      = `ASEL_RS1;
        bsel      = `BSEL_RS2;
        alu_op    = `ALU_ADD;
        imm_sel   = `IMM_I;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        wb_sel    = `WB_ALU;
        branch    = 1'b0;
        jal       = 1'b0;
        jalr      = 1'b0;
        is_ecall  = 1'b0;
        is_ebreak = 1'b0;
        illegal   = 1'b1;

        case (opcode)
            `OP_R: begin
                if (funct7 == 7'b0000000) begin
                    reg_write = 1'b1;
                    asel      = `ASEL_RS1;
                    bsel      = `BSEL_RS2;
                    wb_sel    = `WB_ALU;
                    illegal   = 1'b0;
                    case (funct3)
                        3'b000: alu_op = `ALU_ADD;
                        3'b001: alu_op = `ALU_SLL;
                        3'b010: alu_op = `ALU_SLT;
                        3'b011: alu_op = `ALU_SLTU;
                        3'b100: alu_op = `ALU_XOR;
                        3'b101: alu_op = `ALU_SRL;
                        3'b110: alu_op = `ALU_OR;
                        3'b111: alu_op = `ALU_AND;
                        default: illegal = 1'b1;
                    endcase
                end else if (funct7 == 7'b0100000) begin
                    if (funct3 == 3'b000) begin
                        reg_write = 1'b1;
                        asel      = `ASEL_RS1;
                        bsel      = `BSEL_RS2;
                        wb_sel    = `WB_ALU;
                        alu_op    = `ALU_SUB;
                        illegal   = 1'b0;
                    end else if (funct3 == 3'b101) begin
                        reg_write = 1'b1;
                        asel      = `ASEL_RS1;
                        bsel      = `BSEL_RS2;
                        wb_sel    = `WB_ALU;
                        alu_op    = `ALU_SRA;
                        illegal   = 1'b0;
                    end
                end else if (funct7 == 7'b0000001) begin
                    // Extensão RV32M: mul, mulh, mulhsu, mulhu, div, divu, rem, remu.
                    reg_write = 1'b1;
                    asel      = `ASEL_RS1;
                    bsel      = `BSEL_RS2;
                    wb_sel    = WB_MULDIV;
                    illegal   = 1'b0;
                end
            end

            `OP_IMM: begin
                case (funct3)
                    3'b000: begin // addi
                        reg_write = 1'b1; asel = `ASEL_RS1; bsel = `BSEL_IMM;
                        imm_sel = `IMM_I; wb_sel = `WB_ALU; alu_op = `ALU_ADD;
                        illegal = 1'b0;
                    end
                    3'b010: begin // slti
                        reg_write = 1'b1; asel = `ASEL_RS1; bsel = `BSEL_IMM;
                        imm_sel = `IMM_I; wb_sel = `WB_ALU; alu_op = `ALU_SLT;
                        illegal = 1'b0;
                    end
                    3'b011: begin // sltiu
                        reg_write = 1'b1; asel = `ASEL_RS1; bsel = `BSEL_IMM;
                        imm_sel = `IMM_I; wb_sel = `WB_ALU; alu_op = `ALU_SLTU;
                        illegal = 1'b0;
                    end
                    3'b100: begin // xori
                        reg_write = 1'b1; asel = `ASEL_RS1; bsel = `BSEL_IMM;
                        imm_sel = `IMM_I; wb_sel = `WB_ALU; alu_op = `ALU_XOR;
                        illegal = 1'b0;
                    end
                    3'b110: begin // ori
                        reg_write = 1'b1; asel = `ASEL_RS1; bsel = `BSEL_IMM;
                        imm_sel = `IMM_I; wb_sel = `WB_ALU; alu_op = `ALU_OR;
                        illegal = 1'b0;
                    end
                    3'b111: begin // andi
                        reg_write = 1'b1; asel = `ASEL_RS1; bsel = `BSEL_IMM;
                        imm_sel = `IMM_I; wb_sel = `WB_ALU; alu_op = `ALU_AND;
                        illegal = 1'b0;
                    end
                    3'b001: begin // slli
                        if (funct7 == 7'b0000000) begin
                            reg_write = 1'b1; asel = `ASEL_RS1; bsel = `BSEL_IMM;
                            imm_sel = `IMM_I; wb_sel = `WB_ALU; alu_op = `ALU_SLL;
                            illegal = 1'b0;
                        end
                    end
                    3'b101: begin // srli / srai
                        if (funct7 == 7'b0000000) begin
                            reg_write = 1'b1; asel = `ASEL_RS1; bsel = `BSEL_IMM;
                            imm_sel = `IMM_I; wb_sel = `WB_ALU; alu_op = `ALU_SRL;
                            illegal = 1'b0;
                        end else if (funct7 == 7'b0100000) begin
                            reg_write = 1'b1; asel = `ASEL_RS1; bsel = `BSEL_IMM;
                            imm_sel = `IMM_I; wb_sel = `WB_ALU; alu_op = `ALU_SRA;
                            illegal = 1'b0;
                        end
                    end
                    default: ;
                endcase
            end

            `OP_LOAD: begin
                case (funct3)
                    3'b000, 3'b001, 3'b010, 3'b100, 3'b101: begin
                        reg_write = 1'b1;
                        asel      = `ASEL_RS1;
                        bsel      = `BSEL_IMM;
                        alu_op    = `ALU_ADD;
                        imm_sel   = `IMM_I;
                        mem_read  = 1'b1;
                        wb_sel    = `WB_MEM;
                        illegal   = 1'b0;
                    end
                    default: ;
                endcase
            end

            `OP_STORE: begin
                case (funct3)
                    3'b000, 3'b001, 3'b010: begin
                        asel      = `ASEL_RS1;
                        bsel      = `BSEL_IMM;
                        alu_op    = `ALU_ADD;
                        imm_sel   = `IMM_S;
                        mem_write = 1'b1;
                        illegal   = 1'b0;
                    end
                    default: ;
                endcase
            end

            `OP_BRANCH: begin
                case (funct3)
                    3'b000, 3'b001, 3'b100, 3'b101, 3'b110, 3'b111: begin
                        imm_sel = `IMM_B;
                        branch  = 1'b1;
                        illegal = 1'b0;
                    end
                    default: ;
                endcase
            end

            `OP_LUI: begin
                reg_write = 1'b1;
                asel      = `ASEL_ZERO;
                bsel      = `BSEL_IMM;
                alu_op    = `ALU_ADD;
                imm_sel   = `IMM_U;
                wb_sel    = `WB_ALU;
                illegal   = 1'b0;
            end

            `OP_AUIPC: begin
                reg_write = 1'b1;
                asel      = `ASEL_PC;
                bsel      = `BSEL_IMM;
                alu_op    = `ALU_ADD;
                imm_sel   = `IMM_U;
                wb_sel    = `WB_ALU;
                illegal   = 1'b0;
            end

            `OP_JAL: begin
                reg_write = 1'b1;
                imm_sel   = `IMM_J;
                wb_sel    = `WB_PC4;
                jal       = 1'b1;
                illegal   = 1'b0;
            end

            `OP_JALR: begin
                if (funct3 == 3'b000) begin
                    reg_write = 1'b1;
                    asel      = `ASEL_RS1;
                    bsel      = `BSEL_IMM;
                    alu_op    = `ALU_ADD;
                    imm_sel   = `IMM_I;
                    wb_sel    = `WB_PC4;
                    jalr      = 1'b1;
                    illegal   = 1'b0;
                end
            end

            `OP_FENCE: begin
                if (funct3 == 3'b000) begin
                    // NOP em processador de ciclo único.
                    illegal = 1'b0;
                end
            end

            `OP_SYSTEM: begin
                if (instr == `INSTR_ECALL) begin
                    is_ecall = 1'b1;
                    illegal  = 1'b0;
                end else if (instr == `INSTR_EBREAK) begin
                    is_ebreak = 1'b1;
                    illegal   = 1'b0;
                end
            end

            default: ;
        endcase
    end
endmodule
`default_nettype wire
