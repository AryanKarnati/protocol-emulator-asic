# Makefile
# See https://docs.cocotb.org/en/stable/quickstart.html for more info

# defaults
SIM ?= icarus
FST ?= -fst # Use more efficient FST format
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(PWD)/../src
PROJECT_SOURCES = project.v polyglot.v

ifneq ($(GATES),yes)

# RTL simulation:
SIM_BUILD				= sim_build/rtl
VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES))

else

# Gate level simulation:
SIM_BUILD				= sim_build/gl
COMPILE_ARGS    += -DGL_TEST
COMPILE_ARGS    += -DFUNCTIONAL
COMPILE_ARGS    += -DSIM
# Cell models for the PDK in $(PDK) (ihp-sg13cmos5l or ihp-sg13g2), e.g. sg13cmos5l_stdcell.v
PDK ?= ihp-sg13cmos5l
PDK_CELL_PREFIX = $(patsubst ihp-%,%,$(PDK))
PDK_LIBS_REF = $(PDK_ROOT)/$(PDK)/libs.ref
VERILOG_SOURCES += $(PDK_LIBS_REF)/$(PDK_CELL_PREFIX)_io/verilog/$(PDK_CELL_PREFIX)_io.v
# Newer PDK versions ship the UDP (user-defined primitive) models in a separate file
VERILOG_SOURCES += $(wildcard $(PDK_LIBS_REF)/$(PDK_CELL_PREFIX)_stdcell/verilog/$(PDK_CELL_PREFIX)_udp.v)
VERILOG_SOURCES += $(PDK_LIBS_REF)/$(PDK_CELL_PREFIX)_stdcell/verilog/$(PDK_CELL_PREFIX)_stdcell.v

# this gets copied in by the GDS action workflow
VERILOG_SOURCES += $(PWD)/gate_level_netlist.v

endif

# Allow sharing configuration between design and testbench via `include`:
COMPILE_ARGS 		+= -I$(SRC_DIR)

# Include the testbench sources:
VERILOG_SOURCES += $(PWD)/tb.v
TOPLEVEL = tb

# List test modules to run, separated by commas and without the .py suffix:
COCOTB_TEST_MODULES = test,test_debug,test_proto_uart,test_proto_ws2812,test_proto_uart_rx,test_proto_spi,test_proto_spi_target,test_proto_i2c,test_proto_i2c_target,test_proto_la,test_proto_lcu,test_can_node,test_prog_owire,test_prog_jtag,test_prog_swd,test_prog_can,test_prog_dmx512,test_prog_ps2,test_proto_usb_host,test_proto_eth,test_proto_eth_tx,test_proto_usb_dev,test_host_bridge,test_eth_bridge,test_reset_path,test_eth_diff,test_tp_cp_basic,test_tp_cp_proto,test_tp_cp_hand,test_tp_mp,test_tp_pe,test_tp_sd,test_tp_slow

# COVERAGE_VCD=1 records the top-level inputs of each chip test to cov_vcd/<test>.vcd (cov_vcd.py).
# Off by default; the runs are unchanged without it.
ifeq ($(COVERAGE_VCD),1)
export COVERAGE_VCD
endif

# Protocol tests (protocols.md section 5). PROTO=1 builds with VCD dumping of the testbench's
# own signals (tb.vcd), for the sigrok-cli decodes. `make proto-sigrok` runs each test that
# records a sigrok expectation on its own (one VCD per test), then decodes its VCD with
# sigrok_check.py. Without sigrok-cli the decode is skipped; with REQUIRE_SIGROK=1 it fails.
PROTO_SIM_BUILD = sim_build/proto
PROTO_SIGROK_TESTS ?= test_uart_tx_115200 test_uart_tx_1000000 test_ws2812_800k test_ws2812_reset test_uart_rx_115200 test_spi_controller_mode0_1mhz test_spi_controller_mode1_1mhz test_spi_controller_mode2_1mhz test_spi_controller_mode3_1mhz test_spi_target_mode0_1mhz test_i2c_controller_write_100k test_i2c_target_write_100k test_lcu_usb_tx_data0_1byte test_lcu_usb_tx_data1_3bytes_stuffing test_lcu_usb_tx_data0_8bytes test_lcu_can_tx_id123_dlc1 test_lcu_can_tx_crc_stuffing test_lcu_can_tx_back_to_back test_can_node_acks_lcu_can_tx test_usb_host_decodes_lcu_usb_tx_data0_1byte test_usb_host_decodes_lcu_usb_tx_data1_stuffing test_usb_dev_setup_data0_acked test_usb_host_to_lcu_usb_rx_data0_3bytes
ifeq ($(PROTO),1)
COMPILE_ARGS += -DVCD_DUMP
FST =
COCOTB_TEST_MODULES = test_proto_uart,test_proto_ws2812,test_proto_uart_rx,test_proto_spi,test_proto_spi_target,test_proto_i2c,test_proto_i2c_target,test_proto_la,test_proto_lcu,test_can_node,test_proto_usb_host,test_proto_eth,test_proto_eth_tx,test_proto_usb_dev,test_host_bridge,test_eth_bridge,test_reset_path,test_eth_diff
SIM_BUILD = $(PROTO_SIM_BUILD)
endif

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim

# One sigrok-decoded test: its own simulation (so its VCD holds only it), then the decode.
# Each test writes its own results file (COCOTB_RESULTS_FILE, which overrides any value in the
# environment), so the main run's results.xml is left alone.
# The VCD and the expectation are kept under proto_vcd/ and proto_expect/. Defined after the
# include, so `make` still runs cocotb's default target.
.PHONY: proto-sigrok
proto-sigrok:
	rm -rf proto_vcd proto_results proto_expect
	mkdir -p proto_vcd proto_results
	rc=0; \
	for t in $(PROTO_SIGROK_TESTS); do \
		rm -f tb.vcd; \
		COCOTB_RESULTS_FILE=proto_results/$$t.xml $(MAKE) PROTO=1 COCOTB_TEST_FILTER="\.$$t$$" || rc=1; \
		[ -f proto_results/$$t.xml ] || rc=1; \
		if [ -f tb.vcd ]; then mv tb.vcd proto_vcd/$$t.vcd; else rc=1; fi; \
		python3 sigrok_check.py $$t || rc=1; \
	done; \
	python3 merge_results.py proto-results.xml proto_results/*.xml || rc=1; \
	exit $$rc

# Simulator-free bus checks (block 6 Tier 2 CAN node, block 7 target models): their own rules and
# sigrok-cli decodes of the models' waveforms. REQUIRE_SIGROK=1 makes a missing sigrok-cli a failure.
.PHONY: bus-models
bus-models:
	python3 -m unittest test_bus_models

# Third-party programs (docs/third_party.md): simulator-free checks of the vendored sources and the triage.
.PHONY: tp-static
tp-static:
	PYTHONDONTWRITEBYTECODE=1 python3 -B -m unittest test_tp_static
