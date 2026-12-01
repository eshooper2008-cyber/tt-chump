## How it works

CHUMP-8 is an 8-bit accumulator CPU, extended from the 4-bit breadboard CHUMP design. It has:

- an 8-bit program counter (PC) and a 12-bit-wide program ROM holding five built-in programs
- a 74181-style ALU with one shared 8-bit adder (16 arithmetic and 16 logic functions)
- an 8-bit accumulator, a 9-bit address register (8-bit address plus write-enable), and 16 bytes of RAM

Each 12-bit instruction is `opcode (3 bits) · it (1 bit) · value (8 bits)`. If `it` is 1 the instruction uses the RAM byte at the current address instead of the value.

| Opcode | Instruction | Effect |
|---|---|---|
| 000 | LOAD | A = value |
| 001 | ADD | A = A + value |
| 010 | SUBTRACT | A = A - value |
| 011 | STORETO | RAM[value] = A |
| 100 | READ | point the address register at RAM[value] |
| 110 | GOTO | PC = value |
| 111 | IFZERO | if A == 0, PC = value |

The CPU runs one instruction per clock cycle.

## How to test

1. Set `ui[2:0]` to choose a program: 0 = counter, 1 = countdown, 2 = running light, 3 = multiply (7 x 6), 4 = fibonacci.
2. Set `ui[5:4]` to choose what the outputs show: 00 = accumulator, 01 = RAM data, 10 = MUX (operand), 11 = instruction opcode bits.
3. Pulse `rst_n` low, then let it run. Use a slow clock (a few Hz) to watch the accumulator on the LEDs.
4. The program counter is always visible on `uio[7:0]`.

Expected results with `ui[5:4] = 00`: the counter counts up; countdown goes 10 to 0 and stops; the running light walks 1, 2, 4 ... 128 and repeats; multiply ends on 42; fibonacci shows 1, 2, 3, 5, 8, 13 ... 233.

## External hardware

None required. LEDs on the outputs and a slow clock make the programs easy to watch.
