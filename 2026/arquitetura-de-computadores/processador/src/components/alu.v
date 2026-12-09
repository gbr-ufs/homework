module alu (
    input  logic [31:0] a,
    b,
    input  logic [ 4:0] alucontrol,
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
  assign isAddSub = ~alucontrol[4] & ~alucontrol[3] & ((~alucontrol[2] & ~alucontrol[1]) | (~alucontrol[1] & alucontrol[0]));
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
      5'b00000: result = sum;                     // Addition.
      5'b00001: result = sum;                     // Subtraction.
      5'b00010: result = a & b;                   // Bitwise AND.
      5'b00011: result = a | b;                   // Bitwise OR.
      5'b00100: result = a << b[4:0];             // Shift left.
      5'b00101: result = {31'b0, slt};            // Set on Less Than.
      5'b00110: result = a >> b[4:0];             // Shift right logical.
      5'b00111: result = a * b;                   // Multiplication.
      5'b01000: result = a ^ b;                   // Bitwise XOR.
      5'b01001: result = {31'b0, a < b};          // Set on Less Than Unsigned.
      5'b01010: result = $signed(a) >>> b[4:0];   // Shift right arithmetic.
      5'b01011: result = b;                       // Pass B (lui).
      5'b01100: result = mulh;                    // Multiplication high (signed x signed).
      5'b01101: result = mulhsu;                  // Multiplication high (signed x unsigned).
      5'b01110: result = mulhu;                   // Multiplication high (unsigned x unsigned).
      5'b01111: begin                             // Signed division.
        if (b == 32'b0) result = 32'hFFFF_FFFF;
        else if (a == 32'h8000_0000 && b == 32'hFFFF_FFFF) result = 32'h8000_0000;
        else result = $signed(a) / $signed(b);
      end
      5'b10000: begin                             // Unsigned division.
        if (b == 32'b0) result = 32'hFFFF_FFFF;
        else result = a / b;
      end
      5'b10001: begin                             // Signed remainder.
        if (b == 32'b0) result = a;
        else if (a == 32'h8000_0000 && b == 32'hFFFF_FFFF) result = 32'b0;
        else result = $signed(a) % $signed(b);
      end
      5'b10010: begin                             // Unsigned remainder.
        if (b == 32'b0) result = a;
        else result = a % b;
      end
      default:  result = 32'bx;                   // Don't care.
    endcase

  assign zero = (result == 32'b0);
endmodule
