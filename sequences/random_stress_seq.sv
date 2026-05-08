class random_stress_seq extends uvm_sequence#(axi_lite_txn);
	`uvm_object_utils(random_stress_seq)
	
	function new(string name = "random_stress_seq");
		super.new(name);
	endfunction 
	
	task body();
		axi_lite_txn tr; 
		
		repeat(200) begin 
			tr = axi_lite_txn::type_id::create("tr");
			start_item(tr);
			if(!tr.randomize())
				`uvm_fatal("SEQ","Randomization Failed")
			finish_item(tr);
		end 
	endtask 
endclass