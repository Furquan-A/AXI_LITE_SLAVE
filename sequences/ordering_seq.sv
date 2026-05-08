class ordering_seq extends uvm_sequence #(axi_lite_txn);
    `uvm_object_utils(ordering_seq)

    function new(string name = "ordering_seq");
        super.new(name);
    endfunction

    task body();
        do_write(WR_AW_FIRST,   4'h0, 32'h11111111, 4'hF);
        do_read(4'h0);
        do_write(WR_W_FIRST,    4'h0, 32'h22222222, 4'hF);
        do_read(4'h0);
        do_write(WR_SAME_CYCLE, 4'h0, 32'h33333333, 4'hF);
        do_read(4'h0);
    endtask

    task do_write(axi_wr_order_e wr_order, bit [3:0] addr, bit [31:0] data, bit [3:0] wstrb);
        axi_lite_txn tr = axi_lite_txn::type_id::create("wr_tr");
        start_item(tr);
        if (!tr.randomize() with {
            op       == AXI_LITE_WRITE;
            wr_order == local::wr_order;
            addr     == local::addr;
            data     == local::data;
            wstrb    == local::wstrb;
        })
            `uvm_fatal("SEQ", "Randomization failed")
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
