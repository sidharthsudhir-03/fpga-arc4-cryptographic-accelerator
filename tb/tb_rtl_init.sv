`timescale 1ps / 1ps

module tb_rtl_init;

    // Testbench signals
    logic clk;
    logic rst_n;
    logic en;
    logic rdy;
    logic [7:0] addr;
    logic [7:0] wrdata;
    logic wren;

    // Array to store written values for checking later
    logic [7:0] memory [0:255];

    // Instantiate the init module
    init dut (
        .clk(clk),
        .rst_n(rst_n),
        .en(en),
        .rdy(rdy),
        .addr(addr),
        .wrdata(wrdata),
        .wren(wren)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10 ns period clock
    end

    // Test sequence
    initial begin
        // Test Case 1: Basic Functionality
        $display("Starting Test Case 1: Basic Functionality");
        run_basic_test();
        
        // Test Case 2: Reset During Operation
        $display("\nStarting Test Case 2: Reset During Operation");
        run_reset_during_operation();

        // Test Case 3: Re-enable After Completion
        $display("\nStarting Test Case 3: Re-enable After Completion");
        run_reenable_after_completion();

        // End simulation
        $display("All test cases completed.");
        $stop;
    end

    // Task for basic functionality test
    task run_basic_test;
        integer i;
        begin
            // Initialize signals
            rst_n = 0;
            en = 0;
            clear_memory();

            // Apply reset
            #10;
            rst_n = 1;

            // Wait until module is ready, then enable it for one cycle
            wait (rdy == 1);
            en = 1;
            #10; // Keep `en` high for one cycle
            en = 0;

            // Capture values during WRITE phase
            while (rdy == 0) begin
                @(posedge clk);
                if (wren) begin
                    memory[addr] = wrdata;
                end
            end

            // Check if the memory was written correctly
            check_results();
        end
    endtask

    // Task for reset during operation test
    task run_reset_during_operation;
        integer i;
        begin
            // Initialize signals
            rst_n = 0;
            en = 0;
            clear_memory();

            // Apply reset
            #10;
            rst_n = 1;

            // Start the module operation
            wait (rdy == 1);
            en = 1;
            #10;
            en = 0;

            // Wait for a few cycles to let it start writing
            repeat(50) @(posedge clk);

            // Assert reset in the middle of the WRITE phase
            rst_n = 0;
            @(posedge clk);
            rst_n = 1;

            // After reset, the module should return to IDLE and wait for `en` to be asserted again
            wait (rdy == 1);

            // Check if the memory was partially written before reset
            check_partial_results(50);  // Checks the first 50 addresses for expected values

            // Enable the module again to complete the operation
            en = 1;
            #10;
            en = 0;

            // Capture the remaining values during WRITE phase
            while (rdy == 0) begin
                @(posedge clk);
                if (wren) begin
                    memory[addr] = wrdata;
                end
            end

            // Check if the memory was written correctly from the start
            check_results();
        end
    endtask

    // Task for re-enable after completion test
    task run_reenable_after_completion;
        integer i;
        begin
            // Run the basic test first to complete one operation
            run_basic_test();

            // Re-enable the module after completion
            wait (rdy == 1);
            en = 1;
            #10;
            en = 0;

            // Clear memory to test the second write cycle
            clear_memory();

            // Capture values during the second WRITE phase
            while (rdy == 0) begin
                @(posedge clk);
                if (wren) begin
                    memory[addr] = wrdata;
                end
            end

            // Check if the memory was written correctly again
            check_results();
        end
    endtask

    // Task to clear the memory array
    task clear_memory;
        integer i;
        begin
            for (i = 0; i < 256; i = i + 1) begin
                memory[i] = 8'b0;
            end
        end
    endtask

    // Task to check full memory results
    task check_results;
        integer i;
        begin
            for (i = 0; i < 256; i = i + 1) begin
                if (memory[i] !== i) begin
                    $display("Error: Mismatch at address %0d. Expected %0d, got %0d", i, i, memory[i]);
                end else begin
                    $display("Pass: Address %0d correctly contains %0d", i, memory[i]);
                end
            end
        end
    endtask

    // Task to check partial results
    task check_partial_results(input integer limit);
        integer i;
        begin
            for (i = 0; i < limit; i = i + 1) begin
                if (memory[i] !== i) begin
                    $display("Error: Mismatch at address %0d. Expected %0d, got %0d", i, i, memory[i]);
                end else begin
                    $display("Pass: Address %0d correctly contains %0d", i, memory[i]);
                end
            end
        end
    endtask

endmodule

