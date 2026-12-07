# Asynchronous FIFO Design using Verilog

## Overview
This project implements an **Asynchronous FIFO (First-In First-Out)** using Verilog HDL. The FIFO allows data to be written and read using two independent clock domains operating at different frequencies.

The design uses Gray-code pointers and synchronizer flip-flops to handle clock domain crossing (CDC).

## Design Specifications

| Parameter | Value |
|---|---|
| Data Width | 8 bits |
| FIFO Depth | 8 |
| Address Width | 3 bits |
| Write Clock | 10 ns period |
| Read Clock | 14 ns period |
| HDL | Verilog |
| Simulation Tool | ModelSim |

## Features

- Independent read and write clock domains.
- Binary read and write pointers.
- Gray-code pointer conversion.
- Two-flip-flop synchronizers for clock domain crossing.
- FULL flag generation.
- EMPTY flag generation.
- Active-low reset signals.
- Separate read and write operations.

## Architecture

The asynchronous FIFO consists of the following major blocks:

1. **FIFO Memory:** Stores the input data.
2. **Write Pointer:** Keeps track of the write location.
3. **Read Pointer:** Keeps track of the read location.
4. **Gray Code Conversion:** Converts binary pointers into Gray code for safe clock domain crossing.
5. **Synchronizer:** Synchronizes Gray-code pointers between the two clock domains.
6. **FULL and EMPTY Logic:** Generates status flags to indicate FIFO conditions.

## Testbench

The design is simulated using a Verilog testbench with independent write and read clocks.

The following scenarios are covered:

- Reset operation.
- Writing data into the FIFO.
- FIFO FULL condition.
- Attempted write during FULL condition.
- Reading data from the FIFO.
- FIFO EMPTY condition.
- Attempted read during EMPTY condition.
- Simultaneous read and write operations.

Simulation results are observed using ModelSim waveform and transcript windows.

## Tools Used

- Verilog HDL
- ModelSim
- GitHub

## How to Simulate

1. Open ModelSim.
2. Create a new project or open a working directory.
3. Add the RTL design and testbench files.
4. Compile both Verilog files.
5. Start the simulation using `async_fifo_tb` as the top module.
6. Run the simulation and observe the waveforms.

### ModelSim Commands

```tcl
vlib work
vlog rtl/asynch_fifo.v
vlog testbench/async_fifo_tb.v
vsim work.async_fifo_tb
add wave -r /*
run -all
```

## Project Structure

```text
Asynchronous-FIFO/
│
├── rtl/
│   └── asynch_fifo.v
│
├── testbench/
│   └── async_fifo_tb.v
│
├── README.md
└── .gitignore
```

## Author

**Sai Kiran**

M.Tech – VLSI  
Indian Institute of Technology Tirupati

---

*This project was developed as part of my learning in RTL Design and Verilog HDL.*
