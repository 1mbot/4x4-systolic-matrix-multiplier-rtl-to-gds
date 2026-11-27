`timescale 1ns/1ps
// 4x4 weight-stationary-free, output-stationary systolic MAC mesh.
// Feed A row i at cycle k+i and B column j at cycle k+j for reduction index k.
module systolic_array_4x4 (
    input wire clk, input wire rst_n, input wire clear, input wire en,
    input wire signed [7:0] a0, a1, a2, a3,
    input wire signed [7:0] b0, b1, b2, b3,
    output wire signed [31:0] c00, c01, c02, c03,
    output wire signed [31:0] c10, c11, c12, c13,
    output wire signed [31:0] c20, c21, c22, c23,
    output wire signed [31:0] c30, c31, c32, c33
);
    wire signed [7:0] a [0:3][0:4];
    wire signed [7:0] b [0:4][0:3];
    wire signed [31:0] acc [0:3][0:3];

    assign a[0][0]=a0; assign a[1][0]=a1; assign a[2][0]=a2; assign a[3][0]=a3;
    assign b[0][0]=b0; assign b[0][1]=b1; assign b[0][2]=b2; assign b[0][3]=b3;

    genvar r,c;
    generate
      for (r=0; r<4; r=r+1) begin: ROWS
        for (c=0; c<4; c=c+1) begin: COLS
          mac_pe u_pe (
            .clk(clk), .rst_n(rst_n), .clear(clear), .en(en),
            .a_in(a[r][c]), .b_in(b[r][c]),
            .a_out(a[r][c+1]), .b_out(b[r+1][c]), .acc(acc[r][c])
          );
        end
      end
    endgenerate

    assign c00=acc[0][0]; assign c01=acc[0][1]; assign c02=acc[0][2]; assign c03=acc[0][3];
    assign c10=acc[1][0]; assign c11=acc[1][1]; assign c12=acc[1][2]; assign c13=acc[1][3];
    assign c20=acc[2][0]; assign c21=acc[2][1]; assign c22=acc[2][2]; assign c23=acc[2][3];
    assign c30=acc[3][0]; assign c31=acc[3][1]; assign c32=acc[3][2]; assign c33=acc[3][3];
endmodule
