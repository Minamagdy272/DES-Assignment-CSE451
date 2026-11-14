module DES_enc (
    input logic [1:64] plaintext,
    input logic [1:64] key ,
    output logic [1:64] ciphertext
);
localparam int shift_values [1:16] = '{
    1, 1, 2, 2,
    2, 2, 2, 2,
    1, 2, 2, 2,
    2, 2, 2, 1
};
endmodule 