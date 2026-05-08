class axi_lite_agent extends uvm_agent;
    `uvm_component_utils(axi_lite_agent)

    uvm_analysis_port #(axi_lite_txn) mon_ap;

    axi_lite_driver    drvh;
    axi_lite_monitor   monh;
    axi_lite_sequencer seqrh;
    axi_lite_agent_cfg cfg;

    function new(string name = "axi_lite_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_ap = new("mon_ap", this);

        if (!uvm_config_db#(axi_lite_agent_cfg)::get(this, "", "cfg", cfg))
            `uvm_fatal("AXI_LITE_AGENT", "Cannot get agent config from config_db")

        if (cfg.vif == null)
            `uvm_fatal("AXI_LITE_AGENT", "cfg.vif is null")

        uvm_config_db#(virtual axi_lite_if)::set(this, "monh", "vif", cfg.vif);

        monh = axi_lite_monitor::type_id::create("monh", this);

        if (cfg.is_active == UVM_ACTIVE) begin
            uvm_config_db#(virtual axi_lite_if)::set(this, "drvh", "vif", cfg.vif);
            drvh  = axi_lite_driver::type_id::create("drvh", this);
            seqrh = axi_lite_sequencer::type_id::create("seqrh", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        monh.ap.connect(mon_ap);
        if (cfg.is_active == UVM_ACTIVE) begin
            drvh.seq_item_port.connect(seqrh.seq_item_export);
        end
    endfunction

endclass
