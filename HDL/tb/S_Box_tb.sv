module S_Box_tb ();
    logic [1:48] in_S;
    logic [1:32] out_S;

    S_box dut (.*);

    initial begin
        in_S = 48'b011100_010001_011100_110010_111000_010101_110011_110000;
    end

    always @(out_S) begin
        assert (out_S === 32'b0000_1100_0010_0001_0110_1101_0101_0000)
            $display("S-box testcase successful for S1-S8");
        else
            $error("Expected 0C216D50, got %h", out_S);
        $finish;
    end
endmodule