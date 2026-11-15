module key_scheduler_tb ();
    logic [1:28] c0, d0;
    logic [1:28] c1, d1;
    logic [1:28] c2, d2;
    logic [1:28] c3, d3;
    logic [1:48] k1;
    logic [1:48] k3;

    key_scheduler #(.shift_value(1)) dut_round_1 (
        .c_i_minus_1(c0),
        .d_i_minus_1(d0),
        .c_i(c1),
        .d_i(d1),
        .k_i(k1)
    );

    key_scheduler #(.shift_value(2)) dut_round_3 (
        .c_i_minus_1(c2),
        .d_i_minus_1(d2),
        .c_i(c3),
        .d_i(d3),
        .k_i(k3)
    );

    initial begin
        $display("BEGIN key_scheduler test");

        {c0, d0} = 56'b1111000_0110011_0010101_0100000_1010101_0110011_0011110_0000000;

        #10;

        if ({c1, d1} ===
            56'b1110000_1100110_0101010_1000001_0101010_1100110_0111100_0000001)
            $display("TEST 1 PASSED: rotated PC1 key");
        else
            $error("TEST 1 FAILED: expected rotated key, got %b", {c1, d1});

        if (k1 === 48'h0B02679B49A5)
            $display("TEST 1 PASSED: round 1 subkey");
        else
            $error("TEST 1 FAILED: expected subkey 0B02679B49A5, got %h", k1);

        {c0, d0} = 56'b1110000_1100110_0101010_1000001_0101010_1100110_0111100_0000001;

        #10;

        if ({c1, d1} ===
            56'b1100001_1001100_1010101_0000011_1010101_1001100_1111000_0000010)
            $display("TEST 2 PASSED: rotated round 2 key");
        else
            $error("TEST 2 FAILED: expected round 2 rotated key, got %b", {c1, d1});

        if (k1 === 48'h69A659256A26)
            $display("TEST 2 PASSED: round 2 subkey");
        else
            $error("TEST 2 FAILED: expected subkey 69A659256A26, got %h", k1);

        {c2, d2} = 56'b1100001_1001100_1010101_0000011_1010101_1001100_1111000_0000010;

        #10;

        if ({c3, d3} ===
            56'b0000110_0110010_1010100_0001111_1010110_0110011_1100000_0001010)
            $display("TEST 3 PASSED: rotated round 3 key");
        else
            $error("TEST 3 FAILED: expected round 3 rotated key, got %b", {c3, d3});

        if (k3 === 48'h45D48AB428D2)
            $display("TEST 3 PASSED: round 3 subkey");
        else
            $error("TEST 3 FAILED: expected subkey 45D48AB428D2, got %h", k3);

        $display("END key_scheduler test");
    end
endmodule