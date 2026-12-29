`timescale 1ns/1ps

module apbslavedirectedtb;

    // Clock and reset signals
    logic pclk;
    logic presetn;

    // APB interface signals
    logic psel;
    logic penable;
    logic pwrite;
    logic [7:0] paddr;
    logic [31:0] pwdata;
    logic [31:0] prdata;
    logic pready;
    logic pslverr;

    // input
    logic [31:0] write_data;

    // output

    logic [31:0] read_data;

    // simulated peripheral signals
    logic hw_busy;
    logic [3:0] hw_code;
    logic hw_done; 
    logic [15:0] tresh;
    logic [2:0] mode;
    logic en;
    logic start;
    logic err;

    // Instantiate the APB slave module
    apb_csr_top #(
        .NUM_WAIT_STATES(1)
    ) dut (
        // APB interface
        .pclk(pclk),
        .presetn(presetn),
        .psel(psel),
        .penable(penable),
        .pwrite(pwrite),
        .paddr(paddr),
        .pwdata(pwdata),
        .prdata(prdata),
        .pready(pready),
        .pslverr(pslverr),

        // simulated peripheral signals
        .hw_busy(hw_busy), 
        .hw_code(hw_code), 
        .hw_done(hw_done), 
        .tresh(tresh), 
        .mode(mode), 
        .en(en),    
        .start(start)  
    );

    always #5 pclk = ~pclk; // Clock generation
    
    // write task
    task automatic apb_write(input logic [7:0] addr, input logic [31:0] data,
                            output logic err);
        @(posedge pclk);              // SETUP
        psel <= 1; penable <= 0; pwrite <= 1;
        paddr <= addr; pwdata <= data;
        @(posedge pclk);              // ACCESS
        penable <= 1;
        do @(posedge pclk); while (!pready);
        err = pslverr;
        psel <= 0; penable <= 0;
    endtask


        //read task
    task automatic apb_read(input logic [7:0] addr, output logic [31:0] data,
                            output logic err);
        @(posedge pclk);
        psel <= 1; penable <= 0; pwrite <= 0;
        paddr <= addr;
        @(posedge pclk);
        penable <= 1;
        do @(posedge pclk); while (!pready);
        data = prdata;
        err  = pslverr;
        psel <= 0; penable <= 0;
    endtask


    initial begin
        pclk = 1;
        presetn = 0;
        psel = 0;
        penable = 0;
        pwrite = 0;
        paddr = 0;
        pwdata = 0;
        hw_busy = 0;
        hw_code = 0;
        hw_done = 0;
        #20 presetn = 1; // Release reset after 20 time units   

        // write to CTRL register
        apb_write(8'h00, 32'h00010001, err); // en=1, tresh=1, mode=0
            #10;
        // read back CTRL register
        apb_read(8'h00, read_data, err);
        if (read_data !== 32'h00010001) $display("Error: CTRL register readback mismatch");

        // hardware writes status register
        hw_busy = 1;
        hw_code = 4'hA;
        #10;
        // read back STATUS register
        apb_read(8'h04, read_data, err);
        if (read_data !== 32'h000000A1) $display("Error: STATUS register readback mismatch");
         
         #10;

        // test reset values

        //set to 0 because they are inputs and wouldnt be affected by reset
        hw_busy = 0;
        hw_code = 0;

        presetn = 0;
        #10 presetn = 1;
        apb_read(8'h00, read_data, err);
        if (read_data !== 32'h00000000) $display("Error: CTRL register reset value mismatch");
        #10;
        apb_read(8'h04, read_data, err);
        if (read_data !== 32'h00000000) $display("Error: STATUS register reset value mismatch");
        #10;
        apb_read(8'h08, read_data, err);
        if (read_data !== 32'h00000000) $display("Error: IFLAG register reset value mismatch");
        #10;
        apb_read(8'h0C, read_data, err);
        if (read_data !== 32'h00000000) $display("Error: START register reset value mismatch");

        // test write one clear bit
        
        // write with just one pulse
        @(negedge pclk) hw_done = 1;
        @(negedge pclk) hw_done = 0;
        #10;
        apb_read(8'h08, read_data, err);
        if (read_data !== 32'h00000001) $display("Error: IFLAG register readback mismatch after hw_done");
        apb_write(8'h08, 32'h00000001, err); // clear done bit
        #10;
        apb_read(8'h08, read_data, err);
        if (read_data !== 32'h00000000) $display("Error: IFLAG register readback mismatch after clearing done bit");

        #10;
        // start bit test
        apb_write(8'h0C, 32'h00000001, err);
        @(negedge pclk);
        if (start !== 1'b1) $display("Error: START no se activo");
        @(negedge pclk);
        if (start !== 1'b0) $display("Error: START duro mas de un ciclo");

        #10;
        // test invalid address
        apb_write(8'h10, 32'hDEADBEEF, err);
        if (!err) $display("Error: Invalid address write did not set error flag");
        #10;
        apb_read(8'h10, read_data, err);
        if (!err) $display("Error: Invalid address read did not set error flag");
       
       $display("End of test"); $finish;
    end




endmodule
