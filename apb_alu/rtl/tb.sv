
module tb_design;

    // 1. Signal declaration
    reg clk;
    reg presetn;

    reg psel;
    reg pena;
    reg pwrite;
    reg [7:0] paddr;
    reg [31:0] pwdata;

    wire [31:0] prdata;
    wire pready;
    wire pslverr;

    integer pass_count = 0;
    integer fail_count = 0;

    reg [31:0] read_data;

    // 2. DUT instantiation
    design #(.DW(32)) DUT (
        .clk(clk),
        .presetn(presetn),
        .psel(psel),
        .pena(pena),
        .pwrite(pwrite),
        .paddr(paddr),
        .pwdata(pwdata),
        .prdata(prdata),
        .pready(pready),
        .pslverr(pslverr)
    );

    // 3. Clock generation
    always #5 clk = ~clk;

    // 4. APB WRITE TASK
    task apb_write(
        input [7:0] addr,
        input [31:0] data
    );
    begin
        @(negedge clk);
        psel   = 1;
        pena   = 0;
        pwrite = 1;
        paddr  = addr;
        pwdata = data;

        @(negedge clk);
        pena = 1;

        @(negedge clk);
        psel   = 0;
        pena   = 0;
        pwrite = 0;
        paddr  = 0;
        pwdata = 0;
    end
    endtask

    // 5. APB READ TASK
    task apb_read(
        input [7:0] addr,
        output [31:0] data
    );
    begin
        @(negedge clk);
        psel   = 1;
        pena   = 0;
        pwrite = 0;
        paddr  = addr;

        @(negedge clk);
        pena = 1;

        #1;
        data = prdata;

      $display("APB READ: Address=%h Data=%h Error=%b",addr, data, pslverr);

        @(negedge clk);
        psel  = 0;
        pena  = 0;
        paddr = 0;
    end
    endtask

    // 6. ALU CHECK TASK
    task check_alu(
        input [3:0] opcode_value,
        input [31:0] operand_a,
        input [31:0] operand_b,
        input [31:0] expected_result,
        input expected_error
    );
    begin

        // Write operands
        apb_write(8'h08, operand_a);
        apb_write(8'h0C, operand_b);

        // Write opcode
        apb_write(8'h10, {28'b0, opcode_value});

        // Start ALU operation
        apb_write(8'h00, 32'h00000001);

        // Wait for controller completion
        wait (DUT.done == 1'b1);
        @(negedge clk);

        // Read result
        apb_read(8'h14, read_data);

        // Compare result
        if (read_data == expected_result) begin
          $display("PASS: Expected=%h Actual=%h",expected_result, read_data);
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Expected=%h Actual=%h",expected_result, read_data);
            fail_count = fail_count + 1;
        end

        // Read status
        apb_read(8'h04, read_data);

        if (read_data[2] == expected_error &&
            read_data[1] == 1'b1 &&
            read_data[0] == 1'b0) begin

            $display("PASS: STATUS=%h", read_data);
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: STATUS=%h", read_data);
            fail_count = fail_count + 1;
        end

    end
    endtask

    // 7. MAIN TEST
    initial begin

        clk    = 0;
        presetn = 0;

        psel   = 0;
        pena   = 0;
        pwrite = 0;
        paddr  = 0;
        pwdata = 0;

        // Reset
        repeat(2) @(negedge clk);
        presetn = 1;
        $display(" APB TO ALU VERIFICATION START");

        // ADD: 20 + 5 = 25
        $display("\nTEST: ADD");
        check_alu(4'b0000, 20, 5, 25, 0);

        // SUB: 20 - 5 = 15
        $display("\nTEST: SUB");
        check_alu(4'b0001, 20, 5, 15, 0);

        // AND: 12 & 10 = 8
        $display("\nTEST: AND");
        check_alu(4'b0010, 12, 10, 8, 0);

        // OR: 12 | 10 = 14
        $display("\nTEST: OR");
        check_alu(4'b0011, 12, 10, 14, 0);

        // XOR: 12 ^ 10 = 6
        $display("\nTEST: XOR");
        check_alu(4'b0100, 12, 10, 6, 0);

        // NOT: ~20
        $display("\nTEST: NOT");
        check_alu(4'b0101, 20, 0, 32'hFFFFFFEB, 0);

        // RIGHT SHIFT: 20 >> 2 = 5
        $display("\nTEST: RIGHT SHIFT");
        check_alu(4'b0110, 20, 2, 5, 0);

        // LEFT SHIFT: 3 << 2 = 12
        $display("\nTEST: LEFT SHIFT");
        check_alu(4'b0111, 3, 2, 12, 0);

        // COMPARE: 20 == 20
        $display("\nTEST: COMPARE");
        check_alu(4'b1000, 20, 20, 1, 0);

        // INVALID OPCODE
        $display("\nTEST: INVALID OPCODE");
        check_alu(4'b1111, 20, 5, 0, 1);

        $display("TOTAL PASS = %0d", pass_count);
      $display("TOTAL FAIL = %0d", fail_count);

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        #20;
        $finish;

    end

endmodule
