module doublecrack(input logic clk, input logic rst_n,
             input logic en, output logic rdy,
             output logic [23:0] key, output logic key_valid,
             output logic [7:0] ct_addr, input logic [7:0] ct_rddata);

    logic en_c1, en_c2;
	 logic c1_done, c2_done;
	 logic rdy_c1, rdy_c2;
	 logic key_valid1, key_valid2;
	 logic grant_c1;
	 logic grant_c2;
	 logic [23:0] key1, key2;
	 logic [7:0] ct_addr_c1, ct_addr_c2;
	 logic [7:0] pt_addr_c;
	 logic [7:0] pt_rddata_c1, pt_rddata_c2;
	 logic start;
	 
	 logic [7:0] pt_addr, pt_wrdata, pt_rddata;
	 logic pt_wren;
	 logic [8:0] i;
	 
	 typedef enum logic[2:0]{IDLE, START_C1, START_C2, PROCESS, FETCH_MEM, WAIT, WRITE_MEM, DONE} state_t;
	 state_t present_state;
	 
	 assign rdy = (present_state == IDLE) || (present_state == DONE);
	 assign start = rdy && en;
	 assign key_valid = c1_done || c2_done;
	 assign key = c1_done ? key1 : c2_done ? key2 : 24'd0;
    
    // this memory must have the length-prefixed plaintext if key_valid
    pt_mem pt( .address(pt_addr),
					.clock(clk),
					.data(pt_wrdata),
					.wren(pt_wren),
					.q(pt_rddata));

    // for this task only, you may ADD ports to crack
    crack c1( .clk(clk),
				  .rst_n(rst_n),
				  .en(en_c1),
				  .odd(1'b1),
				  .stop(c2_done),
				  .rdy(rdy_c1),
				  .key(key1),
				  .key_valid(key_valid1),
				  .plaintext_address(pt_addr_c),
				  .ct_addr(ct_addr_c1),
				  .crack_done(c1_done),
				  .ct_rddata(ct_rddata),
				  .plaintext_rddata(pt_rddata_c1),
				  .req(req_c1));
				  
    crack c2( .clk(clk),
				  .rst_n(rst_n),
				  .en(en_c2),
				  .odd(1'b0),
				  .stop(c1_done),
				  .rdy(rdy_c2),
				  .key(key2),
				  .key_valid(key_valid2),
				  .plaintext_address(pt_addr_c),
				  .ct_addr(ct_addr_c2),
				  .crack_done(c2_done),
				  .ct_rddata(ct_rddata),
				  .plaintext_rddata(pt_rddata_c2),
				  .req(req_c2));
				  
	 arbiter ar( .clk(clk),
					 .rst_n(rst_n),
                .req1(req_c1),
					 .grant1(grant_c1),
                .addr1(ct_addr_c1),
                .req2(req_c2),
                .grant2(grant_c2),
                .addr2(ct_addr_c2),
                .addr_out(ct_addr)); 
				  
				  
    
    always_ff @(posedge clk) begin
	 
		if(~rst_n) begin
			present_state <= IDLE;
			en_c1 <= 1'd0;
			en_c2 <= 1'd0;
			i <=  8'd1;
		end
		
		else begin
			case(present_state)
				IDLE: begin
					present_state <= start ? START_C1 : IDLE;
					en_c1 <= 1'd0;
					en_c2 <= 1'd0;
					i <= 8'd1;
				end
				
				START_C1: begin
					present_state <= (!rdy_c1 && rdy_c2) ? START_C2 : START_C1;
					en_c1 <= 1'd1;
					en_c2 <= 1'd0;
					i <= 8'd1;
				end
				
				START_C2: begin
					present_state <= (!rdy_c1 && !rdy_c2) ? PROCESS : START_C2;
					en_c1 <= 1'd0;
					en_c2 <= 1'd1;
					i <= 8'd1;
				end
				
				PROCESS: begin
					present_state <= (rdy_c1 && rdy_c2) ? FETCH_MEM : PROCESS;
					en_c1 <= 1'd0;
					en_c2 <= 1'd0;
					i <= 8'd1;
				end
				
				FETCH_MEM: begin
					present_state <= WAIT;
					en_c1 <= 1'd0;
					en_c2 <= 1'd0;
					i <= i;
				end
				
				WAIT: begin
					present_state <= WRITE_MEM;
					en_c1 <= 1'd0;
					en_c2 <= 1'd0;
					i <= i;
				end
				
				WRITE_MEM: begin
					present_state <= (pt_wrdata < 'h20 || pt_wrdata > 'h7e) ? DONE : FETCH_MEM;
					en_c1 <= 1'd0;
					en_c2 <= 1'd0;
					i <= i + 1;
				end
				
				DONE: begin
					en_c1 <= 1'd0;
					en_c2 <= 1'd0;
				end
			endcase
		end
	end
	
	always_comb begin
	
		pt_wrdata = 8'd0;
		pt_addr = 8'd0;
		pt_wren = 1'd0;
		pt_addr_c = 8'd0;
		
		case(present_state)
					
			FETCH_MEM: begin
				pt_wrdata = pt_wrdata;
				pt_addr = i;
				pt_wren = 1'd0;
				pt_addr_c = i;
			end
			
			WAIT: begin
				pt_wrdata = pt_wrdata;
				pt_addr = i;
				pt_wren = 1'd0;
				pt_addr_c = i;
			end
					
			WRITE_MEM: begin
				pt_wrdata = c1_done ? pt_rddata_c1 : pt_rddata_c2;
				pt_addr = i;
				pt_wren = 1'd1;
				pt_addr_c = i;
			end
			
		endcase
	end			

endmodule: doublecrack
