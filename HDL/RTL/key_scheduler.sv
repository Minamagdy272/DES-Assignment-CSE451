module key_scheduler #(
    parameter shift_value = 1
)(
    input logic [1:28] c_i_minus_1, d_i_minus_1,
    output logic [1:28] c_i, d_i,
    output logic [1:48] k_i
);
    left_Shift #(.shift_value (shift_value)) left_Shift_c (
        .in_LS(c_i_minus_1),
        .out_LS(c_i)
    );
    left_Shift #(.shift_value (shift_value)) left_Shift_d (
        .in_LS(d_i_minus_1),
        .out_LS(d_i)
    );

    permutation_Choice_2 PC2_inst (
        .in_PC2({c_i, d_i}),
        .out_PC2(k_i)
    );
    
endmodule