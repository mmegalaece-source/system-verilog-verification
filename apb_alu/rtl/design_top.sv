`include "apb_reg.sv"
`include "alu_controller.sv"
`include "alu.sv"
module design #(parameter DW =32)
  (input wire clk,
   input wire presetn,
   
   //apb interface
   input wire psel,
   input wire pena,
   input wire pwrite,
   input wire [7:0] paddr,
   input wire [31:0] pwdata,
   
   output wire[31:0] prdata,
   output wire pready,
   output wire pslverr);
  
  wire [DW-1:0] op_a;
  wire [DW-1:0] op_b;
  wire [3:0] opcode;
  wire start_pulse;
  
  wire [DW-1:0] a_lat;
  wire [DW-1:0] b_lat;
  wire [3:0] op_lat;  
  wire [DW-1:0] alu_y;
  wire alu_illegal;
  
  wire busy;
  wire done;
  wire err_illegal_op;
  wire [DW-1:0]result;
  wire [3:0]flags;
  
  assign flags=4'b0000;
  
  apb_master #(.DW(DW)) u_apb
  (.clk(clk),
   .presetn(presetn),
   .psel(psel),
   .pena(pena),
   .pwrite(pwrite),
   .paddr(paddr),
   .pwdata(pwdata),
   .prdata(prdata),
   .pready(pready),
   .pslverr(pslverr),
   .op_a(op_a),
   .op_b(op_b),
   .opcode(opcode),
   .start_pulse(start_pulse),
   .busy(busy),
   .done(done),
   .err_illegal_op(err_illegal_op),
   .result(result),
   .flags(flags));
  
  //ALU controller
  
  alu_controller #(.DW(DW)) u_controller
  (.clk(clk),
   .presetn(presetn),
   .op_a(op_a),
   .op_b(op_b),
   .opcode(opcode),
   .start_pulse(start_pulse),
   .alu_y(alu_y),
   .alu_illegal(alu_illegal),
   .a_lat(a_lat),
   .b_lat(b_lat),
   .op_lat(op_lat),
   .busy(busy),
   .done(done),
   .err_illegal_op(err_illegal_op),
   .result(result));
  
  //ALU core
  
  alu #(.DW(DW)) u_alu
  (.op_a(a_lat),
   .op_b(b_lat),
   .opcode(op_lat),
   .result(alu_y),
   .err_illegal_op(alu_illegal));
endmodule
   
