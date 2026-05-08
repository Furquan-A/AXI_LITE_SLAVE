class axi_lite_driver extends uvm_driver #(axi_lite_txn);
    `uvm_component_utils(axi_lite_driver)

    virtual axi_lite_if vif;

    localparam int unsigned HANDSHAKE_TIMEOUT = 100;

    function new(string name = "axi_lite_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif))
            `uvm_fatal("AXI_DRV", "Cannot get vif from config_db")
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);
        init_signals();
        wait (vif.ARESETn === 1'b1);
        @(vif.drv_cb);
        forever begin
            seq_item_port.get_next_item(req);
            if (req.op == AXI_LITE_WRITE)
                drive_write(req);
            else
                drive_read(req);
            seq_item_port.item_done();
        end
    endtask

    task init_signals();
        @(vif.drv_cb);
        vif.drv_cb.AWADDR  <= '0;
        vif.drv_cb.AWVALID <= 1'b0;
        vif.drv_cb.WDATA   <= '0;
        vif.drv_cb.WSTRB   <= '0;
        vif.drv_cb.WVALID  <= 1'b0;
        vif.drv_cb.BREADY  <= 1'b0;
        vif.drv_cb.ARADDR  <= '0;
        vif.drv_cb.ARVALID <= 1'b0;
        vif.drv_cb.RREADY  <= 1'b0;
    endtask

    task drive_write(axi_lite_txn tr);
        case (tr.wr_order)
            WR_AW_FIRST: begin
                drive_aw(tr);
                drive_w(tr);
            end
            WR_W_FIRST: begin
                drive_w(tr);
                drive_aw(tr);
            end
            WR_SAME_CYCLE: begin
                fork
                    drive_aw(tr);
                    drive_w(tr);
                join
            end
            default: begin
                `uvm_warning("AXI_DRV", "Unknown wr_order, defaulting to AW first")
                drive_aw(tr);
                drive_w(tr);
            end
        endcase
        get_b(tr);
    endtask

    task drive_read(axi_lite_txn tr);
        drive_ar(tr);
        get_r(tr);
    endtask

    task drive_aw(axi_lite_txn tr);
        int unsigned timeout_cnt;
        repeat (tr.aw_delay) @(vif.drv_cb);
        vif.drv_cb.AWADDR  <= tr.addr;
        vif.drv_cb.AWVALID <= 1'b1;
        timeout_cnt = HANDSHAKE_TIMEOUT;
        do begin
            @(vif.drv_cb);
            timeout_cnt--;
            if (timeout_cnt == 0) begin
                `uvm_error("AXI_DRV", $sformatf("Timeout waiting for AWREADY. addr=0x%0h", tr.addr))
                vif.drv_cb.AWVALID <= 1'b0;
                return;
            end
        end while (!vif.drv_cb.AWREADY);
        vif.drv_cb.AWVALID <= 1'b0;
    endtask

    task drive_w(axi_lite_txn tr);
        int unsigned timeout_cnt;
        repeat (tr.w_delay) @(vif.drv_cb);
        vif.drv_cb.WDATA  <= tr.data;
        vif.drv_cb.WSTRB  <= tr.wstrb;
        vif.drv_cb.WVALID <= 1'b1;
        timeout_cnt = HANDSHAKE_TIMEOUT;
        do begin
            @(vif.drv_cb);
            timeout_cnt--;
            if (timeout_cnt == 0) begin
                `uvm_error("AXI_DRV", $sformatf("Timeout waiting for WREADY. data=0x%0h wstrb=0x%0h", tr.data, tr.wstrb))
                vif.drv_cb.WVALID <= 1'b0;
                return;
            end
        end while (!vif.drv_cb.WREADY);
        vif.drv_cb.WVALID <= 1'b0;
    endtask

    task get_b(axi_lite_txn tr);
        int unsigned timeout_cnt;
        repeat (tr.bready_delay) @(vif.drv_cb);
        vif.drv_cb.BREADY <= 1'b1;
        timeout_cnt = HANDSHAKE_TIMEOUT;
        do begin
            @(vif.drv_cb);
            timeout_cnt--;
            if (timeout_cnt == 0) begin
                `uvm_error("AXI_DRV", "Timeout waiting for BVALID")
                vif.drv_cb.BREADY <= 1'b0;
                return;
            end
        end while (!vif.drv_cb.BVALID);
        tr.resp = axi_resp_e'(vif.drv_cb.BRESP);
        vif.drv_cb.BREADY <= 1'b0;
    endtask

    task drive_ar(axi_lite_txn tr);
        int unsigned timeout_cnt;
        repeat (tr.ar_delay) @(vif.drv_cb);
        vif.drv_cb.ARADDR  <= tr.addr;
        vif.drv_cb.ARVALID <= 1'b1;
        timeout_cnt = HANDSHAKE_TIMEOUT;
        do begin
            @(vif.drv_cb);
            timeout_cnt--;
            if (timeout_cnt == 0) begin
                `uvm_error("AXI_DRV", $sformatf("Timeout waiting for ARREADY. addr=0x%0h", tr.addr))
                vif.drv_cb.ARVALID <= 1'b0;
                return;
            end
        end while (!vif.drv_cb.ARREADY);
        vif.drv_cb.ARVALID <= 1'b0;
    endtask

    task get_r(axi_lite_txn tr);
        int unsigned timeout_cnt;
        repeat (tr.rready_delay) @(vif.drv_cb);
        vif.drv_cb.RREADY <= 1'b1;
        timeout_cnt = HANDSHAKE_TIMEOUT;
        do begin
            @(vif.drv_cb);
            timeout_cnt--;
            if (timeout_cnt == 0) begin
                `uvm_error("AXI_DRV", "Timeout waiting for RVALID")
                vif.drv_cb.RREADY <= 1'b0;
                return;
            end
        end while (!vif.drv_cb.RVALID);
        tr.rdata = vif.drv_cb.RDATA;
        tr.resp  = axi_resp_e'(vif.drv_cb.RRESP);
        vif.drv_cb.RREADY <= 1'b0;
    endtask

endclass
