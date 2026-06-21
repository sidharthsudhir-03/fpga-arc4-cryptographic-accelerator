`timescale 1ps/1ps

module crack (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        en,
	 input  logic        odd,
	 input  logic        stop,
	 input  logic [ 7:0] plaintext_address,
    output logic        rdy,
    output logic [23:0] key,
    output logic        key_valid,
    output logic [ 7:0] ct_addr,
	 output logic        crack_done,
    input  logic [ 7:0] ct_rddata,
	 output logic [ 7:0] plaintext_rddata,
	 output logic        req
);

    logic [7:0] pt_addr, pt_addr_arc4;
    logic [7:0] pt_wrdata;
    logic [7:0] pt_rddata;
    logic pt_wren;

    logic [7:0] ct_addr_arc4;
    logic en_arc4, rdy_arc4, req_arc4;

    logic [7:0] message_length;
    logic [7:0] i;
	 logic start;
	 logic key_check;

    typedef enum {
        IDLE,
        FETCH_MSG_LENGTH,
		  CAPTURE_MSG_LENGTH,
        START_ARC4,
        ARC4,
		  ARC4_DONE,
        FETCH_PT,
        VALIDATE,
        DONE
    } state_t;

    state_t present_state;
	 
	     pt_mem pt (
        .address(pt_addr),
        .clock(clk),
        .data(pt_wrdata),
        .wren(pt_wren),
        .q(pt_rddata)
    );

    arc4 a4 (
        .clk(clk),
        .rst_n(rst_n),
        .en(en_arc4),
        .rdy(rdy_arc4),
        .key(key),
        .ct_addr(ct_addr_arc4),
        .ct_rddata(ct_rddata),
        .pt_addr(pt_addr_arc4),
        .pt_rddata(pt_rddata),
        .pt_wrdata(pt_wrdata),
        .pt_wren(pt_wren),
		  .req(req_arc4)
    );
	 
	 assign rdy = (present_state == IDLE) || (present_state == DONE);
	 assign start = rdy && en;
	 
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            present_state <= IDLE;
            key   <= odd ? 24'h000001 : 24'h000000;
				i <= 8'd1;
				en_arc4 <= 1'd0;
				message_length <= 8'd0;
				key_valid <= 1'd1;
				key_check <= 1'd0;
				crack_done <= 1'd0;
        end
		  
		  else if (stop) begin
				present_state <= DONE;
				crack_done <= 1'd0;
		end
				
        else begin
				case(present_state)
					IDLE: begin
						present_state <= start ? FETCH_MSG_LENGTH : IDLE;
						key   <= odd ? 24'h000001 : 24'h000000;
						i <= 8'd1;
						en_arc4 <= 1'd0;
						message_length <= 8'd0;
						key_valid <= 1'd1;
						key_check <= 1'd0;
						crack_done <= 1'd0;
					end
					FETCH_MSG_LENGTH: begin
						present_state <= CAPTURE_MSG_LENGTH;
						i <= i;
						en_arc4 <= 1'd0;
						message_length <= message_length;
						key_valid <= 1'd1;
						key_check <= 1'd0;
						crack_done <= 1'd0;
					end
					CAPTURE_MSG_LENGTH: begin
						present_state <= START_ARC4;
						i <= i;
						en_arc4 <= 1'd0;
						message_length <= ct_rddata;
						key_valid <= 1'd1;
						key_check <= 1'd0;
						crack_done <= 1'd0;
					end
					START_ARC4: begin
						present_state <= rdy_arc4 ? START_ARC4 : ARC4;
						en_arc4 <= 1'd1;
						message_length <= message_length;
						key_valid <= 1'd1;
						key_check <= 1'd0;
						crack_done <= 1'd0;
					end
					ARC4:begin
						present_state <= rdy_arc4 ? FETCH_PT : ARC4;
						en_arc4 <= 1'd0;
						message_length <= message_length;
						key_valid <= 1'd1;
						key_check <= 1'd0;
						crack_done <= 1'd0;
					end
					FETCH_PT:begin
						present_state <= VALIDATE;
						en_arc4 <= 1'd0;
						key_check <= key_check;
						crack_done <= 1'd0;
					end
					VALIDATE:begin
						case({key_check, key_valid})
							2'b11: begin
								present_state <= DONE;
								key <= key;
								i <= i;
								crack_done <= 1'd1;
							end
							2'b10: begin
								present_state <= START_ARC4;
								key <= key + 2;
								i <= 8'd1;
							end
							2'b01: begin
								present_state <= FETCH_PT;
								key <= key;
								i <= i + 1;
							end
							2'b00: begin
								present_state <= START_ARC4;
								key <= key + 2;
								i <= 8'd1;
							end
						endcase
						en_arc4 <= 1'd0;	
						key_valid <= (pt_rddata < 'h20 || pt_rddata > 'h7e) ? 1'd0 : 1'd1;
						key_check <= (i == message_length);
					end
					DONE:begin
						key   <= key;
						i <= 8'd1;
						en_arc4 <= 1'd0;
						message_length <= message_length;
						key_valid <= key_valid && key_check;
						key_check <= key_check;
					end
				endcase
			end
		end
            

    always_comb begin
		  ct_addr = 8'd0;
		  pt_addr = 8'd0;
		  plaintext_rddata = 8'd0;
		  req = 1'd0;
        case (present_state)
            IDLE: begin
                ct_addr = 8'd0;
					 pt_addr = 8'd0;
					 plaintext_rddata = 8'd0;
					 req = 1'd0;
            end
            FETCH_MSG_LENGTH: begin
                ct_addr = 8'd0;
					 pt_addr = 8'd0;
					 plaintext_rddata = 8'd0;
					 req = 1'd1;
            end
				CAPTURE_MSG_LENGTH: begin
                ct_addr = 8'd0;
					 pt_addr = 8'd0;
					 plaintext_rddata = 8'd0;
					 req = 1'd0;
            end
            START_ARC4: begin
                ct_addr = ct_addr_arc4;
					 pt_addr = pt_addr_arc4;
					 plaintext_rddata = 8'd0;
					 req = req_arc4;
            end
				ARC4: begin
					 ct_addr = ct_addr_arc4;
					 pt_addr = pt_addr_arc4;
					 plaintext_rddata = 8'd0;
					 req = req_arc4;
				end
            ARC4_DONE: begin
					 ct_addr = ct_addr_arc4;
					 pt_addr = pt_addr_arc4;
					 plaintext_rddata = 8'd0;
					 req = req_arc4;
            end
            FETCH_PT: begin
					 ct_addr = ct_addr;
					 pt_addr = i;
					 plaintext_rddata = 8'd0;
					 req = 1'd0;
            end
            VALIDATE: begin
					 ct_addr = ct_addr;
					 pt_addr = pt_addr;
					 plaintext_rddata = 8'd0;
					 req = 1'd0;
            end
            DONE: begin
					 ct_addr = ct_addr;
					 pt_addr = plaintext_address;
					 plaintext_rddata = pt_rddata;
					 req = 1'd0;
            end
				default: begin
					 ct_addr = ct_addr;
					 pt_addr = pt_addr;
					 plaintext_rddata = 8'd0;
					 req = 1'd0;
				end
        endcase
    end
endmodule 