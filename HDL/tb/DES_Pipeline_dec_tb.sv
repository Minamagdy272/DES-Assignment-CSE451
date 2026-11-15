`timescale 1ns/1ps

module DES_Pipeline_dec_tb;

    logic [1:64] plaintext;
    logic [1:64] key;
    logic rst, clk, valid_in;

    logic [1:64] ciphertext;
    logic valid_out;

    logic [1:64] expected_results [0:2];

    integer passed = 0;
    integer failed = 0;
    integer received = 0;

    // DUT
    DES_Pipeline_dec DUT (
        .plaintext(plaintext),
        .key(key),
        .rst(rst),
        .clk(clk),
        .valid_in(valid_in),
        .ciphertext(ciphertext),
        .valid_out(valid_out)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Expected decrypted plaintexts
    initial begin
        expected_results[0] = 64'h0123456789ABCDEF;
        expected_results[1] = 64'h0000000000000000;
        expected_results[2] = 64'hFFFFFFFFFFFFFFFF;
    end

    // Output monitor
    // Check after the positive-edge nonblocking assignments settle
    always @(posedge clk) begin
        #1;

        if (rst && valid_out) begin

            if (received < 3) begin

                if (ciphertext === expected_results[received]) begin
                    $display("PASS: Test %0d", received + 1);
                    $display("Expected = %016h",
                             expected_results[received]);
                    $display("Actual   = %016h\n", ciphertext);

                    passed = passed + 1;
                end
                else begin
                    $error("FAIL: Test %0d", received + 1);
                    $error("Expected = %016h",
                             expected_results[received]);
                    $error("Actual   = %016h\n", ciphertext);

                    failed = failed + 1;
                end

            end
            else begin
                $error("ERROR: Unexpected valid_out transaction!");
                failed = failed + 1;
            end

            received = received + 1;
        end
    end

    // Test procedure
    initial begin

        // Initial values
        rst = 0;
        valid_in = 0;
        plaintext = '0;
        key = '0;

        $display("======================================");
        $display("   PIPELINED DES DECRYPTION TESTBENCH");
        $display("======================================");

        // Active-low reset
        repeat (3) @(negedge clk);
        rst = 1;

        // Test 1: Standard DES test vector
        @(negedge clk);
        plaintext = 64'h85E813540F0AB405;
        key       = 64'h133457799BBCDFF1;
        valid_in  = 1;

        // Test 2: All-zero vector
        @(negedge clk);
        plaintext = 64'h8CA64DE9C1B123A7;
        key       = 64'h0000000000000000;
        valid_in  = 1;

        // Test 3: All-one vector
        @(negedge clk);
        plaintext = 64'h7359B2163E4EDC58;
        key       = 64'hFFFFFFFFFFFFFFFF;
        valid_in  = 1;

        // Stop sending inputs
        @(negedge clk);
        valid_in = 0;
        plaintext = '0;
        key = '0;

        // Wait for pipeline to finish
        repeat (25) @(posedge clk);
        #2;

        // Final summary
        $display("\n======================================");
        $display("             TEST SUMMARY");
        $display("======================================");

        $display("Tests sent:     3");
        $display("Tests received: %0d", received);
        $display("Passed:         %0d", passed);
        $display("Failed:         %0d", failed);

        if (passed == 3 && failed == 0 && received == 3)
            $display("\nALL TESTS PASSED!");
        else
            $error("\nTESTBENCH FAILED!");

        $display("======================================");

        $finish;
    end

    // Watchdog: prevent simulation from running indefinitely
    initial begin
        #1000;
        $display("ERROR: Simulation timeout!");
        $finish;
    end

endmodule
