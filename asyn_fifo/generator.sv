class generator;
  mailbox gen2drv;  
  
  function new(mailbox gen2drv,mailbox gen2scr);
        this.gen2drv = gen2drv;
    endfunction
  
    task run();
        transaction tr;
      //write transaction
        for (int i = 0; i < 8; i++) begin
            tr = new();
            tr.wr_en = 1;
            tr.rd_en = 0;
            tr.wr_data = 8'hA0 + i;
            gen2drv.put(tr);
            $display("[GENERATOR] WRITE DATA = %02h",tr.wr_data);
        end
      //read transaction
        for (int i = 0; i < 8; i++) begin
            tr = new();
            tr.wr_en = 0;
            tr.rd_en = 1;
            tr.wr_data = 0;
            gen2drv.put(tr);
        end
    endtask
endclass
