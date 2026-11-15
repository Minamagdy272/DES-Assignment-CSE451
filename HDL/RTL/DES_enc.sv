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
logic [1:32] in_L [1:16];
logic [1:32] in_R [1:16];

logic [1:28] in_key_L [1:16];
logic [1:28] in_key_R [1:16];

logic [1:32] out_L [1:16];
logic [1:32] out_R [1:16];

logic [1:28] out_key_L [1:16];
logic [1:28] out_key_R [1:16];

logic [1:64] out_IP;
logic [1:56] out_PC1;

logic [1:64] swap_out;

initial_Permutation IP_inst(
    .in_IP(plaintext),
    .out_IP(out_IP)
);

permutation_Choice_1 PC1_inst(
    .in_PC1(key),
    .out_PC1(out_PC1)
);
assign in_L[1] = out_IP[1:32];
assign in_L[2:16] = out_L [1:15];

assign in_R[1] = out_IP[33:64];
assign in_R[2:16] = out_R [1:15];

assign in_key_L[1] = out_PC1[1:28];
assign in_key_L[2:16] = out_key_L [1:15];

assign in_key_R[1] = out_PC1[29:56];
assign in_key_R[2:16] = out_key_R [1:15];


generate;
    genvar i ;
    for (i=1; i<17 ; i=i+1)
        begin
            single_round #(.shift_value (shift_values[i]))round_inst(
                .in_L(in_L[i]) , 
                .in_R(in_R[i]) ,
                .in_key_L(in_key_L[i]) , 
                .in_key_R(in_key_R[i]),
                .out_L(out_L[i]) , 
                .out_R(out_R[i]),
                .out_key_L(out_key_L[i]) , 
                .out_key_R(out_key_R[i])
            );
        end
endgenerate

swap swap_inst(
    .in_SWAP({out_L[16],out_R[16]}),
    .out_SWAP(swap_out)
);

inverse_Initial_Permutation IVP_inst (
    .in_IP_INV(swap_out),
    .out_IP_INV(ciphertext)
);
endmodule 