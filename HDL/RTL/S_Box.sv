module S_box (
    input logic [1:48] in_S,
    output logic [1:32] out_S
);
    localparam int S1 [0:3] [0:15] = '{
        '{14, 4, 13, 1, 2, 15, 11, 8, 3, 10, 6, 12, 5, 9, 0, 7},
        '{0, 15, 7, 4, 14, 2, 13, 1, 10, 6, 12, 11, 9, 5, 3, 8},
        '{4, 1, 14, 8, 13, 6, 2, 11, 15, 12, 9, 7, 3, 10, 5, 0},
        '{15, 12, 8, 2, 4, 9, 1, 7, 5, 11, 3, 14, 10 ,0 ,6 ,13}
    };
    localparam int S2 [0:3] [0:15] = '{
        '{15, 1, 8, 14, 6, 11, 3, 4, 9, 7, 2, 13, 12, 0, 5, 10},
        '{3, 13, 4, 7, 15, 2, 8, 14, 12, 0, 1, 10, 6 ,9 ,11 ,5},
        '{0 ,14 ,7 ,11 ,10 ,4 ,13 ,1 ,5 ,8 ,12 ,6 ,9 ,3 ,2 ,15},
        '{13 ,8 ,10 ,1 ,3 ,15 ,4 ,2 ,11 ,6 ,7 ,12 ,0 ,5 ,14 ,9}
    };
    localparam int S3 [0:3] [0:15] = '{
        '{10 ,0 ,9 ,14 ,6 ,3 ,15 ,5 ,1 ,13 ,12 ,7 ,11 ,4 ,2 ,8},
        '{13 ,7 ,0 ,9 ,3 ,4 ,6 ,10 ,2 ,8 ,5 ,14 ,12 ,11 ,15 ,1},
        '{13 ,6 ,4 ,9 ,8 ,15 ,3 ,0 ,11 ,1 ,2 ,12, 5, 10, 14, 7},
        '{1, 10, 13, 0, 6, 9, 8, 7, 4, 15, 14, 3, 11, 5, 2, 12}
    };
    localparam int S4 [0:3] [0:15] = '{
        '{7, 13, 14, 3, 0, 6, 9, 10, 1, 2, 8, 5, 11, 12, 4, 15},
        '{13 ,8 ,11 ,5 ,6 ,15 ,0 ,3 ,4 ,7 ,2 ,12 ,1 ,10 ,14 ,9},
        '{10 ,6 ,9 ,0 ,12 ,11 ,7 ,13 ,15 ,1 ,3 ,14 ,5 ,2 ,8 ,4},
        '{3 ,15 ,0 ,6 ,10 ,1 ,13 ,8 ,9 ,4 ,5 ,11 ,12 ,7 ,2 ,14}
    };

    logic [1:6] row;
    logic [1:4] col;
    
    assign row = {in_S[1], in_S[6]};
    assign col = in_S[2:5];

    logic [1:4] out_S1, out_S2, out_S3, out_S4;

    always_comb begin
        out_S1 = S1[row][col];
        out_S2 = S2[row][col];
        out_S3 = S3[row][col];
        out_S4 = S4[row][col];
    end

    assign out_S = {out_S1, out_S2, out_S3, out_S4};
    
    
endmodule


/*
always_comb begin
        row = {in_S[1], in_S[6]};
        col = in_S[2:5];

        case (row)
            2'b00: sbox_out = S1[col];
            2'b01: sbox_out = S2[col];
            2'b10: sbox_out = S3[col];
            2'b11: sbox_out = S4[col];
            default: sbox_out = 4'b0000; // Default case to avoid latches
        endcase
    end

    assign out_S = {sbox_out, sbox_out}; // Concatenate the output from the S-boxes
    */