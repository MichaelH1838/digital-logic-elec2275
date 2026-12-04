# 4-bit Adder/Subtractor with Seven-Segment Display

A 4-bit adder/subtractor built around a 7483 4-bit binary adder, with the result shown as a two-digit decimal number (0-15) on the DE10-Lite's seven-segment displays.

## How it works

- **Adder/subtractor (`addSub.bdf`):** each B input goes through an XOR gate with the `Mode` (M) signal, and M also feeds the adder's carry-in.
  - M = 0 → A + B
  - M = 1 → B is inverted and 1 is added (two's complement) → A - B
- **Display (`sevenSeg.v`):** a Verilog `case` statement turns the 4-bit result into two seven-segment digits (tens and ones). The displays are active-low, so 0 = segment on.
- **Top level (`output_files/overallAdder.bdf`):** connects the switches, the adder/subtractor, LEDs for the binary result, and the seven-segment module.

![Adder/subtractor BDF](images/addSub_bdf.png)

![Top-level BDF](images/top_level_bdf.png)

Running on the board:

<img src="images/de10_lite_running.jpg" width="350">

## Files

| File | What it is |
|---|---|
| `overallAdder.qpf` / `.qsf` | Quartus project and settings (includes all pin assignments) |
| `addSub.bdf` / `.bsf` | Adder/subtractor schematic and its symbol |
| `sevenSeg.v` / `.bsf` | Seven-segment decoder (Verilog) and its symbol |
| `output_files/overallAdder.bdf` | Top-level schematic |
| `Waveform1.vwf`, `sevenSeg.vwf` | Simulation waveforms |

## Running it

Open `overallAdder.qpf` in Quartus Prime (made in 18.1 Lite), compile, and program a DE10-Lite. Inputs A and B and Mode are on the slide switches.
