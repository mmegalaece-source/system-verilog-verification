class generator;
    mailbox gen2drv;

    function new(mailbox gen2drv, mailbox gen2scr);
        this.gen2drv = gen2drv;
    endfunction

    task write_run();
        transaction tr;
        repeat(8) begin
            tr = new();
            if (!tr.randomize() with {
                wr_en == 1;
                rd_en == 0;
            }) begin
                $fatal(1, "WRITE RANDOMIZATION FAILED");
            end
            else begin
                $display("[GENERATOR] RANDOMIZATION SUCCESS");
            end
            gen2drv.put(tr);
            $display("[GENERATOR] WRITE DATA = %02h",tr.wr_data);                     
        end
    endtask


    task read_run();
        transaction tr;
        repeat(8) begin
            tr = new();
            tr.wr_en = 0;
            tr.rd_en = 1;
            gen2drv.put(tr);          
        end
    endtask

    task run();
        write_run();
        read_run();
    endtask
endclass
