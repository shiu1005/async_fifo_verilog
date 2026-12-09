
`timescale 1ns/1ps

module tb_async_fifo_reset;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;

    // ========================================
    // 1. Signal Declaration
    // ========================================

    reg wclk;
    reg wrst_n;
    reg winc;
    reg [DATA_WIDTH-1:0] wdata;
    wire wfull;

    reg rclk;
    reg rrst_n;
    reg rinc;
    wire [DATA_WIDTH-1:0] rdata;
    wire rempty;


    // ========================================
    // 2. DUT Instantiation
    // ========================================

    async_fifo #(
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


    // ========================================
    // 3. Clock Generation
    // ========================================

    // Write clock: 10 ns period
    initial wclk = 1'b0;
    always #5 wclk = ~wclk;

    // Read clock: 14 ns period
    initial rclk = 1'b0;
    always #7 rclk = ~rclk;


    // ========================================
    // 4. Task: Check Reset Assertion
    // ========================================

    task check_reset_assertion;
        begin
            // Allow asynchronous reset updates
            #0.1;

            // Both clock domains must enter reset
            if (u_dut.wrst_n_sync !== 1'b0)
                $fatal(1, "FAIL: Write reset assertion");

            if (u_dut.rrst_n_sync !== 1'b0)
                $fatal(1, "FAIL: Read reset assertion");

            // Check pointer initialization
            if (u_dut.wptr !== 0 ||
                u_dut.rptr !== 0)
                $fatal(1, "FAIL: Pointer reset");

            // Check FIFO status
            if (wfull !== 1'b0 ||
                rempty !== 1'b1)
                $fatal(1, "FAIL: FIFO reset status");

            $display("PASS: Asynchronous Assertion");
        end
    endtask


    // ========================================
    // 5. Task: Check Reset Deassertion
    // ========================================

    task check_reset_deassertion;
        begin

            // Check both clock domains concurrently
            fork

                // Write Domain
                begin
                    @(posedge wclk);
                    #1;

                    // First rising edge
                    if (u_dut.wrst_n_sync !== 1'b0)
                        $fatal(1,
                            "FAIL: Write reset released too early");

                    @(posedge wclk);
                    #1;

                    // Second rising edge
                    if (u_dut.wrst_n_sync !== 1'b1)
                        $fatal(1,
                            "FAIL: Write reset not released");

                    $display(
                        "PASS: Write Reset Synchronization");
                end

                // Read Domain
                begin
                    @(posedge rclk);
                    #1;

                    // First rising edge
                    if (u_dut.rrst_n_sync !== 1'b0)
                        $fatal(1,
                            "FAIL: Read reset released too early");

                    @(posedge rclk);
                    #1;

                    // Second rising edge
                    if (u_dut.rrst_n_sync !== 1'b1)
                        $fatal(1,
                            "FAIL: Read reset not released");

                    $display(
                        "PASS: Read Reset Synchronization");
                end

            join

            // Both domains are ready
            wait (u_dut.wrst_n_sync &&
                  u_dut.rrst_n_sync);

        end
    endtask


    // ========================================
    // 6. Task: Write One Data
    // ========================================

    task write_data;
        input [DATA_WIDTH-1:0] data;

        begin
            wait (wfull == 1'b0);

            @(negedge wclk);
            winc  = 1'b1;
            wdata = data;

            // Data is written at the rising edge
            @(negedge wclk);
            winc = 1'b0;

            $display("WRITE: %h", data);
        end
    endtask


    // ========================================
    // 7. Task: Read and Verify One Data
    // ========================================

    task read_data;
        input [DATA_WIDTH-1:0] expected_data;

        begin
            wait (rempty == 1'b0);

            @(negedge rclk);

            // Asynchronous read memory:
            // Check data before advancing read pointer
            if (rdata !== expected_data)
                $fatal(1,
                    "FAIL: Expected=%h, Actual=%h",
                    expected_data, rdata);

            rinc = 1'b1;

            // Read pointer advances at the rising edge
            @(negedge rclk);
            rinc = 1'b0;

            $display("PASS: READ %h", expected_data);
        end
    endtask


    // ========================================
    // 8. Main Test Sequence
    // ========================================

    initial begin

        // Initialize all inputs
        wrst_n = 1'b1;
        rrst_n = 1'b1;
        winc   = 1'b0;
        rinc   = 1'b0;
        wdata  = 0;


        // ------------------------------------
        // TC1: Asynchronous Reset Assertion
        // ------------------------------------

        $display("\n--- TC1: Reset Assertion ---");

        // Assert reset away from clock edges
        #2.2;
        wrst_n = 1'b0;
        rrst_n = 1'b0;

        check_reset_assertion();


        // ------------------------------------
        // TC2: Synchronous Reset Deassertion
        // ------------------------------------

        $display("\n--- TC2: Reset Deassertion ---");

        // Keep reset active for sufficient time
        #20;

        // Release external resets
        wrst_n = 1'b1;
        rrst_n = 1'b1;

        check_reset_deassertion();


        // ------------------------------------
        // TC3: Normal FIFO Operation
        // ------------------------------------

        $display("\n--- TC3: Normal Operation ---");

        write_data(8'hA1);
        write_data(8'hB2);
        write_data(8'hC3);

        read_data(8'hA1);
        read_data(8'hB2);
        read_data(8'hC3);

        if (rempty !== 1'b1)
            $fatal(1, "FAIL: FIFO should be empty");

        $display("PASS: Normal FIFO Operation");


        // ------------------------------------
        // TC4: Write Reset Only
        // ------------------------------------

        $display("\n--- TC4: Write Reset Only ---");

        // Store unread data in FIFO
        write_data(8'hD4);
        write_data(8'hE5);

        wait (rempty == 1'b0);

        // Assert only Write Reset
        @(negedge wclk);
        #0.2;

        wrst_n = 1'b0;

        // Both domains should enter reset
        check_reset_assertion();

        #20;
        wrst_n = 1'b1;

        check_reset_deassertion();

        $display("PASS: Write Reset Clears Entire FIFO");


        // ------------------------------------
        // TC5: Read Reset Only
        // ------------------------------------

        $display("\n--- TC5: Read Reset Only ---");

        // Store new unread data
        write_data(8'hF6);
        write_data(8'h17);

        wait (rempty == 1'b0);

        // Assert only Read Reset
        @(negedge rclk);
        #0.2;

        rrst_n = 1'b0;

        // Both domains should enter reset
        check_reset_assertion();

        #20;
        rrst_n = 1'b1;

        check_reset_deassertion();

        $display("PASS: Read Reset Clears Entire FIFO");


        // ------------------------------------
        // TC6: FIFO Operation After Reset
        // ------------------------------------

        $display("\n--- TC6: Operation After Reset ---");

        // Write and read completely new data
        write_data(8'h88);
        write_data(8'h99);

        read_data(8'h88);
        read_data(8'h99);

        if (rempty !== 1'b1)
            $fatal(1, "FAIL: FIFO should be empty");

        $display("PASS: FIFO Operation After Reset");


        // ------------------------------------
        // Simulation Complete
        // ------------------------------------

        $display("\n================================");
        $display(" ALL RESET TESTS PASSED");
        $display("================================");

        $finish;

    end


    // ========================================
    // 9. Simulation Timeout
    // ========================================

    initial begin
        #10000;
        $fatal(1, "FAIL: Simulation Timeout");
    end

endmodule
