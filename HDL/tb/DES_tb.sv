`timescale 1ns/1ps

// ============================================================================
// Self-checking testbench for DES_enc -> DES_dec
//   plaintext --> [DES_enc] --> ciphertext --> [DES_dec] --> plaintext_out
//   Checks: plaintext_out == plaintext for every test.
//   Extra checks: known-answer vectors, complementation property,
//                 parity-bit independence, ciphertext sanity.
// Both DUTs are combinational, so we apply inputs, wait, then compare.
// ============================================================================
module DES_tb;

    // ------------------------------------------------------------------ DUT IO
    logic [1:64] plaintext;
    logic [1:64] key;
    wire  [1:64] ciphertext;
    wire  [1:64] plaintext_out;

    // Enc output feeds Dec input directly
    DES_enc enc_inst (
        .plaintext  (plaintext),
        .key        (key),
        .ciphertext (ciphertext)
    );

    DES_dec dec_inst (
        .ciphertext (ciphertext),
        .key        (key),
        .plaintext  (plaintext_out)
    );

    // ------------------------------------------------------------- Scoreboard
    int unsigned total_tests = 0;
    int unsigned pass_count  = 0;
    int unsigned fail_count  = 0;

    localparam int NUM_RANDOM   = 5000;
    localparam int SETTLE_DELAY = 10;   // ns, enough for combinational logic

    // Apply a vector, wait, and check enc->dec round trip
    task automatic run_test(input logic [1:64] pt,
                            input logic [1:64] k,
                            input string       name);
        logic [1:64] ct_seen;
        begin
            plaintext = pt;
            key       = k;
            #(SETTLE_DELAY);
            ct_seen = ciphertext;
            total_tests++;

            if (^{plaintext_out, ct_seen} === 1'bx) begin
                fail_count++;
                $display("[%0t] FAIL (X/Z) %s : PT=%016h KEY=%016h CT=%016h PT_OUT=%016h",
                         $time, name, pt, k, ct_seen, plaintext_out);
            end
            else if (plaintext_out !== pt) begin
                fail_count++;
                $display("[%0t] FAIL %s : PT=%016h KEY=%016h CT=%016h PT_OUT=%016h",
                         $time, name, pt, k, ct_seen, plaintext_out);
            end
            else begin
                pass_count++;
            end
        end
    endtask

    // Round trip + compare ciphertext against expected value (known answer)
    task automatic run_kat(input logic [1:64] pt,
                           input logic [1:64] k,
                           input logic [1:64] expected_ct,
                           input string       name);
        begin
            plaintext = pt;
            key       = k;
            #(SETTLE_DELAY);
            total_tests++;

            if (ciphertext !== expected_ct) begin
                fail_count++;
                $display("[%0t] FAIL KAT %s : PT=%016h KEY=%016h CT=%016h EXPECTED=%016h",
                         $time, name, pt, k, ciphertext, expected_ct);
            end
            else if (plaintext_out !== pt) begin
                fail_count++;
                $display("[%0t] FAIL KAT-DEC %s : PT=%016h KEY=%016h CT=%016h PT_OUT=%016h",
                         $time, name, pt, k, ciphertext, plaintext_out);
            end
            else begin
                pass_count++;
            end
        end
    endtask

    // DES complementation property: DES(~K, ~P) = ~DES(K, P)
    task automatic run_complement_test(input logic [1:64] pt,
                                       input logic [1:64] k,
                                       input string       name);
        logic [1:64] ct1, ct2;
        begin
            plaintext = pt;  key = k;
            #(SETTLE_DELAY);
            ct1 = ciphertext;

            plaintext = ~pt; key = ~k;
            #(SETTLE_DELAY);
            ct2 = ciphertext;

            total_tests++;
            if (ct2 !== ~ct1) begin
                fail_count++;
                $display("[%0t] FAIL COMPLEMENT %s : PT=%016h KEY=%016h CT=%016h CT(~,~)=%016h",
                         $time, name, pt, k, ct1, ct2);
            end
            else if (plaintext_out !== ~pt) begin
                fail_count++;
                $display("[%0t] FAIL COMPLEMENT-DEC %s : ~PT=%016h PT_OUT=%016h",
                         $time, name, ~pt, plaintext_out);
            end
            else begin
                pass_count++;
            end
        end
    endtask

    // Key parity bits (LSB of each byte) must not affect the result
    task automatic run_parity_test(input logic [1:64] pt,
                                   input logic [1:64] k,
                                   input logic [1:64] parity_flip,
                                   input string       name);
        logic [1:64] ct1, ct2;
        logic [1:64] mask;
        begin
            mask = parity_flip & 64'h0101010101010101;

            plaintext = pt; key = k;
            #(SETTLE_DELAY);
            ct1 = ciphertext;

            key = k ^ mask;
            #(SETTLE_DELAY);
            ct2 = ciphertext;

            total_tests++;
            if (ct1 !== ct2) begin
                fail_count++;
                $display("[%0t] FAIL PARITY %s : PT=%016h KEY=%016h KEY'=%016h CT=%016h CT'=%016h",
                         $time, name, pt, k, k ^ mask, ct1, ct2);
            end
            else if (plaintext_out !== pt) begin
                fail_count++;
                $display("[%0t] FAIL PARITY-DEC %s : PT=%016h PT_OUT=%016h",
                         $time, name, pt, plaintext_out);
            end
            else begin
                pass_count++;
            end
        end
    endtask

    // Sanity: encryption must actually change the data (not a pass-through)
    task automatic run_not_passthrough_test(input logic [1:64] pt,
                                            input logic [1:64] k,
                                            input string       name);
        begin
            plaintext = pt; key = k;
            #(SETTLE_DELAY);
            total_tests++;
            if (ciphertext === pt) begin
                fail_count++;
                $display("[%0t] FAIL PASSTHROUGH %s : CT == PT == %016h", $time, name, pt);
            end
            else if (plaintext_out !== pt) begin
                fail_count++;
                $display("[%0t] FAIL PASSTHROUGH-DEC %s : PT=%016h PT_OUT=%016h",
                         $time, name, pt, plaintext_out);
            end
            else
                pass_count++;
        end
    endtask

    // 64-bit random helper
    function automatic logic [1:64] rand64();
        return {$urandom(), $urandom()};
    endfunction

    // ----------------------------------------------------------- Main stimulus
    logic [1:64] rpt, rkey;
    logic [1:64] weak_keys [0:3];
    logic [1:64] semi_weak [0:11];

    initial begin
        plaintext = '0;
        key       = '0;
        #5;

        $display("==================================================");
        $display("  DES enc -> dec self-checking testbench");
        $display("==================================================");

        // ------------------------------------------------------------------
        // 1) Known-answer tests (classic published DES vectors)
        //    Note: if these fail but the round-trip tests pass, check the
        //    bit-numbering convention / permutation tables of your DUT.
        // ------------------------------------------------------------------
        $display("--- Known answer tests ---");
        run_kat(64'h0123456789ABCDEF, 64'h133457799BBCDFF1, 64'h85E813540F0AB405, "KAT1 (classic example)");
        run_kat(64'h0000000000000000, 64'h0000000000000000, 64'h8CA64DE9C1B123A7, "KAT2 (all zeros)");
        run_kat(64'hFFFFFFFFFFFFFFFF, 64'hFFFFFFFFFFFFFFFF, 64'h7359B2163E4EDC58, "KAT3 (all ones)");
        run_kat(64'h1000000000000001, 64'h3000000000000000, 64'h958E6E627A05557B, "KAT4");
        run_kat(64'h8000000000000000, 64'h0101010101010101, 64'h95F8A5E5DD31D900, "KAT5 (variable PT)");

        // ------------------------------------------------------------------
        // 2) Directed round-trip tests
        // ------------------------------------------------------------------
        $display("--- Directed tests ---");
        run_test(64'h0000000000000000, 64'h0000000000000000, "zeros/zeros");
        run_test(64'hFFFFFFFFFFFFFFFF, 64'hFFFFFFFFFFFFFFFF, "ones/ones");
        run_test(64'h0000000000000000, 64'hFFFFFFFFFFFFFFFF, "zeros/ones");
        run_test(64'hFFFFFFFFFFFFFFFF, 64'h0000000000000000, "ones/zeros");
        run_test(64'hAAAAAAAAAAAAAAAA, 64'h5555555555555555, "AA/55");
        run_test(64'h5555555555555555, 64'hAAAAAAAAAAAAAAAA, "55/AA");
        run_test(64'h0123456789ABCDEF, 64'hFEDCBA9876543210, "inc/dec pattern");
        run_test(64'hFEDCBA9876543210, 64'h0123456789ABCDEF, "dec/inc pattern");
        run_test(64'h00000000FFFFFFFF, 64'hFFFFFFFF00000000, "half/half");
        run_test(64'hFFFFFFFF00000000, 64'h00000000FFFFFFFF, "half/half swapped");
        run_test(64'hDEADBEEFCAFEBABE, 64'h0F1571C947D9E859, "deadbeef");
        run_test(64'h8000000000000000, 64'h0000000000000000, "PT MSB only");
        run_test(64'h0000000000000001, 64'h0000000000000000, "PT LSB only");

        // ------------------------------------------------------------------
        // 3) Walking-one / walking-zero plaintext (fixed key)
        // ------------------------------------------------------------------
        $display("--- Walking plaintext tests ---");
        for (int b = 0; b < 64; b++) begin
            run_test(64'h1 << b,   64'h133457799BBCDFF1, $sformatf("walk1 PT bit %0d", b));
            run_test(~(64'h1 << b), 64'h133457799BBCDFF1, $sformatf("walk0 PT bit %0d", b));
        end

        // ------------------------------------------------------------------
        // 4) Walking-one / walking-zero key (fixed plaintext)
        // ------------------------------------------------------------------
        $display("--- Walking key tests ---");
        for (int b = 0; b < 64; b++) begin
            run_test(64'h0123456789ABCDEF, 64'h1 << b,    $sformatf("walk1 KEY bit %0d", b));
            run_test(64'h0123456789ABCDEF, ~(64'h1 << b), $sformatf("walk0 KEY bit %0d", b));
        end

        // ------------------------------------------------------------------
        // 5) Weak and semi-weak keys (enc/dec must still round-trip)
        // ------------------------------------------------------------------
        $display("--- Weak / semi-weak key tests ---");
        weak_keys[0] = 64'h0101010101010101;
        weak_keys[1] = 64'hFEFEFEFEFEFEFEFE;
        weak_keys[2] = 64'hE0E0E0E0F1F1F1F1;
        weak_keys[3] = 64'h1F1F1F1F0E0E0E0E;

        semi_weak[0]  = 64'h01FE01FE01FE01FE;  semi_weak[1]  = 64'hFE01FE01FE01FE01;
        semi_weak[2]  = 64'h1FE01FE00EF10EF1;  semi_weak[3]  = 64'hE01FE01FF10EF10E;
        semi_weak[4]  = 64'h01E001E001F101F1;  semi_weak[5]  = 64'hE001E001F101F101;
        semi_weak[6]  = 64'h1FFE1FFE0EFE0EFE;  semi_weak[7]  = 64'hFE1FFE1FFE0EFE0E;
        semi_weak[8]  = 64'h011F011F010E010E;  semi_weak[9]  = 64'h1F011F010E010E01;
        semi_weak[10] = 64'hE0FEE0FEF1FEF1FE;  semi_weak[11] = 64'hFEE0FEE0FEF1FEF1;

        foreach (weak_keys[i]) begin
            run_test(64'h0123456789ABCDEF, weak_keys[i], $sformatf("weak key %0d", i));
            run_test(rand64(),             weak_keys[i], $sformatf("weak key %0d rand", i));
        end
        foreach (semi_weak[i]) begin
            run_test(64'h0123456789ABCDEF, semi_weak[i], $sformatf("semi-weak key %0d", i));
            run_test(rand64(),             semi_weak[i], $sformatf("semi-weak key %0d rand", i));
        end

        // ------------------------------------------------------------------
        // 6) Complementation property & parity-bit independence
        // ------------------------------------------------------------------
        $display("--- Property tests (complement, parity) ---");
        for (int n = 0; n < 200; n++) begin
            rpt  = rand64();
            rkey = rand64();
            run_complement_test(rpt, rkey, $sformatf("complement #%0d", n));
            run_parity_test    (rpt, rkey, rand64(), $sformatf("parity #%0d", n));
        end

        // ------------------------------------------------------------------
        // 7) Random tests
        // ------------------------------------------------------------------
        $display("--- Random tests (%0d) ---", NUM_RANDOM);
        for (int n = 0; n < NUM_RANDOM; n++) begin
            rpt  = rand64();
            rkey = rand64();
            run_test(rpt, rkey, $sformatf("random #%0d", n));
        end

        // Random plaintexts with one fixed random key (many blocks, same key)
        rkey = rand64();
        for (int n = 0; n < 1000; n++)
            run_test(rand64(), rkey, $sformatf("same-key random #%0d", n));

        // Same plaintext with many random keys
        rpt = rand64();
        for (int n = 0; n < 1000; n++)
            run_test(rpt, rand64(), $sformatf("same-pt random #%0d", n));

        // Sanity: ciphertext is not a pass-through
        for (int n = 0; n < 100; n++)
            run_not_passthrough_test(rand64(), rand64(), $sformatf("not-passthrough #%0d", n));

        // ------------------------------------------------------------------
        // Summary
        // ------------------------------------------------------------------
        #10;
        $display("==================================================");
        $display("  TOTAL : %0d", total_tests);
        $display("  PASS  : %0d", pass_count);
        $display("  FAIL  : %0d", fail_count);
        if (fail_count == 0 && pass_count == total_tests)
            $display("  RESULT: *** ALL TESTS PASSED ***");
        else
            $display("  RESULT: *** TEST FAILED ***");
        $display("==================================================");
        $stop;
    end

    // Watchdog
    initial begin
        #100_000_000;
        $display("ERROR: simulation timeout");
        $stop;
    end

endmodule