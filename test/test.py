# SPDX-FileCopyrightText: © 2026 Elliott Hooper
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

COUNTER, COUNTDOWN, RUNNING_LIGHT, MULTIPLY, FIBONACCI = range(5)
SHOW_ACCUM = 0b00 << 4


async def start(dut, program):
    """Pick a program, reset the CPU, and show the accumulator on uo_out."""
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())
    dut.ena.value = 1
    dut.uio_in.value = 0
    dut.ui_in.value = SHOW_ACCUM | program
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1


async def accum_trace(dut, cycles):
    """Return the list of distinct accumulator values seen, in order."""
    seen = []
    for _ in range(cycles):
        await ClockCycles(dut.clk, 1)
        v = dut.uo_out.value
        if not v.is_resolvable:
            continue
        v = int(v)
        if not seen or seen[-1] != v:
            seen.append(v)
    return seen


@cocotb.test()
async def test_counter(dut):
    await start(dut, COUNTER)
    seen = await accum_trace(dut, 40)
    dut._log.info(f"counter: {seen}")
    assert seen[:6] == [0, 1, 2, 3, 4, 5]


@cocotb.test()
async def test_countdown(dut):
    await start(dut, COUNTDOWN)
    seen = await accum_trace(dut, 60)
    dut._log.info(f"countdown: {seen}")
    assert seen[-11:] == [10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0]


@cocotb.test()
async def test_running_light(dut):
    await start(dut, RUNNING_LIGHT)
    seen = await accum_trace(dut, 60)
    dut._log.info(f"running light: {seen}")
    lights = [1, 2, 4, 8, 16, 32, 64, 128]
    assert seen[seen.index(1):seen.index(1) + 8] == lights


@cocotb.test()
async def test_multiply(dut):
    await start(dut, MULTIPLY)
    await ClockCycles(dut.clk, 200)
    dut._log.info(f"multiply: accumulator = {int(dut.uo_out.value)}")
    assert int(dut.uo_out.value) == 42


@cocotb.test()
async def test_fibonacci(dut):
    await start(dut, FIBONACCI)
    seen = await accum_trace(dut, 300)
    dut._log.info(f"fibonacci: {seen}")
    fib = [1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144, 233]
    it = iter(seen)
    assert all(n in it for n in fib), "Fibonacci numbers missing or out of order"


@cocotb.test()
async def test_pc_on_uio(dut):
    await start(dut, COUNTDOWN)
    await ClockCycles(dut.clk, 60)
    assert int(dut.uio_oe.value) == 0xFF
    assert int(dut.uio_out.value) == 4   # countdown parks on its GOTO 4
