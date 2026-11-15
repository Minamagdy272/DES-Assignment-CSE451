module DES_dec_tb ();
    logic [1:64] ciphertext, key, plaintext;

    DES_dec DES_dec_inst (
        .ciphertext (ciphertext),
        .key (key),
        .plaintext (plaintext)
    );

    initial begin
        $display("BEGIN DES_dec test");

        ciphertext = 64'h85E813540F0AB405;
        key = 64'h133457799BBCDFF1;

        #10;

        if (plaintext === 64'h0123456789ABCDEF)
            $display("DES_dec TEST PASSED");
        else
            $error("DES_dec TEST FAILED: expected 0123456789ABCDEF, got %h",
                   plaintext);

        $display("Ciphertext = %h", ciphertext);
        $display("Key        = %h", key);
        $display("Plaintext  = %h", plaintext);
        $display("END DES_dec test");
    end
endmodule