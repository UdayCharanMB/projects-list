# UART Transmitter and Receiver Verification using Verilog HDL

## Project Overview

This project focuses on the RTL design and functional verification of a Universal Asynchronous Receiver/Transmitter (UART) communication system using Verilog HDL.

The project implements an 8-bit UART transmitter and receiver supporting standard 8N1 serial communication. A self-checking verification testbench is developed to validate data transmission, reception, baud-rate timing, reset behaviour and error detection.

The primary objective is to verify that the UART design operates according to the communication protocol under normal and abnormal operating conditions.

## Project Objectives

- Design a UART transmitter using Verilog HDL.
- Design a UART receiver using Verilog HDL.
- Implement finite state machines for transmission and reception.
- Verify UART 8N1 communication protocol.
- Develop a self-checking Verilog testbench.
- Verify serial-to-parallel and parallel-to-serial conversion.
- Validate baud-rate timing and data integrity.
- Test reset and error-handling functionality.
- Analyse simulation waveforms and debug functional issues.

## UART Configuration

| Parameter | Configuration |
|---|---|
| Communication Protocol | UART |
| Data Width | 8 Bits |
| Start Bits | 1 |
| Stop Bits | 1 |
| Parity | None |
| Frame Format | 8N1 |
| Data Transmission | LSB First |
| Idle State | Logic HIGH |
| Baud Rate | Parameterized |
| RTL Language | Verilog HDL |

## System Architecture

The design consists of three main modules:

### 1. UART Transmitter

Converts parallel 8-bit data into serial data.

Responsibilities:
- Accept parallel input data.
- Generate UART start bit.
- Transmit eight data bits in LSB-first order.
- Generate stop bit.
- Maintain baud-rate timing.
- Generate transmission completion and busy signals.

### 2. UART Receiver

Converts incoming serial data into parallel data.

Responsibilities:
- Detect incoming start bit.
- Synchronize asynchronous RX input.
- Sample data at the centre of each bit period.
- Reconstruct 8-bit data.
- Validate the stop bit.
- Generate data-valid and framing-error signals.

### 3. Verification Testbench

Validates the functionality of the UART design.

Responsibilities:
- Clock and reset generation.
- Input stimulus generation.
- UART loopback verification.
- Expected versus actual data comparison.
- Timeout detection.
- Functional test execution.
- PASS/FAIL reporting.
- Waveform generation.

## Verification Methodology

A self-checking testbench is used to verify the UART implementation.

The verification process includes:

1. Analyse the UART communication specification.
2. Develop the RTL design.
3. Prepare a verification plan.
4. Develop the testbench.
5. Apply directed test cases.
6. Execute RTL simulation.
7. Compare expected and received data.
8. Analyse waveform results.
9. Debug design failures.
10. Perform regression testing.

## Verification Test Cases

| Test ID | Test Scenario | Expected Behaviour |
|---|---|---|
| TC01 | Reset verification | DUT enters idle state |
| TC02 | Transmit 0x00 | Correct reception |
| TC03 | Transmit 0xFF | Correct reception |
| TC04 | Transmit 0x55 | Correct reception |
| TC05 | Transmit 0xAA | Correct reception |
| TC06 | Transmit 0xA5 | Correct reception |
| TC07 | Transmit 0x3C | Correct reception |
| TC08 | Back-to-back transmission | All frames received correctly |
| TC09 | TX busy verification | New request ignored while busy |
| TC10 | Baud-rate verification | Correct bit timing |
| TC11 | Invalid start bit | False start rejected |
| TC12 | Framing error | Invalid stop bit detected |
| TC13 | Reset during transmission | Transmission aborted |
| TC14 | Random data testing | Data integrity maintained |

## Verification Features

- Directed stimulus generation.
- Self-checking testbench.
- Expected and actual data comparison.
- UART loopback testing.
- Timeout-based failure detection.
- Framing-error detection.
- Reset verification.
- Simulation waveform analysis.

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Verilog HDL | RTL design |
| Icarus Verilog | RTL simulation |
| GTKWave | Waveform analysis |
| VS Code | Code development |
| Git | Version control |
| GitHub | Project repository management |

## Repository Structure

```text
uart-verification/
│
├── rtl/
│   ├── uart_tx.v
│   ├── uart_rx.v
│   └── uart_top.v
│
├── testbench/
│   └── uart_tb.v
│
├── simulation/
│   └── waveforms.vcd
│
├── docs/
│   └── verification_plan.md
│
├── README.md
└── .gitignore
```

## Simulation Instructions

### Step 1: Install Icarus Verilog

Ubuntu / WSL2:

```bash
sudo apt update
sudo apt install iverilog gtkwave -y
```

### Step 2: Compile RTL and Testbench

```bash
iverilog -g2012 -o uart_sim \
rtl/uart_tx.v \
rtl/uart_rx.v \
rtl/uart_top.v \
testbench/uart_tb.v
```

### Step 3: Run Simulation

```bash
vvp uart_sim
```

### Step 4: View Waveforms

```bash
gtkwave waveforms.vcd
```

## Expected Simulation Behaviour

The testbench is expected to verify the following data patterns:

- 0x00
- 0xFF
- 0x55
- 0xAA
- 0xA5
- 0x3C

The testbench reports PASS or FAIL based on the comparison between expected and received data.

Simulation results should be added after executing the testbench.

## Future Enhancements

- SystemVerilog-based verification environment.
- SystemVerilog Assertions (SVA).
- Constrained-random stimulus generation.
- Functional coverage implementation.
- Automated scoreboard.
- Parity generation and checking.
- Configurable data width.
- Configurable stop bits.
- Multiple baud-rate verification.
- Error injection and recovery testing.

## Skills Demonstrated

- RTL Design using Verilog HDL.
- Digital Design Fundamentals.
- Finite State Machine Design.
- UART Serial Communication Protocol.
- Functional Verification.
- Testbench Development.
- Self-checking Verification.
- Simulation and Debugging.
- Waveform Analysis.
- Git and GitHub.

## Conclusion

This project demonstrates the implementation and functional verification of a UART transmitter and receiver using Verilog HDL.

Through directed testing, self-checking mechanisms, simulation and waveform analysis, the project aims to validate UART communication functionality and identify potential design issues.

The project establishes a foundation for further development in RTL design, functional verification and SystemVerilog-based verification methodologies.
