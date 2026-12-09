module aludec (
    input logic opb5,
    input logic [2:0] funct3,
    input logic funct7b5,
    input logic funct7b0,
    input logic [1:0] ALUOp,
    output logic [4:0] ALUControl
);
  logic RtypeSub;

  assign RtypeSub = funct7b5 & opb5;  // TRUE for R-type subtract

  always_comb
    case (ALUOp)
      2'b00: ALUControl = 5'b00000;  // Addition.
      2'b01:
      case (funct3)  // Branches.
        3'b100:  ALUControl = 5'b00101;  // blt (slt)
        3'b101:  ALUControl = 5'b00101;  // bge (slt)
        3'b110:  ALUControl = 5'b01001;  // bltu (sltu)
        3'b111:  ALUControl = 5'b01001;  // bgeu (sltu)
        default: ALUControl = 5'b00001;  // beq, bne (sub)
      endcase
      2'b10:
      case (funct3)  // R-type or I-type ALU.
        3'b000:
        if (opb5 & funct7b0) ALUControl = 5'b00111;  // mul
        else if (RtypeSub) ALUControl = 5'b00001;  // sub
        else ALUControl = 5'b00000;  // add, addi
        3'b001:
        if (opb5 & funct7b0) ALUControl = 5'b01100;  // mulh
        else ALUControl = 5'b00100;  // sll, slli
        3'b010:
        if (opb5 & funct7b0) ALUControl = 5'b01101;  // mulhsu
        else ALUControl = 5'b00101;  // slt, slti
        3'b011:
        if (opb5 & funct7b0) ALUControl = 5'b01110;  // mulhu
        else ALUControl = 5'b01001;  // sltu, sltiu
        3'b100:
        if (opb5 & funct7b0) ALUControl = 5'b01111;  // div
        else ALUControl = 5'b01000;  // xor, xori
        3'b101:
        if (opb5 & funct7b0) ALUControl = 5'b10000;  // divu
        else if (funct7b5) ALUControl = 5'b01010;  // sra, srai
        else ALUControl = 5'b00110;  // srl, srli
        3'b110:
        if (opb5 & funct7b0) ALUControl = 5'b10001;  // rem
        else ALUControl = 5'b00011;  // or, ori
        3'b111:
        if (opb5 & funct7b0) ALUControl = 5'b10010;  // remu
        else ALUControl = 5'b00010;  // and, andi
        default: ALUControl = 5'bxxxxx;  // Don't care.
      endcase
      2'b11: ALUControl = 5'b01011;  // Pass B (lui).
      default: ALUControl = 5'bxxxxx;  // Don't care.
    endcase
endmodule
