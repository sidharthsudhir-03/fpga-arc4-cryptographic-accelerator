module arc4_top(input logic CLOCK_50, input logic [3:0] KEY, input logic [9:0] SW,
             output logic [6:0] HEX0, output logic [6:0] HEX1, output logic [6:0] HEX2,
             output logic [6:0] HEX3, output logic [6:0] HEX4, output logic [6:0] HEX5,
             output logic [9:0] LEDR);


	 logic [7:0] ct_addr, ct_rddata;
    logic en_dc, rdy_dc;
    logic [23:0] key;
    logic key_valid;
	 
	 assign LEDR[0] = rdy_dc;

    typedef enum {
        IDLE_DC,
        WAIT_DC,
		  DC,
        DONE
    } state_t;

    state_t present_state;
	 
	 ct_mem ct(.address(ct_addr),
				  .clock(CLOCK_50),
              .q(ct_rddata));
				  
    doublecrack dc(.clk(CLOCK_50),
					    .rst_n(KEY[3]),
					    .en(en_dc),
					    .rdy(rdy_dc),
					    .key(key),
					    .key_valid(key_valid),
					    .ct_addr(ct_addr),
					    .ct_rddata(ct_rddata));
						 
	hex7seg BYTE1(key[23:20], HEX5);
	hex7seg BYTE2(key[19:16], HEX4);
	hex7seg BYTE3(key[15:12], HEX3);
	hex7seg BYTE4(key[11: 8], HEX2);
	hex7seg BYTE5(key[ 7: 4], HEX1);
	hex7seg BYTE6(key[ 3: 0], HEX0);
		


    always_ff @(posedge CLOCK_50) begin
        if (!KEY[3]) begin
			present_state <= IDLE_DC;
			en_dc <= 1'b0;
		  end
        else begin
			case (present_state)
            IDLE_DC: begin
                if (rdy_dc) begin
                    en_dc   <= 1'b1;
                    present_state <= WAIT_DC;
                end
            end
            WAIT_DC: begin
					 en_dc <= 1'b0;
					 present_state <= DC;
				end
				DC: begin
					if (rdy_dc) present_state <= DONE;
				end
            DONE: en_dc <= 1'b0;
        endcase
		 end
    end


endmodule: task5

module hex7seg(input logic [3:0] hex, output logic [6:0] seg7);

    // Define seven-segment display outputs for hexadecimal digits 0-F
    `define HEX_0 7'b1000000  // "0"
    `define HEX_1 7'b1111001  // "1"
    `define HEX_2 7'b0100100  // "2"
    `define HEX_3 7'b0110000  // "3"
    `define HEX_4 7'b0011001 // "4"
    `define HEX_5 7'b0010010  // "5"
    `define HEX_6 7'b0000010  // "6"
    `define HEX_7 7'b1111000  // "7"
    `define HEX_8 7'b0000000  // "8"
    `define HEX_9 7'b0010000  // "9"
    `define HEX_A 7'b0001000  // "A"
    `define HEX_B 7'b0000011  // "B"
    `define HEX_C 7'b0100111  // "C"
    `define HEX_D 7'b0100001  // "D"
    `define HEX_E 7'b0000110  // "E"
    `define HEX_F 7'b0001110  // "F"
    `define HEX_BLANK 7'b1111111 // Blank display

    always_comb begin
        case(hex)
            4'h0: seg7 = `HEX_0;
            4'h1: seg7 = `HEX_1;
            4'h2: seg7 = `HEX_2;
            4'h3: seg7 = `HEX_3;
            4'h4: seg7 = `HEX_4;
            4'h5: seg7 = `HEX_5;
            4'h6: seg7 = `HEX_6;
            4'h7: seg7 = `HEX_7;
            4'h8: seg7 = `HEX_8;
            4'h9: seg7 = `HEX_9;
            4'hA: seg7 = `HEX_A;
            4'hB: seg7 = `HEX_B;
            4'hC: seg7 = `HEX_C;
            4'hD: seg7 = `HEX_D;
            4'hE: seg7 = `HEX_E;
            4'hF: seg7 = `HEX_F;
            default: seg7 = `HEX_BLANK;
        endcase
    end

endmodule
