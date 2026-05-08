class wstrb_coverage_seq extends uvm_sequence #(axi_lite_txn);
    `uvm_object_utils(wstrb_coverage_seq)

    function new(string name = "wstrb_coverage_seq");
        super.new(name);
    endfunction

    task body();
        // Full and zero
        do_write(4'h0, 32'hAABBCCDD, 4'hF);
        do_read(4'h0);
        do_write(4'h0, 32'h55555555, 4'h0);
        do_read(4'h0);
    
        // All single byte patterns
        do_write(4'h0, 32'h11111111, 4'h1);
        do_read(4'h0);
        do_write(4'h0, 32'h22222222, 4'h2);
        do_read(4'h0);
        do_write(4'h0, 32'h33333333, 4'h4);
        do_read(4'h0);
        do_write(4'h0, 32'h44444444, 4'h8);
        do_read(4'h0);
    
        // All partial patterns
        do_write(4'h0, 32'h55555555, 4'h3);
        do_read(4'h0);
        do_write(4'h0, 32'h66666666, 4'h5);
        do_read(4'h0);
        do_write(4'h0, 32'h77777777, 4'h6);
        do_read(4'h0);
        do_write(4'h0, 32'h88888888, 4'h7);
        do_read(4'h0);
        do_write(4'h0, 32'h99999999, 4'h9);
        do_read(4'h0);
        do_write(4'h0, 32'hAAAAAAAA, 4'hA);
        do_read(4'h0);
        do_write(4'h0, 32'hBBBBBBBB, 4'hC);
        do_read(4'h0);
        
        // FIll remaining Cross Bins 
        do_write(4'h8, 32'h11111111, 4'hF);
        do_read(4'h8);
        do_write(4'hC, 32'h22222222, 4'hF);
        do_read(4'hC);
        do_write(4'h8, 32'h33333333, 4'h0);
        do_read(4'h8);
        do_write(4'hC, 32'h44444444, 4'h0);
        do_read(4'hC);
        do_write(4'h0, 32'h55555555, 4'h0);
        do_read(4'h0);
        do_write(4'h4, 32'h66666666, 4'hF);
        do_read(4'h4);
        
        // Fill all addr × single_byte cross bins
        // reg[0] with all single bytes
        do_write(4'h0, 32'h11111111, 4'h1);
        do_write(4'h0, 32'h22222222, 4'h2);
        do_write(4'h0, 32'h33333333, 4'h4);
        do_write(4'h0, 32'h44444444, 4'h8);
    
        // reg[1] with all single bytes
        do_write(4'h4, 32'h11111111, 4'h1);
        do_write(4'h4, 32'h22222222, 4'h2);
        do_write(4'h4, 32'h33333333, 4'h4);
        do_write(4'h4, 32'h44444444, 4'h8);
    
        // reg[2] with all single bytes
        do_write(4'h8, 32'h11111111, 4'h1);
        do_write(4'h8, 32'h22222222, 4'h2);
        do_write(4'h8, 32'h33333333, 4'h4);
        do_write(4'h8, 32'h44444444, 4'h8);
    
        // reg[3] with all single bytes
        do_write(4'hC, 32'h11111111, 4'h1);
        do_write(4'hC, 32'h22222222, 4'h2);
        do_write(4'hC, 32'h33333333, 4'h4);
        do_write(4'hC, 32'h44444444, 4'h8);
    
        // All registers with no_strobe and full_strobe
        do_write(4'h0, 32'hFFFFFFFF, 4'hF);
        do_write(4'h0, 32'hFFFFFFFF, 4'h0);
        do_write(4'h4, 32'hFFFFFFFF, 4'hF);
        do_write(4'h4, 32'hFFFFFFFF, 4'h0);
        do_write(4'h8, 32'hFFFFFFFF, 4'hF);
        do_write(4'h8, 32'hFFFFFFFF, 4'h0);
        do_write(4'hC, 32'hFFFFFFFF, 4'hF);
        do_write(4'hC, 32'hFFFFFFFF, 4'h0);
    endtask

    task do_write(bit [3:0] addr, bit [31:0] data, bit [3:0] wstrb);
        axi_lite_txn tr = axi_lite_txn::type_id::create("wr_tr");
        start_item(tr);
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
        if (!tr.randomize() with {
            op   == AXI_LITE_READ;
            addr == local::addr;
        })
            `uvm_fatal("SEQ", "Randomization failed")
        finish_item(tr);
    endtask

endclass
