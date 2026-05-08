class read_all_seq extends uvm_sequence #(axi_lite_txn);
    `uvm_object_utils(read_all_seq)

    function new(string name = "read_all_seq");
        super.new(name);
    endfunction

    task body();
        do_read(4'h0);
        do_read(4'h4);
        do_read(4'h8);
        do_read(4'hC);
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