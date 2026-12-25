# UART Transmitter and Receiver Verification Using SystemVerilog and UVM

## 1. Project Overview

This project focuses on the functional verification of a Universal Asynchronous Receiver Transmitter (UART) using SystemVerilog and the Universal Verification Methodology (UVM).

The objective is to develop a modular, reusable and self-checking UVM verification environment to validate UART transmitter and receiver functionality through directed and constrained-random testing.

The verification environment uses a UART loopback configuration, where the transmitter's serial output is connected to the receiver's serial input. The received data is monitored and compared against the expected transmitted data using a UVM scoreboard.

## 2. Project Objectives

- Understand UART serial communication and the 8N1 protocol.
- Develop and integrate UART transmitter and receiver RTL modules.
- Build a reusable UVM verification environment.
- Generate directed and randomized test transactions.
- Verify serial data transmission and reception.
- Implement a self-checking scoreboard.
- Monitor DUT behaviour using UVM monitors.
- Collect functional coverage.
- Identify functional mismatches through simulation and debugging.

## 3. UART Specifications

| Parameter | Configuration |
|---|---|
| Communication Protocol | UART |
| Clock Frequency | 50 MHz (reference configuration) |
| Baud Rate | 9600 (reference configuration) |
| Simulation Clock Divider | 16 |
| Data Width | 8 bits |
| Start Bits | 1 |
| Stop Bits | 1 |
| Parity | None |
| Frame Format | 8N1 |
| Bit Order | LSB First |
| Reset | Active HIGH |
| Communication | Full Duplex |

**Note:** The simulation uses a reduced clock divider to accelerate verification. The reference hardware configuration and simulation configuration are different.

## 4. UART Architecture

UART consists of two primary functional blocks.

### UART Transmitter (TX)

The transmitter converts parallel input data into serial output data.

Main functions:
- Accepts 8-bit parallel input data.
- Generates the UART start bit.
- Transmits data bits sequentially, LSB first.
- Generates the stop bit.
- Provides transmission busy and completion signals.

### UART Receiver (RX)

The receiver converts incoming serial data into parallel data.

Main functions:
- Detects the incoming start bit.
- Samples serial data at the appropriate bit intervals.
- Reconstructs the original 8-bit data.
- Checks the stop bit.
- Generates a data-valid signal.
- Reports framing errors.

## 5. UVM Verification Architecture

The project follows a modular UVM architecture.

```text
                  UVM TEST
                      |
                      v
                   UVM ENV
                      |
          +-----------+-----------+
          |                       |
          v                       v
       UART AGENT              SCOREBOARD
          |
     +----+------+
     |           |
     v           v
 SEQUENCER    MONITOR
     |
     v
   DRIVER
     |
     v
  UART DUT
     |
     v
  TX -> RX
```

### UVM Components

| Component | Responsibility |
|---|---|
| Transaction | Represents UART data transactions |
| Sequence | Generates directed and randomized transactions |
| Sequencer | Controls transaction flow |
| Driver | Applies transaction data to the DUT |
| Monitor | Observes received data and DUT signals |
| Agent | Groups driver, sequencer and monitor |
| Scoreboard | Compares expected and actual data |
| Coverage | Tracks exercised data patterns |
| Environment | Instantiates and connects verification components |
| Test | Controls the verification execution |

## 6. Project Directory Structure

```text
UART_UVM_Project/
│
├── RTL/
│   ├── uart_tx.sv
│   ├── uart_rx.sv
│   └── uart_top.sv
│
├── INTERFACE/
│   └── uart_if.sv
│
├── UVM/
│   ├── uart_pkg.sv
│   ├── uart_transaction.sv
│   ├── uart_sequence.sv
│   ├── uart_sequencer.sv
│   ├── uart_driver.sv
│   ├── uart_monitor.sv
│   ├── uart_agent.sv
│   ├── uart_scoreboard.sv
│   ├── uart_coverage.sv
│   ├── uart_env.sv
│   └── uart_test.sv
│
├── TB/
│   └── tb_top.sv
│
├── SIM/
│   └── run.do
│
└── README.md
```

## 7. Verification Test Scenarios

The following test scenarios are included in the initial verification plan.

