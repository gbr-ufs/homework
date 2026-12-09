module alu (
    input  logic [31:0] a,
    b,
    input  logic [ 3:0] alucontrol,
    output logic [31:0] result,
    output logic        zero
);
  // Conditional invert of B.
  logic [31:0] condinvb;
  logic [31:0] sum;
  logic v;
  logic isAddSub;
  logic slt;
  logic signed [63:0] mul_ss;
  logic [31:0] mulh;
  logic signed [63:0] mul_su;
  logic [31:0] mulhsu;
  logic [63:0] mul_uu;
  logic [31:0] mulhu;

  // Invert b when alucontrol[0] is 1 (one's complement for sub/slt).
  assign condinvb = alucontrol[0] ? ~b : b;
  // Add alucontrol[0] as carry-in to complete two's complement on subtraction (a + ~b + 1 = a - b).
  assign sum = a + condinvb + alucontrol[0];
  // Overflow detection only for signed arithmetic operations (add, sub, slt).
  assign isAddSub = ~alucontrol[3] & ((~alucontrol[2] & ~alucontrol[1]) | (~alucontrol[1] & alucontrol[0]));
  // Overflow flag.
  assign v = ~(alucontrol[0] ^ a[31] ^ b[31]) & (a[31] ^ sum[31]) & isAddSub;
  // Set on Less Than. The "^" is used to handle potential overflows.
  assign slt = sum[31] ^ v;
  // 64-bit signed x signed multiplication (upper 32 bits for mulh).
  assign mul_ss = $signed({{32{a[31]}}, a}) * $signed({{32{b[31]}}, b});
  assign mulh = mul_ss[63:32];
  // 64-bit signed x unsigned multiplication (upper 32 bits for mulhsu).
  assign mul_su = $signed({{32{a[31]}}, a}) * $signed({32'b0, b});
  assign mulhsu = mul_su[63:32];
  // 64-bit unsigned x unsigned multiplication (upper 32 bits for mulhu).
  assign mul_uu = {32'b0, a} * {32'b0, b};
  assign mulhu = mul_uu[63:32];

  always_comb
    case (alucontrol)
      4'b0000: result = sum;           // Addition.
      4'b0001: result = sum;           // Subtraction.
      4'b0010: result = a & b;         // Bitwise AND.
      4'b0011: result = a | b;         // Bitwise OR.
      4'b0100: result = a << b[4:0];   // Shift left.
      4'b0101: result = {31'b0, slt};  // Set on Less Than.
      4'b0110: result = a >> b[4:0];   // Shift right logical.
      4'b0111: result = a * b;         // Multiplication.
      4'b1000: result = a ^ b;         // Bitwise XOR.
      4'b1001: result = {31'b0, a < b};         // Set on Less Than Unsigned.
      4'b1010: result = $signed(a) >>> b[4:0];  // Shift right arithmetic.
      4'b1011: result = b;                      // Pass B (lui).
      4'b1100: result = mulh;                   // Multiplication high (signed x signed).
      4'b1101: result = mulhsu;                 // Multiplication high (signed x unsigned).
      4'b1110: result = mulhu;                  // Multiplication high (unsigned x unsigned).
      4'b1111: begin                            // Signed division.
        if (b == 32'b0) result = 32'hFFFF_FFFF;
        else if (a == 32'h8000_0000 && b == 32'hFFFF_FFFF) result = 32'h8000_0000;
        else result = $signed(a) / $signed(b);
      end
      default: result = 32'bx;                  // Don't care.
    endcase

  assign zero = (result == 32'b0);
endmodule
