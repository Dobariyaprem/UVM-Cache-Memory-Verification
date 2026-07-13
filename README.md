# Cache Memory Verification using UVM

## Overview

This project implements a Universal Verification Methodology (UVM) testbench to verify a Direct-Mapped Cache Memory designed in Verilog. The verification environment uses constrained-random stimulus generation, self-checking scoreboard, and layered UVM architecture to validate cache functionality.

---

## Features

- Direct-Mapped Cache Memory Verification
- Random Read and Write Transactions
- Cache Hit and Cache Miss Verification
- Self-Checking Scoreboard
- Layered UVM Testbench Architecture
- Transaction-Based Verification
- Reusable Verification Components

---

## UVM Components

- Transaction
- Sequence (Generator)
- Sequencer
- Driver
- Monitor
- Scoreboard
- Agent
- Environment
- Test
- Top Testbench

---

## DUT Specifications

- 32-bit Address Bus
- 32-bit Data Bus
- 16 Cache Lines
- Direct-Mapped Cache
- Valid Bit
- Tag Memory
- Data Memory
- Read Operation
- Write Operation
- Cache Hit Detection
- Cache Miss Handling

---

## Project Structure

```
.
├── dut.sv
├── interface.sv
├── test_bench.sv
└── tb_top.sv
```

---

## Verification Flow

```
Sequence
    │
    ▼
Sequencer
    │
    ▼
Driver
    │
    ▼
Cache DUT
    │
    ▼
Monitor
    │
    ▼
Scoreboard
```

---

## Test Scenarios

- Cache Reset
- Read Hit
- Read Miss
- Write Hit
- Write Miss
- Random Read Transactions
- Random Write Transactions
- Mixed Read/Write Operations

---

## Tools Used

- SystemVerilog
- UVM (Universal Verification Methodology)
- QuestaSim / ModelSim (or any UVM-supported simulator)

---

## Learning Outcomes

- UVM Factory
- UVM Phases
- Virtual Interface
- Configuration Database
- Sequence and Sequencer
- Driver and Monitor
- Analysis Port
- Scoreboard Implementation
- Constrained Random Verification
- Self-Checking Testbench

---

## Author

**Prem Dobariya**
