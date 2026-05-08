class repeated_write_seq extends uvm_sequence#(axi_lite_txn);
	`uvm_object_utils(repeated_write_seq)
	
	function new(string name = "repeated_write_seq");
		super.new(name);
	endfunction 
	

	task body();
		// Overwrite reg[0] three times
		do_write(4'h0, 32'hAAAAAAAA, 4'hF);
		do_write(4'h0, 32'hBBBBBBBB, 4'hF);
		do_write(4'h0, 32'hCCCCCCCC, 4'hF);
		do_read(4'h0);  // expect 0xCCCCCCCC

		// Overwrite reg[1] three times
		do_write(4'h4, 32'h11111111, 4'hF);
		do_write(4'h4, 32'h22222222, 4'hF);
		do_write(4'h4, 32'h33333333, 4'hF);
		do_read(4'h4);  // expect 0x33333333
	endtask 
	
	task do_write(bit [3:0] addr, bit [31:0] data, bit [3:0]wstrb);
		axi_lite_txn tr = axi_lite_txn::type_id::create("tr");
		start_item(tr);
		if(!tr.randomize() with {
			op == AXI_LITE_WRITE;
			addr == local::addr;
			data == local::data;
			wstrb == local::wstrb;
		})
			`uvm_fatal("SEQ","Randomization Failed")
		finish_item(tr);
	endtask
	
	task do_read(bit [3:0] addr);
        axi_lite_txn tr = axi_lite_txn::type_id::create("rd_tr");
        start_item(tr);
        if (!tr.randomize() with {
            op   == AXI_LITE_READ;
            addr == local::addr;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(tr);
    endtask
endclass 