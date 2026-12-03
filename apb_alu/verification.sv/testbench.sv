`include "interface.sv"
`include "transaction.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"
`include "environment.sv"
`include "agent.sv"

module tb_top;
  bit clk = 0;
  always #5 clk = ~clk;
  apb_if vif(clk);

  // DUT
design dut (
  .clk (clk),
  .presetn (vif.presetn),
  .psel (vif.psel),
  .pena (vif.penable),
  .pwrite (vif.pwrite),
  .paddr (vif.paddr),
  .pwdata (vif.pwdata),
  .prdata (vif.prdata),
  .pready (vif.pready),
  .pslverr (vif.pslverr));

agent ag;
  agent ag;

  initial begin
    $display(" APB TO ALU VERIFICATION START");
    ag = new(vif);
   vif.presetn = 0;
   vif.psel = 0;
   vif.penable = 0;
   vif.pwrite = 0;
   vif.paddr = 0;
   vif.pwdata = 0;
    repeat (5) @(posedge clk);
    @(negedge clk);
    vif.presetn = 1;
    $display("RESET RELEASED");
    
    fork
      ag.run();
    join_none
    
    #2000;
    ag.scb.report();
    $display(" APB TO ALU VERIFICATION END");
    $finish;
  end
  
  initial begin
    $dumpfile("apb_alu.vcd");
    $dumpvars(0, tb_top);
  end

endmodule
