module permutation_Choice_2 (
    input logic [1:56] in_PC2,
    output logic [1:48] out_PC2
);

    localparam int PC2 [1:48] = '{
        14, 17, 11, 24,  1,  5,
         3, 28, 15,  6, 21, 10,
        23, 19, 12,  4, 26,  8,
        16,  7, 27, 20, 13,  2,
        41, 52, 31, 37, 47, 55,
        30, 40, 51, 45, 33, 48,
        44, 49, 39, 56, 34, 53,
        46, 42, 50, 36, 29, 32
    };
    generate;
        for (genvar i = 1; i <= 48; i++) begin
            assign out_PC2 [i] = in_PC2 [PC2 [i]];
        end
    endgenerate

endmodule