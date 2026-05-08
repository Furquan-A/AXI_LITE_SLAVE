class address_coverage_seq extends uvm_sequence #(axi_lite_txn);
    `uvm_object_utils(address_coverage_seq)

    function new(string name = "address_coverage_seq");
        super.new(name);
    endfunction

    task body();
        // All four valid registers
        do_write(4'h0, 32'h11111111, 4'hF);
        do_read(4'h0);
        do_write(4'h4, 32'h22222222, 4'hF);
        do_read(4'h4);
        do_write(4'h8, 32'h33333333, 4'hF);
        do_read(4'h8);
        do_write(4'hC, 32'h44444444, 4'hF);
        do_read(4'hC);

        // Invalid — unaligned addresses (SLVERR)
        do_write(4'h3, 32'hDEADBEEF, 4'hF);
        do_read(4'h3);
        do_write(4'h7, 32'hDEADBEEF, 4'hF);
        do_read(4'h7);
    endtask

    task do_write(bit [3:0] addr, bit [31:0] data, bit [3:0] wstrb);
        axi_lite_txn tr = axi_lite_txn::type_id::create("wr_tr");
        start_item(tr);
        tr.c_addr_align.constraint_mode(0);
        if (!tr.randomize() with {
            op    == AXI_LITE_WRITE;
            addr  == local::addr;
            data  == local::data;
            wstrb == local::wstrb;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(tr);
    endtask

    task do_read(bit [3:0] addr);
        axi_lite_txn tr = axi_lite_txn::type_id::create("rd_tr");
        start_item(tr);
        tr.c_addr_align.constraint_mode(0);
        if (!tr.randomize() with {
            op   == AXI_LITE_READ;
            addr == local::addr;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(tr);
    endtask

endclass
