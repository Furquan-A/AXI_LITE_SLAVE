#!/bin/bash
# ============================================
# AXI-Lite Slave UVM — Compile Script
# ============================================

echo "========================================="
echo "  Compiling AXI-Lite UVM Testbench"
echo "========================================="

xrun -sv -uvm \
     -timescale 1ns/1ps \
     +incdir+axi_agent \
     +incdir+environment \
     +incdir+sequences \
     +incdir+tests \
     -access +rwc \
     -compile \
     -coverage all \
     -covoverwrite \
     rtl/axi4lite_reg_slave.sv \
     axi_lite_if.sv \
     SVA/axi_lite_assertions.sv \
     axi_lite_pkg.sv \
     axi_lite_top_tb.sv \
     -l compile.log

if [ $? -eq 0 ]; then
    echo "========================================="
    echo "  Compilation PASSED"
    echo "========================================="
else
    echo "========================================="
    echo "  Compilation FAILED — check compile.log"
    echo "========================================="
    exit 1
fi