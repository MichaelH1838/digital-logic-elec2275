//seven segment
//inputs are Q (Q3, Q2, Q1, Q0)
//outputs are A (A0 to A6) and B (B0 to B6) to match your table
//the case statement allows you to perform different operations based on your input

module sevenSeg(input [3:0]Q, input clk, output reg [0:6] N);
	always @(Q) begin		//anytime the input Q changes
		case (Q)
			0: begin                //to display a 1
				N = 7'b0010010;
				wait (clk == 1)
				wait (clk == 0)
				wait (clk == 1)
				wait (clk == 0)
				N = 7'b1001111;      //B should be 1001111 (from your table) to display a 1
				end	
			1: begin                //to display a 2
				N = 7'b0010010;       //B should be 0010010 (from your table) to display a 2
				end	
			2: begin   
            N = 7'b0001100;
				wait (clk == 1)
				wait (clk == 0)
				wait (clk == 1)
				wait (clk == 0)
				N = 7'b1001111;			//to display a 3
            end				//A should be 1111111 (from your table) to turn off display
		endcase
	end
endmodule 	