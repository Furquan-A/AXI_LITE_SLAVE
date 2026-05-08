class axi_lite_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(axi_lite_scoreboard)

    uvm_analysis_imp #(axi_lite_txn, axi_lite_scoreboard) imp;

    logic [31:0] reg_model [4];

    int unsigned pass_count;
    int unsigned fail_count;

    function new(string name = "axi_lite_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        imp = new("imp", this);
        foreach (reg_model[i])
            reg_model[i] = '0;
        pass_count = 0;
        fail_count = 0;
    endfunction

    function void write(axi_lite_txn tr);
        int idx;
        axi_resp_e exp_resp;
        logic [31:0] exp_data;
        logic valid_addr;

        idx        = tr.addr >> 2;
        valid_addr = (tr.addr[1:0] == 2'b00) && (idx >= 0) && (idx < 4);

        case (tr.op)
            AXI_LITE_WRITE: begin
                exp_resp = valid_addr ? AXI_OKAY : AXI_SLVERR;

                if (tr.resp !== exp_resp) begin
                    `uvm_error("AXI_SCB",
                        $sformatf("WRITE RESP MISMATCH addr=0x%0h exp_resp=%s got_resp=%s",
                                  tr.addr, exp_resp.name(), tr.resp.name()))
                    fail_count++;
                end
                else begin
                    `uvm_info("AXI_SCB",
                        $sformatf("WRITE RESP PASS addr=0x%0h resp=%s",
                                  tr.addr, tr.resp.name()), UVM_LOW)
                    pass_count++;
                end

                if (valid_addr && (tr.resp == AXI_OKAY)) begin
                    for (int i = 0; i < 4; i++) begin
                        if (tr.wstrb[i])
                            reg_model[idx][8*i +: 8] = tr.data[8*i +: 8];
                    end
                    `uvm_info("AXI_SCB",
                        $sformatf("MODEL UPDATE reg[%0d]=0x%08h", idx, reg_model[idx]),
                        UVM_HIGH)
                end
            end

            AXI_LITE_READ: begin
                exp_resp = valid_addr ? AXI_OKAY : AXI_SLVERR;
                exp_data = valid_addr ? reg_model[idx] : '0;

                if (tr.resp !== exp_resp) begin
                    `uvm_error("AXI_SCB",
                        $sformatf("READ RESP MISMATCH addr=0x%0h exp_resp=%s got_resp=%s",
                                  tr.addr, exp_resp.name(), tr.resp.name()))
                    fail_count++;
                end
                else if (tr.rdata !== exp_data) begin
                    `uvm_error("AXI_SCB",
                        $sformatf("READ DATA MISMATCH addr=0x%0h exp_data=0x%08h got_data=0x%08h",
                                  tr.addr, exp_data, tr.rdata))
                    fail_count++;
                end
                else begin
                    `uvm_info("AXI_SCB",
                        $sformatf("READ PASS addr=0x%0h data=0x%08h resp=%s",
                                  tr.addr, tr.rdata, tr.resp.name()), UVM_LOW)
                    pass_count++;
                end
            end

            default: begin
                `uvm_error("AXI_SCB", $sformatf("Unknown transaction op received"))
                fail_count++;
            end
        endcase
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("AXI_SCB",
            $sformatf("\n========================================\nSCOREBOARD SUMMARY: PASS=%0d FAIL=%0d\n========================================",
                      pass_count, fail_count),
            UVM_NONE)
    endfunction
	
	function void reset_model();
		foreach (reg_model[i])
			reg_model[i] = '0;
		`uvm_info("AXI_SCB", "Register model reset : all registers cleared to zero", UVM_LOW)
	endfunction
	

endclass
