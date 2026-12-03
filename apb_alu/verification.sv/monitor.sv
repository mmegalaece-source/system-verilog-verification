class monitor;
  virtual apb_if vif;
  mailbox mon2scb;

  function new(virtual apb_if vif, mailbox mon2scb);
    this.vif = vif;
    this.mon2scb = mon2scb;

  endfunction
  
  task run();
    transaction tr;
    $display("[MON] Starting monitor");
    forever begin
      @(posedge vif.clk);
      if (vif.presetn && vif.psel && vif.penable && vif.pready) begin
        tr = new();
        tr.write = vif.pwrite;
        tr.addr = vif.paddr;
        if (vif.pwrite)
          tr.data = vif.pwdata;
        else
          tr.data = vif.prdata;
        tr.error = vif.pslverr;
        mon2scb.put(tr);
        $display("[MON] WRITE=%0b ADDR=%h DATA=%0d ERROR=%0b",tr.write, tr.addr, tr.data, tr.error);
      end
    end
  endtask
endclass
