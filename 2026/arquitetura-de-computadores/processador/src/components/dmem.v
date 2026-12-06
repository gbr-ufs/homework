module dmem (
    input  logic        clk,
    we,
    input  logic [ 2:0] funct3,
    input  logic [31:0] a,
    wd,
    output logic [31:0] rd
);
  logic [31:0] RAM[63:0];

  initial $readmemh("src/tests/matrix_multiply_data.txt", RAM);

  assign rd = RAM[a[31:2]];  // Word aligned.

  always_ff @(posedge clk)
    if (we) begin
      case (funct3)
        3'b000:  // sb
        case (a[1:0])
          2'b00: RAM[a[31:2]] <= {RAM[a[31:2]][31:8], wd[7:0]};
          2'b01: RAM[a[31:2]] <= {RAM[a[31:2]][31:16], wd[7:0], RAM[a[31:2]][7:0]};
          2'b10: RAM[a[31:2]] <= {RAM[a[31:2]][31:24], wd[7:0], RAM[a[31:2]][15:0]};
          2'b11: RAM[a[31:2]] <= {wd[7:0], RAM[a[31:2]][23:0]};
        endcase
        3'b001:  // sh
        case (a[1])
          1'b0: RAM[a[31:2]] <= {RAM[a[31:2]][31:16], wd[15:0]};
          1'b1: RAM[a[31:2]] <= {wd[15:0], RAM[a[31:2]][15:0]};
        endcase
        3'b010:  // sw
        RAM[a[31:2]] <= wd;
        default: RAM[a[31:2]] <= wd;
      endcase
    end
endmodule
