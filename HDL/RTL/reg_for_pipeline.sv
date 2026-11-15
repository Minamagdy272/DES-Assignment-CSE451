module reg_for_pipeline #(parameter key_width = 56 , parameter last = 0)(
    input logic [1:64] in_text,
    input logic [1:key_width] in_key,
    input logic valid_in ,
    input logic clk,rst,
    output logic [1:64] out_text ,
    output logic [1:key_width] out_key,
    output logic valid_out
);
generate;

if (last)
    begin
        always @ (posedge clk or negedge rst)
            begin
                if (!rst)
                    begin
                        out_text <= 0 ;
                        valid_out <= 0 ;
                    end
                else
                    begin
                        out_text <= in_text ;
                        valid_out <= valid_in ;
                    end
            end
    end
else
    begin
        always @ (posedge clk or negedge rst)
            begin
                if (!rst)
                    begin
                        out_text <= 0;
                        out_key <= 0;
                        valid_out <=0;
                    end
                else
                    begin
                        out_text <= in_text;
                        out_key <= in_key;
                        valid_out <= valid_in;
                    end
            end
    end
endgenerate
endmodule