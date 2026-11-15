module DES_Pipeline_enc_tb(
);
    logic clk, rst;
    logic valid_in, valid_out;
    logic [1:64] plaintext, key, ciphertext;

    DES_Pipeline_enc DES_Pipeline_enc_inst (
        .*
    );

    task reset ();
        begin
            rst = 1;
            #10;
            rst = 0;
        end
    endtask

    task drive_input (
        input logic [1:64] test_plaintext,
        input logic [1:64] test_key,
        input logic test_valid_in
    );
        begin
            @ (negedge clk);
            plaintext = test_plaintext;
            key = test_key;
            valid_in = test_valid_in;
        end
    endtask

    task monitor_output (
        output logic [1:64] out_ciphertext,
        output logic out_valid_out
    );
        begin
            @ (negedge clk);
            out_ciphertext = ciphertext;
            out_valid_out = valid_out;
        end
    endtask

    task check_output (
        input logic [1:64] expected_ciphertext,
        input logic expected_valid_out
    );
        begin
            @ (posedge clk);
            if (valid_out !== expected_valid_out) begin
                $error("Valid output mismatch: expected %b, got %b",
                       expected_valid_out, valid_out);
            end
            if (ciphertext !== expected_ciphertext) begin
                $error("Ciphertext mismatch: expected %h, got %h",
                       expected_ciphertext, ciphertext);
            end
        end
    endtask
endmodule