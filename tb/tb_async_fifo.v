`timescale 1ns/1ps

module tb_async_fifo;
    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;

    // TODO 1: Declare testbench signals
    // Write Domain
    reg wclk;
    reg wrst_n;
    reg winc;
    reg [DATA_WIDTH-1:0] wdata;
    wire wfull;

    // Read Domain
    reg rclk;
    reg rrst_n;
    reg rinc;
    wire [DATA_WIDTH-1:0] rdata;
    wire rempty;

    // TODO 2: Instantiate the DUT
    // Module name: async_fifo
    // Instance name: u_dut
    async_fifo # (
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_dut (
        .wclk(wclk),
        .wrst_n(wrst_n),
        .winc(winc),
        .wdata(wdata),
        .wfull(wfull),

        .rclk(rclk),
        .rrst_n(rrst_n),
        .rinc(rinc),
        .rdata(rdata),
        .rempty(rempty)
    );


// TODO 3: Clock initialization and generation
// wclk = 100 MHz
// rclk = 71.43 MHz
initial wclk=1'b0;
always #5 wclk = ~wclk;

initial rclk=1'b0;
always #7 rclk = ~rclk;

// TODO 4: Write reset generation
// Release reset after 3 falling edges of wclk
initial begin
    wrst_n = 1'b0;
    @(posedge wclk);
    repeat(3) @(negedge wclk);
    wrst_n = 1'b1;
end

// TODO 5: Read reset generation
// Release reset after 3 falling edges of rclk
initial begin
    rrst_n = 1'b0;
    @(posedge rclk);
    repeat(3) @(negedge rclk);
    rrst_n = 1'b1;
end


// TODO 6: Initialize stimulus signals
initial begin
    winc = 1'b0;
    rinc = 1'b0;
    wdata = {DATA_WIDTH{1'b0}};

    // TODO 7: Wait for both resets to be released
    // Wait for both local reset synchronizers to finish.
    wait (u_dut.wrst_n_sync && u_dut.rrst_n_sync);

    // TODO 8: Write three data
    // Write A1
    @(negedge wclk);
    winc = 1'b1;
    wdata = 8'ha1;

    // Write B2
    @(negedge wclk);
    wdata = 8'hb2;

    // Write C3
    @(negedge wclk);
    wdata = 8'hc3;

    // Stop writing
    @(negedge wclk);
    winc = 1'b0;
    wdata = {DATA_WIDTH{1'b0}};

    // TODO 9: Wait until FIFO is not empty
    wait (!rempty);

    // TODO 10: Read three data
    // Enable read at falling edge
    @(negedge rclk);
    rinc = 1'b1;

    // Read and display data at rising edges
    // Hint: repeat (3) begin ... end
    repeat(3) begin
        @(posedge rclk);
        if (u_dut.rinc_safe && !rempty)
            $display("Time = %0t, Data = %h", $time, rdata);
        else
             $display("ERROR: Invalid read");
    end

    // Disable read at falling edge
    @(negedge rclk);
    rinc = 1'b0;

    // TODO 11: Finish simulation
    #30;
    if (rempty)
        $display("FIFO is empty");
    else
        $display("ERROR: Incorrect FIFO status");
    $finish;
end

// Simulation timeout (watchdog)
initial begin
    #1000; // Allow extra reset synchronization latency
    $display("ERROR: Simulation timeout");
    $finish;
end

 // Waveform dump
initial begin
    $dumpfile("async_fifo.vcd");
    $dumpvars(0, tb_async_fifo);
end

endmodule
