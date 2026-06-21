module arbiter(
    input  logic        clk,
    input  logic        rst_n,
    input  logic        req1,
    output logic        grant1,
    input  logic [7:0]  addr1,
    input  logic        req2,
    output logic        grant2,
    input  logic [7:0]  addr2,
    output logic [7:0]  addr_out
);

    assign addr_out = req1 ? addr1 : req2 ? addr2 : 8'd0;
	 
	 always_ff @(posedge clk) begin
		grant1 <= req1;
		grant2 <= req2;
	 end

endmodule
