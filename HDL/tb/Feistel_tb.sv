module Feistel_tb;

    logic [1:32] in_F;
    logic [1:48] in_key;
    logic [1:32] out_F;

    integer passed, failed;

    // DUT
    Feistel DUT (
        .in_F(in_F),
        .in_key(in_key),
        .out_F(out_F)
    );

    task automatic check_result(
        input logic [1:32] expected,
        input integer test_num
    );
    begin
        #10;

        if (out_F === expected) begin
            $display("TEST %0d PASSED", test_num);
            passed = passed + 1;
        end
        else begin
            $display("TEST %0d FAILED", test_num);
            $display("Input    = %h", in_F);
            $display("Key      = %h", in_key);
            $display("Expected = %h", expected);
            $display("Actual   = %h", out_F);
            failed = failed + 1;
        end
    end
    endtask

    initial begin
        $display("BEGIN Feistel test");
        passed = 0;
        failed = 0;

        $display("--------------------------------");
        $display("       DES FEISTEL TEST");
        $display("--------------------------------");

        // Test Case 1: Standard DES test vector
        in_F   = 32'hF0AAF0AA;
        in_key = 48'h1B02EFFC7072;

        check_result(32'h234AA9BB, 1);

        // Test Case 2: Zero input and zero key
        in_F   = 32'h00000000;
        in_key = 48'h000000000000;

        check_result(32'hD8D8DBBC, 2);

        // Test Case 3: All ones
        in_F   = 32'hFFFFFFFF;
        in_key = 48'hFFFFFFFFFFFF;

        check_result(32'hD8D8DBBC, 3);

        // Final summary
        $display("--------------------------------");
        $display("       TEST SUMMARY");
        $display("--------------------------------");
        $display("Passed = %0d", passed);
        $display("Failed = %0d", failed);

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        $display("--------------------------------");

        // $finish;

    end

endmodule
