module Feistel (
    input logic [1:32] in_F ,
    input logic [1:48] in_key,
    output logic [1:32] out_F
);
logic [1:48] out_EXP,out_xor;
logic [1:32] out_S_box;
expansion_Permutation E_table_inst (
    .in_EXP(in_F),
    .out_EXP(out_EXP)
);

xor_logic #(.DATA_WIDTH (48)) xor_logic_inst (
    .in_xor1(out_EXP),
    .in_xor2(in_key),
    .out_xor(out_xor)
);

S_box S_box_inst (
    .in_S(out_xor),
    .out_S(out_S_box)
);

permutation permutation_inst(
    .in_P(out_S_box),
    .out_P(out_F)
);
endmodule 