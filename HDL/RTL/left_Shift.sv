module left_Shift #(parameter shift_value = 1) (
    input logic [1:28] in_LS,
    output logic [1:28] out_LS
);
localparam left_SV = shift_value +1 , right_SV = shift_value ;
generate;
if ( shift_value == 0)
    assign out_LS = in_LS;
else
    assign out_LS = {in_LS[left_SV : 28],in_LS[1:right_SV]};
endgenerate
endmodule