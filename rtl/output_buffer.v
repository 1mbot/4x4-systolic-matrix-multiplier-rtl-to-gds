`timescale 1ns/1ps
// Captures all 16 PE accumulators when the controller asserts capture.
module output_buffer (
 input wire clk, input wire rst_n, input wire capture,
 input wire signed [31:0] c00,c01,c02,c03,c10,c11,c12,c13,
 input wire signed [31:0] c20,c21,c22,c23,c30,c31,c32,c33,
 input wire [3:0] raddr, output reg signed [31:0] rdata
);
 reg signed [31:0] mem [0:15];
 always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
   mem[0]<=0; mem[1]<=0; mem[2]<=0; mem[3]<=0; mem[4]<=0; mem[5]<=0; mem[6]<=0; mem[7]<=0;
   mem[8]<=0; mem[9]<=0; mem[10]<=0; mem[11]<=0; mem[12]<=0; mem[13]<=0; mem[14]<=0; mem[15]<=0;
  end else if (capture) begin
   mem[0]<=c00; mem[1]<=c01; mem[2]<=c02; mem[3]<=c03;
   mem[4]<=c10; mem[5]<=c11; mem[6]<=c12; mem[7]<=c13;
   mem[8]<=c20; mem[9]<=c21; mem[10]<=c22; mem[11]<=c23;
   mem[12]<=c30; mem[13]<=c31; mem[14]<=c32; mem[15]<=c33;
  end
 end
 always @* rdata=mem[raddr];
endmodule
