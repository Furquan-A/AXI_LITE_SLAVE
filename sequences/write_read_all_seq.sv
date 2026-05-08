class write_read_all_seq extends uvm_sequence#(axi_lite_txn);
	`uvm_object_utils(write_read_all_seq)
	
	function new(string name = "write_read_all_seq");
		super.new(name);
	endfunction 
	
	task body();
		do_write(4'h0,32'hAABBCCDD,4'hF);
		do_write(4'h4,32'hBBBBBBBB,4'hF);
		do_write(4'h8,32'hCCCCCCCC,4'hF);
		do_write(4'hC,32'hDDDDDDDD,4'hF);
		
		do_read(4'h8);
		do_read(4'h0);
		do_read(4'hC);
		do_read(4'h4);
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
		