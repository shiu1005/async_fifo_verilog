
`timescale 1ns/1ps

module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    // Write Domain Interface
    input wire wclk,
    input wire wrst_n,
    input wire winc,
    input wire [DATA_WIDTH-1:0] wdata,
    output wire wfull,

    // Read Domain Interface
    input wire rclk,
    input wire rrst_n,
    input wire rinc,
    output wire [DATA_WIDTH-1:0] rdata,
    output wire rempty
);

    // 1. Internal wires
    wire [ADDR_WIDTH:0] rptr;
    wire [ADDR_WIDTH:0] wptr;
    wire [ADDR_WIDTH:0] wq2_rptr;
    wire [ADDR_WIDTH:0] rq2_wptr;
    wire [ADDR_WIDTH-1:0] waddr;
    wire [ADDR_WIDTH-1:0] raddr;

    // NEW: Reset synchronization signals
    wire fifo_arst_n;
    wire wrst_n_sync;
    wire rrst_n_sync;

    // NEW: Safe read/write requests
    wire winc_safe;
    wire rinc_safe;


    // NEW: Common asynchronous reset
    assign fifo_arst_n = wrst_n & rrst_n;

    // NEW: Disable transactions during local reset
    assign winc_safe = winc & wrst_n_sync;
    assign rinc_safe = rinc & rrst_n_sync;


    // NEW: Write domain reset synchronizer
    reset_sync u_wreset_sync (
        .clk(wclk),
        .arst_n(fifo_arst_n),
        .srst_n(wrst_n_sync)
    );

    // NEW: Read domain reset synchronizer
    reset_sync u_rreset_sync (
        .clk(rclk),
        .arst_n(fifo_arst_n),
        .srst_n(rrst_n_sync)
    );


    // 2. Instantiate fifo_mem
    fifo_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_fifo_mem (
        .wclk(wclk),
        .wdata(wdata),
        .waddr(waddr),
        .winc(winc_safe),        // MODIFIED
        .rdata(rdata),
        .raddr(raddr),
        .wfull(wfull)
    );

    // 3. Instantiate sync_r2w
    sync_r2w #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_sync_r2w (
        .wclk(wclk),
        .wrst_n(wrst_n_sync),    // MODIFIED
        .rptr(rptr),
        .wq2_rptr(wq2_rptr)
    );

    // 4. Instantiate sync_w2r
    sync_w2r #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_sync_w2r (
        .rclk(rclk),
        .rrst_n(rrst_n_sync),    // MODIFIED
        .wptr(wptr),
        .rq2_wptr(rq2_wptr)
    );

    // 5. Instantiate rptr_empty
    rptr_empty #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_rptr_empty (
        .rclk(rclk),
        .rrst_n(rrst_n_sync),    // MODIFIED
        .rinc(rinc_safe),        // MODIFIED
        .rq2_wptr(rq2_wptr),
        .raddr(raddr),
        .rptr(rptr),
        .rempty(rempty)
    );

    // 6. Instantiate wptr_full
    wptr_full #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_wptr_full (
        .wclk(wclk),
        .wrst_n(wrst_n_sync),    // MODIFIED
        .winc(winc_safe),        // MODIFIED
        .wq2_rptr(wq2_rptr),
        .waddr(waddr),
        .wptr(wptr),
        .wfull(wfull)
    );

endmodule
