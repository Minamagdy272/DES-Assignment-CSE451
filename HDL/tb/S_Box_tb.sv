
module S_Box_tb;

    logic [1:48] in_SBOX_tb;
    logic [1:32] out_SBOX_tb;

    // DUT
    S_box DUT (
        .in_S(in_SBOX_tb),
        .out_S(out_SBOX_tb)
    );

    initial begin

        // Test Case 1: All zeros
        in_SBOX_tb = 48'h000000000000;

        #10;

        if (out_SBOX_tb === 32'hEFA72C4D)
            $display("TEST 1 PASSED");
        else begin
            $display("TEST 1 FAILED");
            $display("Expected = EFA72C4D");
            $display("Actual   = %h", out_SBOX_tb);
        end

        // Test Case 2: All ones
        in_SBOX_tb = 48'hFFFFFFFFFFFF;

        #10;

        if (out_SBOX_tb === 32'h283CD3A5)
            $display("TEST 2 PASSED");
        else begin
            $display("TEST 2 FAILED");
            $display("Expected = 283CD3A5");
            $display("Actual   = %h", out_SBOX_tb);
        end
        // Test Case 3: Different input pattern
        in_SBOX_tb = 48'h123456789ABC;

        #10;

        $display("TEST 3: DIFFERENT INPUT");
        $display("Input  = %h", in_SBOX_tb);
        $display("Output = %h", out_SBOX_tb);
        $finish;

    end

endmodule
