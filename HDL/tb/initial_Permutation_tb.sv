module initial_Permutation_tb;

    logic [1:64] in_IP_tb;
    logic [1:64] out_IP_tb;

    // DUT
    initial_Permutation DUT (
        .in_IP(in_IP_tb),
        .out_IP(out_IP_tb)
    );

    initial begin
        $display("BEGIN initial_Permutation test");

        // Test Case 1
        in_IP_tb = 64'h0123456789ABCDEF;

        #10;

        if (out_IP_tb == 64'hCC00CCFFF0AAF0AA) begin
            $display("TEST PASSED");
            $display("Input  = %h", in_IP_tb);
            $display("Output = %h", out_IP_tb);
        end
        else begin
            $error("TEST FAILED: input %h, expected CC00CCFFF0AAF0AA, got %h",
                   in_IP_tb, out_IP_tb);
        end

        $display("END initial_Permutation test");
    end

endmodule
