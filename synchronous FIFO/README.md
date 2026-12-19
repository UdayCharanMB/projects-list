# Synchronous FIFO Design and Functional Verification Using SystemVerilog

<p align="center">
  <strong>RTL Design | SystemVerilog | Functional Verification | Scoreboard | Constrained-Random Testing</strong>
</p>

## 1. Project Overview

This project focuses on the RTL design and functional verification of a **Synchronous FIFO (First-In First-Out)** using Verilog/SystemVerilog.

A FIFO is a memory-based storage structure that follows the First-In First-Out principle. The first data written into the FIFO is the first data read from it.

The project implements a parameterized synchronous FIFO and verifies its functionality using a SystemVerilog testbench with directed testing, constrained/random stimulus, and a queue-based reference model.

The primary objective is to understand FIFO architecture, RTL implementation, verification planning, scoreboard development, and simulation-based debugging.

## 2. Project Objectives

- Design a synchronous FIFO using Verilog/SystemVerilog.
- Understand FIFO read and write operations.
- Implement write and read pointers.
- Implement FIFO full and empty status logic.
- Develop a self-checking SystemVerilog testbench.
- Build a queue-based reference model.
- Compare DUT output against expected data.
- Perform directed and random testing.
- Analyze simulation waveforms.
- Verify FIFO boundary conditions and corner cases.

## 3. FIFO Specifications

| Parameter | Value |
|---|---|
| FIFO Type | Synchronous FIFO |
| Data Width | 8 bits |
| FIFO Depth | 16 entries |
| Address Width | 4 bits |
| Clock | Single clock |
| Reset | Active-low asynchronous reset |
| Write Interface | `wr_en`, `din` |
| Read Interface | `rd_en` |
| Output | `dout` |
| Status Flags | `full`, `empty` |

**Note:** The current implementation assumes a power-of-two FIFO depth.

## 4. FIFO Architecture

The FIFO consists of the following main blocks:

1. **Memory Array:** Stores the input data.
2. **Write Pointer:** Indicates the next memory location for writing.
3. **Read Pointer:** Indicates the next memory location for reading.
4. **Occupancy Counter:** Tracks the number of stored entries.
5. **Full Flag:** Indicates that the FIFO has reached maximum capacity.
6. **Empty Flag:** Indicates that the FIFO contains no valid entries.

### Block-Level Architecture

```text
              +----------------------+
              |      FIFO DUT        |
              |                      |
 wr_en ------>|                      |
 rd_en ------>|                      |
 din -------->|     Memory Array     |----> dout
 clk -------->|                      |
 rst_n ------>|                      |
              |                      |
              |   Write Pointer      |
              |   Read Pointer       |
              |   Occupancy Counter |
              |                      |
              |   Full Flag --------|----> full
              |   Empty Flag -------|----> empty
              +----------------------+
```

## 5. Verification Architecture

The project uses a self-checking testbench architecture.

```text
             +-------------------+
             |   Testbench       |
             +-------------------+
                      |
                      v
             +-------------------+
             |    Stimulus       |
             | Directed/Random   |
             +-------------------+
                      |
                      v
             +-------------------+
             |       DUT         |
             |   Synchronous FIFO|
             +-------------------+
                      |
                      v
             +-------------------+
             |     Monitor       |
             +-------------------+
                      |
                      v
             +-------------------+
             |  Reference Model  |
             |  SystemVerilog    |
             |      Queue        |
             +-------------------+
                      |
                      v
             +-------------------+
             |    Scoreboard     |
             | Expected vs Actual|
             +-------------------+
```

### Verification Components

| Component | Responsibility |
|---|---|
| DUT | FIFO RTL implementation |
| Testbench | Controls the verification process |
| Stimulus | Generates input transactions |
| Reference Model | Maintains expected FIFO data |
| Scoreboard | Compares expected and actual read data |
| Monitor | Observes DUT transactions |
| Waveform | Helps debug signal behavior |

## 6. FIFO Operation

### Write Operation

- Write operation occurs when `wr_en = 1` and `full = 0`.
- Input data is stored in the FIFO memory.
- Write pointer increments.
- FIFO occupancy increases.

### Read Operation

- Read operation occurs when `rd_en = 1` and `empty = 0`.
- Data is read from the FIFO memory.
- Read pointer increments.
- FIFO occupancy decreases.

### FIFO Status Conditions

| Condition | Full | Empty |
|---|---:|---:|
| FIFO empty | 0 | 1 |
| FIFO partially filled | 0 | 0 |
| FIFO completely full | 1 | 0 |

### Simultaneous Read and Write

The current RTL uses the following acceptance policy:

- At empty: write is accepted, read is rejected.
- At full: read is accepted, write is rejected.
- At intermediate occupancy: both operations are accepted.

## 7. Test Scenarios

The following test scenarios are included in the testbench:

