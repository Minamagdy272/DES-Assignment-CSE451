
module permutation_Choice_1_tb;

    logic [1:64] in_PC1_tb;
    logic [1:56] out_PC1_tb;

    // DUT
    permutation_Choice_1 DUT (
        .in_PC1(in_PC1_tb),
        .out_PC1(out_PC1_tb)
    );

    initial begin

        // Test Case 1
        in_PC1_tb = 64'h133457799BBCDFF1;

        #10;

        if (out_PC1_tb == 56'hF0CCAAF556678F) begin
            $display("TEST PASSED");
            $display("Input  = %h", in_PC1_tb);
            $display("Output = %h", out_PC1_tb);
        end
        else begin
            $display("TEST FAILED");
            $display("Input    = %h", in_PC1_tb);
            $display("Expected = F0CCAAF556678F");
            $display("Actual   = %h", out_PC1_tb);
        end

        $finish;
    end

endmodule
