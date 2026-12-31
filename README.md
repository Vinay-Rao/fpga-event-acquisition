# FPGA-Based Real-Time Event Acquisition and Instrumentation Controller

## Overview

This project implements a VHDL-based real-time digital event acquisition system. It captures external digital events, timestamps them using a free-running counter, stores event records in a synchronous FIFO, and makes the captured records available to a host through a memory-mapped register interface.

The design is developed and verified using GHDL and Yosys on macOS.

## Key Features

- Two-stage synchronizer for asynchronous external event input.
- Rising-edge event detection.
- 32-bit free-running timestamp counter.
- 48-bit event records containing timestamp, event ID, and flags.
- 16-entry synchronous FIFO.
- FIFO overflow handling using a drop-newest policy.
- Host register interface with automatic FIFO prefetch.
- 32-bit host data path for reading 48-bit event records.
- VHDL testbenches covering individual modules and integrated system behavior.

## System Architecture

```mermaid
flowchart TD
    A[External Digital Event Input] --> B[Event Synchronizer]
    B --> C[Rising-Edge Detector]
    C --> D[Event Capture]
    E[32-bit Timestamp Counter] --> D
    D -->|48-bit Event Record| F[16 x 48-bit FIFO]
    F --> G[Host Register Interface]
    G --> H[Host / External Controller]
```

The event synchronizer samples the external input and generates a one-clock-cycle pulse for each detected rising edge.

The event capture logic combines the current timestamp with the event ID and flags to form a 48-bit record. The record is written to the FIFO when space is available. If the FIFO is full, the incoming event is dropped.

The host register interface retrieves records from the FIFO and holds each record stable while the host reads its two 32-bit register portions.

## Event Record Format

Each event record is 48 bits wide:

| Field | Width | Description |
|---|---:|---|
| Timestamp | 32 bits | Free-running counter value |
| Event ID | 8 bits | Event identifier; V1 uses `0x01` |
| Flags | 8 bits | Event status flags; V1 uses `0x00` |

The timestamp represents the counter value sampled by the event capture logic when the synchronized event pulse is recognized. Synchronization latency and clock-cycle quantization therefore apply.

## Host Register Interface

The host accesses the event record through four 32-bit registers:

| Offset | Register | Access | Description |
|---|---|---|---|
| `0x00` | STATUS | Read | Bit 0 indicates whether a record is available |
| `0x04` | DATA_LOW | Read | Bits [31:0] of the held event record |
| `0x08` | DATA_HIGH | Read | Bits [47:32], zero-extended to 32 bits |
| `0x0C` | CONTROL | Write | Bit 0 requests removal of the current record (POP) |

The host reads both data registers before issuing the POP command. The interface then releases the current record and automatically fetches the next available record.

## Repository Structure

```text
fpga-event-acquisition/
├── rtl/                    # Synthesizable VHDL design
├── tb/                     # VHDL testbenches
├── sim/
│   └── waveforms/           # Simulation waveform captures
├── synthesis/
│   ├── netlist/             # Generated Verilog netlists
│   └── reports/             # Yosys synthesis reports
├── docs/                    # Architecture and verification documentation
├── Makefile                 # Build, test and synthesis automation
└── README.md
```

## Toolchain

- GHDL 6.1.0 — VHDL analysis, simulation, and Verilog generation.
- Yosys 0.71+ — generic synthesis and netlist analysis.
- Surfer — waveform inspection.
- VHDL-2008.

## Build and Verification

Run all testbenches:

```bash
make test
```

Run the test suite followed by synthesis:

```bash
make synth
```

Remove generated build files:

```bash
make clean
```

The test suite includes nine testbenches covering the individual RTL modules and integrated system scenarios, including FIFO overflow, empty FIFO behavior, simultaneous FIFO read/write, and multiple event capture.

## Synthesis

The synthesis flow consists of:

1. GHDL converts the VHDL top-level design into Verilog.
2. Yosys performs generic synthesis and generates a synthesis statistics report.
3. Yosys performs an intermediate memory-inference analysis.
4. Yosys generates a generic technology-mapped netlist.

**Note:** This project currently uses generic Yosys synthesis and technology mapping. It does not yet include FPGA-vendor-specific mapping, placement, routing, timing closure, or physical resource utilization results. The inferred FIFO memory has not been demonstrated to map to a physical block RAM.

## Documentation

- [System Architecture](docs/architecture.md)
- [Functional Verification](docs/verification.md)

## Project Scope

This is a Version 1 implementation focused on digital event capture, timestamping, buffering, and host-side record retrieval.

The design uses a single clock domain and a simple register interface. Features such as AXI/APB integration, DMA, interrupt generation, multiple clock domains, and FPGA-specific implementation are outside the current V1 scope.

## License

[Add license information here]
