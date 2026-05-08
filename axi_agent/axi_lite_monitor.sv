class axi_lite_monitor extends uvm_monitor;
    `uvm_component_utils(axi_lite_monitor)

    uvm_analysis_port #(axi_lite_txn) ap;

    virtual axi_lite_if vif;

    function new(string name = "axi_lite_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif))
            `uvm_fatal("AXI_MON", "Cannot get vif from config_db")
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        wait (vif.ARESETn === 1'b1);
        @(vif.mon_cb);
        fork
            collect_write();
            collect_read();
        join_none
    endtask

    task collect_write();
        axi_lite_txn tr;
        bit          aw_seen;
        bit          w_seen;
        logic [3:0]  aw_addr;
        logic [31:0] w_data;
        logic [3:0]  w_strb;

        aw_seen = 1'b0;
        w_seen  = 1'b0;
        aw_addr = '0;
        w_data  = '0;
        w_strb  = '0;

        forever begin
            @(vif.mon_cb);

            if (vif.mon_cb.AWVALID && vif.mon_cb.AWREADY) begin
                aw_addr = vif.mon_cb.AWADDR;
                aw_seen = 1'b1;
            end

            if (vif.mon_cb.WVALID && vif.mon_cb.WREADY) begin
                w_data = vif.mon_cb.WDATA;
                w_strb = vif.mon_cb.WSTRB;
                w_seen = 1'b1;
            end

            if (aw_seen && w_seen && vif.mon_cb.BVALID && vif.mon_cb.BREADY) begin
                tr = axi_lite_txn::type_id::create("tr");
                tr.op    = AXI_LITE_WRITE;
                tr.addr  = aw_addr;
                tr.data  = w_data;
                tr.wstrb = w_strb;
                tr.resp  = axi_resp_e'(vif.mon_cb.BRESP);
                ap.write(tr);

                aw_seen = 1'b0;
                w_seen  = 1'b0;
                aw_addr = '0;
                w_data  = '0;
                w_strb  = '0;
            end
        end
    endtask

    task collect_read();
        axi_lite_txn tr;
        bit          ar_seen;
        logic [3:0]  ar_addr;

        ar_seen = 1'b0;
        ar_addr = '0;

        forever begin
            @(vif.mon_cb);

            if (vif.mon_cb.ARVALID && vif.mon_cb.ARREADY) begin
                ar_addr = vif.mon_cb.ARADDR;
                ar_seen = 1'b1;
            end

            if (ar_seen && vif.mon_cb.RVALID && vif.mon_cb.RREADY) begin
                tr = axi_lite_txn::type_id::create("tr");
                tr.op    = AXI_LITE_READ;
                tr.addr  = ar_addr;
                tr.rdata = vif.mon_cb.RDATA;
                tr.resp  = axi_resp_e'(vif.mon_cb.RRESP);
                ap.write(tr);

                ar_seen = 1'b0;
                ar_addr = '0;
            end
        end
    endtask

endclass
