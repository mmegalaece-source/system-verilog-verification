class scoreboard;
  mailbox mon2scb;
  transaction tr;
  bit [31:0] op_a;
  bit [31:0] op_b;
  bit [31:0] opcode;
  bit [31:0] expected;
  int pass_count = 0;
  int fail_count = 0;

  function new(mailbox mon2scb);
    this.mon2scb = mon2scb;
  endfunction

  task run();
    forever begin
      mon2scb.get(tr);
      if (tr.error) begin
        $display("SCOREBOARD: apb address at address %h", tr.addr);
      end

      else if (tr.write) begin
        if (tr.addr == 8'h08) begin
          op_a = tr.data;
        end

        else if (tr.addr == 8'h0C) begin
          op_b = tr.data;
        end

        else if (tr.addr == 8'h10) begin
          opcode = tr.data;
        end
      end
      else begin
        if (tr.addr == 8'h14) begin
          case (opcode)
            0: expected = op_a + op_b;
            1: expected = op_a - op_b;
            2: expected = op_a & op_b;
            3: expected = op_a | op_b;
            4: expected = op_a ^ op_b;
            5: expected = ~op_a;
            6: expected = op_a >> op_b;
            7: expected = op_a << op_b;
            8: expected = (op_a == op_b) ? 1 : 0;
          default: expected = 0;
    endcase
          // Compare expected and actual result
          if (tr.data === expected) begin
            pass_count++;
            $display("PASS: EXPECTED=%0d ACTUAL=%0d", expected, tr.data);
          end
          else begin
            fail_count++;
            $display("FAIL: EXPECTED=%0d ACTUAL=%0d", expected, tr.data);
          end
        end
      end
    end
  endtask
  task report();
    $display("PASS COUNT = %0d", pass_count);
    $display("FAIL COUNT = %0d", fail_count);

  endtask
endclass
