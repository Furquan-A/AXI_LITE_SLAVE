class axi_lite_env extends uvm_env;
    `uvm_component_utils(axi_lite_env)

    axi_lite_agent      agnth;
    axi_lite_scoreboard axi_sb;
    axi_lite_coverages cov;

    function new(string name = "axi_lite_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agnth  = axi_lite_agent::type_id::create("agnth", this);
        axi_sb = axi_lite_scoreboard::type_id::create("axi_sb", this);
        cov = axi_lite_coverages::type_id::create("cov",this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agnth.mon_ap.connect(axi_sb.imp);
        agnth.mon_ap.connect(cov.analysis_export);
    endfunction

endclass
