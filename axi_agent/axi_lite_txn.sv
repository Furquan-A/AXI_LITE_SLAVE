class axi_lite_txn extends uvm_sequence_item;

    rand axi_lite_op_e       op;
    rand bit [3:0]           addr;
    rand bit [31:0]          data;
    rand bit [3:0]           wstrb;
    rand axi_wr_order_e      wr_order;

    rand int unsigned        aw_delay;
    rand int unsigned        w_delay;
    rand int unsigned        ar_delay;
    rand int unsigned        rready_delay;
    rand int unsigned        bready_delay;

         bit [31:0]          rdata;
         axi_resp_e          resp;

    `uvm_object_utils_begin(axi_lite_txn)
        `uvm_field_enum(axi_lite_op_e,  op,           UVM_ALL_ON)
        `uvm_field_int (                addr,         UVM_ALL_ON)
        `uvm_field_int (                data,         UVM_ALL_ON)
        `uvm_field_int (                wstrb,        UVM_ALL_ON)
        `uvm_field_enum(axi_wr_order_e, wr_order,     UVM_ALL_ON)
        `uvm_field_int (                aw_delay,     UVM_ALL_ON)
        `uvm_field_int (                w_delay,      UVM_ALL_ON)
        `uvm_field_int (                ar_delay,     UVM_ALL_ON)
        `uvm_field_int (                rready_delay, UVM_ALL_ON)
        `uvm_field_int (                bready_delay, UVM_ALL_ON)
        `uvm_field_int (                rdata,        UVM_ALL_ON)
        `uvm_field_enum(axi_resp_e,     resp,         UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "axi_lite_txn");
        super.new(name);
    endfunction

    constraint c_addr_align {
        addr[1:0] == 2'b00;
    }

    constraint c_wstrb_default {
        soft wstrb == 4'hF;
    }

    constraint c_delays {
        aw_delay     inside {[0:5]};
        w_delay      inside {[0:5]};
        ar_delay     inside {[0:5]};
        rready_delay inside {[0:5]};
        bready_delay inside {[0:5]};
    }

    constraint c_wr_order_valid {
        (op == AXI_LITE_READ) -> wr_order == WR_AW_FIRST;
    }

    function string convert2string();
        return $sformatf("%s addr=0x%0h data=0x%08h wstrb=0x%0h resp=%s",
                         op.name(), addr, data, wstrb, resp.name());
    endfunction

endclass
