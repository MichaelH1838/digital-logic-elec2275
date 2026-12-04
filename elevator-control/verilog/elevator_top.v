// DE10-Lite top level
// SW[0]=C SW[1]=D SW[2]=E SW[3]=F SW[4]=K SW[9]=emergency stop
// KEY[0] = step (press to move), KEY[1] = reset
// HEX0 = current floor, LEDR[1:0] = state bits, LEDR[9] = e-stop on

module elevator_top (
    input  wire       MAX10_CLK1_50,
    input  wire [1:0] KEY,     // active-low push buttons
    input  wire [9:0] SW,
    output wire [7:0] HEX0,    // active-low, HEX0[7] = decimal point
    output wire [9:0] LEDR
);
    wire clk   = MAX10_CLK1_50;
    wire rst_n = KEY[1];

    // sync + debounce KEY[0], then make a 1-clock pulse on each press
    reg [1:0]  key_sync   = 2'b00;
    reg [19:0] cnt        = 20'd0;   // ~20 ms at 50 MHz
    reg        key_stable = 1'b0;
    reg        key_prev   = 1'b0;
    always @(posedge clk) begin
        key_sync <= {key_sync[0], ~KEY[0]};
        if (key_sync[1] == key_stable) cnt <= 0;
        else begin
            cnt <= cnt + 1'b1;
            if (&cnt) key_stable <= key_sync[1];
        end
        key_prev <= key_stable;
    end
    wire step = key_stable & ~key_prev;

    wire [1:0] floor;
    elevator_fsm fsm (
        .clk(clk), .rst_n(rst_n), .step(step), .estop(SW[9]),
        .C(SW[0]), .D(SW[1]), .E(SW[2]), .F(SW[3]), .K(SW[4]),
        .floor(floor)
    );

    wire [0:6] seg;            // seg[0] = a ... seg[6] = g
    seven_seg_floor disp (.floor(floor), .seg(seg));
    assign HEX0[6:0] = {seg[6], seg[5], seg[4], seg[3], seg[2], seg[1], seg[0]}; // HEX0[0] = a
    assign HEX0[7] = 1'b1;   // decimal point off

    assign LEDR[1:0] = floor;
    assign LEDR[8:2] = 7'b0;
    assign LEDR[9]   = SW[9];
endmodule
