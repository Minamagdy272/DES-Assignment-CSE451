
module left_Shift_tb;

    logic [1:28] in_LS;

    logic [1:28] out_LS1;
    logic [1:28] out_LS2;
    logic [1:28] out_LS3;
    logic [1:28] out_LS4;

    // DUT instances
    left_Shift #(.shift_value(1)) DUT1 (
        .in_LS(in_LS), .out_LS(out_LS1)
    );

    left_Shift #(.shift_value(2)) DUT2 (
        .in_LS(in_LS), .out_LS(out_LS2)
    );

    left_Shift #(.shift_value(3)) DUT3 (
        .in_LS(in_LS), .out_LS(out_LS3)
    );

    left_Shift #(.shift_value(4)) DUT4 (
        .in_LS(in_LS), .out_LS(out_LS4)
    );

    initial begin
        $display("BEGIN left_Shift test");

        in_LS = 28'b1001011010110010110101101011;

        #10;

        $display("Input = %b", in_LS);

        $display("Shift 1 = %b", out_LS1);
        $display("Shift 2 = %b", out_LS2);
        $display("Shift 3 = %b", out_LS3);
        $display("Shift 4 = %b", out_LS4);

        // Check expected outputs
        if (out_LS1 === {in_LS[2:28], in_LS[1:1]})
            $display("Shift 1: PASSED");
        else
            $error("Shift 1: FAILED");

        if (out_LS2 === {in_LS[3:28], in_LS[1:2]})
            $display("Shift 2: PASSED");
        else
            $error("Shift 2: FAILED");

        if (out_LS3 === {in_LS[4:28], in_LS[1:3]})
            $display("Shift 3: PASSED");
        else
            $error("Shift 3: FAILED");

        if (out_LS4 === {in_LS[5:28], in_LS[1:4]})
            $display("Shift 4: PASSED");
        else
            $error("Shift 4: FAILED");

        $display("END left_Shift test");
    end

endmodule
