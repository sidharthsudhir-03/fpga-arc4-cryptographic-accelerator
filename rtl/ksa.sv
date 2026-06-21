`timescale 1ps / 1ps

module ksa(input logic clk, input logic rst_n,
           input logic en, output logic rdy,
           input logic [23:0] key,
           output logic [7:0] addr, input logic [7:0] rddata, output logic [7:0] wrdata, output logic wren);

    logic [7:0] i;
    logic [7:0] temp;
    logic [7:0] j;
	 logic start;


    typedef enum logic[2:0] {INITIALIZE, READ_i, READ_j, WRITE_i, WRITE_j} state_t;
	 state_t present_state;
	 
	 assign rdy = (present_state == INITIALIZE);
	 assign start = rdy && en;

    always_ff @(posedge clk)begin
    
        if(~rst_n) begin
			present_state <= INITIALIZE;
         i <= 8'd0;
         j <= 8'd0;
         temp <= 8'd0;
        end
        
        else begin
            case (present_state)
                INITIALIZE: begin
                  i <= 8'd0;
                  j <= 8'd0;
                  temp <= 8'd0;
                  present_state <= start ? READ_i : INITIALIZE;
                end

                READ_i: begin 
						present_state <= READ_j;
					 end

                READ_j: begin
						present_state <= WRITE_i;
						i <= i;
						temp <= rddata;
						j <= j + rddata + key[23 - (8 * (i % 3)) -: 8]; 
					end

                WRITE_i: begin
						present_state <= WRITE_j;
						j <= j;
						temp <= temp;
					 end
					 
                WRITE_j: begin
                  i <= (i == 8'd255) ? 8'd0 : i + 1;
                  present_state <= (i == 8'd255) ? INITIALIZE : READ_i;
                end

                default: begin
						present_state <= INITIALIZE;
					 end
            endcase
        end
    end


    always_comb begin

        case (present_state)
            INITIALIZE: begin
                addr = 8'd0;
                wrdata = 8'd0;
                wren = 1'd0;
            end

            READ_i: begin
                addr = i;
                wrdata = 8'd0;
                wren = 1'd0;
            end

            READ_j: begin     
                addr = j + rddata + key[23 - (8 * (i % 3)) -: 8];
                wrdata = 8'd0;
                wren = 1'd0;
            end

            WRITE_i: begin
                addr = i;
                wrdata = rddata;
                wren = 1'd1;
            end

            WRITE_j: begin
                addr = j;
                wrdata = temp;
                wren = 1'd1;
            end

            default: begin
                addr = 8'd0;
                wrdata = 8'd0;
                wren = 8'd0;
            end
        endcase   
    end
endmodule 