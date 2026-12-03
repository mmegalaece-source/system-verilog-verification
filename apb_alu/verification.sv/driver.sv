class driver;
  virtual apb_if vif;
  mailbox gen2drv;
  transaction tr;

  function new(mailbox gen2drv, virtual apb_if vif);
    this.gen2drv = gen2drv;
    this.vif = vif;
  endfunction

  task run();
    forever begin
      gen2drv.get(tr);

 //setup phase
      @(negedge vif.clk);
      vif.psel    = 1;
      vif.penable = 0;
      vif.pwrite  = tr.write;
      vif.paddr   = tr.addr;
      vif.pwdata  = tr.data;
      @(negedge vif.clk);
      vif.penable = 1;
 // Wait for APB transfer completion
      do begin
        @(posedge vif.clk);
      end
      while (vif.pready !== 1'b1);
      @(negedge vif.clk);
      vif.psel    = 0;
      vif.penable = 0;
      vif.pwrite  = 0;
      $display("[DRV] WRITE=%0b ADDR=%h DATA=%0d",tr.write, tr.addr, tr.data);
    end
  endtask
endclass
