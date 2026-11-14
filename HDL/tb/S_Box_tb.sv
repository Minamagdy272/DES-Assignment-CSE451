
module S_Box_tb;

    logic [1:48] in_SBOX_tb;
    logic [1:32] out_SBOX_tb;

    integer pass_count = 0;
    integer fail_count = 0;

    // DUT
    S_box DUT (
        .in_S(in_SBOX_tb),
        .out_S(out_SBOX_tb)
    );

    initial begin
in_SBOX_tb = 48'h000000000000;
    
    #10;
    
    $display("================================");
    $display("Input       = %h", in_SBOX_tb);
    $display("DUT Input   = %h", DUT.in_S);
    $display("Row1        = %b", DUT.row1);
    $display("Col1        = %b", DUT.col1);
    $display("S1[0][0]    = %h", DUT.S1[0][0]);
    $display("S1 Output   = %h", DUT.out_S1);
    $display("S2 Output   = %h", DUT.out_S2);
    $display("Final Output= %h", out_SBOX_tb);
    $display("================================");
        // Test Case 1: All zeros
        in_SBOX_tb = 48'h000000000000;
        #10;

        if (out_SBOX_tb === 32'hEFA72C4D) begin
            $display("TEST 1 PASSED");
            pass_count = pass_count + 1;
        end
        else begin
            $display("TEST 1 FAILED");
            $display("Expected = %h", 32'hEFA72C4D);
            $display("Actual   = %h", out_SBOX_tb);
            fail_count = fail_count + 1;
        end


        // Test Case 2: All ones
        in_SBOX_tb = 48'hFFFFFFFFFFFF;
        #10;

        if (out_SBOX_tb === 32'hD9CE3DCB) begin
            $display("TEST 2 PASSED");
            pass_count = pass_count + 1;
        end
        else begin
            $display("TEST 2 FAILED");
            $display("Expected = %h", 32'hD9CE3DCB);
            $display("Actual   = %h", out_SBOX_tb);
            fail_count = fail_count + 1;
        end


        // Test Case 3: Different input pattern
        in_SBOX_tb = 48'h123456789ABC;
        #10;

        if (out_SBOX_tb === 32'hD8259735) begin
            $display("TEST 3 PASSED");
            pass_count = pass_count + 1;
        end
        else begin
            $display("TEST 3 FAILED");
            $display("Input    = %h", in_SBOX_tb);
            $display("Expected = %h", 32'hD8259735);
            $display("Actual   = %h", out_SBOX_tb);
            fail_count = fail_count + 1;
        end


        // Test Case 4: Reference S1-S8 testcase
        in_SBOX_tb = 48'b011100_010001_011100_110010_111000_010101_110011_110000;
        #10;

        if (out_SBOX_tb === 32'h0C216D50) begin
            $display("TEST 4 PASSED");
            pass_count = pass_count + 1;
        end
        else begin
            $display("TEST 4 FAILED");
            $display("Expected = %h", 32'h0C216D50);
            $display("Actual   = %h", out_SBOX_tb);
            fail_count = fail_count + 1;
        end


        // Final Test Summary
        $display("");
        $display("================================");
        $display("         TEST SUMMARY");
        $display("================================");
        $display("Total Tests : 4");
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("================================");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;

    end

endmodule
