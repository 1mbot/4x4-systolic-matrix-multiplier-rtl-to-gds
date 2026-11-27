`timescale 1ns/1ps
// Ten active array cycles (0..9) plus clear/prime/capture sequencing.
module systolic_controller (
 input wire clk, input wire rst_n, input wire start,
 output reg clear, output reg active, output reg done, output reg capture,
 output reg [3:0] cycle_count
);
 localparam IDLE=3'd0, CLEAR=3'd1, PRIME=3'd2, RUN=3'd3, FINISH=3'd4;
 reg [2:0] state;
 always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin state<=IDLE; clear<=0; active<=0; done<=0; capture<=0; cycle_count<=0; end
  else begin
   clear<=0; done<=0; capture<=0;
   case(state)
    IDLE: if(start) begin state<=CLEAR; end
    CLEAR: begin clear<=1; active<=0; cycle_count<=0; state<=PRIME; end
    // The array consumes the registered clear pulse on this edge.
    PRIME: begin clear<=0; active<=1; cycle_count<=0; state<=RUN; end
    RUN: begin
     if(cycle_count==4'd9) begin active<=0; capture<=1; state<=FINISH; end
     else cycle_count<=cycle_count+1'b1;
    end
    // Output buffer captures on this edge; done is raised simultaneously.
    FINISH: begin active<=0; capture<=0; done<=1; state<=IDLE; end
    default: begin state<=IDLE; active<=0; end
   endcase
  end
 end
endmodule
