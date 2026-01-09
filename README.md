# Asynchronous FIFO Design (Verilog)

![Language](https://img.shields.io/badge/Language-Verilog-blue) ![Tools](https://img.shields.io/badge/Tools-Xilinx%20Vivado-green)

A fully synthesizable, parameterizable **Asynchronous FIFO (First-In-First-Out)** memory buffer designed to safely cross data between two independent clock domains. This project implements industry-standard Gray Code synchronization to prevent metastability and has been verified with CDC (Clock Domain Crossing) constraints in Xilinx Vivado.

## 🚀 Project Overview

In digital systems, data often needs to move between subsystems running at different frequencies (e.g., a 100MHz Processor communicating with a 50MHz Peripheral). A simple direct connection would cause data loss or metastability.

This **Asynchronous FIFO** solves this problem by using a dual-port memory array and a robust pointer synchronization mechanism.

### Key Features

- **True Asynchronous Operation:** Supports independent Read and Write clocks (e.g., 100MHz Write / 40MHz Read).
- **Gray Code Pointers:** Uses Gray code for pointer passing to minimize multi-bit synchronization errors (only one bit changes at a time).
- **Parameterizable:** Depth (`ADDRSIZE`) and Data Width (`DATASIZE`) can be configured at instantiation.
- **CDC Safe:** Includes 2-stage synchronizers (Double-Flopping) for safely passing pointers across domains.
- **Status Flags:** Real-time `write_full` and `read_empty` indicators to prevent overflow and underflow.

---

## 🛠 Architecture

The design is modular and consists of four main components, as illustrated in the high-level block diagram below.

![Block Diagram](Docs/ASYNC_FIFO.png)
_(Figure 1: High-Level Architecture showing the Dual-Port RAM and Cross-Domain Pointer Synchronization)_

### Module Breakdown

1.  **`FIFO_Memory.v`**: The storage element. It is a Dual-Port RAM allowing simultaneous writes (on `write_clk`) and reads (on `read_clk`).
2.  **`Synchronizer.v`**: A 2-stage flip-flop chain that synchronizes the read pointer into the write domain and vice versa. This is critical for preventing metastability.
3.  **`Write_Pointer_Handler.v`**: Manages the write pointer, converts it to Gray code, and generates the `write_full` flag.
4.  **`Read_Pointer_Handler.v`**: Manages the read pointer, converts it to Gray code, and generates the `read_empty` flag.

### Synthesized Schematic

The design was synthesized in Vivado, resulting in the following RTL structure:
![RTL Schematic](Docs/RTL.png)

---

## 📊 Verification & Results

The design has been rigorously verified through functional simulation

### 1. Functional Simulation

The testbench verifies three critical scenarios:

**Case A: Write until Full**
The FIFO is written to continuously. The `write_full` flag asserts correctly when the memory depth is reached, protecting against overflow.
![Write Full Waveform](Docs/RTL_Test_Case_1.png)

**Case B: Read until Empty**
The FIFO is read from continuously. The `read_empty` flag asserts correctly when all data is consumed, protecting against underflow.
![Read Empty Waveform](Docs/RTL_Test_Case_2.png)

### 2. Resource Utilization

The design is highly efficient. For a standard configuration (Depth=16, Width=8), it utilizes minimal FPGA resources:

- **LUTs:** 32
- **Flip-Flops:** 40
- **IO:** 24

![Utilization](Docs/Resource_utilization.png)

### 3. Timing Performance

Static Timing Analysis (STA) confirms that the design meets all timing requirements at the specified clock frequencies (100 MHz Write / 50 MHz Read).

The analysis shows **0 failing endpoints**, confirming that the internal logic is fast enough for the target speeds and that the asynchronous clock groups were correctly constrained to ignore false paths between domains.

![Timing Summary](Docs/Timing_summary.png)

### 4. Power Consumption

Power analysis was performed on the synthesized netlist. The design is extremely energy-efficient, suitable for low-power embedded applications.

- **Total On-Chip Power:** 0.074 W (74 mW)

## ![Power Report](Docs/Power_report.png)
