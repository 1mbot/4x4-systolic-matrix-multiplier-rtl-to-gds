`timescale 1ns/1ps
module tb_systolic_array_4x4;
  reg clk=0, rst_n=0, clear=0, en=0;
  reg signed [7:0] a0,a1,a2,a3,b0,b1,b2,b3;
  wire signed [31:0] c00,c01,c02,c03,c10,c11,c12,c13,c20,c21,c22,c23,c30,c31,c32,c33;
  integer k;
  systolic_array_4x4 dut(.*);
  always #5 clk=~clk;
  task drive_cycle(input integer t);
    begin
      // A = [[1,2,3,4], [5,6,7,8], [1,0,1,0], [-1,2,-3,4]]
      // B = [[1,0,2,1], [0,1,1,2], [2,1,0,1], [1,2,1,0]]
      a0=(t>=0 && t<4)?t+1:0;
      a1=(t>=1 && t<5)?t+4:0;
      a2=(t>=2 && t<6)?(((t-2)%2)==0?1:0):0;
      a3=(t>=3 && t<7)?((t-3)==0?-1:((t-3)==1?2:((t-3)==2?-3:4))):0;
      b0=(t>=0 && t<4)?((t==2)?2:((t==3)?1:((t==0)?1:0))):0;
      b1=(t>=1 && t<5)?((t==1)?0:((t==2)?1:((t==3)?1:2))):0;
      b2=(t>=2 && t<6)?((t==2)?2:((t==3)?1:((t==4)?0:1))):0;
      b3=(t>=3 && t<7)?((t==3)?1:((t==4)?2:((t==5)?1:0))):0;
    end
  endtask
  initial begin
    a0=0;a1=0;a2=0;a3=0;b0=0;b1=0;b2=0;b3=0;
    repeat(2) @(posedge clk); rst_n<=1; clear<=1; en<=1;
    @(posedge clk); clear<=0;
    for(k=0;k<10;k=k+1) begin @(negedge clk); drive_cycle(k); @(posedge clk); end
    #1;
    $display("C =");
    $display("%0d %0d %0d %0d",c00,c01,c02,c03);
    $display("%0d %0d %0d %0d",c10,c11,c12,c13);
    $display("%0d %0d %0d %0d",c20,c21,c22,c23);
    $display("%0d %0d %0d %0d",c30,c31,c32,c33);
    if(c00!==11 || c01!==13 || c02!==8 || c03!==8 ||
       c10!==27 || c11!==29 || c12!==24 || c13!==24 ||
       c20!==3 || c21!==1 || c22!==2 || c23!==2 ||
       c30!==-3 || c31!==7 || c32!==4 || c33!==0) begin
       $display("TEST FAILED"); $finish;
    end
    $display("TEST PASSED"); $finish;
  end
endmodule
