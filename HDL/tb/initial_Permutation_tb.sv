module initial_Permutation (
    input logic [1:64] in_IP,
    output logic [1:64] out_IP
);
localparam  int index_location [1:64];
index_location = [
    58, 50, 42, 34, 26, 18, 10, 2,
    60, 52, 44, 36, 28, 20, 12, 4,
    62, 54, 46, 38, 30, 22, 14, 6,
    64, 56, 48, 40, 32, 24, 16, 8,
    57, 49, 41, 33, 25, 17, 9, 1,
    59, 51, 43, 35, 27, 19, 11, 3,
    61, 53, 45, 37, 29, 21, 13, 5,
    63, 55, 47, 39, 31, 23, 15, 7];
    generate;
        genvar i; 
        for (i=1 ; i<65 ; i = i+1)
            begin
                out_IP[i] = in_IP [index_location[i]];
            end
    endgenerate
endmodule