| Test ID | Test Scenario | Purpose |
|---|---|---|
| TC01 | Reset operation | Verify FIFO reset |
| TC02 | Single write | Verify data storage |
| TC03 | Single read | Verify data retrieval |
| TC04 | Multiple writes | Verify sequential writes |
| TC05 | FIFO full condition | Verify maximum capacity |
| TC06 | Write when full | Verify overflow protection |
| TC07 | Multiple reads | Verify sequential reads |
| TC08 | FIFO empty condition | Verify empty status |
| TC09 | Read when empty | Verify underflow protection |
| TC10 | Simultaneous read/write | Verify concurrent operations |
| TC11 | Random transactions | Exercise different input combinations |
| TC12 | FIFO drain | Verify remaining stored data |

## 8. Scoreboard and Reference Model

A SystemVerilog queue is used as the reference model.

The reference queue stores the expected FIFO data in the same order as accepted write transactions.

During accepted read transactions:

1. The expected data is retrieved from the reference queue.
2. The DUT output is sampled after the clock edge.
3. Expected and actual data are compared.
4. Any mismatch is reported as an error.

Example:

```systemverilog
logic [7:0] ref_queue[$];

if (expected_read)
    expected_data = ref_queue.pop_front();

if (expected_write)
    ref_queue.push_back(din);
```

The scoreboard checks read-data ordering and detects data mismatches.

## 9. Random Testing

The testbench includes random read, write, and input data generation.

Example:

```systemverilog
repeat (500) begin
    drive_cycle(
        $urandom_range(0,1),
        $urandom_range(0,1),
        $urandom
    );
end
```

This helps exercise different FIFO operating conditions beyond manually selected directed test cases.

## 10. Simulation and Waveform Analysis

The following signals should be monitored during simulation:

| Signal | Description |
|---|---|
| `clk` | System clock |
| `rst_n` | Active-low reset |
| `wr_en` | Write enable |
| `rd_en` | Read enable |
| `din` | Input data |
| `dout` | Output data |
| `full` | FIFO full indicator |
| `empty` | FIFO empty indicator |
| `dut.wr_ptr` | Internal write pointer |
| `dut.rd_ptr` | Internal read pointer |
| `dut.count` | Internal occupancy counter |

### Expected Waveform Behavior

- Reset clears the FIFO pointers and occupancy count.
- Write transactions increment the write pointer.
- Read transactions increment the read pointer.
- FIFO full becomes high when occupancy reaches 16.
- FIFO empty becomes high when occupancy reaches zero.
- Output data follows FIFO insertion order.

Waveform inspection is useful for identifying pointer errors, incorrect status flags, and read/write timing issues.

## 11. Tools and Technologies

- **HDL:** Verilog / SystemVerilog
- **Verification:** SystemVerilog Testbench
- **Simulation:** Questa or another compatible SystemVerilog simulator
- **Waveform Analysis:** GTKWave / Questa Waveform Viewer
- **Repository Management:** Git and GitHub

## 12. Project Directory Structure

```text
Synchronous-FIFO-Verification/
│
├── README.md
│
├── rtl/
│   └── sync_fifo.sv
│
├── testbench/
│   └── fifo_tb.sv
│
├── simulation/
│   └── fifo.vcd
│
└── docs/
    └── waveform_screenshots/
```

## 13. How to Run the Project

### Option 1: EDA Playground

1. Open [EDA Playground](https://www.edaplayground.com/).
2. Select a SystemVerilog-capable simulator.
3. Paste the FIFO RTL into the Design section.
4. Paste the complete testbench into the Testbench section.
5. Enable waveform dumping if supported.
6. Run the simulation.
7. Inspect the console output and waveforms.

### Option 2: Questa Simulator

Compile the source files:

```bash
vlog -sv sync_fifo.sv testbench.sv
```

Run the simulation:

```bash
vsim -c fifo_tb -do "run -all; quit"
```

For GUI waveform analysis:

```tcl
vsim fifo_tb
add wave -r *
run -all
```

## 14. Expected Simulation Results

The testbench prints:

- Read-data comparison results.
- Expected data and actual data on mismatches.
- Total number of read checks.
- Total number of scoreboard errors.
- Final PASS or FAIL status.

A passing result indicates that all performed read-data comparisons matched the reference model.

**Important:** A passing result from this testbench does not establish complete verification of every FIFO status flag or all possible corner cases.

## 15. Current Verification Scope and Future Improvements

The current implementation provides a starting point for functional verification.

Potential improvements include:

- Add SystemVerilog Assertions (SVA).
- Add functional coverage and cross coverage.
- Implement a separate monitor and scoreboard.
- Introduce transaction classes and mailboxes.
- Add reset-during-traffic scenarios.
- Add parameterized testing for different FIFO depths and widths.
- Add reproducible random seeds.
- Develop a UVM-based verification environment.
- Add bug injection and coverage-driven testing.

## 16. Learning Outcomes

Through this project, the following concepts can be practiced:

- Synchronous FIFO architecture.
- RTL coding using SystemVerilog.
- Pointer and occupancy management.
- Self-checking testbench development.
- Queue-based reference modeling.
- Scoreboard implementation.
- Directed and random stimulus generation.
- Simulation debugging.
- Waveform analysis.
- Functional verification fundamentals.

## 17. Author

**MBUTRONICS**

VLSI | RTL Design | Design Verification | Embedded Systems

---

*This project is intended for educational purposes and hands-on practice in RTL design and functional verification.*
