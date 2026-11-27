`timescale 1ns/1ps
// Original 8-bit signed multiply-accumulate processing element.
module mac_pe (
    input  wire               clk,
    input  wire               rst_n,
    input  wire               clear,
    input  wire               en,
    input  wire signed [7:0]  a_in,
    input  wire signed [7:0]  b_in,
    output reg  signed [7:0]  a_out,
    output reg  signed [7:0]  b_out,
    output reg  signed [31:0] acc
);
    wire signed [15:0] product = $signed(a_in) * $signed(b_in);
    wire signed [31:0] product_ext = {{16{product[15]}}, product};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_out <= 8'sd0;
            b_out <= 8'sd0;
            acc   <= 32'sd0;
        end else if (clear) begin
            a_out <= 8'sd0;
            b_out <= 8'sd0;
            acc   <= 32'sd0;
        end else if (en) begin
            a_out <= a_in;
            b_out <= b_in;
            acc   <= acc + product_ext;
        end
    end
endmodule
