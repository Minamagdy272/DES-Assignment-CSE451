module inverse_Initial_Permutation_tb ();
    logic [1:64] in_IP_INV;
    logic [1:64] out_IP_INV;
    logic test_started;

    inverse_Initial_Permutation dut (.*);


    initial begin
        $display("BEGIN inverse_Initial_Permutation test");
        in_IP_INV = 64'hD3A5_7C19_E6B2_480F;
        
    end

    always @(out_IP_INV) begin
        assert (out_IP_INV === 64'h53E2_960F_65B4_CCF0) $display ("INV IP Testcase successfull");
        else $error("Expected 53E2_960F_65B4_CCF0, got %h", out_IP_INV);
        $display("END inverse_Initial_Permutation test");
    end
endmodule