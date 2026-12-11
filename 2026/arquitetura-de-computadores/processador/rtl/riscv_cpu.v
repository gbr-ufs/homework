// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  riscv_cpu.v -- Topo estrutural do processador RV32IM de ciclo único
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
`timescale 1ns/1ps

module riscv_cpu (
    input  wire        clk,
    input  wire        rst,
    output wire        halt_ecall,
    output wire        halt_ebreak,
    output wire        illegal,
    output wire        fault,
    output wire [31:0] dbg_pc,
    output wire [31:0] dbg_instr
);
    localparam [1:0] WB_MULDIV = 2'd3;

    // ---- Sinais do caminho de dados ----------------------------------------
    wire [31:0] pc;
    wire [31:0] next_pc_val;
    wire [31:0] pc_plus4;
    wire [31:0] instr;
    wire [31:0] imm;
    wire [31:0] rd1;
    wire [31:0] rd2;
    wire [31:0] alu_result;
    wire [31:0] muldiv_result;
    wire [31:0] dmem_rdata;
    wire [31:0] dmem_wdata;
    wire [31:0] load_data;
    wire [3:0]  dmem_be;

    reg  [31:0] alu_a;
    wire [31:0] alu_b;
    reg  [31:0] wb_data;

    // ---- Campos da instrução -----------------------------------------------
    wire [4:0] rs1    = instr[19:15];
    wire [4:0] rs2    = instr[24:20];
    wire [4:0] rd     = instr[11:7];
    wire [2:0] funct3 = instr[14:12];

    // ---- Sinais de controle e exceções -------------------------------------
    wire       reg_write;
    wire [1:0] asel;
    wire       bsel;
    wire [3:0] alu_op;
    wire [2:0] imm_sel;
    wire       mem_read;
    wire       mem_write;
    wire [1:0] wb_sel;
    wire       branch;
    wire       jal;
    wire       jalr;
    wire       is_ecall;
    wire       is_ebreak;
    wire       ctrl_illegal;

    wire       take;
    wire       imem_fault;
    wire       lsu_fault;
    wire       lsu_dmem_we;

    wire       lsu_mem_read;
    wire       lsu_mem_write;
    wire       block;
    wire       rf_we;
    wire       pc_en;
    wire       dmem_we_en;

    // ---- Bloqueio de escritas em caso de instrução ilegal ou falha ---------
    assign lsu_mem_read  = mem_read  & ~imem_fault & ~ctrl_illegal;
    assign lsu_mem_write = mem_write & ~imem_fault & ~ctrl_illegal;

    assign illegal     = ctrl_illegal & ~imem_fault;
    assign fault       = imem_fault | lsu_fault;
    assign halt_ecall  = is_ecall  & ~imem_fault;
    assign halt_ebreak = is_ebreak & ~imem_fault;

    assign block      = illegal | fault;
    assign rf_we      = reg_write & ~block;
    assign pc_en      = ~block;
    assign dmem_we_en = lsu_dmem_we & ~block;

    assign dbg_pc    = pc;
    assign dbg_instr = instr;

    // ---- Muxes da ALU e de write-back --------------------------------------
    always @(*) begin
        case (asel)
            `ASEL_RS1:  alu_a = rd1;
            `ASEL_PC:   alu_a = pc;
            `ASEL_ZERO: alu_a = 32'd0;
            default:    alu_a = 32'd0;
        endcase
    end

    assign alu_b = (bsel == `BSEL_IMM) ? imm : rd2;

    always @(*) begin
        case (wb_sel)
            `WB_ALU:   wb_data = alu_result;
            `WB_MEM:   wb_data = load_data;
            `WB_PC4:   wb_data = pc_plus4;
            WB_MULDIV: wb_data = muldiv_result;
            default:   wb_data = alu_result;
        endcase
    end

    // ---- Instanciação estrutural dos módulos (nomes obrigatórios) ----------
    pc_reg u_pc (
        .clk     (clk),
        .rst     (rst),
        .en      (pc_en),
        .next_pc (next_pc_val),
        .pc      (pc)
    );

    imem u_imem (
        .addr  (pc),
        .instr (instr),
        .fault (imem_fault)
    );

    control u_control (
        .instr     (instr),
        .reg_write (reg_write),
        .asel      (asel),
        .bsel      (bsel),
        .alu_op    (alu_op),
        .imm_sel   (imm_sel),
        .mem_read  (mem_read),
        .mem_write (mem_write),
        .wb_sel    (wb_sel),
        .branch    (branch),
        .jal       (jal),
        .jalr      (jalr),
        .is_ecall  (is_ecall),
        .is_ebreak (is_ebreak),
        .illegal   (ctrl_illegal)
    );

    immgen u_immgen (
        .instr   (instr),
        .imm_sel (imm_sel),
        .imm     (imm)
    );

    regfile u_regfile (
        .clk (clk),
        .rst (rst),
        .we  (rf_we),
        .rs1 (rs1),
        .rs2 (rs2),
        .rd  (rd),
        .wd  (wb_data),
        .rd1 (rd1),
        .rd2 (rd2)
    );

    alu u_alu (
        .a      (alu_a),
        .b      (alu_b),
        .alu_op (alu_op),
        .result (alu_result)
    );

    muldiv u_muldiv (
        .a      (rd1),
        .b      (rd2),
        .funct3 (funct3),
        .result (muldiv_result)
    );

    branch_unit u_branch (
        .a      (rd1),
        .b      (rd2),
        .funct3 (funct3),
        .take   (take)
    );

    next_pc u_next (
        .pc         (pc),
        .imm        (imm),
        .alu_result (alu_result),
        .branch     (branch),
        .take       (take),
        .jal        (jal),
        .jalr       (jalr),
        .pc_plus4   (pc_plus4),
        .next_pc    (next_pc_val)
    );

    lsu u_lsu (
        .addr       (alu_result),
        .store_data (rd2),
        .funct3     (funct3),
        .mem_read   (lsu_mem_read),
        .mem_write  (lsu_mem_write),
        .dmem_rdata (dmem_rdata),
        .dmem_we    (lsu_dmem_we),
        .dmem_be    (dmem_be),
        .dmem_wdata (dmem_wdata),
        .load_data  (load_data),
        .fault      (lsu_fault)
    );

    dmem u_dmem (
        .clk   (clk),
        .we    (dmem_we_en),
        .be    (dmem_be),
        .addr  (alu_result),
        .wdata (dmem_wdata),
        .rdata (dmem_rdata)
    );
endmodule
`default_nettype wire
