// reusable APB slave interface
module apb_slave #(
    parameter int ADDR_W          = 8,
    parameter int NUM_REGS        = 4,
    parameter int NUM_WAIT_STATES = 0
) (
    input  logic              pclk, presetn,
    input  logic              psel, penable, pwrite,
    input  logic [ADDR_W-1:0] paddr,
    input  logic [31:0]       pwdata,
    output logic [31:0]       prdata,
    output logic              pready, pslverr,

    // bus to any bank
    output logic              wr_en,
    output logic [ADDR_W-1:0] addr,
    output logic [31:0]       wdata,
    input  logic [31:0]       rdata
);
    localparam int CNT_W = $clog2(NUM_WAIT_STATES + 2);

    logic [CNT_W-1:0] wait_cnt;

    wire access   = psel && penable;
    wire bad_addr = (paddr[1:0] != 2'b00) || (paddr[ADDR_W-1:2] >= NUM_REGS);

    // counts the wait cicles in the access phase
    always_ff @(posedge pclk or negedge presetn) begin
        if (!presetn)               wait_cnt <= '0;
        else if (access && !pready) wait_cnt <= wait_cnt + 1'b1;
        else                        wait_cnt <= '0;
    end

    assign pready  = (wait_cnt == CNT_W'(NUM_WAIT_STATES));
    assign pslverr = access && pready && bad_addr;

    assign wr_en  = access && pready && pwrite && !bad_addr;
    assign addr   = paddr;
    assign wdata  = pwdata;
    assign prdata = rdata;
endmodule