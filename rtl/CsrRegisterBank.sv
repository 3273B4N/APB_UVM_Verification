module CsrRegisterBank (
    input logic clk,
    input logic rst_n,
    input logic [7:0] addr,
    input logic [31:0] wdata,
    input logic write_enable,
    output logic [31:0] rdata,

    // from hardware
    input logic hw_busy,
    input logic [3:0] hw_code,
    input logic hw_done,

    // to hardware
    output logic [31:16] tresh,
    output logic [2:0] mode,
    output logic en,
    output logic start

);
    // parameters for register addresses
    localparam logic [7:0] CTRL_ADDR   = 8'h00;
    localparam logic [7:0] STATUS_ADDR = 8'h04;
    localparam logic [7:0] IFLAG_ADDR  = 8'h08;
    localparam logic [7:0] START_ADDR    = 8'h0C;

    // internal wire for w1c register
    logic done;

    // Write operation
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            en <= 1'b0;
            tresh <= 16'b0;
            mode <= 3'b0;
            start <= 1'b0;
        end else begin
                    start <= 1'b0; // Clear start signal after write
            if (write_enable) begin
            case (addr)
                CTRL_ADDR: begin
                    en <= wdata[0];
                    tresh <= wdata[31:16];
                    mode <= wdata[3:1];
                    done <= 1'b0; 
                end

                IFLAG_ADDR: begin
                       if(wdata[0]) done <= 1'b0; // write one clear bit

                end
                START_ADDR: begin
                    start <= wdata[0]; 
                end

                default: begin
                    // Do nothing for invalid addresses
                end
            endcase
        end
            if (hw_done) done <= 1'b1; 

        end

    end

    // Read operation
    always_comb begin
        case (addr)
            CTRL_ADDR:  rdata = {tresh, 12'b0, mode, en};
            STATUS_ADDR: rdata = {24'b0, hw_code, 3'b0, hw_busy};
            IFLAG_ADDR: rdata = {31'b0, done};
            default: rdata = 32'b0; // Return 0 for invalid addresses
        endcase
    end
endmodule