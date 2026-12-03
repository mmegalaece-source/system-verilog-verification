class generator;
  mailbox gen2drv;
  transaction tr;

  bit [31:0] a;
  bit [31:0] b;
  bit [3:0] op;

  function new(mailbox gen2drv);
    this.gen2drv = gen2drv;
  endfunction

  task send(
    bit wr,
    bit [7:0] addr,
    bit [31:0] data);
    tr = new();
    tr.write = wr;
    tr.addr = addr;
    tr.data = data;
    gen2drv.put(tr);
    $display("[GEN] WRITE=%0b ADDR=%h DATA=%0d",wr, addr, data);
  endtask
  
  task run();
    repeat(10) begin
     if (!std::randomize(a, b, op) with {
        a inside {[0:100]};
        b inside {[0:100]};
        op inside {[0:8]};
    if (op inside {6, 7})
      b inside {[0:31]};})       
      $fatal("Randomization failed");
      
      $display("\n RANDOM ALU TEST");
      $display("OP_A = %0d", a);
      $display("OP_B = %0d", b);
      $display("OPCODE = %0d", op);

      send(1, 8'h08, a);  // OP_A
      send(1, 8'h0C, b);  // OP_B
      send(1, 8'h10, op); // OPCODE
      send(1, 8'h00, 1);  // CTRL START
      send(0, 8'h14, 0);  // RESULT READ
    end
    $display("\nGENERATOR FINISHED");
  endtask
endclass
