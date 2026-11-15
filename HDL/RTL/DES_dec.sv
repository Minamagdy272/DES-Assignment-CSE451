module DES_dec (
    input logic [1:64] ciphertext,
    input logic [1:64] key ,
    output logic [1:64] plaintext
);
    localparam int shift_values [1:16] = '{
        0,  27, 26, 26,
        26, 26, 26, 26,
        27, 26, 26, 26,
        26, 26, 26, 27
    };

    logic [1:32] l_i [0:16], r_i [0:16];
    logic [1:28] k_l_i [0:16], k_r_i [0:16];
    logic [1:64] ip_out, swap_out;

    initial_Permutation IP_inst (
        .in_IP (ciphertext),
        .out_IP (ip_out)
    );

    assign l_i[0] = {ip_out [1:32]};
    assign r_i[0] = {ip_out [33:64]};

    permutation_Choice_1 PC1_inst (
        .in_PC1 (key),
        .out_PC1 ({k_l_i [0], k_r_i [0]})
    );

    generate;
        for (genvar i=1; i<=16; i++) begin: round_logic
           single_round #(.shift_value (shift_values[i])) round_i (
                .in_L (l_i [i-1]),
                .in_R (r_i [i-1]),
                .in_key_L (k_l_i [i-1]), 
                .in_key_R (k_r_i [i-1]),
                .out_L (l_i [i]), 
                .out_R (r_i [i]),
                .out_key_L (k_l_i [i]), 
                .out_key_R (k_r_i [i])
            ); 
        end
    endgenerate

    swap swap_inst (
        .in_SWAP({l_i [16], r_i [16]}),
        .out_SWAP(swap_out)
    );

    inverse_Initial_Permutation IP_inv_inst (
        .in_IP_INV (swap_out),
        .out_IP_INV (plaintext)
    );
endmodule 