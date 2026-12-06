# SRAM Controller — RTL Design and Verification

## Overview

This project implements a **256 × 8 behavioral SRAM controller** using Verilog HDL. The controller uses a Finite State Machine (FSM) to manage synchronous read and write operations through a bidirectional data bus.

The design was verified using a self-checking testbench covering functional operations, boundary conditions and reset behaviour.

## Features

- 256 × 8 behavioral SRAM organization
- Four-state FSM-based controller
- Synchronous read and write operations
- Bidirectional data bus interface
- Address and control signal management
- Reset functionality

## Architecture

The controller uses a four-state FSM to coordinate memory access operations.

The FSM manages:
- Read and write operation sequencing
- Memory address handling
- Data transfer through the bidirectional data bus
- Control signal generation

## Verification

A self-checking Verilog testbench was developed to verify the functionality of the SRAM controller.

**Verification Result: 17/17 Checks Passed**

The testbench covers:

- Read and write operations
- Boundary address conditions
- Data retention
- Control signal behaviour
- Reset functionality

## Tools and Technologies

- **HDL:** Verilog
- **Simulation:** Xilinx Vivado
- **Verification:** Self-checking testbench

## Repository Structure

```text
SRAM-Controller/
│
├── RTL/
│   └── sram_controller.v
│
├── Testbench/
│   └── sram_controller_tb.v
│
└── README.md
```

*Note: Update the filenames and folder structure above to match your actual repository.*

## Key Learning Outcomes

- FSM-based RTL design
- Behavioral memory modelling
- Synchronous memory read/write operations
- Testbench development and functional verification
- Debugging and simulation using Vivado

---

**Project Focus:** RTL Design | Memory Controllers | FSM Design | Functional Verification
