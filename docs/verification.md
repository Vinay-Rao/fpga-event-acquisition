# Functional Verification

## 1. Overview

The FPGA-Based Real-Time Event Acquisition and Instrumentation Controller is verified using VHDL testbenches executed with GHDL.

Verification is performed at two levels:

- **Module-level verification:** Individual RTL modules are tested independently.
- **System-level verification:** The integrated top-level design is tested across normal and corner-case operating conditions.

The Version 1 verification suite contains nine testbenches.

## 2. Verification Environment

| Parameter | Configuration |
|---|---|
| Simulator | GHDL 6.1.0 |
| Language standard | VHDL-2008 |
| System clock | 50 MHz |
| Clock period | 20 ns |
| Clock domains | Single |
| Reset | Synchronous, active-low |
| FIFO depth | 16 entries |
| FIFO record width | 48 bits |

All testbenches are compiled and executed using the project Makefile.

## 3. Testbench Inventory

| Testbench | RTL Under Test | Verification Focus |
|---|---|---|
| `tb_and_gate` | AND gate | Basic combinational logic |
| `tb_timestamp_counter` | Timestamp counter | Reset, incrementing, and counter operation |
| `tb_event_synchronizer` | Event synchronizer | Input synchronization and rising-edge detection |
| `tb_event_capture` | Event capture | Record generation and FIFO write control |
| `tb_sync_fifo` | Synchronous FIFO | FIFO read/write, ordering, full/empty, and simultaneous operations |
| `tb_host_register_interface` | Host register interface | Register access, prefetch, holding register, and POP behavior |
| `tb_fpga_event_acquisition_top` | Integrated top-level design | Normal event capture, record integrity, overflow, and empty FIFO |
| `tb_fpga_event_acquisition_concurrent` | Integrated top-level design | Simultaneous FIFO read and write |
| `tb_fpga_event_acquisition_two_events` | Integrated top-level design | Multiple event capture while a previous record is held |

## 4. Module-Level Verification

### 4.1 AND Gate

**Testbench:** `tb/tb_and_gate.vhd`

The AND gate testbench verifies the truth table of the combinational logic.

### 4.2 Timestamp Counter

**Testbench:** `tb/tb_timestamp_counter.vhd`

The timestamp counter testbench verifies:

- Reset behavior.
- Counter initialization.
- Incrementing on rising clock edges.
- Correct counter progression.

### 4.3 Event Synchronizer

**Testbench:** `tb/tb_event_synchronizer.vhd`

The event synchronizer testbench verifies:

- Synchronization of the external event input.
- Rising-edge detection.
- Generation of a one-clock-cycle event pulse.
- No repeated pulses while the input remains high.

### 4.4 Event Capture

**Testbench:** `tb/tb_event_capture.vhd`

The event capture testbench verifies:

- Generation of the 48-bit event record.
- Timestamp field placement.
- Event ID and flags.
- FIFO write-enable behavior.
- Overflow indication when the FIFO is full.

### 4.5 Synchronous FIFO

**Testbench:** `tb/tb_sync_fifo.vhd`

The FIFO testbench verifies:

- Reset and empty state.
- Single write and read operations.
- Data ordering.
- FIFO fill to full capacity.
- Rejection of writes while full.
- FIFO drain to empty.
- Rejection of reads while empty.
- Simultaneous accepted read and write operations.

The testbench checks that the occupancy and data ordering remain correct across these operations.

### 4.6 Host Register Interface

**Testbench:** `tb/tb_host_register_interface.vhd`

The host interface testbench verifies:

- Register read and write operations.
- STATUS register behavior.
- DATA_LOW and DATA_HIGH access.
- Automatic FIFO prefetch.
- Holding-register stability.
- POP command behavior.
- Handling of FIFO data-valid responses.

## 5. System-Level Verification

### 5.1 Basic Event Acquisition

**Testbench:** `tb/tb_fpga_event_acquisition_top.vhd`

The integrated system testbench verifies normal event acquisition and host retrieval.

The test covers:

- Capture of multiple external events.
- Generation and retrieval of event records.
- Event record integrity.
- Timestamp progression.
- Correct record ordering.
- No unexpected event loss during normal operation.

### 5.2 FIFO Overflow

**Testbench:** `tb/tb_fpga_event_acquisition_top.vhd`

