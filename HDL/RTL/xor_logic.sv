module xor_logic #(parameter DATA_WIDTH = 32)(
    input logic [1:DATA_WIDTH]  in_xor1,in_xor2,
    output logic [1:DATA_WIDTH] out_xor
);

assign out_xor = in_xor1 ^ in_xor2;

endmodule