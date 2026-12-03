class environment;
  virtual apb_if vif;
  mailbox gen2drv;
  mailbox mon2scb;
  generator gen;
  driver drv;
  monitor mon;
  scoreboard scb;

  function new(virtual apb_if vif);
    this.vif = vif;
    gen2drv = new();
    mon2scb = new();
    gen = new(gen2drv);
    drv = new(gen2drv, vif);
    mon = new(vif, mon2scb);
    scb = new(mon2scb);
  endfunction

  task run();
    fork
      gen.run();
      drv.run();
      mon.run();
      scb.run();
    join_none
  endtask
endclass
