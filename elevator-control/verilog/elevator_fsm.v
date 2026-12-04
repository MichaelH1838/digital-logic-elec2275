// Elevator FSM: state register + next-state logic
// estop holds the elevator on its current floor until it is released

module elevator_fsm (
    input  wire       clk,
    input  wire       rst_n,   // active-low reset, starts on floor 1
    input  wire       step,    // move one transition when high (1 clk pulse)
    input  wire       estop,   // emergency stop: freeze state
    input  wire       C, D, E, F, K,
    output reg  [1:0] floor    // {A,B}
);
    wire DA, DB;

    elevator_next_state ns (
        .A(floor[1]), .B(floor[0]),
        .C(C), .D(D), .E(E), .F(F), .K(K),
        .DA(DA), .DB(DB)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            floor <= 2'b00;
        else if (step && !estop)
            floor <= {DA, DB};
    end
endmodule
