`timescale 1ns/1ps
module sync_r2w #(
    parameter ADDR_WIDTH = 4
)(
    input wire wclk,
    input wire wrst_n,
    input wire [ADDR_WIDTH:0] rptr,
    (* ASYNC_REG = "TRUE" *)
    output reg [ADDR_WIDTH:0] wq2_rptr
);

    // TODO 1: Declare first-stage register
    (* ASYNC_REG = "TRUE" *)
    reg [ADDR_WIDTH:0] wq1_rptr;

    // TODO 2: Implement 2-FF synchronizer
    //         with active-low asynchronous reset
    always@(posedge wclk or negedge wrst_n)begin
        if(!wrst_n) begin
            wq1_rptr<={(ADDR_WIDTH+1){1'b0}};
            wq2_rptr<={(ADDR_WIDTH+1){1'b0}};
        end
        else begin
            wq1_rptr<=rptr;
            wq2_rptr<=wq1_rptr;
        end
    end

endmodule
