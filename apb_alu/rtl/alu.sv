module alu #(parameter DW = 32)
  (input wire [DW-1:0] op_a,
   input wire [DW-1:0] op_b,
   input wire [3:0] opcode,
   
   output reg [DW-1:0]result,
   output reg err_illegal_op,
   output reg [3:0] flags);
   reg[DW:0] temp;
  
  always @(*)begin
    result = {DW{1'b0}};
    err_illegal_op = 1'b0;
    flags=4'b0000;
    temp={(DW+1){1'b0}};
    case (opcode)
      
      //ADD 
      4'b0000:begin
        temp={1'b0,op_a}+{1'b0,op_b};
        result=temp[DW-1:0];
        
        //carry flag
        flags[2]=temp[DW];
        
        //overflow
        flags[0]=(~(op_a[DW-1]^op_b[DW-1]))&(result[DW-1]^op_a[DW-1]);
      end
      
      //SUB
      4'b0001:begin
        result = op_a - op_b;
        
        //carry flag:when no borrow
        flags[2] = (op_a >= op_b);
        
        //overflow flag
        flags[0] = (op_a[DW-1] ^ op_b[DW-1]) & (result[DW-1] ^ op_a[DW-1]);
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
    
    //negative flags    
    flags[3]=result[DW-1];
    
    //zero flag
    flags[1]=(result==0);
  end
endmodule
