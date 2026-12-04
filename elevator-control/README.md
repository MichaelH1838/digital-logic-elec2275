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
DB = A'B'F + B'C'F + B'D + CFK' + DF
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

## Files

| File | What it is |
|---|---|
| `sevenSeg_floor.v` | Verilog module that shows the current floor number on the seven-segment display |
| `images/` | Schematics, state diagram, K-maps, and waveform from the project |

> The original Quartus project files (.bdf schematics) for this design aren't included here, so the screenshots above document the design.

## Testing

Tested on the DE10-Lite: the floor and call buttons and the key were mapped to switches, and the emergency stop was mapped to the CLR switch. Flipping CLR stopped the elevator on its current floor, and it went back to normal once CLR was turned off.
