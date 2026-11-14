module swap_tb ();
    logic [1:64] in_SWAP;
    logic [1:64] out_SWAP;

    swap dut (.*);

    initial begin
        in_SWAP = 64'hffff_ffff_0000_0000;
    end

    always @(out_SWAP) begin
        assert (out_SWAP === 64'h0000_0000_ffff_ffff)
            $display("Swap testcase successful");
        else
            $error("Expected 0000_0000_ffff_ffff, got %h", out_SWAP);
        $finish;
    end
endmodule