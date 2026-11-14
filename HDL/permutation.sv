module  permutation (
    input logic [1:32] in_P,
    output logic [1:32] out_P
);
localparam int index_location [1:32] = '{
    16, 7, 20, 21,
    29, 12, 28, 17,
    1, 15, 23, 26,
    5, 18, 31, 10,
    2, 8, 24, 14,
    32, 27, 3, 9,
    19, 13, 30, 6,
    22, 11, 4, 25
};
generate;
    genvar i ;
    for (i=1 ; i < 33 ; i = i+1)
        begin
            assign out_P [i] = in_P[index_location[i]];
        end
endgenerate
endmodule