# Asynchronous FIFO Verification using SystemVerilog

## 1. Project Overview

This project implements and verifies an **Asynchronous First-In-First-Out (FIFO)** using SystemVerilog.

An asynchronous FIFO is a memory buffer used to transfer data between two independent clock domains. It allows data to be written and read using different clock frequencies while maintaining data integrity and correct data ordering.

The project focuses on RTL design, Clock Domain Crossing (CDC), Gray-code pointer synchronisation, FIFO status flags, and functional verification using a self-checking testbench.

## 2. Project Specifications

| Parameter | Specification |
|---|---|
| Design | Asynchronous FIFO |
| Hardware Description Language | SystemVerilog |
| FIFO Depth | 8 words |
| Data Width | 8 bits |
| Write Clock | 100 MHz |
| Read Clock | 50 MHz |
| Write Clock Period | 10 ns |
| Read Clock Period | 20 ns |
| Address Width | 3 bits |
| Pointer Width | 4 bits |
| Reset | Active-low asynchronous reset |
| Verification | Self-checking testbench |

## 3. Project Directory Structure

```text
async_fifo_sv/
│
├── async_fifo.sv
│   └── Asynchronous FIFO RTL design
│
├── tb_async_fifo.sv
│   └── SystemVerilog verification testbench
│
├── async_fifo.vcd
│   └── Simulation waveform output
│
└── README.md
    └── Project documentation
```

## 4. FIFO Architecture

The asynchronous FIFO consists of the following components:

### 4.1 FIFO Memory
- Stores input data temporarily.
- Supports independent write and read clock domains.
- Memory depth is 8 words.
- Each word contains 8 bits.

### 4.2 Write Pointer
- Identifies the next memory location for writing.
- Increments after every accepted write operation.
- Uses an additional wrap bit to detect FIFO full conditions.

### 4.3 Read Pointer
- Identifies the next memory location for reading.
- Increments after every accepted read operation.
- Uses an additional wrap bit.

### 4.4 Binary-to-Gray Code Conversion

Gray code is used to reduce multi-bit transition problems when transferring pointer information between independent clock domains.

Conversion formula:

```text
Gray = Binary XOR (Binary >> 1)
```

### 4.5 Two-Stage Synchronizer

Two flip-flops are used to synchronise Gray-coded pointers between clock domains.

- Read pointer is synchronised into the write clock domain.
- Write pointer is synchronised into the read clock domain.

This reduces the probability of metastability propagating into the receiving logic.

### 4.6 FIFO Status Flags

**Full Flag:**
Indicates that the FIFO cannot accept another write operation.

**Empty Flag:**
Indicates that no unread data is available in the FIFO.

## 5. RTL Design

File: `async_fifo.sv`

The RTL implementation contains:

- FIFO memory declaration.
- Binary pointer generation.
- Gray-code conversion.
- Write pointer synchronisation.
- Read pointer synchronisation.
- FIFO full detection.
- FIFO empty detection.
- Independent write and read clock processes.

## 6. Verification Testbench

File: `tb_async_fifo.sv`

The SystemVerilog testbench verifies the FIFO functionality using independent clock generators and a self-checking expected-data queue.

### Test Scenarios

| Test No. | Test Case | Expected Behaviour |
|---|---|---|
| 1 | Reset Test | FIFO resets to empty state |
| 2 | Single Write/Read | Correct data transfer |
| 3 | Multiple Writes | Multiple data words stored |
| 4 | Multiple Reads | Data retrieved in correct order |
| 5 | FIFO Full | Full flag asserted |
| 6 | FIFO Drain | All stored data retrieved |
| 7 | FIFO Empty | Empty flag asserted |

### Scoreboard Verification

A SystemVerilog queue is used to store expected data.

The scoreboard compares the expected data with the actual FIFO output during every accepted read transaction.

It detects:
- Data mismatch.
- Incorrect data ordering.
- Unexpected read operations.
- Scoreboard inconsistencies.

## 7. Tools and Technologies

| Tool / Technology | Purpose |
|---|---|
| SystemVerilog | RTL design and testbench |
| Icarus Verilog | Compilation and simulation |
| GTKWave | Waveform analysis |
| VCD | Simulation waveform storage |

## 8. Simulation Procedure

### Step 1: Install Icarus Verilog

Ubuntu:

```bash
sudo apt update
sudo apt install iverilog gtkwave
```

### Step 2: Navigate to the Project Directory

```bash
cd async_fifo_sv
```

### Step 3: Compile the RTL and Testbench

```bash
iverilog -g2012 -o fifo_sim async_fifo.sv tb_async_fifo.sv
```

### Step 4: Run the Simulation

```bash
vvp fifo_sim
```

### Step 5: View the Waveform

```bash
gtkwave async_fifo.vcd
```

## 9. Expected Simulation Behaviour

The simulation should demonstrate:

1. Correct FIFO reset operation.
2. Successful single data write and read.
3. Successful multiple data transactions.
4. Correct data ordering.
5. Correct FIFO full flag assertion.
6. Correct FIFO empty flag assertion.
7. Successful data comparison through the scoreboard.

A successful run should finish with:

```text
================================
 ALL TESTS PASSED SUCCESSFULLY
================================
```

The actual console output and timestamps depend on the simulator.

## 10. Important Signals for Waveform Analysis

| Signal | Description |
|---|---|
| `wr_clk` | Write clock |
| `rd_clk` | Read clock |
| `rst_n` | Active-low reset |
| `wr_en` | Write enable |
| `rd_en` | Read enable |
| `din` | Input data |
| `dout` | Output data |
| `full` | FIFO full flag |
| `empty` | FIFO empty flag |
| `wbin` | Binary write pointer |
| `rbin` | Binary read pointer |
| `wgray` | Gray-code write pointer |
| `rgray` | Gray-code read pointer |
| `wgray_sync2` | Synchronised write pointer |
| `rgray_sync2` | Synchronised read pointer |

## 11. Future Improvements

The current project provides a basic directed verification environment.

The following improvements can extend it into a more comprehensive Design Verification project:

- Constrained-random transaction generation.
- Simultaneous read and write verification.
- Pointer rollover verification.
- Reset during active transactions.
- SystemVerilog Assertions (SVA).
- Functional coverage using covergroups.
- Clock frequency and phase variation.
- UVM-based verification environment.
- CDC structural analysis and timing constraints.

## 12. Conclusion

This project demonstrates the design and functional verification of an asynchronous FIFO using SystemVerilog.

It provides practical understanding of FIFO architecture, independent clock domains, Gray-code pointer conversion, synchronisation techniques, full and empty flag generation, and self-checking verification.

The project serves as a foundation for advanced RTL Design Verification using SystemVerilog Assertions, functional coverage, constrained-random testing, and UVM.

---

**Project:** Asynchronous FIFO Verification

**Domain:** Digital Design and Verification

**Language:** SystemVerilog

**Verification Methodology:** Self-Checking Testbench
