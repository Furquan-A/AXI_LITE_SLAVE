class single_write_seq extends uvm_sequence #(axi_lite_txn);
    `uvm_object_utils(single_write_seq)

    function new(string name = "single_write_seq");
        super.new(name);
    endfunction

    task body();
        axi_lite_txn wr_tr, rd_tr;

        // Write
        wr_tr = axi_lite_txn::type_id::create("wr_tr");
        start_item(wr_tr);
        if (!wr_tr.randomize() with {
            op    == AXI_LITE_WRITE;
            addr  == 4'h4;
            data  == 32'hAABBCCDD;
            wstrb == 4'hF;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(wr_tr);

        // Read back
        rd_tr = axi_lite_txn::type_id::create("rd_tr");
        start_item(rd_tr);
        if (!rd_tr.randomize() with {
            op   == AXI_LITE_READ;
            addr == 4'h4;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(rd_tr);
    endtask

endclass
