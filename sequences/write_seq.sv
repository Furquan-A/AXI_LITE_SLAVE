class write_seq extends uvm_sequence #(axi_lite_txn);
    `uvm_object_utils(write_seq)

    function new(string name = "write_seq");
        super.new(name);
    endfunction

    task body();
        do_write(4'h0, 32'h11111111, 4'hF);
        do_write(4'h0, 32'h22222222, 4'hF);
        do_write(4'h0, 32'h33333333, 4'hF);
    endtask

    task do_write(bit [3:0] addr, bit [31:0] data, bit [3:0] wstrb);
        axi_lite_txn tr = axi_lite_txn::type_id::create("wr_tr");
        start_item(tr);
        if (!tr.randomize() with {
            op       == AXI_LITE_WRITE;
            addr     == local::addr;
            data     == local::data;
            wstrb    == local::wstrb;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(tr);
    endtask
endclass 