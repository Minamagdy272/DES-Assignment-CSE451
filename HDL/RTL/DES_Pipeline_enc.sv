module DES_Pipeline_enc (
    input logic clk, rst,
    input logic valid_in,
    input logic [1:64] plaintext,
    input logic [1:64] key ,
    output logic [1:64] ciphertext,
    output logic valid_out
);
    localparam int shift_values [1:16] = '{
        1, 1, 2, 2,
        2, 2, 2, 2,
        1, 2, 2, 2,
        2, 2, 2, 1
    };

    logic [1:64] plaintext_reg, key_reg, out_IP_INV;
    logic valid_out_reg [0:16];
    logic [1:32] l_i_reg [0:16], r_i_reg [0:16];
    logic [1:28] k_l_i_reg [0:16], k_r_i_reg [0:16];

    reg_for_pipeline #(.key_width (64), .last (0)) reg_for_pipeline_inst_0 (
        .in_text (plaintext),
        .in_key (key),
        .valid_in (valid_in),
        .clk (clk),
        .rst (rst),
        .out_text (plaintext_reg),
        .out_key (key_reg),
        .valid_out (valid_out_reg[0])
    );    

    reg_for_pipeline #(.last (1)) reg_for_pipeline_inst_17 (
        .in_text (out_IP_INV),
        .in_key (),
        .valid_in (valid_out_reg[16]),
        .clk (clk),
        .rst (rst),
        .out_text (ciphertext),
        .out_key (),
        .valid_out (valid_out)
    );

    logic [1:32] l_i [1:16], r_i [1:16];
    logic [1:28] k_l_i [1:16], k_r_i [1:16];
    logic [1:64] ip_out, swap_out;

    initial_Permutation IP_inst (
        .in_IP (plaintext_reg),
        .out_IP (ip_out)
    );

    assign l_i_reg[0] = {ip_out [1:32]};
    assign r_i_reg[0] = {ip_out [33:64]};

    permutation_Choice_1 PC1_inst (
        .in_PC1 (key_reg),
        .out_PC1 ({k_l_i_reg [0], k_r_i_reg [0]})
    );

    generate;
        for (genvar i=1; i<=16; i++) begin: round_logic
           single_round #(.shift_value (shift_values[i])) round_i (
                .in_L (l_i_reg [i-1]),
                .in_R (r_i_reg [i-1]),
                .in_key_L (k_l_i_reg [i-1]), 
                .in_key_R (k_r_i_reg [i-1]),
                .out_L (l_i [i]), 
                .out_R (r_i [i]),
                .out_key_L (k_l_i [i]), 
                .out_key_R (k_r_i [i])
            );
            reg_for_pipeline #(.key_width (56), .last (0)) reg_for_pipeline_inst_i (
                .in_text ({l_i [i], r_i [i]}),
                .in_key ({k_l_i [i], k_r_i [i]}),
                .valid_in (valid_out_reg[i-1]),
                .clk (clk),
                .rst (rst),
                .out_text ({l_i_reg [i], r_i_reg [i]}),
                .out_key ({k_l_i_reg [i], k_r_i_reg [i]}),
                .valid_out (valid_out_reg[i])
            );
        end
    endgenerate

    swap swap_inst (
        .in_SWAP({l_i_reg [16], r_i_reg [16]}),
        .out_SWAP(swap_out)
    );

    inverse_Initial_Permutation IP_inv_inst (
        .in_IP_INV (swap_out),
        .out_IP_INV (out_IP_INV)
    );
endmodule