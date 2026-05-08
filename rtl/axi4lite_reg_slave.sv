module axi4lite_reg_slave #(
    parameter ADDR_WIDTH = 4,
    parameter DATA_WIDTH = 32,
    parameter NUM_REGS   = 4
)(
    input  logic                      ACLK,
    input  logic                      ARESETn,

    input  logic [ADDR_WIDTH-1:0]     AWADDR,
    input  logic                      AWVALID,
    output logic                      AWREADY,

    input  logic [DATA_WIDTH-1:0]     WDATA,
    input  logic [(DATA_WIDTH/8)-1:0] WSTRB,
    input  logic                      WVALID,
    output logic                      WREADY,

    output logic [1:0]                BRESP,
    output logic                      BVALID,
    input  logic                      BREADY,

    input  logic [ADDR_WIDTH-1:0]     ARADDR,
    input  logic                      ARVALID,
    output logic                      ARREADY,

    output logic [DATA_WIDTH-1:0]     RDATA,
    output logic [1:0]                RRESP,
    output logic                      RVALID,
    input  logic                      RREADY
);

    localparam STRB_WIDTH  = DATA_WIDTH / 8;
    localparam BYTE_OFFSET = $clog2(STRB_WIDTH);
    localparam REG_BITS    = (NUM_REGS > 1) ? $clog2(NUM_REGS) : 1;

    logic [DATA_WIDTH-1:0] reg_file [0:NUM_REGS-1];

    logic                  aw_done;
    logic                  w_done;
    logic [ADDR_WIDTH-1:0] aw_addr_latched;
    logic [DATA_WIDTH-1:0] w_data_latched;
    logic [STRB_WIDTH-1:0] w_strb_latched;

    logic aw_fire, w_fire;
    logic write_commit;

    assign aw_fire      = AWVALID && AWREADY;
    assign w_fire       = WVALID  && WREADY;
    assign write_commit = (aw_done || aw_fire) && (w_done || w_fire) && !BVALID;

    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn)
            AWREADY <= 1'b1;
        else if (aw_fire)
            AWREADY <= 1'b0;
        else if (BVALID && BREADY)
            AWREADY <= 1'b1;
    end

    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn)
            WREADY <= 1'b1;
        else if (w_fire)
            WREADY <= 1'b0;
        else if (BVALID && BREADY)
            WREADY <= 1'b1;
    end

    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            aw_done         <= 1'b0;
            aw_addr_latched <= '0;
        end
        else if (aw_fire) begin
            aw_done         <= 1'b1;
            aw_addr_latched <= AWADDR;
        end
        else if (BVALID && BREADY) begin
            aw_done <= 1'b0;
        end
    end

    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            w_done         <= 1'b0;
            w_data_latched <= '0;
            w_strb_latched <= '0;
        end
        else if (w_fire) begin
            w_done         <= 1'b1;
            w_data_latched <= WDATA;
            w_strb_latched <= WSTRB;
        end
        else if (BVALID && BREADY) begin
            w_done <= 1'b0;
        end
    end

    always_ff @(posedge ACLK or negedge ARESETn) begin
        integer i, idx;
        logic [ADDR_WIDTH-1:0] addr;
        logic [DATA_WIDTH-1:0] data;
        logic [STRB_WIDTH-1:0] strb;
        logic valid_addr;

        if (!ARESETn) begin
            BVALID <= 1'b0;
            BRESP  <= 2'b00;
            for (i = 0; i < NUM_REGS; i = i + 1)
                reg_file[i] <= '0;
        end
        else begin
            if (BVALID && BREADY)
                BVALID <= 1'b0;

            if (write_commit) begin
                addr = aw_fire ? AWADDR : aw_addr_latched;
                data = w_fire  ? WDATA  : w_data_latched;
                strb = w_fire  ? WSTRB  : w_strb_latched;

                idx = addr >> BYTE_OFFSET;

                valid_addr = (addr[BYTE_OFFSET-1:0] == '0) && (idx < NUM_REGS);

                if (valid_addr) begin
                    for (i = 0; i < STRB_WIDTH; i = i + 1) begin
                        if (strb[i])
                            reg_file[idx][8*i +: 8] <= data[8*i +: 8];
                    end
                    BRESP <= 2'b00;
                end
                else begin
                    BRESP <= 2'b10;
                end

                BVALID <= 1'b1;
            end
        end
    end

    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn)
            ARREADY <= 1'b1;
        else if (ARVALID && ARREADY)
            ARREADY <= 1'b0;
        else if (RVALID && RREADY)
            ARREADY <= 1'b1;
    end

    always_ff @(posedge ACLK or negedge ARESETn) begin
        integer idx;
        logic valid_addr;

        if (!ARESETn) begin
            RVALID <= 1'b0;
            RRESP  <= 2'b00;
            RDATA  <= '0;
        end
        else begin
            if (RVALID && RREADY)
                RVALID <= 1'b0;

            if (ARVALID && ARREADY) begin
                idx = ARADDR >> BYTE_OFFSET;
                valid_addr = (ARADDR[BYTE_OFFSET-1:0] == '0) && (idx < NUM_REGS);

                RVALID <= 1'b1;

                if (valid_addr) begin
                    RDATA <= reg_file[idx];
                    RRESP <= 2'b00;
                end
                else begin
                    RDATA <= '0;
                    RRESP <= 2'b10;
                end
            end
        end
    end

endmodule
