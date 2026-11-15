module single_round #(parameter shift_value = 1)(
    input logic [1:32] in_L , in_R ,
    input logic [1:28] in_key_L , in_key_R,
    output logic [1:32] out_L , out_R,
    output logic [1:28] out_key_L , out_key_R
);
logic [1:48] key_from_key_schedular ;
logic [1:32] Feistel_out;
Feistel Feistel_inst(
    .in_F(in_R) ,
    .in_key(key_from_key_schedular),
    .out_F(Feistel_out)
);

xor_logic #(.DATA_WIDTH(32)) xor_logic_inst (
    .in_xor1(Feistel_out),
    .in_xor2(in_L),
    .out_xor(out_R)
);
assign out_L = in_R;
key_scheduler #(
    .shift_value (shift_value)
)key_scheduler_inst(
    .c_i_minus_1(in_key_L), 
    .d_i_minus_1(in_key_R),
    .c_i(out_key_L), 
    .d_i(out_key_R),
    .k_i(key_from_key_schedular)
);
endmodule