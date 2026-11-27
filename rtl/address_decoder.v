`timescale 1ns/1ps
// Decode the educational memory-mapped bus address space.
module address_decoder(
 input wire req, input wire we, input wire [11:0] addr, input wire [31:0] wdata,
 output wire a_we, output wire b_we, output wire start,
 output wire a_sel, output wire b_sel, output wire c_sel, output wire status_sel
);
 assign a_we = req && we && (addr < 12'h040) && (addr[1:0]==2'b00);
 assign b_we = req && we && (addr >= 12'h040) && (addr < 12'h080) && (addr[1:0]==2'b00);
 assign start = req && we && (addr==12'h080) && wdata[0];
 assign a_sel = (addr < 12'h040) && (addr[1:0]==2'b00);
 assign b_sel = (addr >= 12'h040) && (addr < 12'h080) && (addr[1:0]==2'b00);
 assign status_sel = (addr==12'h084);
 assign c_sel = (addr >= 12'h100) && (addr < 12'h140) && (addr[1:0]==2'b00);
endmodule
