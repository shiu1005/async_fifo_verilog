`timescale 1ns/1ps
module fifo_mem #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    input wire wclk,
    input wire winc,
    input wire wfull,

    input wire [DATA_WIDTH-1:0] wdata,
    input wire [ADDR_WIDTH-1:0] waddr,
    input wire [ADDR_WIDTH-1:0] raddr,

    output wire [DATA_WIDTH-1:0] rdata
);

    // TODO 1: Define FIFO depth
    localparam FIFO_DEPTH = 2**ADDR_WIDTH;

    // TODO 2: Declare FIFO memory
    reg [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

    // TODO 3: Synchronous write operation
    always@(posedge wclk) begin
        if (winc && !wfull)
            mem[waddr] <= wdata;
    end

    // TODO 4: Asynchronous read operation
    assign rdata = mem[raddr];

endmodule
