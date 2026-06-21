`timescale 1ps / 1ps

module tb_rtl_arc4;

    // Signals for the DUT
    logic clk;
    logic rst_n;
    logic en;
    logic [23:0] key;
    logic [7:0] ct_rddata;
    logic [7:0] pt_rddata;
    
    // Outputs from the DUT
    logic rdy;
    logic [7:0] ct_addr;
    logic [7:0] pt_addr;
    logic [7:0] pt_wrdata;
    logic pt_wren;

    // Instantiate the DUT
    arc4 dut(
        .clk(clk),
        .rst_n(rst_n),
        .en(en),
        .rdy(rdy),
        .key(key),
        .ct_addr(ct_addr),
        .ct_rddata(ct_rddata),
        .pt_addr(pt_addr),
        .pt_rddata(pt_rddata),
        .pt_wrdata(pt_wrdata),
        .pt_wren(pt_wren)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Initial setup
    initial begin
        // Initialize inputs
        clk = 0;
        rst_n = 0;
        en = 0;
        key = 24'h1A2B3C;
        ct_rddata = 8'h00;
        pt_rddata = 8'h00;

        // Reset sequence
        #10 rst_n = 1;
        #10 en = 1;  // Enable the module to start the process

        // Wait for the operation to complete
        wait(rdy == 1);  // Wait until ready goes high after PRGA
        $display("Operation complete");

        #10 $stop; // End the simulation
    end

 
    // Stimulus for ct_rddata and pt_rddata (if required)
    always_ff @(posedge clk) begin
        if (dut.task_state == dut.PRGA) begin
            // Provide ciphertext data for decryption
            ct_rddata = $random % 256;
        end
    end
endmodule
