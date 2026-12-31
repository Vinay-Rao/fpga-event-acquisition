GHDL ?= ghdl
YOSYS ?= yosys

STD = --std=08

BUILD_DIR = build/ghdl
SYNTH_DIR = synthesis
NETLIST_DIR = $(SYNTH_DIR)/netlist
REPORT_DIR = $(SYNTH_DIR)/reports

TOP = fpga_event_acquisition_top

RTL = \
	rtl/and_gate.vhd \
	rtl/timestamp_counter.vhd \
	rtl/event_synchronizer.vhd \
	rtl/event_capture.vhd \
	rtl/sync_fifo.vhd \
	rtl/host_register_interface.vhd \
	rtl/fpga_event_acquisition_top.vhd

TB_SOURCES = \
	tb/tb_and_gate.vhd \
	tb/tb_timestamp_counter.vhd \
	tb/tb_event_synchronizer.vhd \
	tb/tb_event_capture.vhd \
	tb/tb_sync_fifo.vhd \
	tb/tb_host_register_interface.vhd \
	tb/tb_fpga_event_acquisition_top.vhd \
	tb/tb_fpga_event_acquisition_concurrent.vhd \
	tb/tb_fpga_event_acquisition_two_events.vhd

TESTBENCHES = \
	tb_and_gate \
	tb_timestamp_counter \
	tb_event_synchronizer \
	tb_event_capture \
	tb_sync_fifo \
	tb_host_register_interface \
	tb_fpga_event_acquisition_top \
	tb_fpga_event_acquisition_concurrent \
        tb_fpga_event_acquisition_two_events

.PHONY: all analyze test synth clean

all: test

analyze:
	mkdir -p $(BUILD_DIR)
	$(GHDL) -a $(STD) --workdir=$(BUILD_DIR) $(RTL)
	$(GHDL) -a $(STD) --workdir=$(BUILD_DIR) $(TB_SOURCES)

test: analyze
	@set -e; \
	for tb in $(TESTBENCHES); do \
		echo ""; \
		echo "========================================"; \
		echo "Running $$tb"; \
		echo "========================================"; \
		$(GHDL) -e $(STD) --workdir=$(BUILD_DIR) $$tb; \
		$(GHDL) -r $(STD) --workdir=$(BUILD_DIR) $$tb; \
	done

synth: test
	mkdir -p $(NETLIST_DIR) $(REPORT_DIR)
	$(GHDL) --synth $(STD) --workdir=$(BUILD_DIR) --out=verilog $(TOP) > $(NETLIST_DIR)/$(TOP).v
	$(YOSYS) -p "read_verilog $(NETLIST_DIR)/$(TOP).v; hierarchy -top $(TOP); synth -top $(TOP); stat" > $(REPORT_DIR)/$(TOP)_synthesis.log
	$(YOSYS) -p "read_verilog $(NETLIST_DIR)/$(TOP).v; hierarchy -top $(TOP); proc; opt; memory_dff; memory_collect; stat" > $(REPORT_DIR)/$(TOP)_memory_inference.log
	$(YOSYS) -p "read_verilog $(NETLIST_DIR)/$(TOP).v; hierarchy -top $(TOP); proc; opt; memory_dff; memory_collect; flatten; opt; techmap; opt; write_verilog $(NETLIST_DIR)/fpga_event_acquisition_mapped.v"

clean:
	rm -rf build test_results.log
