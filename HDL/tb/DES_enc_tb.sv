`timescale 1ns/1ps

module DES_enc_tb;

    logic [1:64] plaintext;
    logic [1:64] key;
    logic [1:64] ciphertext;

    logic [1:64] expected_ciphertext;

    integer passed = 0;
    integer failed = 0;

    // DUT
    DES_enc DUT (
        .plaintext(plaintext),
        .key(key),
        .ciphertext(ciphertext)
    );

    // Test task
    task automatic check_result;
        input logic [1:64] test_plaintext;
        input logic [1:64] test_key;
        input logic [1:64] expected_result;

        begin
            plaintext = test_plaintext;
            key = test_key;
            expected_ciphertext = expected_result;

            #100;

            if (ciphertext === expected_ciphertext) begin
                $display("PASS: Plaintext=%h | Key=%h | Ciphertext=%h",
                         plaintext, key, ciphertext);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: Plaintext=%h | Key=%h",
                         plaintext, key);
                $display("Expected: %h", expected_ciphertext);
                $display("Actual:   %h", ciphertext);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $display("======================================");
        $display("       DES ENCRYPTION TESTBENCH");
        $display("======================================");

        // Test 1: Standard DES test vector
        check_result(
            64'h0123456789ABCDEF,
            64'h133457799BBCDFF1,
            64'h85E813540F0AB405
        );

        // Test 2: All zeros
        check_result(
            64'h0000000000000000,
            64'h0000000000000000,
            64'h8CA64DE9C1B123A7
        );

        // Test 3: All ones
        check_result(
            64'hFFFFFFFFFFFFFFFF,
            64'hFFFFFFFFFFFFFFFF,
            64'h7359B2163E4EDC58
        );

        // Test summary
        $display("\n======================================");
        $display("             TEST SUMMARY");
        $display("======================================");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);

        if (failed == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $display("======================================");

        // $finish;
    end

endmodule