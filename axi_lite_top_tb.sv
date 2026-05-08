module axi_lite_top_tb;

    import uvm_pkg::*;
    import axi_lite_pkg::*;
    `include "uvm_macros.svh"

    logic ACLK;

    axi_lite_if vif(ACLK);

    // Clock generation — 10ns period
    initial begin
        ACLK = 0;
        forever #5 ACLK = ~ACLK;
    end

    // Reset generation
    initial begin
        vif.ARESETn = 0;
        repeat (5) @(posedge ACLK);
        vif.ARESETn = 1;
    end

    // DUT instantiation
    axi4lite_reg_slave #(
        .ADDR_WIDTH (4),
        .DATA_WIDTH (32),
        .NUM_REGS   (4)
    ) dut (
        .ACLK    (ACLK),
        .ARESETn (vif.ARESETn),
        .AWADDR  (vif.AWADDR),
        .AWVALID (vif.AWVALID),
        .AWREADY (vif.AWREADY),
        .WDATA   (vif.WDATA),
        .WSTRB   (vif.WSTRB),
        .WVALID  (vif.WVALID),
        .WREADY  (vif.WREADY),
        .BRESP   (vif.BRESP),
        .BVALID  (vif.BVALID),
        .BREADY  (vif.BREADY),
        .ARADDR  (vif.ARADDR),
        .ARVALID (vif.ARVALID),
        .ARREADY (vif.ARREADY),
        .RDATA   (vif.RDATA),
        .RRESP   (vif.RRESP),
        .RVALID  (vif.RVALID),
        .RREADY  (vif.RREADY)
    );

    // UVM entry point
    initial begin
        uvm_config_db#(virtual axi_lite_if)::set(null, "*", "vif", vif);
        run_test();
    end

endmodule

bind axi4lite_reg_slave axi_lite_sva sva_inst (.*);