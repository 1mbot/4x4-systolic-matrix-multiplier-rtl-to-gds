`timescale 1ns/1ps
// Presents A rows and B columns with the injection skew required by the mesh.
// cycle_count is the global array cycle (0..9).
module input_skew (
 input wire [3:0] cycle_count,
 input wire signed [7:0] a00,a01,a02,a03,a10,a11,a12,a13,
 input wire signed [7:0] a20,a21,a22,a23,a30,a31,a32,a33,
 input wire signed [7:0] b00,b01,b02,b03,b10,b11,b12,b13,
 input wire signed [7:0] b20,b21,b22,b23,b30,b31,b32,b33,
 output reg signed [7:0] a0,a1,a2,a3,b0,b1,b2,b3
);
 always @* begin
  a0=0; a1=0; a2=0; a3=0; b0=0; b1=0; b2=0; b3=0;
  case (cycle_count)
   0: begin a0=a00; b0=b00; end
   1: begin a0=a01; a1=a10; b0=b10; b1=b01; end
   2: begin a0=a02; a1=a11; a2=a20; b0=b20; b1=b11; b2=b02; end
   3: begin a0=a03; a1=a12; a2=a21; a3=a30; b0=b30; b1=b21; b2=b12; b3=b03; end
   4: begin a1=a13; a2=a22; a3=a31; b1=b31; b2=b22; b3=b13; end
   5: begin a2=a23; a3=a32; b2=b32; b3=b23; end
   6: begin a3=a33; b3=b33; end
   default: begin end
  endcase
 end
endmodule