| Test ID | Test Scenario | Expected Behaviour |
|---|---|---|
| TC01 | Reset test | DUT enters the defined reset state |
| TC02 | Transmit 0x00 | Correct data reception |
| TC03 | Transmit 0xFF | Correct data reception |
| TC04 | Transmit 0x55 | Correct alternating pattern |
| TC05 | Transmit 0xAA | Correct alternating pattern |
| TC06 | Transmit 0xA5 | Correct data reception |
| TC07 | Transmit 0x96 | Correct data reception |
| TC08 | Random data testing | Correct reception of randomized data |
| TC09 | Loopback testing | Transmitted and received data match |

Additional planned verification scenarios:

- Back-to-back data transmission.
- Reset during active transmission.
- Invalid start-bit conditions.
- Invalid stop-bit conditions.
- Baud-rate timing verification.
- Receiver noise tolerance.
- Framing-error detection.

These additional scenarios require dedicated stimulus, checking and coverage implementation.

## 8. Functional Coverage

A SystemVerilog covergroup is used to track important data patterns.

Coverage bins include:

- All-zero data: 0x00
- All-one data: 0xFF
- Alternating pattern: 0x55
- Opposite alternating pattern: 0xAA
- Other data patterns

Functional coverage helps identify which data patterns have been exercised during simulation.

## 9. Scoreboard Verification

The UVM scoreboard compares expected transmitted data against actual received data.

Example:

```text
Expected Data = 0xA5
Actual Data   = 0xA5

Result        = PASS
```

For a mismatch:

```text
Expected Data = 0xA5
Actual Data   = 0xA4

Result        = FAIL
```

The scoreboard reports mismatches using UVM reporting mechanisms.

## 10. Simulation Environment

### Required Tools

- SystemVerilog-compatible simulator.
- UVM library.
- QuestaSim / ModelSim or Synopsys VCS.
- Waveform viewer for signal analysis.

### Recommended Simulator

Siemens QuestaSim.

### Compilation

Compile the RTL modules:

```tcl
vlog -sv RTL/uart_tx.sv
vlog -sv RTL/uart_rx.sv
vlog -sv RTL/uart_top.sv
```

Compile the interface:

```tcl
vlog -sv INTERFACE/uart_if.sv
```

Compile the UVM package:

```tcl
vlog -sv +incdir+$UVM_HOME/src UVM/uart_pkg.sv
```

Compile the testbench top:

```tcl
vlog -sv TB/tb_top.sv
```

### Run Simulation

```tcl
vsim -uvmcontrol=all work.tb_top
```

Add waveforms:

```tcl
add wave -r sim:/tb_top/*
```

Run:

```tcl
run -all
```

**Note:** The commands assume a compatible UVM installation and an appropriately configured `$UVM_HOME` environment variable. Use the simulator's precompiled UVM library if required.

## 11. Expected Verification Results

The expected results for the initial directed and randomized test scenarios are:

| Test | Expected Result |
|---|---|
| Reset | PASS |
| 0x00 transmission | PASS |
| 0xFF transmission | PASS |
| 0x55 transmission | PASS |
| 0xAA transmission | PASS |
| 0xA5 transmission | PASS |
| 0x96 transmission | PASS |
| Random data | PASS |
| Loopback comparison | PASS |

**Important:** These are expected outcomes, not measured simulation results. Actual results should be documented after successful compilation and execution.

## 12. Skills Demonstrated

- Verilog and SystemVerilog RTL analysis.
- Universal Asynchronous Receiver Transmitter (UART) protocol.
- Finite State Machine (FSM) analysis.
- SystemVerilog interfaces and classes.
- UVM testbench architecture.
- UVM sequences and sequencers.
- Driver and monitor implementation.
- Scoreboard-based checking.
- Functional coverage.
- Directed and constrained-random testing.
- RTL simulation and waveform debugging.

## 13. Future Enhancements

The verification environment can be extended with:

1. Independent UART transmitter and receiver verification.
2. UART protocol-level monitors.
3. SystemVerilog Assertions (SVA).
4. Advanced functional coverage and cross coverage.
5. Back-to-back frame testing.
6. Invalid frame and error-injection testing.
7. Baud-rate mismatch verification.
8. Reset and corner-case testing.
9. UVM regression testing.
10. Complete verification coverage analysis.

## 14. Conclusion

This project demonstrates the development of a modular UVM-based verification environment for UART transmitter and receiver functionality.

It applies important Design Verification concepts, including transaction generation, stimulus driving, signal monitoring, scoreboard-based checking and functional coverage.

The project provides a foundation for understanding industry-standard SystemVerilog and UVM verification methodologies used in digital design verification.
