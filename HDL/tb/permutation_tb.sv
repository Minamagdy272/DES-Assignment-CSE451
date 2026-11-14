module permutation_tb;

    logic [1:32] in_P_tb;
    logic [1:32] out_P_tb;

    // DUT
    permutation DUT (
        .in_P(in_P_tb),
        .out_P(out_P_tb)
    );

    initial begin
        $display("BEGIN permutation test");

        // Test Case 1
        in_P_tb = 32'h12345678;

        #10;

        if (out_P_tb === 32'h6E34140E) begin
            $display("TEST 1 PASSED");
            $display("Input    = %h", in_P_tb);
            $display("Output   = %h", out_P_tb);
        end
        else begin
            $error("TEST 1 FAILED: input %h, expected 6E34140E, got %h",
                   in_P_tb, out_P_tb);
        end

        // Test Case 2
        in_P_tb = 32'hFFFFFFFF;

        #10;

        if (out_P_tb === 32'hFFFFFFFF)
            $display("TEST 2 PASSED");
        else
            $error("TEST 2 FAILED: expected FFFFFFFF, got %h", out_P_tb);

        // Test Case 3
        in_P_tb = 32'h00000000;

        #10;

        if (out_P_tb === 32'h00000000)
            $display("TEST 3 PASSED");
        else
            $error("TEST 3 FAILED: expected 00000000, got %h", out_P_tb);

        $display("END permutation test");
    end

endmodule
