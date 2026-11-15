module DES_Pipeline_dec (
    input logic [1:64] plaintext,
    input logic [1:64] key ,
    input logic rst , clk , valid_in ,
    output logic [1:64] ciphertext,
    output logic valid_out
);
localparam int shift_values [1:16] = '{
    0,  27, 26, 26,
    26, 26, 26, 26,
    27, 26, 26, 26,
    26, 26, 26, 27
};
logic [1:64] plaintext_sync;
logic [1:64] key_sync;
logic valid_in_sync;
logic [1:64] ciphertext_comb ;

reg_for_pipeline #(.key_width(64) ,.last(0))input_buffer(
    .in_text(plaintext),
    .in_key(key),
    .valid_in(valid_in) ,
    .clk(clk),
    .rst(rst),
    .out_text(plaintext_sync) ,
    .out_key(key_sync),
    .valid_out(valid_in_sync)
);

logic valid_I [1:16];
logic valid_O_sync [1:16];

logic [1:32] in_L [1:16];
logic [1:32] in_R [1:16];

logic [1:28] in_key_L [1:16];
logic [1:28] in_key_R [1:16];

logic [1:32] out_L [1:16];
logic [1:32] out_R [1:16];

logic [1:28] out_key_L [1:16];
logic [1:28] out_key_R [1:16];

logic [1:32] out_L_sync [1:16];
logic [1:32] out_R_sync [1:16];

logic [1:28] out_key_L_sync [1:16];
logic [1:28] out_key_R_sync [1:16];

logic [1:64] out_IP;
logic [1:56] out_PC1;

logic [1:64] swap_out;

initial_Permutation IP_inst(
    .in_IP(plaintext_sync),
    .out_IP(out_IP)
);

permutation_Choice_1 PC1_inst(
    .in_PC1(key_sync),
    .out_PC1(out_PC1)
);
assign valid_I[1] = valid_in_sync;
assign valid_I [2:16] = valid_O_sync[1:15];

assign in_L[1] = out_IP[1:32];
assign in_L[2:16] = out_L_sync [1:15];

assign in_R[1] = out_IP[33:64];
assign in_R[2:16] = out_R_sync [1:15];

assign in_key_L[1] = out_PC1[1:28];
assign in_key_L[2:16] = out_key_L_sync [1:15];

assign in_key_R[1] = out_PC1[29:56];
assign in_key_R[2:16] = out_key_R_sync [1:15];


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
            reg_for_pipeline #(.key_width(56) ,.last(0))round_buffer(
                .in_text({out_L[i],out_R[i]}),
                .in_key({out_key_L[i],out_key_R[i]}),
                .valid_in(valid_I[i]) ,
                .clk(clk),
                .rst(rst),
                .out_text({out_L_sync[i],out_R_sync[i]}) ,
                .out_key({out_key_L_sync[i],out_key_R_sync[i]}),
                .valid_out(valid_O_sync[i])
            );
        end
endgenerate

swap swap_inst(
    .in_SWAP({out_L_sync[16],out_R_sync[16]}),
    .out_SWAP(swap_out)
);

inverse_Initial_Permutation IVP_inst (
    .in_IP_INV(swap_out),
    .out_IP_INV(ciphertext_comb)
);

reg_for_pipeline #(.key_width(64) ,.last(1))output_buffer(
    .in_text(ciphertext_comb),
    .valid_in(valid_O_sync[16]) ,
    .clk(clk),
    .rst(rst),
    .out_text(ciphertext) ,
    .valid_out(valid_out)
);
endmodule 