#!/bin/bash
# ============================================
# AXI-Lite Slave UVM — Run Script
# ============================================
# Usage:
#   ./run.sh <test_name> [seed]
#
# Examples:
#   ./run.sh simple_write_read_test
#   ./run.sh random_stress_test 12345
#   ./run.sh all
#   ./run.sh regression

TEST=${1:-simple_write_read_test}
SEED=${2:-random}

# ============================================
# List of all tests
# ============================================
ALL_TESTS=(
    simple_write_read_test
    wstrb_coverage_test
    address_coverage_test
    ordering_test
    back_to_back_test
    reset_during_txn_test
    write_read_all_test
    repeated_write_test
    delayed_responses_test
    random_stress_test
)

STRESS_SEEDS=(1 12345 99999 42 77777)

# ============================================
# Function to run a single test
# ============================================
run_test() {
    local test_name=$1
    local seed=$2

    echo "-----------------------------------------"
    echo "  Running: $test_name (seed=$seed)"
    echo "-----------------------------------------"

    xrun -sv -uvm \
         -timescale 1ns/1ps \
         +incdir+axi_agent \
         +incdir+environment \
         +incdir+sequences \
         +incdir+tests \
         -access +rwc \
         -coverage all \
         -covoverwrite \
         rtl/axi4lite_reg_slave.sv \
         axi_lite_if.sv \
         SVA/axi_lite_assertions.sv \
         axi_lite_pkg.sv \
         axi_lite_top_tb.sv \
         +UVM_TESTNAME=$test_name \
         +UVM_VERBOSITY=UVM_LOW \
         +SVSEED=$seed \
         -l run_${test_name}.log

    if [ $? -eq 0 ]; then
        # Extract scoreboard result
        result=$(grep "SCOREBOARD SUMMARY" run_${test_name}.log)
        echo "  $result"

        # Check for assertion failures
        assert_fail=$(grep -c "SVA FAIL\|assert.*failed\|*E,ASRTST" run_${test_name}.log)
        if [ "$assert_fail" -gt 0 ]; then
            echo "  ? ASSERTION FAILURES DETECTED"
        else
            echo "  ? Assertions: All passed"
        fi
    else
        echo "  ? SIMULATION FAILED — check run_${test_name}.log"
    fi
    echo ""
}

# ============================================
# Main
# ============================================

case $TEST in
    "all")
        echo "========================================="
        echo "  Running All Directed Tests"
        echo "========================================="
        PASS=0
        FAIL=0
        for t in "${ALL_TESTS[@]}"; do
            run_test "$t" "random"
            if grep -q "FAIL=0" run_${t}.log; then
                PASS=$((PASS + 1))
            else
                FAIL=$((FAIL + 1))
            fi
        done
        echo "========================================="
        echo "  SUMMARY: $PASS passed, $FAIL failed"
        echo "========================================="
        ;;

    "regression")
        echo "========================================="
        echo "  Full Regression"
        echo "========================================="
        # Run all directed tests
        for t in "${ALL_TESTS[@]}"; do
            run_test "$t" "random"
        done
        # Run stress with multiple seeds
        echo "-----------------------------------------"
        echo "  Multi-seed Stress Tests"
        echo "-----------------------------------------"
        for s in "${STRESS_SEEDS[@]}"; do
            run_test "random_stress_test" "$s"
        done
        # Final summary
        echo "========================================="
        echo "  Regression Results"
        echo "========================================="
        for log in run_*.log; do
            test_name=$(echo $log | sed 's/run_//' | sed 's/.log//')
            result=$(grep "SCOREBOARD SUMMARY" $log 2>/dev/null)
            if echo "$result" | grep -q "FAIL=0"; then
                printf "  ? %-30s %s\n" "$test_name" "$result"
            else
                printf "  ? %-30s %s\n" "$test_name" "$result"
            fi
        done
        echo "========================================="
        ;;

    *)
        # Run single test
        run_test "$TEST" "$SEED"
        ;;
esac