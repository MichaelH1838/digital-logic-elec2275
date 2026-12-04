// Shows the current floor (1-3) on a seven-segment display
// Active-low segments in order {a,b,c,d,e,f,g}, same codes as the original lab table

module seven_seg_floor (
    input  wire [1:0] floor,
    output reg  [0:6] seg
);
    always @(*) begin
        case (floor)
            2'b00:   seg = 7'b1001111; // 1
            2'b01:   seg = 7'b0010010; // 2
            2'b10:   seg = 7'b0000110; // 3
            default: seg = 7'b1111110; // "-" (unused state)
        endcase
    end
endmodule
