# Elevator Control (FSM) - ELEC 2275 Final Project

A 3-floor elevator controller designed as a finite state machine and run on a DE10-Lite FPGA board. The current floor shows on a seven-segment display.

## Requirements

- Travels between 3 floors
- Inside buttons (pick a floor) and outside call buttons (call the elevator to your floor)
- Floor 3 is locked unless a **key override** input is on (but the elevator can still pick someone up from floor 3 without the key)
- **Emergency stop** overrides everything and holds the elevator on its current floor until it's turned off

## Design

**States:** 2 bits (A, B) for the current floor: Floor 1 = `00`, Floor 2 = `01`, Floor 3 = `10`.

**Inputs:**

| Signal | Meaning |
|---|---|
| C, D | Inside floor-select buttons |
| E, F | Outside call buttons |
| K | Key override for floor 3 |
| CLR | Emergency stop (clears the flip-flops) |

**Steps I took:**
1. Wrote a full state table (2 state bits + 5 inputs = 128 rows) with don't cares for unused states and impossible input combos
2. Drew the state diagram
3. Used K-maps to simplify the next-state logic
4. Built the circuit in Quartus with a 7474 dual D flip-flop holding the state, then simulated and tested it on the board

### State diagram
![State diagram](images/state_diagram.jpg)

### Next-state equations (from K-maps)

```
DA = A'B'D'E + A'B'CF'K + BDE + BCK + CE
DB = A'B'F + B'C'F + B'D + CFK' + DF      <- original (has a bug, see update below)
DB = B'F + B'D + CFK' + DF                <- corrected
```

| DA | DB |
|---|---|
| ![K-map DA](images/kmap_DA.png) | ![K-map DB](images/kmap_DB.png) |

### Next-state logic block
![System block diagram](images/system_block_diagram.png)

### Top level
The next-state logic is packaged as a symbol and feeds a 7474 D flip-flop. The flip-flop outputs (current floor) loop back into the logic and also go into the seven-segment display module.

![Top-level BDF](images/top_level_bdf.png)

### Simulation
![Waveform](images/waveform.png)

## 2026 update: verified Verilog version

I came back to this project and rewrote it in synthesizable Verilog with a self-checking testbench (in [`verilog/`](verilog/)). Checking the design against the full state table turned up three things to fix:

1. **Bug in DB.** On floor 3 with the key on and a call from floor 2 (ABCDEFK = 1010011), the old DB equation gave floor 1 instead of floor 2. The terms `A'B'F + B'C'F` simplify to `B'F` once that row is fixed, so the corrected equation is also smaller. DA was already correct.
2. **Typo in the state table.** One row (ABCDEFK = 0010000) said the elevator goes to floor 3 without the key. The equations were right on this row, so it was only a typo.
3. **Display code.** The original `sevenSeg_floor.v` used `wait` statements, which simulate but can't be built into hardware. The new `seven_seg_floor.v` is plain combinational logic.

| File | What it is |
|---|---|
| `verilog/elevator_next_state.v` | Next-state logic (DA, DB) with the corrected equation |
| `verilog/elevator_fsm.v` | 2-bit state register + emergency stop (holds the floor) + reset |
| `verilog/seven_seg_floor.v` | Floor number to seven-segment (active-low) |
| `verilog/elevator_top.v` | DE10-Lite top level: switches for buttons/key/e-stop, debounced KEY0 to step, HEX0 shows the floor |
| `verilog/tb_elevator.v` | Testbench: checks all 108 defined next-state bits in the state table, then runs move / key / e-stop / reset sequences |
| `verilog/state_table.mem` | The state table (with the typo fixed), read by the testbench |

Run the testbench with [Icarus Verilog](https://steveicarus.github.io/iverilog/):

```bash
cd verilog
iverilog -g2012 -o sim tb_elevator.v elevator_fsm.v elevator_next_state.v seven_seg_floor.v
vvp sim
```

```
State table: 108 next-state bits checked, 0 errors
pass: reset starts on floor 1
pass: inside button 2: floor 1 -> 2
...
ALL TESTS PASSED
```

With the original DB equation swapped back in, the testbench fails on exactly row 83 (ABCDEFK = 1010011).

## Original 2024 files

| File | What it is |
|---|---|
| `sevenSeg_floor.v` | Original seven-segment display module (uses `wait`, simulation only) |
| `images/` | Schematics, state diagram, K-maps, and waveform from the project |

> The original Quartus project files (.bdf schematics) for this design aren't included here, so the screenshots above document the design.

## Testing

Tested on the DE10-Lite: the floor and call buttons and the key were mapped to switches, and the emergency stop was mapped to the CLR switch. Flipping CLR stopped the elevator on its current floor, and it went back to normal once CLR was turned off.
