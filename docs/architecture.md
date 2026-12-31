# System Architecture

## 1. Overview

The FPGA-Based Real-Time Event Acquisition and Instrumentation Controller is a VHDL-based digital event acquisition system designed to detect external events, capture timestamps, buffer event records, and provide controlled access to the captured data through a host register interface.

The Version 1 architecture consists of five main RTL modules:

1. Event Synchronizer
2. Timestamp Counter
3. Event Capture
4. Synchronous FIFO
5. Host Register Interface

The system operates using a single 50 MHz clock domain with a synchronous active-low reset.

## 2. System Block Diagram

```mermaid
flowchart TD
    A[External Digital Event Input] --> B[Event Synchronizer]
    B -->|event_pulse| C[Event Capture]
    D[Timestamp Counter] -->|32-bit timestamp| C
    C -->|48-bit record and write enable| E[16 x 48-bit FIFO]
    E -->|data, empty, data_valid| F[Host Register Interface]
    F -->|FIFO read enable| E
    G[Host Controller] <-->|Register read/write interface| F
```

The event acquisition path and host retrieval path operate independently within the same clock domain.

The event acquisition path detects and timestamps incoming events. The FIFO provides temporary storage between event capture and host consumption. The host interface retrieves records and makes them available through memory-mapped registers.

## 3. Clock and Reset

| Parameter | Configuration |
|---|---|
| Clock frequency | 50 MHz |
| Clock period | 20 ns |
| Clock domains | Single |
| Reset | Synchronous, active-low |
| Timestamp width | 32 bits |
| FIFO depth | 16 entries |
| FIFO data width | 48 bits |

All sequential RTL logic uses the system clock. The reset initializes the internal state of the modules.

## 4. RTL Module Architecture

### 4.1 Event Synchronizer

**RTL file:** `rtl/event_synchronizer.vhd`

The external event input may be asynchronous to the FPGA clock. The synchronizer reduces the risk of metastability propagating into the internal synchronous logic.

Its main functions are:

- Sample the external event input through a two-flop synchronizer.
- Maintain a delayed sample of the synchronized signal.
- Detect a rising edge.
- Generate a one-clock-cycle `event_pulse`.

The edge detector compares the current synchronized sample with its previous sample:

```text
event_pulse = synchronized_signal AND NOT delayed_sample
```

The first two registers form the synchronizer chain. The delayed sample is used for rising-edge detection.

The synchronizer reduces metastability propagation risk but does not eliminate metastability entirely.

### 4.2 Timestamp Counter

**RTL file:** `rtl/timestamp_counter.vhd`

The timestamp counter is a 32-bit free-running counter.

Its operation is straightforward:

- Reset initializes the counter to zero.
- The counter increments on every rising edge of the system clock.
- The current counter value is made available to the event capture module.

At 50 MHz, the counter increments every 20 ns.

The counter wraps around after \(2^{32}\) clock cycles, approximately 85.9 seconds.

### 4.3 Event Capture

**RTL file:** `rtl/event_capture.vhd`

The event capture module combines the detected event pulse with the current timestamp to construct an event record.

The 48-bit record format is:

| Field | Width | Description |
|---|---:|---|
| Timestamp | 32 bits | Current timestamp counter value |
| Event ID | 8 bits | Fixed value `0x01` in V1 |
| Flags | 8 bits | Fixed value `0x00` in V1 |

The module generates:

- `fifo_data`: 48-bit event record.
- `fifo_wr_en`: FIFO write request.
- `lost_event`: Indicates an event was detected while the FIFO was full.

The write request is asserted only when an event pulse is detected and the FIFO is not full.

If the FIFO is full, the incoming event is dropped. Existing FIFO records are preserved.

The timestamp represents the counter value sampled when the synchronized event pulse is recognized by the capture logic. It is not an exact measurement of the physical input edge time; synchronizer latency and clock-cycle quantization apply.

### 4.4 Synchronous FIFO

**RTL file:** `rtl/sync_fifo.vhd`

The FIFO buffers captured event records until the host interface retrieves them.

| Parameter | Value |
|---|---:|
| Data width | 48 bits |
| Depth | 16 entries |
| Total storage | 768 bits |
| Write pointer | 4 bits |
| Read pointer | 4 bits |
| Occupancy counter | 5 bits |

The FIFO implements:

- Independent read and write pointers.
- Occupancy tracking.
- Full and empty detection.
- Registered read data.
- A one-cycle `data_valid` indication following an accepted read.

The occupancy counter distinguishes the full and empty conditions when the circular pointers have the same value.

**Write behavior**

A write is accepted when the write request is asserted and the FIFO is not full. An accepted write stores the 48-bit record and advances the write pointer.

