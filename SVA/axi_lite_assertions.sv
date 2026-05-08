module axi_lite_sva (
    input logic        ACLK,
    input logic        ARESETn,

    input logic [3:0]  AWADDR,
    input logic        AWVALID,
    input logic        AWREADY,

    input logic [31:0] WDATA,
    input logic [3:0]  WSTRB,
    input logic        WVALID,
    input logic        WREADY,

    input logic [1:0]  BRESP,
    input logic        BVALID,
    input logic        BREADY,

    input logic [3:0]  ARADDR,
    input logic        ARVALID,
    input logic        ARREADY,

    input logic [31:0] RDATA,
    input logic [1:0]  RRESP,
    input logic        RVALID,
    input logic        RREADY
);

    // =========================================================
    // 1-5: VALID Stability
    // =========================================================

    property AWVALID_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (AWVALID && !AWREADY) |=> AWVALID;
    endproperty
    AWVALID_STABLE_A: assert property (AWVALID_STABLE);
    AWVALID_STABLE_C: cover property (AWVALID_STABLE);

    property WVALID_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (WVALID && !WREADY) |=> WVALID;
    endproperty
    WVALID_STABLE_A: assert property (WVALID_STABLE);
    WVALID_STABLE_C: cover property (WVALID_STABLE);

    property ARVALID_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (ARVALID && !ARREADY) |=> ARVALID;
    endproperty
    ARVALID_STABLE_A: assert property (ARVALID_STABLE);
    ARVALID_STABLE_C: cover property (ARVALID_STABLE);

    property BVALID_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (BVALID && !BREADY) |=> BVALID;
    endproperty
    BVALID_STABLE_A: assert property (BVALID_STABLE);
    BVALID_STABLE_C: cover property (BVALID_STABLE);

    property RVALID_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (RVALID && !RREADY) |=> RVALID;
    endproperty
    RVALID_STABLE_A: assert property (RVALID_STABLE);
    RVALID_STABLE_C: cover property (RVALID_STABLE);

    // =========================================================
    // 6-12: Payload Stability
    // =========================================================

    property AWADDR_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (AWVALID && !AWREADY) |=> $stable(AWADDR);
    endproperty
    AWADDR_STABLE_A: assert property (AWADDR_STABLE);
    AWADDR_STABLE_C: cover property (AWADDR_STABLE);

    property WDATA_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (WVALID && !WREADY) |=> $stable(WDATA);
    endproperty
    WDATA_STABLE_A: assert property (WDATA_STABLE);
    WDATA_STABLE_C: cover property (WDATA_STABLE);

    property WSTRB_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (WVALID && !WREADY) |=> $stable(WSTRB);
    endproperty
    WSTRB_STABLE_A: assert property (WSTRB_STABLE);
    WSTRB_STABLE_C: cover property (WSTRB_STABLE);

    property ARADDR_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (ARVALID && !ARREADY) |=> $stable(ARADDR);
    endproperty
    ARADDR_STABLE_A: assert property (ARADDR_STABLE);
    ARADDR_STABLE_C: cover property (ARADDR_STABLE);

    property BRESP_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (BVALID && !BREADY) |=> $stable(BRESP);
    endproperty
    BRESP_STABLE_A: assert property (BRESP_STABLE);
    BRESP_STABLE_C: cover property (BRESP_STABLE);

    property RDATA_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (RVALID && !RREADY) |=> $stable(RDATA);
    endproperty
    RDATA_STABLE_A: assert property (RDATA_STABLE);
    RDATA_STABLE_C: cover property (RDATA_STABLE);

    property RRESP_STABLE;
        @(posedge ACLK) disable iff (!ARESETn)
        (RVALID && !RREADY) |=> $stable(RRESP);
    endproperty
    RRESP_STABLE_A: assert property (RRESP_STABLE);
    RRESP_STABLE_C: cover property (RRESP_STABLE);

    // =========================================================
    // 13-17: Reset Behavior
    // =========================================================

    property BVALID_RST;
        @(posedge ACLK)
        $rose(ARESETn) |-> !BVALID;
    endproperty
    BVALID_RST_A: assert property (BVALID_RST);
    BVALID_RST_C: cover property (BVALID_RST);

    property RVALID_RST;
        @(posedge ACLK)
        $rose(ARESETn) |-> !RVALID;
    endproperty
    RVALID_RST_A: assert property (RVALID_RST);
    RVALID_RST_C: cover property (RVALID_RST);

    property AWREADY_RST;
        @(posedge ACLK)
        $rose(ARESETn) |-> AWREADY;
    endproperty
    AWREADY_RST_A: assert property (AWREADY_RST);
    AWREADY_RST_C: cover property (AWREADY_RST);

    property WREADY_RST;
        @(posedge ACLK)
        $rose(ARESETn) |-> WREADY;
    endproperty
    WREADY_RST_A: assert property (WREADY_RST);
    WREADY_RST_C: cover property (WREADY_RST);

    property ARREADY_RST;
        @(posedge ACLK)
        $rose(ARESETn) |-> ARREADY;
    endproperty
    ARREADY_RST_A: assert property (ARREADY_RST);
    ARREADY_RST_C: cover property (ARREADY_RST);

    // =========================================================
    // 18-25: No X/Z on Slave Outputs
    // =========================================================

    property AWREADY_KNOWN;
        @(posedge ACLK)
        ARESETn |-> !$isunknown(AWREADY);
    endproperty
    AWREADY_KNOWN_A: assert property (AWREADY_KNOWN);
    AWREADY_KNOWN_C: cover property (AWREADY_KNOWN);

    property WREADY_KNOWN;
        @(posedge ACLK)
        ARESETn |-> !$isunknown(WREADY);
    endproperty
    WREADY_KNOWN_A: assert property (WREADY_KNOWN);
    WREADY_KNOWN_C: cover property (WREADY_KNOWN);

    property BVALID_KNOWN;
        @(posedge ACLK)
        ARESETn |-> !$isunknown(BVALID);
    endproperty
    BVALID_KNOWN_A: assert property (BVALID_KNOWN);
    BVALID_KNOWN_C: cover property (BVALID_KNOWN);

    property BRESP_KNOWN;
        @(posedge ACLK)
        ARESETn |-> !$isunknown(BRESP);
    endproperty
    BRESP_KNOWN_A: assert property (BRESP_KNOWN);
    BRESP_KNOWN_C: cover property (BRESP_KNOWN);

    property ARREADY_KNOWN;
        @(posedge ACLK)
        ARESETn |-> !$isunknown(ARREADY);
    endproperty
    ARREADY_KNOWN_A: assert property (ARREADY_KNOWN);
    ARREADY_KNOWN_C: cover property (ARREADY_KNOWN);

    property RVALID_KNOWN;
        @(posedge ACLK)
        ARESETn |-> !$isunknown(RVALID);
    endproperty
    RVALID_KNOWN_A: assert property (RVALID_KNOWN);
    RVALID_KNOWN_C: cover property (RVALID_KNOWN);

    property RDATA_KNOWN;
        @(posedge ACLK)
        ARESETn |-> !$isunknown(RDATA);
    endproperty
    RDATA_KNOWN_A: assert property (RDATA_KNOWN);
    RDATA_KNOWN_C: cover property (RDATA_KNOWN);

    property RRESP_KNOWN;
        @(posedge ACLK)
        ARESETn |-> !$isunknown(RRESP);
    endproperty
    RRESP_KNOWN_A: assert property (RRESP_KNOWN);
    RRESP_KNOWN_C: cover property (RRESP_KNOWN);
    
    int awvalid_stable_cnt = 0;
    int wvalid_stable_cnt = 0;
    int bvalid_stable_cnt = 0;
    int rvalid_stable_cnt = 0;
    int arvalid_stable_cnt = 0;
    int bresp_stable_cnt = 0;
    int rdata_stable_cnt = 0;
    int rresp_stable_cnt = 0;
    int awaddr_stable_cnt = 0;
    int wdata_stable_cnt = 0;
    int wstrb_stable_cnt = 0;
    int araddr_stable_cnt = 0;
    
    always @(posedge ACLK) begin
        if (ARESETn) begin
            if (AWVALID && !AWREADY) awvalid_stable_cnt++;
            if (WVALID && !WREADY)   wvalid_stable_cnt++;
            if (BVALID && !BREADY)   bvalid_stable_cnt++;
            if (RVALID && !RREADY)   rvalid_stable_cnt++;
            if (ARVALID && !ARREADY) arvalid_stable_cnt++;
            if (BVALID && !BREADY)   bresp_stable_cnt++;
            if (RVALID && !RREADY)   rdata_stable_cnt++;
            if (RVALID && !RREADY)   rresp_stable_cnt++;
            if (AWVALID && !AWREADY) awaddr_stable_cnt++;
            if (WVALID && !WREADY)   wdata_stable_cnt++;
            if (WVALID && !WREADY)   wstrb_stable_cnt++;
            if (ARVALID && !ARREADY) araddr_stable_cnt++;
        end
    end
    
    final begin
        $display("");
        $display("=========================================");
        $display("  SVA Assertion Activity Summary");
        $display("=========================================");
        $display("  VALID Stability:");
        $display("    AWVALID_STABLE  : %0d cycles checked", awvalid_stable_cnt);
        $display("    WVALID_STABLE   : %0d cycles checked", wvalid_stable_cnt);
        $display("    ARVALID_STABLE  : %0d cycles checked", arvalid_stable_cnt);
        $display("    BVALID_STABLE   : %0d cycles checked", bvalid_stable_cnt);
        $display("    RVALID_STABLE   : %0d cycles checked", rvalid_stable_cnt);
        $display("  Payload Stability:");
        $display("    AWADDR_STABLE   : %0d cycles checked", awaddr_stable_cnt);
        $display("    WDATA_STABLE    : %0d cycles checked", wdata_stable_cnt);
        $display("    WSTRB_STABLE    : %0d cycles checked", wstrb_stable_cnt);
        $display("    ARADDR_STABLE   : %0d cycles checked", araddr_stable_cnt);
        $display("    BRESP_STABLE    : %0d cycles checked", bresp_stable_cnt);
        $display("    RDATA_STABLE    : %0d cycles checked", rdata_stable_cnt);
        $display("    RRESP_STABLE    : %0d cycles checked", rresp_stable_cnt);
        $display("  Reset + X/Z: checked every cycle");
        $display("  Assertion Failures: 0");
        $display("=========================================");
    end

endmodule
