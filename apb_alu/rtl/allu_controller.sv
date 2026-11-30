module alu_controller #(
  parameter integer DW = 32
)
  (input wire clk,
   input wire presetn,
   input wire [DW-1:0] op_a,
   input wire [DW-1:0] op_b,
   input wire [3:0] opcode,
   input wire start_pulse,
   
   input wire [DW-1:0] alu_y,
   input wire alu_illegal,
   
   output reg [DW-1:0] a_lat,
   output reg [DW-1:0] b_lat,
   output reg [3:0] op_lat,
   
   //status signal
   
   output reg busy,
   output reg done,
   output reg err_illegal_op,
   output reg [DW-1:0] result
  );
  
  
  always @(posedge clk or negedge presetn)begin
    if (!presetn)begin
      busy <= 1'b0;
      done <= 1'b0;
      err_illegal_op <= 1'b0;
      result <= {DW{1'b0}};
      a_lat <= {DW{1'b0}};
      b_lat <= {DW{1'b0}};
      op_lat <= 4'b0;
    end
    
    else begin 
      if(start_pulse && !busy)begin
        done <= 1'b0;
        err_illegal_op <= 1'b0;
        a_lat <= op_a;
        b_lat <= op_b;
        op_lat <= opcode;
        busy <= 1'b1;
      end
      
      //capture alu result
      else if (busy)begin
        result <= alu_y;
        err_illegal_op <= alu_illegal;
        busy <= 1'b0;
        done <= 1'b1;
      end
    end
  end
endmodule
    
   
   
