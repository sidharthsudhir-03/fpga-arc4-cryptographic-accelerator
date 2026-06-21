`timescale 1ps/1ps

module init(input logic clk, input logic rst_n,
            input logic en, output logic rdy,
            output logic [7:0] addr, output logic [7:0] wrdata, output logic wren);

    typedef enum logic {INITIALIZE, WRITE} state_t;
    state_t present_state;

    logic [7:0] i;
	 logic start;
	 
    assign rdy = (present_state == INITIALIZE);
	 assign start = (rdy && en);

    always_ff @(posedge clk) begin
        if (~rst_n) begin
            present_state <= INITIALIZE;
            wrdata <= 8'd0;
            wren <= 0;
            addr <= 8'd0;
            i <= 8'd0;
        end else begin
            case (present_state)
                INITIALIZE: begin
						  wren <= (start) ? 1 : 0;
						  i <= 8'd0;
						  wrdata <= 8'd0;
						  addr <= 8'd0;
						  present_state <= (start) ? WRITE : INITIALIZE;   
                end

                WRITE: begin
                    wrdata <= wrdata + 1;         
                    addr <= addr + 1;          
                    wren <= (i == 8'd255) ? 0 : 1;
						  i <= (i == 8'd255) ? 9'd0 : i + 1;
						  present_state <= (i == 8'd255) ? INITIALIZE : WRITE;  
                end
            endcase
        end
    end

endmodule
