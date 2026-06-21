`timescale 1ps / 1ps

module tb_rtl_task5;

    // Testbench signals
    logic CLOCK_50;
    logic [3:0] KEY;
    logic [9:0] SW;
    logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    logic [9:0] LEDR;

    // Instantiate the DUT (Device Under Test)
    task5 dut (
        .CLOCK_50(CLOCK_50),
        .KEY(KEY),
        .SW(SW),
        .HEX0(HEX0),
        .HEX1(HEX1),
        .HEX2(HEX2),
        .HEX3(HEX3),
        .HEX4(HEX4),
        .HEX5(HEX5),
        .LEDR(LEDR)
    );

    // Clock generation
    initial begin
        CLOCK_50 = 0;
        forever #1 CLOCK_50 = ~CLOCK_50;  // 50 MHz clock
    end

    // Simulation control
    initial begin
        // Initialize inputs
        KEY = 4'b0111;  // All keys high (de-asserted)
        SW = 10'b0;

        // Apply reset
        #20 KEY[3] = 1;  // Assert reset

        // Wait for the operation to complete
        wait (dut.present_state == dut.DONE);
        
        // Check if the key is found and displayed correctly on HEX displays
        if (dut.dc.key_valid) begin
            $display("Key found: %h", dut.dc.key);
            $display("HEX Display: %b %b %b %b %b %b", HEX5, HEX4, HEX3, HEX2, HEX1, HEX0);
        end else begin
            $display("No valid key found.");
            $display("HEX Display: %b %b %b %b %b %b", HEX5, HEX4, HEX3, HEX2, HEX1, HEX0);
        end

        // End of simulation
		  wait(dut.dc.present_state == 3'd7);
		  $stop;
    end

    // Monitor signals for debugging
    initial begin
        $monitor("Time=%0t | State=%0d | Key=%h | rdy_crack=%b | key_valid=%b", 
                 $time, dut.present_state, dut.dc.key, dut.rdy_dc, dut.key_valid);
    end

endmodule


