module loadext (
    input  logic [31:0] readdata,
    input  logic [ 1:0] byte_offset,
    input  logic [ 2:0] funct3,
    output logic [31:0] loaddata
);
  logic [ 7:0] selected_byte;
  logic [15:0] selected_half;

  always_comb
    case (byte_offset)
      2'b00: selected_byte = readdata[7:0];
      2'b01: selected_byte = readdata[15:8];
      2'b10: selected_byte = readdata[23:16];
      2'b11: selected_byte = readdata[31:24];
    endcase

  assign selected_half = byte_offset[1] ? readdata[31:16] : readdata[15:0];

  always_comb
    case (funct3)
      3'b000:  loaddata = {{24{selected_byte[7]}}, selected_byte};   // lb
      3'b001:  loaddata = {{16{selected_half[15]}}, selected_half};  // lh
      3'b010:  loaddata = readdata;                                  // lw
      3'b100:  loaddata = {24'b0, selected_byte};                    // lbu
      3'b101:  loaddata = {16'b0, selected_half};                    // lhu
      default: loaddata = readdata;
    endcase
endmodule
