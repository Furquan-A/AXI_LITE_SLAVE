# ============================================
# AXI-Lite Slave UVM Verification — Makefile
# Simulator: Xcelium (xrun)
# ============================================

# Simulator
XRUN = xrun

# Compile flags
XRUN_FLAGS = -sv \
             -uvm \
             -timescale 1ns/1ps \
             +incdir+axi_agent \
             +incdir+environment \
             +incdir+sequences \
             +incdir+tests \
             -access +rwc

# Source files
RTL_SRC = rtl/axi4lite_reg_slave.sv
TB_SRC  = axi_lite_if.sv \
          axi_lite_pkg.sv \
          axi_lite_top_tb.sv

# Default test and seed
TEST ?= simple_write_read_test
SEED ?= random

# Run flags
RUN_FLAGS = +UVM_TESTNAME=$(TEST) \
            +UVM_VERBOSITY=UVM_LOW \
            +SVSEED=$(SEED)
            
TB_SRC  = axi_lite_if.sv \
          SVA/axi_lite_assertions.sv \
          axi_lite_pkg.sv \
          axi_lite_top_tb.sv

XRUN_FLAGS = -sv \
             -uvm \
             -timescale 1ns/1ps \
             +incdir+axi_agent \
             +incdir+environment \
             +incdir+sequences \
             +incdir+tests \
             -access +rwc
# ============================================
# Targets
# ============================================

# Compile and run a specific test
run:
	$(XRUN) $(XRUN_FLAGS) $(RTL_SRC) $(TB_SRC) $(RUN_FLAGS) -l run_$(TEST).log

# Individual tests
test_write:
	$(MAKE) run TEST=simple_write_read_test

test_wstrb:
	$(MAKE) run TEST=wstrb_coverage_test

test_address:
	$(MAKE) run TEST=address_coverage_test

test_ordering:
	$(MAKE) run TEST=ordering_test

test_b2b:
	$(MAKE) run TEST=back_to_back_test

test_reset_mid_txn:
	$(MAKE) run TEST=reset_during_txn_test

test_write_read_all:
	$(MAKE) run TEST=write_read_all_test

test_repeated_write:
	$(MAKE) run TEST=repeated_write_test

test_delayed:
	$(MAKE) run TEST=delayed_responses_test

test_stress:
	$(MAKE) run TEST=random_stress_test

# Run stress test with multiple seeds
stress_multi:
	$(MAKE) run TEST=random_stress_test SEED=1
	$(MAKE) run TEST=random_stress_test SEED=12345
	$(MAKE) run TEST=random_stress_test SEED=99999
	$(MAKE) run TEST=random_stress_test SEED=42
	$(MAKE) run TEST=random_stress_test SEED=77777
	@echo "========================================="
	@echo " Stress tests with 5 seeds completed."
	@echo "========================================="

# Run all directed tests
all_tests:
	$(MAKE) run TEST=simple_write_read_test
	$(MAKE) run TEST=wstrb_coverage_test
	$(MAKE) run TEST=address_coverage_test
	$(MAKE) run TEST=ordering_test
	$(MAKE) run TEST=back_to_back_test
	$(MAKE) run TEST=reset_during_txn_test
	$(MAKE) run TEST=write_read_all_test
	$(MAKE) run TEST=repeated_write_test
	$(MAKE) run TEST=delayed_responses_test
	$(MAKE) run TEST=random_stress_test
	@echo "========================================="
	@echo " All tests completed. Check run_*.log"
	@echo "========================================="

# Run everything — all directed + stress with multiple seeds
regression:
	$(MAKE) all_tests
	$(MAKE) stress_multi
	@echo "========================================="
	@echo " Full regression completed."
	@echo "========================================="

# Clean
clean:
	rm -rf xcelium.d INCA_libs xrun.* *.log *.key *.shm waves.shm

# View waveforms
waves:
	simvision waves.shm &

.PHONY: run test_write test_wstrb test_address test_ordering test_b2b test_reset_mid_txn test_write_read_all test_repeated_write test_delayed test_stress stress_multi all_tests regression clean waves