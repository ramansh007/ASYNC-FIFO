# Asynchronous FIFO Design (Verilog)

![Language](https://img.shields.io/badge/Language-Verilog-blue) ![Tools](https://img.shields.io/badge/Tools-Xilinx%20Vivado-green) ![Status](https://img.shields.io/badge/Status-Verified-success)

A fully synthesizable, parameterizable **Asynchronous FIFO (First-In-First-Out)** memory buffer designed to safely cross data between two independent clock domains. This project implements industry-standard Gray Code synchronization to prevent metastability and has been verified with CDC (Clock Domain Crossing) constraints in Xilinx Vivado.

## 🚀 Project Overview

In digital systems, data often needs to move between subsystems running at different frequencies (e.g., a 100MHz Processor communicating with a 40MHz Peripheral). A simple direct connection would cause data loss or metastability.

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

![Block Diagram](ASYNC_FIFO.png)
_(Figure 1: High-Level Architecture showing the Dual-Port RAM and Cross-Domain Pointer Synchronization)_

### Module Breakdown

1.  **`FIFO_Memory.v`**: The storage element. It is a Dual-Port RAM allowing simultaneous writes (on `wclk`) and reads (on `rclk`).
2.  **`Synchronizer.v`**: A 2-stage flip-flop chain that synchronizes the read pointer into the write domain and vice versa. This is critical for preventing metastability.
3.  **`Write_Pointer_Handler.v`**: Manages the write pointer, converts it to Gray code, and generates the `write_full` flag.
4.  **`Read_Pointer_Handler.v`**: Manages the read pointer, converts it to Gray code, and generates the `read_empty` flag.

### Synthesized Schematic

The design was synthesized in Vivado, resulting in the following RTL structure:
![RTL Schematic](RTL.png)

---

## 📊 Verification & Results

The design has been rigorously verified through functional simulation and static timing analysis.

### 1. Functional Simulation

The testbench verifies three critical scenarios:

**Case A: Write until Full**
The FIFO is written to continuously. The `write_full` flag asserts correctly when the memory depth is reached, protecting against overflow.
![Write Full Waveform](RTL_Test_Case_1.png)

**Case B: Read until Empty**
The FIFO is read from continuously. The `read_empty` flag asserts correctly when all data is consumed, protecting against underflow.
![Read Empty Waveform](RTL_Test_Case_2.png)

**Case C: Data Integrity**
Arbitrary data patterns (5, 10, 15...) were written and read back. The simulation confirms that `read_data` matches `write_data` exactly, with the expected 1-cycle read latency.
![Data Integrity](image_696405.png)

### 2. Timing Analysis (Clock Domain Crossing)

Proper timing constraints (`.xdc`) were applied to define `wclk` and `rclk` as asynchronous groups. The Timing Summary confirms that all paths are safe, and the inter-clock paths are correctly ignored for setup/hold analysis, preventing false violations.

![Timing Matrix](image_e323c5.png)
_(Figure 3: Clock Interaction Report - The blue blocks indicate that `wclk` and `rclk` are correctly treated as asynchronous)_

### 3. Resource Utilization

The design is highly efficient. For a standard configuration (Depth=16, Width=8), it utilizes minimal FPGA resources:

- **LUTs:** 32
- **Flip-Flops:** 40
- **IO:** 24

![Utilization](Resource_utilization.png)

---

## ⚙️ How to Use

### Instantiation Template

You can drop the `FIFO_TOP` module directly into your design. Adjust the parameters to fit your data width and buffer depth needs.

```verilog
FIFO_TOP #(
    .DATASIZE(8),       // Width of data bus
    .ADDRSIZE(4)        // Depth = 2^ADDRSIZE (e.g., 4 = 16 words)
) my_async_fifo (
    // Write Interface
    .write_clk(wclk),
    .write_reset_n(wrst_n),
    .write_inc(w_en),
    .write_data(w_data),
    .write_full(w_full),

    // Read Interface
    .read_clk(rclk),
    .read_reset_n(rrst_n),
    .read_inc(r_en),
    .read_data(r_data),
    .read_empty(r_empty)
);
```
