module permutation_Choice_2_tb ();
    logic [1:56] in_PC2;
    logic [1:48] out_PC2;

    permutation_Choice_2 dut (.*);

    initial begin
        $display("BEGIN permutation_Choice_2 test");
        in_PC2 = 56'b1110000_1100110_0101010_1000001_0101010_1100110_0111100_0000001;
    end

    always @(out_PC2) begin
        assert (out_PC2 === 48'h0B02679B49A5)
            $display("PC2 Testcase successful");
        else
            $error("Expected 0B02679B49A5, got %h", out_PC2);
        $display("END permutation_Choice_2 test");
    end
endmodule