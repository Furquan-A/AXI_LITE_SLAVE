class axi_lite_coverages extends uvm_subscriber #(axi_lite_txn);
    `uvm_component_utils(axi_lite_coverages)

    axi_lite_txn tr;

    covergroup cg_address_values with function sample(axi_lite_txn t);
        cp_addr: coverpoint t.addr {
            bins reg0    = {4'h0};
            bins reg1    = {4'h4};
            bins reg2    = {4'h8};
            bins reg3    = {4'hC};
            bins invalid = {[4'h1:4'h3], [4'h5:4'h7], [4'h9:4'hB], [4'hD:4'hF]};
        }
    endgroup

    covergroup cg_operation_type with function sample(axi_lite_txn t);
        cp_op_type: coverpoint t.op;
    endgroup

    covergroup cg_wstrb_pattern with function sample(axi_lite_txn t);
        cp_wstrb: coverpoint t.wstrb {
            bins full_strobe   = {4'hF};
            bins no_strobe     = {4'h0};
            bins single_byte[] = {4'h1, 4'h2, 4'h4, 4'h8};
            bins partial[]     = {4'h3, 4'h5, 4'h6, 4'h7, 4'h9, 4'hA, 4'hC};
        }
    endgroup

    covergroup cg_response_type with function sample(axi_lite_txn t);
        cp_resp_type: coverpoint t.resp {
            bins okay   = {AXI_OKAY};
            bins slverr = {AXI_SLVERR};
        }
    endgroup

    covergroup cg_cross_coverage with function sample(axi_lite_txn t);
        cp_addr: coverpoint t.addr {
            bins reg0 = {4'h0};
            bins reg1 = {4'h4};
            bins reg2 = {4'h8};
            bins reg3 = {4'hC};
        }
        cp_wstrb: coverpoint t.wstrb {
            bins full_strobe   = {4'hF};
            bins no_strobe     = {4'h0};
            bins single_byte[] = {4'h1, 4'h2, 4'h4, 4'h8};
        }
        cp_resp: coverpoint t.resp {
            bins okay   = {AXI_OKAY};
            bins slverr = {AXI_SLVERR};
        }
        cp_op: coverpoint t.op;
        addr_x_wstrb: cross cp_addr, cp_wstrb;
        addr_x_resp: cross cp_addr, cp_resp {
            ignore_bins impossible = binsof(cp_addr) intersect {4'h0, 4'h4, 4'h8, 4'hC} &&
                                     binsof(cp_resp) intersect {AXI_SLVERR};
        }
    endgroup

    function new(string name = "axi_lite_coverages", uvm_component parent = null);
        super.new(name, parent);
        cg_address_values  = new();
        cg_operation_type  = new();
        cg_wstrb_pattern   = new();
        cg_response_type   = new();
        cg_cross_coverage  = new();
    endfunction

    function void write(axi_lite_txn t);
        tr = t;
        cg_address_values.sample(tr);
        cg_operation_type.sample(tr);
        cg_wstrb_pattern.sample(tr);
        cg_response_type.sample(tr);
        cg_cross_coverage.sample(tr);
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV", $sformatf(
            "\n=========================================\n  FUNCTIONAL COVERAGE SUMMARY\n=========================================\n  Address Values : %.2f%%\n  Operation Type : %.2f%%\n  WSTRB Pattern  : %.2f%%\n  Response Type  : %.2f%%\n  Cross Coverage : %.2f%%\n=========================================",
            cg_address_values.get_coverage(),
            cg_operation_type.get_coverage(),
            cg_wstrb_pattern.get_coverage(),
            cg_response_type.get_coverage(),
            cg_cross_coverage.get_coverage()
        ), UVM_NONE)
        `uvm_info("COV", $sformatf("addr_x_wstrb coverage: %.2f%%", cg_cross_coverage.addr_x_wstrb.get_coverage()), UVM_NONE)
`uvm_info("COV", $sformatf("addr_x_resp coverage: %.2f%%", cg_cross_coverage.addr_x_resp.get_coverage()), UVM_NONE)
    endfunction
endclass