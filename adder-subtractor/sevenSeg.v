//seven segment Verilog code
//Michael Harrington

module sevenSeg(input [3:0]Q, output reg [0:6] A, output reg [0:6] B);
	always @(Q) begin		//anytime the input Q changes
		case (Q)
			0: begin                //to display a 0
				A = 7'b1111111;       //A should be 1111111 (from your table) to turn off display
				B = 7'b0000001;       //B should be 0000001 (from your table) to display a 0
				end
			1: begin                //to display a 1
				A = 7'b1111111;       //A should be 1111111 (from your table) to turn off display
				B = 7'b1001111;       //B should be 1001111 (from your table) to display a 1
				end
			2: begin                //to display a 2
				A = 7'b1111111;       //A should be 1111111 (from your table) to turn off display
				B = 7'b0010010;       //B should be 0010010 (from your table) to display a 2
				end
			3: begin
				A = 7'b1111111;
				B = 7'b0000110;
				end
			4: begin
				A = 7'b1111111;
				B = 7'b1001100;
				end
			5: begin
				A = 7'b1111111;
				B = 7'b0100100;
				end
			6: begin
				A = 7'b1111111;
				B = 7'b0100000;
				end
			7: begin
				A = 7'b1111111;
				B = 7'b0001111;
				end
			8: begin
				A = 7'b1111111;
				B = 7'b0000000;
				end
			9: begin
				A = 7'b1111111;
				B = 7'b0001100;
				end
			10: begin
				A = 7'b1001111;
				B = 7'b0000001;
				end
			11: begin
				A = 7'b1001111;
				B = 7'b1001111;
				end
			12: begin
				A = 7'b1001111;
				B = 7'b0010010;
				end
			13: begin
				A = 7'b1001111;
				B = 7'b0000110;
				end
			14: begin
				A = 7'b1001111;
				B = 7'b1001100;
				end
			15: begin
				A = 7'b1001111;
				B = 7'b0100100;
				end
			
		endcase
	end
endmodule 	
