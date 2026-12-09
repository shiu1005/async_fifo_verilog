`timescale 1ns/1ps
module rptr_empty #(
    parameter ADDR_WIDTH = 4
)(
    input wire rclk,
    input wire rrst_n,
    input wire rinc,
    input wire [ADDR_WIDTH:0] rq2_wptr,

    output wire [ADDR_WIDTH-1:0] raddr,
    output reg  [ADDR_WIDTH:0] rptr,
    output reg  rempty
);

    // TODO 1: Declare internal signals
    reg  [ADDR_WIDTH:0] rbin;
    wire [ADDR_WIDTH:0] rbin_next;
    wire [ADDR_WIDTH:0] rgray_next;
    wire rempty_next;

    // TODO 2: Calculate next binary pointer
    // TODO 3: Binary-to-Gray conversion
    // TODO 4: Empty detection 
    assign rbin_next   = rbin + (rinc && (!rempty));
    assign rgray_next  = rbin_next ^ (rbin_next>>1);
    assign rempty_next = rq2_wptr == rgray_next;

    // TODO 5: Update binary and Gray pointer registers and empty flag
    // 電路在 Clock Edge 到達之前，就已經知道：
    // 如果這次讀取成功，FIFO 將會變空。
    // 但是目前 rempty 仍然是 0，因為最後一筆資料 C 還沒有被正式取走。
    always@(posedge rclk or negedge rrst_n) begin
        if(!rrst_n) begin
            rbin   <= {(ADDR_WIDTH+1){1'b0}};
            rptr  <= {(ADDR_WIDTH+1){1'b0}};
            rempty <= 1'b1;
        end
        else begin
            rbin   <= rbin_next;
            rptr  <= rgray_next;
            rempty <= rempty_next;
        end
    end
    // TODO 6: Generate memory read address
    assign raddr = rbin[ADDR_WIDTH-1:0];

endmodule