The FIFO overflow scenario verifies behavior when the FIFO reaches its maximum capacity.

The test checks:

- FIFO full detection.
- Rejection of a new event record when full.
- Assertion of the lost-event indication.
- Preservation of previously stored records.
- Correct retrieval of the retained records.

The implementation follows a drop-newest policy.

### 5.3 Empty FIFO Behavior

**Testbench:** `tb/tb_fpga_event_acquisition_top.vhd`

The empty FIFO scenario verifies that:

- No invalid record is presented when the FIFO is empty.
- The host interface does not retrieve nonexistent FIFO data.
- Record-valid behavior is correct when no record is available.

### 5.4 Simultaneous FIFO Read and Write

**Testbench:** `tb/tb_fpga_event_acquisition_concurrent.vhd`

This test verifies the concurrent acceptance of a new event-record write and an existing FIFO-record read during the host interface's POP and automatic prefetch sequence.

It checks that:

- A new event can be written while an existing FIFO record is read.
- Both FIFO pointers advance when both operations are accepted.
- FIFO occupancy remains unchanged.
- The previously queued record is delivered before the newly captured record.
- No record is lost or corrupted during the operation.

### 5.5 Two-Event Capture

**Testbench:** `tb/tb_fpga_event_acquisition_two_events.vhd`

This test verifies the capture of a second event while the first event record is still held in the host interface.

It checks that:

- The first event is captured and made available to the host.
- A second event is captured while the first record remains held.
- The second event is queued in the FIFO.
- The first record remains stable until POP.
- The second record is automatically fetched after the first is released.
- Both records contain valid event identifiers and increasing timestamps.
- No unexpected event loss occurs.

## 6. Simulation Waveforms

The following VCD files are retained as waveform evidence for important design behaviors. These files are retained simulation captures from the individual module and integrated-system verification activities.

| Waveform | Verification Scenario |
|---|---|
| `event_record_generation.vcd` | Event record generation |
| `event_synchronizer_edge_detection.vcd` | Synchronizer and rising-edge detection |
| `timestamp_counter_operation.vcd` | Timestamp counter operation |
| `fifo_basic_operations.vcd` | FIFO basic read/write behavior |
| `fifo_simultaneous_read_write.vcd` | Simultaneous FIFO read and write |
| `host_register_prefetch_and_pop.vcd` | Host interface prefetch and POP |
| `system_three_event_capture.vcd` | Integrated three-event capture |
| `system_fifo_overflow.vcd` | Integrated FIFO overflow behavior |
| `system_empty_fifo_host_access.vcd` | Empty FIFO host access |
| `system_two_event_capture.vcd` | Second event captured while first record is held |

Waveforms can be inspected using Surfer or another VCD-compatible waveform viewer.

## 7. Running the Verification Suite

Run all nine testbenches:

```bash
make test
```

Run the verification suite followed by synthesis:

```bash
make synth
```

The Makefile analyzes the RTL and testbench sources, elaborates each testbench, and executes the simulations.

## 8. Verification Results

The following verification scenarios have completed successfully:

- Individual RTL module verification.
- Event synchronization and rising-edge detection.
- Timestamp counter operation.
- Event record generation.
- FIFO basic operations and boundary conditions.
- Host register access and automatic prefetch.
- Normal integrated event acquisition.
- FIFO overflow and drop-newest behavior.
- Empty FIFO host access.
- Simultaneous FIFO read and write.
- Multiple event capture while a previous record is held.

All nine testbenches passed in the completed V1 verification run.

## 9. Verification Scope and Limitations

The current verification focuses on functional behavior using GHDL simulation.

The following areas are outside the current V1 verification scope:

- FPGA hardware testing on a physical development board.
- Post-place-and-route timing analysis.
- Physical metastability characterization.
- Formal verification.
- Randomized stress testing.
- Multiple clock-domain operation.
- Standardized AXI/APB bus protocol compliance.

These areas may be considered in future versions.

## 10. Summary

The V1 design has been functionally verified at both module and integrated-system levels.

The test suite covers normal operation, FIFO boundary conditions, overflow handling, host-side record retrieval, and concurrent FIFO activity.

The retained simulation waveforms provide additional evidence of the implemented behavior and can be used for future debugging and design extensions.
