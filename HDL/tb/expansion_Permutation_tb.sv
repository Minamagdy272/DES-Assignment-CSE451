module expansion_Permutation_tb ();
    logic [1:32] in_EXP;
    logic [1:48] out_EXP;

    expansion_Permutation dut (.*);

    initial begin
        $display("BEGIN expansion_Permutation test");
        in_EXP = 32'b1111_0000_1010_1010_1111_0000_1010_1010;
    end

    always @(out_EXP) begin
        assert (out_EXP === 48'b011110_100001_010101_010101_011110_100001_010101_010101)
            $display("Expansion permutation testcase successful");
        else
            $error("Expected 7A15557A1555, got %h", out_EXP);
        $display("END expansion_Permutation test");
    end
endmodule