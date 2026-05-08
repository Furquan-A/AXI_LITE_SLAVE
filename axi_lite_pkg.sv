package axi_lite_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // Typedefs — must come before any class that uses them
    typedef enum {AXI_LITE_READ, AXI_LITE_WRITE} axi_lite_op_e;
    typedef enum {WR_AW_FIRST, WR_W_FIRST, WR_SAME_CYCLE} axi_wr_order_e;
    typedef enum bit [1:0] {
        AXI_OKAY   = 2'b00,
        AXI_EXOKAY = 2'b01,
        AXI_SLVERR = 2'b10,
        AXI_DECERR = 2'b11
    } axi_resp_e;

    // Agent components
    `include "axi_agent/axi_lite_txn.sv"
    `include "axi_agent/axi_lite_agent_cfg.sv"
    `include "axi_agent/axi_lite_sequencer.sv"
    `include "axi_agent/axi_lite_driver.sv"
    `include "axi_agent/axi_lite_monitor.sv"
    `include "axi_agent/axi_lite_agent.sv"

    // Environment (scoreboard before env)
    `include "environment/axi_lite_scoreboard.sv"
    `include "Coverages/axi_lite_coverages.sv"
    `include "environment/axi_lite_env.sv"

    // Sequences
    `include "sequences/single_write_seq.sv"
    `include "sequences/wstrb_coverage_seq.sv"
    `include "sequences/address_coverage_seq.sv"
    `include "sequences/ordering_seq.sv"
    `include "sequences/back_to_back_sequence.sv"
    `include "sequences/read_all_seq.sv"
    `include "sequences/write_seq.sv"
    `include "sequences/write_read_all_seq.sv"
    `include "sequences/repeated_write_seq.sv"
    `include "sequences/delayed_responses_seq.sv"
    `include "sequences/random_stress_seq.sv"

    // Tests
    `include "tests/axi_lite_test.sv"
    `include "tests/all_cov_test.sv"

endpackage
