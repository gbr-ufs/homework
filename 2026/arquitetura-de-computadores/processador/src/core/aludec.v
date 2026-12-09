module aludec (
    input logic opb5,
    input logic [2:0] funct3,
    input logic funct7b5,
    input logic funct7b0,
    input logic [1:0] ALUOp,
    output logic [3:0] ALUControl
);
  logic RtypeSub;

  assign RtypeSub = funct7b5 & opb5;  // TRUE for R-type subtract

  always_comb
    case (ALUOp)
      2'b00: ALUControl = 4'b0000;  // Addition.
      2'b01:
      case (funct3)  // Branches.
        3'b100:  ALUControl = 4'b0101;  // blt (slt)
        3'b101:  ALUControl = 4'b0101;  // bge (slt)
        3'b110:  ALUControl = 4'b1001;  // bltu (sltu)
        3'b111:  ALUControl = 4'b1001;  // bgeu (sltu)
        default: ALUControl = 4'b0001;  // beq, bne (sub)
      endcase
      2'b10:
      case (funct3)  // R-type or I-type ALU.
        3'b000:
        if (opb5 & funct7b0) ALUControl = 4'b0111;  // mul
        else if (RtypeSub) ALUControl = 4'b0001;  // sub
        else ALUControl = 4'b0000;  // add, addi
        3'b001:
        if (opb5 & funct7b0) ALUControl = 4'b1100;  // mulh
        else ALUControl = 4'b0100;  // sll, slli
        3'b010:
        if (opb5 & funct7b0) ALUControl = 4'b1101;  // mulhsu
        else ALUControl = 4'b0101;  // slt, slti
        3'b011:
        if (opb5 & funct7b0) ALUControl = 4'b1110;  // mulhu
        else ALUControl = 4'b1001;  // sltu, sltiu
        3'b100:
        if (opb5 & funct7b0) ALUControl = 4'b1111;  // div
        else ALUControl = 4'b1000;  // xor, xori
        3'b101:
        if (funct7b5) ALUControl = 4'b1010;  // sra, srai
        else ALUControl = 4'b0110;  // srl, srli
        3'b110: ALUControl = 4'b0011;  // or, ori
        3'b111: ALUControl = 4'b0010;  // and, andi
        default: ALUControl = 4'bxxxx;  // Don't care.
      endcase
      2'b11: ALUControl = 4'b1011;  // Pass B (lui).
      default: ALUControl = 4'bxxxx;  // Don't care.
    endcase
endmodule
