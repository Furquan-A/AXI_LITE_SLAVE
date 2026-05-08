class back_to_back_sequence extends uvm_sequence #(axi_lite_txn);
    `uvm_object_utils(back_to_back_sequence)

    function new(string name = "back_to_back_sequence");
        super.new(name);
    endfunction

    task body();
        do_write(4'h0, 32'hAABBCCDD, 4'hF);
        do_read(4'h0);
        do_write(4'h4, 32'h12345678, 4'hF);
        do_read(4'h4);
        do_write(4'h8, 32'h12341234, 4'hF);
        do_read(4'h8);
        do_write(4'hC, 32'hABCDABCD, 4'hF);
        do_read(4'hC);
    endtask

    task do_write(bit [3:0] addr, bit [31:0] data, bit [3:0] wstrb);
        axi_lite_txn tr = axi_lite_txn::type_id::create("wr_tr");
        start_item(tr);
        if (!tr.randomize() with {
            op           == AXI_LITE_WRITE;
            addr         == local::addr;
            data         == local::data;
            wstrb        == local::wstrb;
            aw_delay     == 0;
            w_delay      == 0;
            bready_delay == 0;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(tr);
    endtask

    task do_read(bit [3:0] addr);
        axi_lite_txn tr = axi_lite_txn::type_id::create("rd_tr");
        start_item(tr);
        if (!tr.randomize() with {
            op           == AXI_LITE_READ;
            addr         == local::addr;
            ar_delay     == 0;
            rready_delay == 0;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(tr);
    endtask

endclass
