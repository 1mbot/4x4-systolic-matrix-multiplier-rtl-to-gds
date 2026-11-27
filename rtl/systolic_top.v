`timescale 1ns/1ps
// Integration wrapper. Operand lanes are already skewed by the source/feeder.
module systolic_top (
    input wire clk, input wire rst_n, input wire start,
    input wire signed [7:0] a0,a1,a2,a3, b0,b1,b2,b3,
    output wire active, output wire done,
    output wire signed [31:0] c00,c01,c02,c03,c10,c11,c12,c13,
    output wire signed [31:0] c20,c21,c22,c23,c30,c31,c32,c33
);
    wire clear;
    systolic_controller u_ctrl(.clk(clk),.rst_n(rst_n),.start(start),.clear(clear),.active(active),.done(done));
    systolic_array_4x4 u_array(
      .clk(clk),.rst_n(rst_n),.clear(clear),.en(active),
      .a0(a0),.a1(a1),.a2(a2),.a3(a3),.b0(b0),.b1(b1),.b2(b2),.b3(b3),
      .c00(c00),.c01(c01),.c02(c02),.c03(c03),.c10(c10),.c11(c11),.c12(c12),.c13(c13),
      .c20(c20),.c21(c21),.c22(c22),.c23(c23),.c30(c30),.c31(c31),.c32(c32),.c33(c33));
endmodule
