`timescale 1ns/1ps

module fifo_tb();

    parameter DSIZE = 8; 
    parameter ASIZE = 3;
    parameter WCLK_PERIOD = 10; 
    parameter RCLK_PERIOD = 25;

    logic [DSIZE-1:0] rdata;
    logic             wfull;
    logic             rempty;
    logic [DSIZE-1:0] wdata;
    logic             winc, wclk, wrst_n;
    logic             rinc, rclk, rrst_n;

    fifo #(DSIZE, ASIZE) DUT (
        .rdata(rdata),
        .wfull(wfull),
        .rempty(rempty),
        .wdata(wdata),
        .winc(winc),
        .wclk(wclk),
        .wrst_n(wrst_n),
        .rinc(rinc),
        .rclk(rclk),
        .rrst_n(rrst_n)
    );
  
    initial begin
        fork
            forever begin
                #(WCLK_PERIOD / 2.0) wclk = ~wclk;
            end

            forever begin
                #(RCLK_PERIOD / 2.0) rclk = ~rclk;
            end
        join_none
    end
    
    task apply_reset ();
        wrst_n = 0;
        rrst_n = 0;
        #10;
        wrst_n = 1;
        rrst_n = 1;
    endtask
    
    task initialize_DUT ();
        winc = 0;
        wclk = 0;
        wrst_n = 0;
        rinc = 0;
        rclk = 0;
        rrst_n = 0;
    endtask
    
    task wr_task (
        input logic [DSIZE - 1:0] data
    );
        @(negedge wclk);
        winc = 1;
        wdata = data;
        @(negedge wclk);
        winc = 0;
    endtask
    
    task rd_task ();
        @(negedge rclk);
        rinc = 1;
        @(negedge rclk);
        rinc = 0;
    endtask
    
    initial begin 
        initialize_DUT();     
        apply_reset();
        repeat(8) wr_task($random);
        repeat(8) rd_task();
        $stop;
    end
  
endmodule