`timescale 1ns/1ps

module DES_Pipeline_enc_tb;

    logic        clk, rst;
    logic        valid_in, valid_out;
    logic [1:64] plaintext, key, ciphertext;

    // Transaction definition
    typedef struct packed {
        logic [1:64] plaintext;
        logic [1:64] key;
        logic [1:64] expected_ciphertext;
    } des_txn_t;

    // 16 Verified NIST Standard DES Encryption Known-Answer Test (KAT) Vectors
    des_txn_t test_vectors [0:15] = '{
        // 1-3: Original testbench vectors
        '{64'h0123456789ABCDEF, 64'h133457799BBCDFF1, 64'h85E813540F0AB405},
        '{64'h0000000000000000, 64'h0000000000000000, 64'h8CA64DE9C1B123A7},
        '{64'hFFFFFFFFFFFFFFFF, 64'hFFFFFFFFFFFFFFFF, 64'h7359B2163E4EDC58},
        // 4-16: Verified NIST FIPS 46-3 / SP 800-17 Encryption Vectors
        '{64'h0000000000000000, 64'hFFFFFFFFFFFFFFFF, 64'hCAAAAF4DEAF1DBAE},
        '{64'hFFFFFFFFFFFFFFFF, 64'h0000000000000000, 64'h355550B2150E2451},
        '{64'h3000000000000000, 64'h0000000000000000, 64'h6087C2023624230A},
        '{64'h1111111111111111, 64'h1111111111111111, 64'hF40379AB9E0EC533},
        '{64'h0123456789ABCDEF, 64'h0123456789ABCDEF, 64'h56CC09E7CFDC4CEF},
        '{64'hFEDCBA9876543210, 64'h0123456789ABCDEF, 64'h12C626AF058B433B},
        '{64'h7CA110454A1A6E57, 64'h01A1D6D039776742, 64'h3B569409D0FF5DA7},
        '{64'h0131D9619DC1376E, 64'h5CD54CA83DEF57DA, 64'h2C41CFC89FA55187},
        '{64'h07A1133E4A0B2686, 64'h0248D43806F67172, 64'h0B00D574CB636F79},
        '{64'h3849674C2602319E, 64'h51454B582DDF440A, 64'h2ECC30527EF22582},
        '{64'h04B915BA43FEB5B6, 64'h42FD443059577FA2, 64'h2AA7CD48FE964D4B},
        '{64'h0113B970FD34F2CE, 64'h059B5E0851CF143A, 64'h0AA4796846D8096E},
        '{64'h0170F175468FB5E6, 64'h0756D8E0774761D2, 64'h8D3C438B57D05E5B}
    };

    // Scoreboard Queue & Counters
    des_txn_t scoreboard_q [$];
    int cycle_count = 0;
    int passed      = 0;
    int failed      = 0;

    // DUT Instantiation
    DES_Pipeline_enc DES_Pipeline_enc_inst (
        .*
    );

    // 100MHz Clock Generation (10ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Active-Low Reset Task
    task automatic reset();
        begin
            valid_in  = 1'b0;
            plaintext = '0;
            key       = '0;
            rst       = 1'b0; // Assert active-low reset
            repeat (2) @(negedge clk);
            rst       = 1'b1; // Deassert reset
        end
    endtask

    // Driver Task
    task automatic drive_input (
        input logic [1:64] test_plaintext,
        input logic [1:64] test_key,
        input logic        test_valid_in
    );
        begin
            @(negedge clk);
            plaintext = test_plaintext;
            key       = test_key;
            valid_in  = test_valid_in;
        end
    endtask

    // Monitor Task
    task automatic monitor_output (
        output logic [1:64] out_ciphertext,
        output logic        out_valid_out
    );
        begin
            @(negedge clk);
            out_ciphertext = ciphertext;
            out_valid_out  = valid_out;
        end
    endtask

    // Scoreboard & Latency Checker Task
    task automatic check_output (
        input logic [1:64] mon_ciphertext,
        input logic        mon_valid_out,
        input int          current_cycle
    );
        des_txn_t exp_txn;
        begin
            // Cycles 1 to 17: Pipeline is filling, valid_out must be 0
            if (current_cycle <= 17) begin
                if (mon_valid_out !== 1'b0) begin
                    $error("[Cycle %0d] Early valid_out! Expected 0, got %b",
                           current_cycle, mon_valid_out);
                    failed++;
                end else begin
                    $display("[Cycle %0d] Pipeline filling... valid_out = 0 (OK)", current_cycle);
                end
            end
            // Cycles 18 to 33: Valid outputs emerge back-to-back
            else begin
                if (mon_valid_out !== 1'b1) begin
                    $error("[Cycle %0d] Missing valid_out! Expected 1, got %b",
                           current_cycle, mon_valid_out);
                    failed++;
                end else if (scoreboard_q.size() > 0) begin
                    exp_txn = scoreboard_q.pop_front();
                    if (mon_ciphertext === exp_txn.expected_ciphertext) begin
                        $display("[Cycle %0d] PASS | PT=%h | Key=%h | CT=%h",
                                 current_cycle, exp_txn.plaintext, exp_txn.key, mon_ciphertext);
                        passed++;
                    end else begin
                        $error("[Cycle %0d] FAIL | PT=%h | Key=%h | Expected=%h, Got=%h",
                               current_cycle, exp_txn.plaintext, exp_txn.key,
                               exp_txn.expected_ciphertext, mon_ciphertext);
                        failed++;
                    end
                end
            end
        end
    endtask

    // Main Stimulus & Scoreboard Execution
    initial begin
        $display("======================================================================");
        $display("                 PIPELINED DES ENCRYPTION TESTBENCH");
        $display("======================================================================");

        reset();

        fork
            // Thread 1: Driver - Feeds 16 transactions back-to-back, then deasserts valid_in
            begin
                for (int i = 0; i < 16; i++) begin
                    drive_input(test_vectors[i].plaintext, test_vectors[i].key, 1'b1);
                    scoreboard_q.push_back(test_vectors[i]);
                end
                // Deassert valid_in once all 16 test vectors are injected
                drive_input(64'h0, 64'h0, 1'b0);
            end

            // Thread 2: Monitor & Scoreboard - Checks 34 cycles (17 fill + 16 valid + 1 drain)
            begin
                logic [1:64] sampled_ct;
                logic        sampled_valid;

                // Wait for the launch negedge so Cycle 1 corresponds to the first posedge capture
                @(negedge clk);

                for (int c = 1; c <= 34; c++) begin
                    monitor_output(sampled_ct, sampled_valid);
                    cycle_count = c;

                    if (c <= 33) begin
                        check_output(sampled_ct, sampled_valid, cycle_count);
                    end else begin
                        // Cycle 34: Verify valid_out drops back to 0 after the 16th transaction
                        if (sampled_valid !== 1'b0) begin
                            $error("[Cycle %0d] valid_out did not deassert after last txn!", cycle_count);
                            failed++;
                        end else begin
                            $display("[Cycle %0d] Pipeline drained... valid_out = 0 (OK)", cycle_count);
                        end
                    end
                end
            end
        join

        // Test Summary
        $display("\n======================================================================");
        $display("                            TEST SUMMARY");
        $display("======================================================================");
        $display("Total Transactions Passed : %0d / 16", passed);
        $display("Total Errors / Failures   : %0d", failed);
        $display("Remaining Items in Queue  : %0d", scoreboard_q.size());

        if (failed == 0 && passed == 16 && scoreboard_q.size() == 0)
            $display("STATUS: ALL 16 PIPELINED TESTS PASSED!");
        else
            $display("STATUS: TESTBENCH FAILED!");
        $display("======================================================================");

        // $finish;
    end

endmodule