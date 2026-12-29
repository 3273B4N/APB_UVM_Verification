`include "apb_slave.sv"
`include "CsrRegisterBank.sv"
module apb_csr_top #(
    parameter int NUM_WAIT_STATES = 0
) (
    input  logic        pclk, presetn,
    input  logic        psel, penable, pwrite,
    input  logic [7:0]  paddr,
    input  logic [31:0] pwdata,
    output logic [31:0] prdata,
    output logic        pready, pslverr,

    input  logic        hw_busy,
    input  logic [3:0]  hw_code,
    input  logic        hw_done,
    output logic [15:0] tresh,
    output logic [2:0]  mode,
    output logic        en,
    output logic        start
);
    logic        wr_en;
    logic [7:0]  addr;
    logic [31:0] wdata, rdata;

    apb_slave #(
        .ADDR_W          (8),
        .NUM_REGS        (4),
        .NUM_WAIT_STATES (NUM_WAIT_STATES)
    ) u_apb (
        .pclk         (pclk),
        .presetn      (presetn),
        .psel         (psel),
        .penable      (penable),
        .pwrite       (pwrite),
        .paddr        (paddr),
        .pwdata       (pwdata),
        .prdata       (prdata),
        .pready       (pready),
        .pslverr      (pslverr),
        .wr_en        (wr_en),
        .addr         (addr),
        .wdata        (wdata),
        .rdata        (rdata)
    );

    CsrRegisterBank u_regs (
        .clk          (pclk),
        .rst_n        (presetn),
        .addr         (addr),
        .wdata        (wdata),
        .write_enable (wr_en),
        .rdata        (rdata),
        .hw_busy      (hw_busy),
        .hw_code      (hw_code),
        .hw_done      (hw_done),
        .tresh        (tresh),
        .mode         (mode),
        .en           (en),
        .start        (start)
    );
endmodule