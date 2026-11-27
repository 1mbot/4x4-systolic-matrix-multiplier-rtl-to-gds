`timescale 1ns/1ps
// Memory-mapped 4x4 signed INT8 matrix multiplier.
// A: 0x000..0x03c, B: 0x040..0x07c, START: 0x080, STATUS: 0x084,
// C: 0x100..0x13c. Each matrix element occupies one 32-bit bus word;
// the signed 8-bit value is in wdata[7:0]. Reads sign-extend input values.
module systolic_accelerator (
 input wire clk, input wire rst_n,
 input wire req, input wire we, input wire [11:0] addr,
 input wire [31:0] wdata, output reg [31:0] rdata,
 output wire busy, output wire done
);
 wire a_we,b_we,start,a_sel,b_sel,c_sel,status_sel;
 address_decoder u_decode(.req(req),.we(we),.addr(addr),.wdata(wdata),
  .a_we(a_we),.b_we(b_we),.start(start),.a_sel(a_sel),.b_sel(b_sel),.c_sel(c_sel),.status_sel(status_sel));
 wire clear, active, capture; wire [3:0] cycle_count;
 wire signed [7:0] a0,a1,a2,a3,b0,b1,b2,b3;
 wire signed [31:0] c00,c01,c02,c03,c10,c11,c12,c13,c20,c21,c22,c23,c30,c31,c32,c33;
 wire signed [31:0] result_data;
 reg signed [7:0] amat [0:15];
 reg signed [7:0] bmat [0:15];
 always @(posedge clk) begin
  if (a_we) amat[addr[5:2]] <= wdata[7:0];
  if (b_we) bmat[addr[5:2]] <= wdata[7:0];
 end
 input_skew u_skew(.cycle_count(cycle_count),
  .a00(amat[0]),.a01(amat[1]),.a02(amat[2]),.a03(amat[3]),.a10(amat[4]),.a11(amat[5]),.a12(amat[6]),.a13(amat[7]),
  .a20(amat[8]),.a21(amat[9]),.a22(amat[10]),.a23(amat[11]),.a30(amat[12]),.a31(amat[13]),.a32(amat[14]),.a33(amat[15]),
  .b00(bmat[0]),.b01(bmat[1]),.b02(bmat[2]),.b03(bmat[3]),.b10(bmat[4]),.b11(bmat[5]),.b12(bmat[6]),.b13(bmat[7]),
  .b20(bmat[8]),.b21(bmat[9]),.b22(bmat[10]),.b23(bmat[11]),.b30(bmat[12]),.b31(bmat[13]),.b32(bmat[14]),.b33(bmat[15]),
  .a0(a0),.a1(a1),.a2(a2),.a3(a3),.b0(b0),.b1(b1),.b2(b2),.b3(b3));
 systolic_controller u_ctrl(.clk(clk),.rst_n(rst_n),.start(start),.clear(clear),.active(active),.done(done),.capture(capture),.cycle_count(cycle_count));
 assign busy=active;
 systolic_array_4x4 u_array(.clk(clk),.rst_n(rst_n),.clear(clear),.en(active),
  .a0(a0),.a1(a1),.a2(a2),.a3(a3),.b0(b0),.b1(b1),.b2(b2),.b3(b3),
  .c00(c00),.c01(c01),.c02(c02),.c03(c03),.c10(c10),.c11(c11),.c12(c12),.c13(c13),
  .c20(c20),.c21(c21),.c22(c22),.c23(c23),.c30(c30),.c31(c31),.c32(c32),.c33(c33));
 output_buffer u_out(.clk(clk),.rst_n(rst_n),.capture(capture),
  .c00(c00),.c01(c01),.c02(c02),.c03(c03),.c10(c10),.c11(c11),.c12(c12),.c13(c13),
  .c20(c20),.c21(c21),.c22(c22),.c23(c23),.c30(c30),.c31(c31),.c32(c32),.c33(c33),
  .raddr(addr[5:2]),.rdata(result_data));
 always @* begin
  rdata=32'd0;
  if (status_sel) rdata={30'd0,done,busy};
  else if (c_sel) rdata=result_data;
  else if (a_sel) rdata={{24{amat[addr[5:2]][7]}},amat[addr[5:2]]};
  else if (b_sel) rdata={{24{bmat[addr[5:2]][7]}},bmat[addr[5:2]]};
 end
endmodule
