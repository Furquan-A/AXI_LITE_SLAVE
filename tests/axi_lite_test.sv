class axi_lite_base_test extends uvm_test;
    `uvm_component_utils(axi_lite_base_test)

    virtual axi_lite_if vif;
    axi_lite_agent_cfg  cfg;
    axi_lite_env        envh;

    function new(string name = "axi_lite_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif))
            `uvm_fatal("BASE_TEST", "Cannot get vif")

        cfg = axi_lite_agent_cfg::type_id::create("cfg");
        cfg.is_active = UVM_ACTIVE;
        cfg.vif = vif;

        uvm_config_db#(axi_lite_agent_cfg)::set(this, "*", "cfg", cfg);

        envh = axi_lite_env::type_id::create("envh", this);
    endfunction
    
    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

endclass


class simple_write_read_test extends axi_lite_base_test;
    `uvm_component_utils(simple_write_read_test)

    function new(string name = "simple_write_read_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        single_write_seq seq;
        phase.raise_objection(this);
        seq = single_write_seq::type_id::create("seq");
        seq.start(envh.agnth.seqrh);
        phase.drop_objection(this);
    endtask

endclass


class wstrb_coverage_test extends axi_lite_base_test;
    `uvm_component_utils(wstrb_coverage_test)

    function new(string name = "wstrb_coverage_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        wstrb_coverage_seq seq;
        phase.raise_objection(this);
        seq = wstrb_coverage_seq::type_id::create("seq");
        seq.start(envh.agnth.seqrh);
        phase.drop_objection(this);
    endtask

endclass


class address_coverage_test extends axi_lite_base_test;
    `uvm_component_utils(address_coverage_test)

    function new(string name = "address_coverage_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        address_coverage_seq seq;
        phase.raise_objection(this);
        seq = address_coverage_seq::type_id::create("seq");
        seq.start(envh.agnth.seqrh);
        phase.drop_objection(this);
    endtask

endclass


class ordering_test extends axi_lite_base_test;
    `uvm_component_utils(ordering_test)

    function new(string name = "ordering_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        ordering_seq seq;
        phase.raise_objection(this);
        seq = ordering_seq::type_id::create("seq");
        seq.start(envh.agnth.seqrh);
        phase.drop_objection(this);
    endtask

endclass


class back_to_back_test extends axi_lite_base_test;
    `uvm_component_utils(back_to_back_test)

    function new(string name = "back_to_back_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        back_to_back_sequence seq;
        phase.raise_objection(this);
        seq = back_to_back_sequence::type_id::create("seq");
        seq.start(envh.agnth.seqrh);
        phase.drop_objection(this);
    endtask

endclass

class reset_during_txn_test extends axi_lite_base_test;
	`uvm_component_utils(reset_during_txn_test)
	
	function new(string name = "reset_during_txn_test", uvm_component parent = null);
		super.new(name,parent);
	endfunction 
	
	task run_phase(uvm_phase phase);
		write_seq wri_seq;
		read_all_seq rd_seq;
		single_write_seq wr_seq;
		
		wri_seq = write_seq::type_id::create("wri_seq");
		rd_seq = read_all_seq::type_id::create("rd_seq");
		wr_seq = single_write_seq::type_id::create("wr_seq");
		
		phase.raise_objection(this);
			// write Known Values to the register 
			//seq = single_write_seq::type_id::create("seq");
			wri_seq.start(envh.agnth.seqrh);
			
			vif.ARESETn = 0;
			repeat (5) @(posedge vif.ACLK);
			vif.ARESETn = 1;
			repeat (2) @(posedge vif.ACLK);
			
			envh.axi_sb.reset_model();
			
			rd_seq.start(envh.agnth.seqrh);
			
			// read and write again 
			wr_seq.start(envh.agnth.seqrh);
			
		phase.drop_objection(this);
	endtask 
endclass 

class write_read_all_test extends axi_lite_base_test;
	`uvm_component_utils(write_read_all_test)
	
	function new(string name = "write_read_all_test", uvm_component parent = null);
		super.new(name,parent);
	endfunction 
	
	task run_phase(uvm_phase phase);
		
		write_read_all_seq seq;
		
		phase.raise_objection(this);
			seq = write_read_all_seq::type_id::create("seq");
			seq.start(envh.agnth.seqrh);
		phase.drop_objection(this);
	endtask 
endclass 

class repeated_write_test extends axi_lite_base_test;
	`uvm_component_utils(repeated_write_test)
	
	function new(string name = "repeated_write_test", uvm_component parent = null);
		super.new(name,parent);
	endfunction 
	
	task run_phase(uvm_phase phase);
		
		repeated_write_seq seq;
		
		phase.raise_objection(this);
			seq = repeated_write_seq::type_id::create("seq");
			seq.start(envh.agnth.seqrh);
		phase.drop_objection(this);
	endtask 
endclass 

class delayed_responses_test extends axi_lite_base_test;
	`uvm_component_utils(delayed_responses_test)
	
	function new(string name = "delayed_responses_test", uvm_component parent = null);
		super.new(name,parent);
	endfunction 
	
	task run_phase(uvm_phase phase);
		
		delayed_responses_seq seq;
		
		phase.raise_objection(this);
			seq = delayed_responses_seq::type_id::create("seq");
			seq.start(envh.agnth.seqrh);
		phase.drop_objection(this);
	endtask 
endclass 

class random_stress_test extends axi_lite_base_test;
  `uvm_component_utils(random_stress_test)
  
  function new(string name = "random_stress_test",uvm_component parent = null);
    super.new(name,parent);
  endfunction 
  
  task run_phase(uvm_phase phase);
    random_stress_seq seq;
    
    phase.raise_objection(this);
      seq = random_stress_seq::type_id::create("seq");
      seq.start(envh.agnth.seqrh);
    phase.drop_objection(this);
  endtask 
endclass 