A write request made while the FIFO is full is rejected.

**Read behavior**

A read is accepted when the read request is asserted and the FIFO is not empty. The FIFO registers the selected record, advances the read pointer, and subsequently asserts `data_valid`.

A read request made while the FIFO is empty is rejected.

**Simultaneous read and write**

When both operations are accepted in the same clock cycle, the read and write pointers advance and the occupancy remains unchanged.

The V1 FIFO uses conservative pre-edge full and empty checks. A write requested while already full is rejected even if a read is also requested in that cycle. Similarly, a read requested while already empty is rejected even if a write is requested in that cycle.

### 4.5 Host Register Interface

**RTL file:** `rtl/host_register_interface.vhd`

The host register interface provides access to the FIFO records through a simple 32-bit register interface.

Since each event record is 48 bits wide, the record is exposed through two data registers.

The interface contains:

- A 48-bit holding register.
- A record-valid indication.
- A fetch-pending state used to manage the FIFO read response.
- Automatic FIFO prefetch logic.

**Automatic prefetch operation**

1. When the holding register is invalid and the FIFO is non-empty, the interface requests a FIFO read.
2. It tracks the outstanding request using `fetch_pending`.
3. When `data_valid` is asserted by the FIFO, the returned record is copied into the holding register.
4. The interface asserts `record_valid`.
5. The host can read the record through DATA_LOW and DATA_HIGH.
6. When the host issues POP, the current record is released.
7. If another record is available, the interface automatically fetches it.

The holding register keeps the record stable while the host reads its two portions.

The record_valid indication remains asserted while the current record is held. It is cleared when the host issues a valid POP command, and is asserted again when the next FIFO record is fetched.

The host should read both portions before issuing POP. The hardware does not independently track whether both portions have been read.

The host must use `RECORD_VALID` to determine whether a record is available. The FIFO may already be empty while a valid record remains in the holding register.

## 5. Host Register Map

The host interface uses a 32-bit register data path.

| Offset | Register | Access | Description |
|---|---|---|---|
| `0x00` | STATUS | Read | Bit 0 indicates `RECORD_VALID`; bits 31:1 are zero |
| `0x04` | DATA_LOW | Read | Holding register bits [31:0] |
| `0x08` | DATA_HIGH | Read | Holding register bits [47:32], zero-extended |
| `0x0C` | CONTROL | Write | Bit 0 requests POP |

### Host transaction sequence

To retrieve one event record, the host performs the following sequence:

1. Read STATUS.
2. Check bit 0 for record availability.
3. Read DATA_LOW.
4. Read DATA_HIGH.
5. Write bit 0 = 1 to CONTROL to issue POP.
6. Check STATUS again before retrieving another record.

A POP request when no valid record is held is ignored.

The interface accepts one register read or write transaction at a time. Simultaneous read and write enables are not accepted.

The `reg_ready` signal is asserted when exactly one of `reg_rd_en` or `reg_wr_en` is active. The host must keep the register address and write data stable until the accepting rising clock edge and deassert the request after the edge. Holding a request active across multiple clock cycles can result in repeated transactions.

## 6. End-to-End Data Flow

The complete event acquisition sequence is:

1. An external digital signal transitions from low to high.
2. The event synchronizer samples the input and detects the rising edge.
3. A one-cycle event pulse is generated.
4. The timestamp counter provides its current 32-bit value.
5. Event capture combines the timestamp, event ID, and flags into a 48-bit record.
6. If the FIFO has space, the record is written into the FIFO.
7. The host interface requests and retrieves the next available FIFO record.
8. The record is stored in the host holding register.
9. The host reads the lower and upper portions of the record.
10. The host issues POP to release the record and allow the next record to be fetched.

## 7. Design Decisions and V1 Constraints

The following design decisions define the current implementation:

- A single clock domain is used throughout the design.
- The external event input is synchronized before internal processing.
- The timestamp counter runs continuously.
- Event records use a fixed 48-bit format.
- FIFO overflow follows a drop-newest policy.
- The host interface uses automatic prefetch and a holding register.
- The host reads 48-bit records through two 32-bit registers.
- The host explicitly releases records through the POP command.

The V1 implementation intentionally uses a simple register interface rather than a standardized bus protocol.

## 8. Future Extensions

Potential future enhancements include:

- AXI-Lite or APB host interface integration.
- Interrupt generation when records become available.
- FIFO overflow counters and additional diagnostic status.
- Configurable event identifiers and event flags.
- Multiple event inputs.
- Multiple clock-domain support.
- DMA-based record transfer.
- FPGA-vendor-specific synthesis, placement, routing, and timing analysis.

These features are outside the current V1 implementation.
