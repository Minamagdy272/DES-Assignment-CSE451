module xor_logic_tb;

    // 32-bit signals
    logic [1:32] in1_32_tb, in2_32_tb;
    logic [1:32] out_32_tb;

    // 48-bit signals
    logic [1:48] in1_48_tb, in2_48_tb;
    logic [1:48] out_48_tb;

    // DUT 32-bit
    xor_logic #(.DATA_WIDTH(32)) DUT32 (
        .in_xor1(in1_32_tb),
        .in_xor2(in2_32_tb),
        .out_xor(out_32_tb)
    );

    // DUT 48-bit
    xor_logic #(.DATA_WIDTH(48)) DUT48 (
        .in_xor1(in1_48_tb),
        .in_xor2(in2_48_tb),
        .out_xor(out_48_tb)
    );

    initial begin
        $display("BEGIN xor_logic test");

        // Test Case 1: All zeros
        in1_32_tb = '0;
        in2_32_tb = '0;

        in1_48_tb = '0;
        in2_48_tb = '0;

        #10;

        if (out_32_tb === (in1_32_tb ^ in2_32_tb))
            $display("32-bit Test 1 PASSED");
        else
            $error("32-bit Test 1 FAILED");

        if (out_48_tb === (in1_48_tb ^ in2_48_tb))
            $display("48-bit Test 1 PASSED");
        else
            $error("48-bit Test 1 FAILED");


        // Test Case 2: All ones XOR all zeros
        in1_32_tb = '1;
        in2_32_tb = '0;

        in1_48_tb = '1;
        in2_48_tb = '0;

        #10;

        if (out_32_tb === (in1_32_tb ^ in2_32_tb))
            $display("32-bit Test 2 PASSED");
        else
            $error("32-bit Test 2 FAILED");

        if (out_48_tb === (in1_48_tb ^ in2_48_tb))
            $display("48-bit Test 2 PASSED");
        else
            $error("48-bit Test 2 FAILED");


        // Test Case 3: Different patterns
        in1_32_tb = 32'h12345678;
        in2_32_tb = 32'hABCDEF12;

        in1_48_tb = 48'h123456789ABC;
        in2_48_tb = 48'hFEDCBA987654;

        #10;

        if (out_32_tb === (in1_32_tb ^ in2_32_tb))
            $display("32-bit Test 3 PASSED");
        else
            $error("32-bit Test 3 FAILED");

        if (out_48_tb === (in1_48_tb ^ in2_48_tb))
            $display("48-bit Test 3 PASSED");
        else
            $error("48-bit Test 3 FAILED");


        // Test Case 4: Same inputs
        in1_32_tb = 32'hFFFFFFFF;
        in2_32_tb = 32'hFFFFFFFF;

        in1_48_tb = 48'hFFFFFFFFFFFF;
        in2_48_tb = 48'hFFFFFFFFFFFF;

        #10;

        if (out_32_tb === (in1_32_tb ^ in2_32_tb))
            $display("32-bit Test 4 PASSED");
        else
            $error("32-bit Test 4 FAILED");

        if (out_48_tb === (in1_48_tb ^ in2_48_tb))
            $display("48-bit Test 4 PASSED");
        else
            $error("48-bit Test 4 FAILED");

        $display("END xor_logic test");
    end

endmodule
