class delayed_responses_seq extends uvm_sequence#(axi_lite_txn);
	`uvm_object_utils(delayed_responses_seq)
	
	function new(string name = "delayed_responses_seq");
		super.new(name);
	endfunction 
	
	task body();
		do_write(4'h0, 32'h11111111, 4'hF);
		do_read(4'h0);
		do_write(4'h4, 32'h22222222, 4'hF);
		do_read(4'h4);
	endtask 
	
	task do_write(bit [3:0] addr, bit [31:0] data, bit [3:0]wstrb);
		axi_lite_txn tr = axi_lite_txn::type_id::create("tr");
		start_item(tr);
		tr.c_delays.constraint_mode(0);
		if(!tr.randomize() with {
			op == AXI_LITE_WRITE;
			addr == local::addr;
			data == local::data;
			wstrb == local::wstrb;
			aw_delay     == 0;
			w_delay      == 0;
			bready_delay == 20;
		})
			`uvm_fatal("SEQ","Randomization Failed")
		finish_item(tr);
	endtask
	
	task do_read(bit [3:0] addr);
        axi_lite_txn tr = axi_lite_txn::type_id::create("rd_tr");
        start_item(tr);
		tr.c_delays.constraint_mode(0);
        if (!tr.randomize() with {
            op   == AXI_LITE_READ;
            addr == local::addr;
			ar_delay     == 0;
			rready_delay == 20;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(tr);
    endtask
endclass 