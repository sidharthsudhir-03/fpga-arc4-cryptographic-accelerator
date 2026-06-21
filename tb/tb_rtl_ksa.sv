`timescale 1ps / 1ps

module tb_rtl_ksa;

    // Testbench signals
    logic clk;
    logic rst_n;
    logic en;
    logic rdy;
    logic [23:0] key;
    logic [7:0] addr;
    logic [7:0] rddata;
    logic [7:0] wrdata;
    logic wren;

    // Instantiate the ksa module
    ksa dut (
        .clk(clk),
        .rst_n(rst_n),
        .en(en),
        .rdy(rdy),
        .key(key),
        .addr(addr),
        .rddata(rddata),
        .wrdata(wrdata),
        .wren(wren)
    );

    // Instantiate the s_mem module (single-port RAM)
    s_mem mem (
        .address(addr),
        .clock(clk),
        .data(wrdata),
        .wren(wren),
        .q(rddata)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10 ns clock period
    end

    // Test sequence
    initial begin
        // Reset the design
        rst_n = 0;
        en = 0;
        key = 24'h00033C;
        #20;
        rst_n = 1;
        #10;

        // Initialize memory with values from 0 to 255
        initialize_memory();

        // Start the KSA process
        en = 1;
        wait (rdy == 0);  // Wait until KSA starts
        en = 0;            // Deassert enable once KSA has started

        // Wait until KSA is complete (rdy == 1 again)
        wait (rdy == 1);

        // Verify memory contents after KSA
        verify_memory();

        // End of test
        $display("Test completed.");
        $stop;
    end

    // Task to initialize memory with values 0 to 255 by performing write operations
    task initialize_memory;
        integer i;
        begin
            $display("Initializing memory with values 0 to 255...");
            for (i = 0; i < 256; i = i + 1) begin
                @(posedge clk);
                addr = i;           // Set address to `i`
                wrdata = i;         // Write value `i` at address `i`
                wren = 1;           // Enable write
                @(posedge clk);
                wren = 0;           // Disable write after each cycle
            end
            $display("Memory initialization completed.");
        end
    endtask

    // Task to verify the memory contents after KSA by running the KSA algorithm
    task verify_memory;
        integer i, j;
        reg [7:0] S [0:255];  // Local array to hold the theoretical KSA output
        reg [7:0] read_data;

        begin
            // Initialize S with values 0 to 255
            for (i = 0; i < 256; i = i + 1) begin
                S[i] = i;
            end

            // Run the KSA algorithm to calculate expected S array
            j = 0;
            for (i = 0; i < 256; i = i + 1) begin
                j = (j + S[i] + key[8 * (i % 3) +: 8]) % 256;  // Modulo 256
                // Swap S[i] and S[j]
                {S[i], S[j]} = {S[j], S[i]};
            end

            // Compare calculated S array with memory contents in `s_mem`
            $display("Verifying memory contents after KSA...");
            for (i = 0; i < 256; i = i + 1) begin
                // Set addr and read value from `s_mem`
                addr = i;
                @(posedge clk);  // Wait for one clock cycle for `rddata` to stabilize
                read_data = rddata;

                if (read_data !== S[i]) begin
                    $display("Error: Mismatch at address %h. Expected %h, got %h", i, S[i], read_data);
                end else begin
                    $display("Pass: Address %h correctly contains %h", i, read_data);
                end
            end
        end
    endtask

endmodule
