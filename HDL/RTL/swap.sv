module swap (
    input logic [1:64] in_SWAP,
    output logic [1:64] out_SWAP
);
    assign out_SWAP = {in_SWAP [33:64], in_SWAP [1:32]};
endmodule