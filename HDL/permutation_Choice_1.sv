module permutation_Choice_1 (
    input logic  [1:64] in_PC1,
    output logic [1:56] out_PC1
);
localparam int index_location [1:56] ;
index_location = [
    57, 49, 41, 33, 25, 17, 9,
    1, 58, 50, 42, 34, 26, 18,
    10, 2, 59, 51, 43, 35, 27,
    19, 11, 3, 60, 52, 44, 36,
    63, 55, 47, 39, 31, 23, 15,
    7, 62, 54, 46, 38, 30, 22,
    14, 6, 61, 53, 45, 37, 29,
    21, 13, 5, 28, 20, 12, 4
];

generate;
    genvar i;
    for (i=0;i<57;i=i+1)
        begin
            out_PC1[i] = in_PC1[index_location[i]];
        end
endgenerate
endmodule