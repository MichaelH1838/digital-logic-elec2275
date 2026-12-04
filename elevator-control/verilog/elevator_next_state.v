// Next-state logic for the 3-floor elevator (from the K-maps)
// State {A,B}: floor 1 = 00, floor 2 = 01, floor 3 = 10
// C,D = inside floor buttons, E,F = outside call buttons, K = key for floor 3

module elevator_next_state (
    input  wire A, B,     // present state
    input  wire C, D,     // inside buttons
    input  wire E, F,     // call buttons
    input  wire K,        // key override
    output wire DA, DB    // next state
);
    assign DA = (~A & ~B & ~D & E) | (~A & ~B & C & ~F & K) | (B & D & E) | (B & C & K) | (C & E);

    // Corrected DB: the old A'B'F + B'C'F terms are replaced by B'F
    // (the old version sent the elevator to floor 1 instead of floor 2
    //  when it was on floor 3, the key was on, and someone called from floor 2)
    assign DB = (~B & F) | (~B & D) | (C & F & ~K) | (D & F);
endmodule
