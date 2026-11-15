module single_round_tb;

    logic [1:32] in_L, in_R;
    logic [1:28] in_key_L, in_key_R;

    logic [1:32] out_L, out_R;
    logic [1:28] out_key_L, out_key_R;

    // DUT
    single_round #(
        .shift_value(1)
    ) DUT (
        .in_L(in_L),
        .in_R(in_R),
        .in_key_L(in_key_L),
        .in_key_R(in_key_R),
        .out_L(out_L),
        .out_R(out_R),
        .out_key_L(out_key_L),
        .out_key_R(out_key_R)
    );

    initial begin
        $display("BEGIN single_round_tb test");
        // Standard DES test vector
        in_L     = 32'hCC00CCFF;
        in_R     = 32'hF0AAF0AA;
        in_key_L = 28'hF0CCAAF;
        in_key_R = 28'h556678F;

        #10;

        $display("--------------------------------");
        $display("       DES SINGLE ROUND TEST");
        $display("--------------------------------");

        $display("L0 = %h", in_L);
        $display("R0 = %h", in_R);

        $display("L1 = %h", out_L);
        $display("R1 = %h", out_R);

        $display("C1 = %h", out_key_L);
        $display("D1 = %h", out_key_R);

        // Check L1
        if (out_L === 32'hF0AAF0AA)
            $display("L1 TEST PASSED");
        else
            $error("L1 TEST FAILED");

        // Check R1
        if (out_R === 32'hEF4A6544)
            $display("R1 TEST PASSED");
        else
            $error("R1 TEST FAILED");

        // Check C1
        if (out_key_L === 28'hE19955F)
            $display("C1 TEST PASSED");
        else
            $error("C1 TEST FAILED");

        // Check D1
        if (out_key_R === 28'hAACCF1E)
            $display("D1 TEST PASSED");
        else
            $error("D1 TEST FAILED");

        $display("--------------------------------");

        // $finish;
    end

endmodule
