module maindec (
    input logic [6:0] op,
    output logic [1:0] ResultSrc,
    output logic MemWrite,
    output logic Branch,
    ALUSrc,
    output logic RegWrite,
    output logic [1:0] Jump,
    output logic [2:0] ImmSrc,
    output logic [1:0] ALUOp
);
  logic [12:0] controls;

  assign {RegWrite, ImmSrc, ALUSrc, MemWrite, ResultSrc, Branch, ALUOp, Jump} = controls;

  always_comb
    case (op)
      7'b0000011: controls = 13'b1_000_1_0_01_0_00_00;  // load
      7'b0100011: controls = 13'b0_001_1_1_00_0_00_00;  // store
      7'b0110011: controls = 13'b1_xxx_0_0_00_0_10_00;  // R-type
      7'b1100011: controls = 13'b0_010_0_0_00_1_01_00;  // branch
      7'b0010011: controls = 13'b1_000_1_0_00_0_10_00;  // I-type ALU
      7'b1101111: controls = 13'b1_011_0_0_10_0_00_01;  // jal
      7'b1100111: controls = 13'b1_000_1_0_10_0_00_10;  // jalr
      7'b0110111: controls = 13'b1_100_1_0_00_0_11_00;  // lui
      7'b0010111: controls = 13'b1_100_x_0_11_0_xx_00;  // auipc
      7'b0001111: controls = 13'b0_000_0_0_00_0_00_00;  // fence (nop em ciclo único)
      7'b1110011: controls = 13'b0_000_0_0_00_0_00_00;  // system (ecall, ebreak)
      default:    controls = 13'bx_xxx_x_x_xx_x_xx_xx;  // Don't care.
    endcase
endmodule
