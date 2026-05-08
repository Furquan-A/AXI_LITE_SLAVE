class axi_lite_agent_cfg extends uvm_object;
    `uvm_object_utils(axi_lite_agent_cfg)

    virtual axi_lite_if vif;

    uvm_active_passive_enum is_active = UVM_ACTIVE;

    function new(string name = "axi_lite_agent_cfg");
        super.new(name);
    endfunction
endclass
