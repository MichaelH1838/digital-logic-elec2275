// Testbench for the elevator
// 1) checks the next-state logic against every row of the state table
// 2) runs a few real sequences through the FSM (moving, e-stop, reset)
`timescale 1ns/1ps

module tb_elevator;
    // ---------- part 1: exhaustive state table check ----------
    reg  A, B, C, D, E, F, K;
    wire DA, DB;
    elevator_next_state dut_ns (.A(A), .B(B), .C(C), .D(D), .E(E), .F(F), .K(K), .DA(DA), .DB(DB));

    reg [1:0] table_mem [0:127];
    integer i, checked, errors;

    // ---------- part 2: FSM ----------
    reg clk = 0, rst_n = 0, step = 0, estop = 0;
    reg c, d, e, f, k;
    wire [1:0] floor;
    wire [0:6] seg;
    elevator_fsm    dut (.clk(clk), .rst_n(rst_n), .step(step), .estop(estop),
                         .C(c), .D(d), .E(e), .F(f), .K(k), .floor(floor));
    seven_seg_floor disp (.floor(floor), .seg(seg));
    always #5 clk = ~clk;

    // press "step" once with the given buttons {C,D,E,F,K}
    task press(input [4:0] btn);
        begin
            {c, d, e, f, k} = btn;
            @(negedge clk) step = 1;
            @(negedge clk) step = 0;
        end
    endtask

    task expect_floor(input [1:0] want, input [8*40-1:0] msg);
        begin
            if (floor !== want) begin
                $display("FAIL: %0s  (floor=%b, expected %b)", msg, floor, want);
                errors = errors + 1;
            end else
                $display("pass: %0s", msg);
        end
    endtask

    initial begin
        errors = 0; checked = 0;
        $readmemb("state_table.mem", table_mem);

        for (i = 0; i < 128; i = i + 1) begin
            {A, B, C, D, E, F, K} = i[6:0];
            #1;
            if (table_mem[i][1] !== 1'bx) begin
                checked = checked + 1;
                if (DA !== table_mem[i][1]) begin
                    $display("FAIL row %0d (ABCDEFK=%b): DA=%b expected %b", i, i[6:0], DA, table_mem[i][1]);
                    errors = errors + 1;
                end
            end
            if (table_mem[i][0] !== 1'bx) begin
                checked = checked + 1;
                if (DB !== table_mem[i][0]) begin
                    $display("FAIL row %0d (ABCDEFK=%b): DB=%b expected %b", i, i[6:0], DB, table_mem[i][0]);
                    errors = errors + 1;
                end
            end
        end
        $display("State table: %0d next-state bits checked, %0d errors", checked, errors);

        // sequences (inputs are {C,D,E,F,K})
        c = 0; d = 0; e = 0; f = 0; k = 0;
        #12 rst_n = 1;
        expect_floor(2'b00, "reset starts on floor 1");
        press(5'b01000); expect_floor(2'b01, "inside button 2: floor 1 -> 2");
        press(5'b10000); expect_floor(2'b00, "button 3 without key: denied, back to 1");
        press(5'b10001); expect_floor(2'b10, "button 3 with key: floor 1 -> 3");
        press(5'b00011); expect_floor(2'b01, "call from 2 with key on: 3 -> 2");
        press(5'b00000); expect_floor(2'b00, "no requests: returns to floor 1");
        press(5'b00100); expect_floor(2'b10, "call from 3 (no key needed): 1 -> 3");
        estop = 1;
        press(5'b00010); expect_floor(2'b10, "e-stop on: call ignored, stays on 3");
        estop = 0;
        press(5'b00010); expect_floor(2'b01, "e-stop off: call from 2 works again");
        if (seg !== 7'b0010010) begin $display("FAIL: display should show 2"); errors = errors + 1; end
        else $display("pass: display shows 2");
        rst_n = 0; #10 rst_n = 1;
        expect_floor(2'b00, "reset goes back to floor 1");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
