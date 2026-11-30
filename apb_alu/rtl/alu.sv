module alu #(parameter DW = 32)
  (input wire [DW-1:0] op_a,
   input wire [DW-1:0] op_b,
   input wire [3:0] opcode,
   
   output reg [DW-1:0]result,
   output reg err_illegal_op);
  
  always @(*)begin
    result = {DW{1'b0}};
    err_illegal_op = 1'b0;
    case (opcode)
      
      //ADD 
      4'b0000:begin
        result = op_a + op_b;
      end
      
      //SUB
      4'b0001:begin
        result = op_a - op_b;
      end
      
      //AND
       4'b0010:begin
        result = op_a & op_b;
      end
      
      //OR
       4'b0011:begin
        result = op_a | op_b;
      end
      
      //XOR
       4'b0100:begin
        result = op_a ^ op_b;
      end
      
      //NOT
       4'b0101:begin
        result = ~op_a;
      end
      
      //RIGHT SHIFT
      4'b0110: begin
        result = op_a >> op_b;
      end
      
      //LEFT SHIFT
      4'b0111: begin
        result = op_a << op_b;
      end
      
      //COMPARE
       4'b1000:begin
         result = (op_a == op_b) ? 1 : 0;
      end
      
      
      //Invalid opcode
       default: begin
         result = {DW{1'b0}};
         err_illegal_op = 1'b1;
      end
    endcase
  end
endmodule
