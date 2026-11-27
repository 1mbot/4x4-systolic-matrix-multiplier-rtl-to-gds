`timescale 1ns/1ps
module tb_systolic_accelerator;
 reg clk=0, rst_n=0, req=0, we=0;
 reg [11:0] addr=0; reg [31:0] wdata=0;
 wire [31:0] rdata; wire busy,done;
 integer A[0:15], B[0:15], expected[0:15];
 integer i,j,k,errors,timeout;
 systolic_accelerator dut(.clk(clk),.rst_n(rst_n),.req(req),.we(we),.addr(addr),.wdata(wdata),.rdata(rdata),.busy(busy),.done(done));
 always #5 clk=~clk;
 task bus_write(input [11:0] a,input [31:0] d);
 begin @(negedge clk); req=1; we=1; addr=a; wdata=d; @(negedge clk); req=0; we=0; addr=0; wdata=0; end endtask
 task bus_read(input [11:0] a, output [31:0] d);
 begin @(negedge clk); req=1; we=0; addr=a; #1 d=rdata; @(negedge clk); req=0; addr=0; end endtask
 reg [31:0] rd;
 initial begin
  errors=0;
  repeat(3) @(negedge clk); rst_n=1;
  // Deterministic signed matrices, including negative operands.
  for(i=0;i<16;i=i+1) begin
   A[i]=((i*7)%19)-9;
   B[i]=((i*5+3)%17)-8;
  end
  for(i=0;i<4;i=i+1) for(j=0;j<4;j=j+1) begin
   expected[i*4+j]=0;
   for(k=0;k<4;k=k+1) expected[i*4+j]=expected[i*4+j]+A[i*4+k]*B[k*4+j];
  end
  // Load A and B through the memory-mapped bus.
  for(i=0;i<16;i=i+1) bus_write(i*4,{24'd0,A[i][7:0]});
  for(i=0;i<16;i=i+1) bus_write(12'h040+i*4,{24'd0,B[i][7:0]});
  // Read back representative negative and positive operands.
  bus_read(12'h000,rd);
  if($signed(rd)!==A[0]) begin $display("FAIL A readback: got %0d expected %0d",$signed(rd),A[0]); errors=errors+1; end
  bus_read(12'h044,rd);
  if($signed(rd)!==B[1]) begin $display("FAIL B readback: got %0d expected %0d",$signed(rd),B[1]); errors=errors+1; end
  bus_write(12'h080,32'd1);
  timeout=0;
  while(done!==1'b1 && timeout<40) begin @(negedge clk); timeout=timeout+1; end
  if(timeout>=40) begin $display("FAIL timeout waiting for done"); errors=errors+1; end
  else $display("Accelerator completed in %0d wait cycles",timeout);
  for(i=0;i<16;i=i+1) begin
   bus_read(12'h100+i*4,rd);
   if($signed(rd)!==expected[i]) begin
    $display("FAIL C[%0d,%0d]: got %0d expected %0d",i/4,i%4,$signed(rd),expected[i]); errors=errors+1;
   end
  end
  if(errors==0) $display("PHASE 2/3 INTEGRATION TEST PASSED: all 16 signed results match");
  else $display("PHASE 2/3 INTEGRATION TEST FAILED: %0d errors",errors);
  $finish;
 end
endmodule
