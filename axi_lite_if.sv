interface axi_lite_if(input logic ACLK);

    // Global Reset
    logic ARESETn;

    // Write Address Channel
    logic [3:0]  AWADDR;
    logic        AWVALID;
    logic        AWREADY;

    // Write Data Channel
    logic [31:0] WDATA;
    logic [3:0]  WSTRB;
    logic        WVALID;
    logic        WREADY;

    // Write Response Channel
    logic [1:0]  BRESP;
    logic        BVALID;
    logic        BREADY;

    // Read Address Channel
    logic [3:0]  ARADDR;
    logic        ARVALID;
    logic        ARREADY;

    // Read Data Channel
    logic [31:0] RDATA;
    logic [1:0]  RRESP;
    logic        RVALID;
    logic        RREADY;

    clocking drv_cb @(posedge ACLK);
        default input #1 output #1;
        output ARESETn, AWADDR, AWVALID, WDATA, WSTRB, WVALID, BREADY, ARADDR, ARVALID, RREADY;
        input  AWREADY, WREADY, BRESP, BVALID, ARREADY, RDATA, RRESP, RVALID;
    endclocking

    clocking mon_cb @(posedge ACLK);
        default input #1;
        input ARESETn, AWADDR, AWVALID, WDATA, WSTRB, WVALID, BREADY, ARADDR, ARVALID, RREADY;
        input AWREADY, WREADY, BRESP, BVALID, ARREADY, RDATA, RRESP, RVALID;
    endclocking

    modport DRV_MP (clocking drv_cb);
    modport MON_MP (clocking mon_cb);

endinterface
