# RISC-V UVM Verification Project

## Overview
This project implements a **UVM-based verification environment** for a simple **RISC-V processor design** using **SystemVerilog** and **UVM 1.2**.

The verification environment is developed and tested on:

- **Platform:** EDA Playground
- **Simulator:** Synopsys VCS
- **Language:** SystemVerilog
- **Methodology:** UVM 1.2

The project demonstrates:
- UVM testbench architecture
- Transaction-level communication
- Driver / Monitor operation
- Scoreboard-based checking
- Interface-based DUT connection
- Functional verification flow for RISC-V memory operations

---

# Project Structure

## Design Files

These files implement the actual RISC-V processor hardware modules.

| File Name | Description |
|---|---|
| `alu.v` | Arithmetic Logic Unit implementation |
| `alu_control.v` | Generates ALU control signals |
| `control_unit.v` | Main control logic for instruction decoding |
| `data_memory.v` | Data memory module |
| `design.sv` | Top-level DUT wrapper |
| `imm_gen.v` | Immediate value generator |
| `instruction_memory.v` | Instruction memory module |
| `pc.v` | Program Counter module |
| `register_file.v` | Register bank implementation |

---

## Testbench / UVM Files

These files implement the UVM verification environment.

| File Name | Description |
|---|---|
| `testbench.sv` | Top-level UVM testbench |
| `interface.sv` | SystemVerilog interface connecting DUT and TB |
| `test.sv` | UVM test class |
| `env.sv` | UVM environment |
| `agent.sv` | UVM agent |
| `driver.sv` | UVM driver |
| `monitor.sv` | UVM monitor |
| `sequencer.sv` | UVM sequencer |
| `sequence.sv` | UVM sequence generating transactions |
| `sequence_item.sv` | Transaction / sequence item definition |
| `scoreboard.sv` | Scoreboard for result checking |

---

# UVM Testbench Architecture

The verification environment follows standard UVM hierarchy:

```text
test
 └── env
      └── agent
           ├── sequencer
           ├── driver
           └── monitor

monitor ──> scoreboard
sequence ──> sequencer ──> driver ──> DUT
```

### Component Roles

## Sequence Item
Represents a transaction object containing stimulus data.

## Sequence
Generates randomized or directed transactions.

## Sequencer
Controls transaction flow between sequence and driver.

## Driver
Applies transactions to DUT signals through the interface.

## Monitor
Observes DUT activity and converts signal-level activity into transactions.

## Scoreboard
Checks DUT behavior and validates expected outputs.

## Environment
Connects all UVM components together.

## Test
Builds and runs the complete verification flow.

---

# DUT Overview

The DUT is a simplified RISC-V processor containing:

- Program Counter
- Instruction Memory
- Register File
- Immediate Generator
- ALU
- Control Unit
- Data Memory

The verification mainly focuses on:
- Memory write operations
- Correct address generation
- Correct write data generation

---

# Simulation Setup

## Tool Configuration

| Setting | Value |
|---|---|
| Language | SystemVerilog |
| Simulator | Synopsys VCS |
| UVM Version | UVM 1.2 |

---

# How to Run

## Step 1
Open EDA Playground.

## Step 2
Select:

- **Language:** SystemVerilog
- **Simulator:** Synopsys VCS

## Step 3
Enable:
- UVM support
- UVM 1.2 library

## Step 4
Add all **design files** to the Design section.

## Step 5
Add all **UVM testbench files** to the Testbench section or Additional Files.

## Step 6
Create or upload `run.do` with:

```tcl
run
quit
```

## Step 7
Click **Run**.

---

# Expected Simulation Output

Simulation should complete with:

```text
UVM_ERROR : 0
UVM_FATAL : 0
[scoreboard_class] : 2
```

This indicates:
- No UVM errors
- No fatal failures
- Scoreboard successfully detected expected transactions

---

# Expected Store Transactions

The DUT is expected to generate the following memory write operations:

| Address | Write Data |
|---|---|
| `0x00000000` | `0x0000000c` |
| `0x00000004` | `0x0000000d` |

---

# Important Waveform Signals

After simulation:
1. Open **EPWave**
2. Observe the following signals:

| Signal | Description |
|---|---|
| `top.intf.mem_addr` | Memory address |
| `top.intf.mem_wdata` | Write data |
| `top.intf.mem_wmask` | Write mask |
| `top.intf.mem_rdata` | Read data |
| `top.intf.mem_rstrb` | Read strobe |

---

# Verification Flow

```text
Sequence
   ↓
Sequencer
   ↓
Driver
   ↓
DUT
   ↓
Monitor
   ↓
Scoreboard
```

The scoreboard validates whether:
- Memory addresses are correct
- Written data matches expected values
- DUT behavior follows expected RISC-V execution

---

# Features

- UVM 1.2 based environment
- Modular verification architecture
- Interface-based DUT connectivity
- Scoreboard checking
- Transaction-level stimulus
- Reusable verification components
- Waveform debugging support

---

# Future Improvements

Possible extensions for the project:

- Functional coverage
- Constrained random testing
- Assertions (SVA)
- Multiple instruction testing
- Branch instruction verification
- Load instruction verification
- Coverage-driven verification
- Full RISC-V ISA support

---

# Author

- Garvit Soni
- Kishan Singh
- Ayush Pandey  
