![](../../workflows/gds/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/docs/badge.svg)

# CHUMP-8: an 8-bit CPU on real silicon

CHUMP-8 is an 8-bit accumulator CPU that I took from a 4-bit breadboard computer, to an FPGA, to an ASIC built in IHP's open-source 130 nm process through [Tiny Tapeout](https://tinytapeout.com). The whole CPU (program counter, a 74181-style ALU, an accumulator, 16 bytes of RAM and a program ROM with five built-in programs) fits in a single 202 × 155 µm Tiny Tapeout tile.

**[Open the interactive 3D chip viewer](https://eshooper2008-cyber.github.io/tt-chump/)**

![The finished layout next to the same layout with each module highlighted](docs/images/chip_overlay.jpg)

*Left: the chip as the Tiny Tapeout viewer shows it, with every metal layer on. Right: the same layout with every standard cell colored by the part of the CPU it implements.*

---

## Contents

1. [Where this came from](#where-this-came-from)
2. [Architecture](#architecture)
3. [From FPGA to ASIC: what I had to change](#from-fpga-to-asic-what-i-had-to-change)
4. [Down to the gates](#down-to-the-gates)
5. [The chip](#the-chip)
6. [Verification](#verification)
7. [Using the chip](#using-the-chip)
8. [Building it yourself](#building-it-yourself)

---

## Where this came from

| Stage | What it was |
|---|---|
| **4-bit CHUMP** | A breadboard computer built from TTL chips, with its program stored in an EEPROM |
| **CHUMP-8 on FPGA** | My 8-bit extension, written in Verilog and running on a Gowin FPGA board ([chump-8bit-cpu](https://github.com/eshooper2008-cyber/chump-8bit-cpu)) |
| **CHUMP-8 ASIC** (this repo) | The same CPU, reworked so it can be manufactured as a chip |

---

## Architecture

![Top-level block diagram of the CHUMP module](docs/images/block_diagram.png)

Every instruction is 12 bits: `opcode (3) · it (1) · value (8)`. When the `it` bit is 1, the instruction uses the RAM byte at the current address instead of `value`.

| Opcode | Instruction | What it does |
|:---:|---|---|
| `000` | LOAD | A = value |
| `001` | ADD | A = A + value |
| `010` | SUBTRACT | A = A − value |
| `011` | STORETO | RAM[value] = A |
| `100` | READ | point the address register at RAM[value] |
| `110` | GOTO | PC = value |
| `111` | IFZERO | if A = 0, PC = value |

| Module | Job |
|---|---|
| `PC` | 8-bit program counter. It counts up each cycle or loads a jump target |
| `PROGRAM_EEPROM` | Program ROM holding five programs, selected by input pins |
| `CONTROL` | Turns the 4-bit opcode into ALU function, mode, carry and write-enable signals |
| `MUX` | Chooses the instruction's value or the RAM byte as the operand |
| `ALU` | 74181-style ALU with 16 arithmetic and 16 logic functions |
| `ACCUM` | 8-bit accumulator |
| `ADDR` | Address register: an 8-bit address plus the RAM write-enable bit |
| `RAM` | 16 × 8-bit RAM, written on the clock edge |

The CPU runs one instruction per clock cycle.

---

## From FPGA to ASIC: what I had to change

An FPGA forgives a lot that a real chip won't. These are the changes I made to get CHUMP-8 to build into a chip that works.

### 1. The RAM had a race condition

On the FPGA, the RAM wrote inside an `always @(*)` block, which builds 2,048 latches that write whenever `WE_n` is low. ADDR updates the address and `WE_n` on the same clock edge that ACCUM changes, so for a moment the latches can write the wrong value to the wrong address. In simulation the multiply program gave **49 instead of 42**: the loop counter (7) leaked into the result.

I changed the write to happen on the clock edge (`always @(posedge CLK)`). That removes the race completely, and all five programs now give the right answers.

### 2. The RAM was far too big

256 bytes of latch RAM came to almost **7,000 cells**, much more than a whole tile can hold. My programs only use addresses 0–2, so I cut the RAM to 16 bytes and used the bottom 4 bits of the address. That brought the RAM to **536 cells**, about 13× smaller.

### 3. Real reset instead of `initial`

A chip ignores `initial` blocks: its flip-flops power up as random 0s and 1s. I added an active-low `rst_n` to the PC, accumulator and address register. The address register resets to `9'h100`, which keeps write-enable off so reset can't cause a stray write. RAM isn't reset, so the multiply and fibonacci programs now clear the RAM they use before reading it.

### 4. One clock

The FPGA design made its clock by taking a bit of a counter (`counter[18]`). ASIC timing tools need a single clean clock going straight to every flip-flop, so the CPU now runs directly on the Tiny Tapeout clock. The board can supply a slow clock for watching the programs run.

### 5. An ALU with one adder instead of sixteen

My first ALU listed all 16 arithmetic cases separately, and synthesis built a separate 8-bit adder for each one: **847 cells**. I rebuilt it the way the 74181 works internally:

- each function code picks two operands, X from `S[1:0]` and Y from `S[3:2]`
- a single adder computes `X + Y + Cn`
- logic mode outputs `~(X ^ Y)`

That came to **129 cells**. I checked the new ALU against the old one on all 4,194,304 input combinations (every `A`, `B`, `S`, `M` and `Cn`), and every output matched.

### 6. Fitting 8 output pins

The FPGA version had about 45 output signals, but a Tiny Tapeout tile only has 8 dedicated outputs. I added a wrapper (`project.v`) with an output selector:

- `ui[5:4]` chooses whether the outputs show the accumulator, RAM data, the MUX output or the opcode
- the program counter always appears on the 8 bidirectional pins

### 7. Small things the tools caught

- Verilator refused a module named `TOP`, because that name is reserved inside Verilator, so the top module is now `CHUMP`.
- I connected the ALU's unused carry-out and marked unused signals, so the design passes `verilator --lint-only -Wall` with no warnings.

![Cell counts before and after the changes](docs/images/gate_reduction.png)

The program ROM got bigger on purpose. It went from one hard-coded program to five selectable ones.

---

## Down to the gates

### One bit of the ALU

The new ALU is the same slice repeated 8 times, with the carry chained from one bit to the next. Each slice has two 4-way muxes (which choose X and Y), a full adder, and an XOR that switches between arithmetic and logic mode:

![Gate-level schematic of one ALU bit](docs/images/gates_ALU_bit.png)

[Full 8-bit ALU at gate level (zoomable SVG)](docs/images/gates_ALU.svg)

### Program counter

An 8-bit incrementer (the chain of XOR and AND gates) with a load mux for jumps, plus 8 flip-flops:

![Gate-level schematic of the program counter](docs/images/gates_PC.png)

---

## The chip

![Final layout render from the build](docs/images/chip_render.png)

| | |
|---|---|
| Process | IHP SG13CMOS5L, 130 nm (open-source PDK) |
| Tile | 1 × 1, 202.08 × 154.98 µm |
| Standard cells | 1,499 (plus filler and decap) |
| Flip-flops | 165 |
| Placement density | 85.8% of the core area |
| Clock target | 10 MHz, with +8.0 ns worst-case setup slack |
| Estimated power | about 1.2 mW |

The placement density is the area of the cells divided by the area available for them:

$$
\frac{24{,}823\ \mu\text{m}^2 \text{ of cells}}{28{,}942\ \mu\text{m}^2 \text{ of core}} \approx 85.8\%
$$

### What each part of the layout is

The place-and-route tools flatten the design and rename almost every gate (to names like `_1049_`), so the layout doesn't directly say which module a gate came from. To work it out, I wrote a script that:

1. **Labels the flip-flops by the signal each one drives:** RAM, accumulator, program counter or address register.
2. **Labels every other gate by its connections:** it traces where each gate's signals come from and where they go. For example, gates whose outputs only reach the program counter belong to the PC. Gates whose inputs come only from RAM bits form the RAM's read mux.
3. **Colors each cell** at its real position from the final placement file (DEF).

![Every standard cell colored by module](docs/images/chip_module_map.png)

What the map shows:

- **The RAM takes up almost half the chip.** That's 128 flip-flops plus the decoder and read mux around them. Storage costs the most area by far, which is why cutting the RAM to 16 bytes mattered so much.
- **The tools grouped each module together on their own.** No one told them where things should go. They placed the RAM at the bottom, the ALU on the left, and the program ROM and control on the right, because keeping connected gates close shortens the wires.
- **The black blocks are the clock tree.** These buffers spread the clock evenly to all 165 flip-flops.
- **The gray cells are filler and decap.** Filler cells keep the density on the die even. Decap cells are small capacitors that steady the power supply.

Because the gates are labeled by tracing their connections, the borders between modules are approximate. Gates shared by several modules land in whichever group fits best.

---

## Verification

The design is checked three ways on every push, using GitHub Actions:

1. **RTL simulation** (`test/test.py`, cocotb + Icarus Verilog). It runs all five programs from reset:

   | Test | Checks |
   |---|---|
   | counter | accumulator counts 0, 1, 2, 3, 4, 5 … |
   | countdown | 10 → 0, then stops |
   | running light | 1, 2, 4 … 128, then wraps around |
   | multiply | ends on **42** (7 × 6) |
   | fibonacci | 1, 2, 3, 5, 8 … 233 in order |
   | PC pins | `uio` shows the program counter |

2. **Gate-level simulation:** the same tests run on the final netlist after place and route.
3. **Tiny Tapeout precheck:** confirms the layout follows the manufacturing and pin rules.

---

## Using the chip

| Pins | Function |
|---|---|
| `ui[2:0]` | Program: 0 counter, 1 countdown, 2 running light, 3 multiply, 4 fibonacci |
| `ui[5:4]` | Output view: 00 accumulator, 01 RAM data, 10 MUX output, 11 opcode |
| `uo[7:0]` | The selected view |
| `uio[7:0]` | Program counter (always outputs) |
| `rst_n` | Hold low to reset. Pulse it after changing the program |

Use a clock of a few Hz to watch the programs on LEDs.

---

## Building it yourself

```bash
# Simulate (needs Icarus Verilog and Python)
cd test
pip install -r requirements.txt
make

# Lint
verilator --lint-only -Wall --top-module tt_um_eshooper_chump src/*.v
```

The full ASIC build (synthesis, place and route, GDS) runs automatically in GitHub Actions. Every push produces a new layout and an updated viewer.

## Repository layout

```
src/        Verilog: project.v (pin wrapper), CHUMP.v (CPU top) and one file per module
test/       cocotb testbench
docs/       Datasheet (info.md) and the images in this README
info.yaml   Tiny Tapeout project settings and pinout
```

---

Built by Elliott Hooper · [LinkedIn](https://www.linkedin.com/in/elliott-hooper-93b55b39a)
