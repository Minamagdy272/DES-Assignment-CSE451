`timescale 1ns/1ps

// ============================================================================
// Self-checking testbench:  DES_Pipeline_enc  ->  DES_Pipeline_dec        (v2)
//
//   plaintext --> [DES_Pipeline_enc] --> ciphertext --> [DES_Pipeline_dec] --> plaintext_out
//   (valid_in)                           (valid)                               (valid_out)
//
// What is new compared with v1
//   * Built-in DES reference model: EVERY transaction's ciphertext is checked
//     (not only the 16 known-answer vectors) and the model is self-tested
//     against the known-answer vectors before the real test starts.
//   * ~10x more random traffic, with a smarter stimulus generator (random,
//     all-0/all-1, sparse, dense, repeated patterns, weak/semi-weak keys,
//     parity-bit-only key changes, single-bit avalanche pairs).
//   * More valid_in patterns: back-to-back, fixed duty cycles, bursts with
//     random gaps, periodic patterns, isolated transactions.
//   * Randomized resets: reset at random points of the pipeline fill/drain,
//     random reset length, valid_in held high during reset.
//   * Reproducible: +SEED=<n>, scalable: +SCALE=<percent> (100 = default size),
//     +DUMP_MODEL=<n> prints "PT KEY CT" lines from the model for cross-checks.
//   * Per-phase result table + coverage counters in the summary.
//
// Checks
//   * Encryptor ciphertext == reference model for every transaction
//   * Decrypted output == original plaintext, in order, for every transaction
//   * valid_out only for transactions that were sent (no spurious valids)
//   * Constant latency for enc and for enc+dec (back-to-back and with bubbles)
//   * No X/Z on outputs while valid, valid_out never X/Z
//   * Reset flushes both pipelines (valid_in is ignored while in reset)
//
// Notes
//   * rst is ACTIVE-LOW (same as the existing pipeline testbenches)
//   * The decryptor needs the key together with its data, so the TB feeds it a
//     delayed copy of the key. The encryptor latency is measured automatically
//     at start-up, so nothing is hard-coded.
//   * Passing checks print nothing; only ERRORs, phase headers and the summary.
// ============================================================================
module DES_Pipeline_tb;

    // ------------------------------------------------------------- parameters
    localparam int MAX_ERR_PRINT = 30;
    localparam int MAX_CYCLES    = 100_000_000;   // watchdog (cycles)

    int seed      = 1;
    int scale_pct = 100;     // +SCALE=<percent>

    function automatic int sc(input int n);
        int v;
        begin
            v = (n * scale_pct) / 100;
            return (v < 1) ? 1 : v;
        end
    endfunction

    // ---------------------------------------------------------------- signals
    logic        clk, rst;
    logic        valid_in;
    logic [1:64] plaintext, key;

    wire  [1:64] enc_ct;            // encryptor output
    wire         enc_valid_out;

    wire  [1:64] dec_key;           // key aligned with the ciphertext
    wire  [1:64] dec_pt;            // decryptor output (named "ciphertext" in the DUT)
    wire         dec_valid_out;

    // -------------------------------------------------------------------- DUTs
    DES_Pipeline_enc enc_inst (
        .clk        (clk),
        .rst        (rst),
        .valid_in   (valid_in),
        .plaintext  (plaintext),
        .key        (key),
        .ciphertext (enc_ct),
        .valid_out  (enc_valid_out)
    );

    DES_Pipeline_dec dec_inst (
        .clk        (clk),
        .rst        (rst),
        .valid_in   (enc_valid_out),
        .plaintext  (enc_ct),       // DUT port names are reused: its input is the ciphertext
        .key        (dec_key),
        .ciphertext (dec_pt),       // ... and its output is the recovered plaintext
        .valid_out  (dec_valid_out)
    );

    // ------------------------------------------------------------------ clock
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // free-running cycle counter (updated at posedge, read at negedge -> no races)
    int cyc = 0;
    always @(posedge clk) begin
        cyc <= cyc + 1;
        if (cyc > MAX_CYCLES) begin
            $display("ERROR: simulation timeout (watchdog)");
            $fatal(1, "watchdog");
        end
    end

    // ------------------------------------------------- key delay line for dec
    int enc_lat = 1;                        // measured in calibrate()
    logic [1:64] key_dly [0:63];

    always @(posedge clk) begin
        key_dly[0] <= key;
        for (int i = 1; i < 64; i++)
            key_dly[i] <= key_dly[i-1];
    end

    assign dec_key = key_dly[enc_lat-1];

    // ======================================================================
    // DES reference model (FIPS 46-3).  Bit 1 = MSB, same as the [1:64] ports.
    // ======================================================================
    // BEGIN DES MODEL
    localparam int IP_T [1:64] = '{
        58,50,42,34,26,18,10, 2, 60,52,44,36,28,20,12, 4,
        62,54,46,38,30,22,14, 6, 64,56,48,40,32,24,16, 8,
        57,49,41,33,25,17, 9, 1, 59,51,43,35,27,19,11, 3,
        61,53,45,37,29,21,13, 5, 63,55,47,39,31,23,15, 7};

    localparam int FP_T [1:64] = '{
        40, 8,48,16,56,24,64,32, 39, 7,47,15,55,23,63,31,
        38, 6,46,14,54,22,62,30, 37, 5,45,13,53,21,61,29,
        36, 4,44,12,52,20,60,28, 35, 3,43,11,51,19,59,27,
        34, 2,42,10,50,18,58,26, 33, 1,41, 9,49,17,57,25};

    localparam int E_T [1:48] = '{
        32, 1, 2, 3, 4, 5,  4, 5, 6, 7, 8, 9,
         8, 9,10,11,12,13, 12,13,14,15,16,17,
        16,17,18,19,20,21, 20,21,22,23,24,25,
        24,25,26,27,28,29, 28,29,30,31,32, 1};

    localparam int P_T [1:32] = '{
        16, 7,20,21,29,12,28,17,  1,15,23,26, 5,18,31,10,
         2, 8,24,14,32,27, 3, 9, 19,13,30, 6,22,11, 4,25};

    localparam int PC1_T [1:56] = '{
        57,49,41,33,25,17, 9,  1,58,50,42,34,26,18,
        10, 2,59,51,43,35,27, 19,11, 3,60,52,44,36,
        63,55,47,39,31,23,15,  7,62,54,46,38,30,22,
        14, 6,61,53,45,37,29, 21,13, 5,28,20,12, 4};

    localparam int PC2_T [1:48] = '{
        14,17,11,24, 1, 5,  3,28,15, 6,21,10,
        23,19,12, 4,26, 8, 16, 7,27,20,13, 2,
        41,52,31,37,47,55, 30,40,51,45,33,48,
        44,49,39,56,34,53, 46,42,50,36,29,32};

    localparam int SHIFT_T [1:16] = '{1,1,2,2,2,2,2,2,1,2,2,2,2,2,2,1};

    // S-boxes flattened: index = box*64 + row*16 + col
    localparam int SBOX_T [0:511] = '{
        // S1
        14, 4,13, 1, 2,15,11, 8, 3,10, 6,12, 5, 9, 0, 7,
         0,15, 7, 4,14, 2,13, 1,10, 6,12,11, 9, 5, 3, 8,
         4, 1,14, 8,13, 6, 2,11,15,12, 9, 7, 3,10, 5, 0,
        15,12, 8, 2, 4, 9, 1, 7, 5,11, 3,14,10, 0, 6,13,
        // S2
        15, 1, 8,14, 6,11, 3, 4, 9, 7, 2,13,12, 0, 5,10,
         3,13, 4, 7,15, 2, 8,14,12, 0, 1,10, 6, 9,11, 5,
         0,14, 7,11,10, 4,13, 1, 5, 8,12, 6, 9, 3, 2,15,
        13, 8,10, 1, 3,15, 4, 2,11, 6, 7,12, 0, 5,14, 9,
        // S3
        10, 0, 9,14, 6, 3,15, 5, 1,13,12, 7,11, 4, 2, 8,
        13, 7, 0, 9, 3, 4, 6,10, 2, 8, 5,14,12,11,15, 1,
        13, 6, 4, 9, 8,15, 3, 0,11, 1, 2,12, 5,10,14, 7,
         1,10,13, 0, 6, 9, 8, 7, 4,15,14, 3,11, 5, 2,12,
        // S4
         7,13,14, 3, 0, 6, 9,10, 1, 2, 8, 5,11,12, 4,15,
        13, 8,11, 5, 6,15, 0, 3, 4, 7, 2,12, 1,10,14, 9,
        10, 6, 9, 0,12,11, 7,13,15, 1, 3,14, 5, 2, 8, 4,
         3,15, 0, 6,10, 1,13, 8, 9, 4, 5,11,12, 7, 2,14,
        // S5
         2,12, 4, 1, 7,10,11, 6, 8, 5, 3,15,13, 0,14, 9,
        14,11, 2,12, 4, 7,13, 1, 5, 0,15,10, 3, 9, 8, 6,
         4, 2, 1,11,10,13, 7, 8,15, 9,12, 5, 6, 3, 0,14,
        11, 8,12, 7, 1,14, 2,13, 6,15, 0, 9,10, 4, 5, 3,
        // S6
        12, 1,10,15, 9, 2, 6, 8, 0,13, 3, 4,14, 7, 5,11,
        10,15, 4, 2, 7,12, 9, 5, 6, 1,13,14, 0,11, 3, 8,
         9,14,15, 5, 2, 8,12, 3, 7, 0, 4,10, 1,13,11, 6,
         4, 3, 2,12, 9, 5,15,10,11,14, 1, 7, 6, 0, 8,13,
        // S7
         4,11, 2,14,15, 0, 8,13, 3,12, 9, 7, 5,10, 6, 1,
        13, 0,11, 7, 4, 9, 1,10,14, 3, 5,12, 2,15, 8, 6,
         1, 4,11,13,12, 3, 7,14,10,15, 6, 8, 0, 5, 9, 2,
         6,11,13, 8, 1, 4,10, 7, 9, 5, 0,15,14, 2, 3,12,
        // S8
        13, 2, 8, 4, 6,15,11, 1,10, 9, 3,14, 5, 0,12, 7,
         1,15,13, 8,10, 3, 7, 4,12, 5, 6,11, 0,14, 9, 2,
         7,11, 4, 1, 9,12,14, 2, 0, 6,10,13,15, 3, 5, 8,
         2, 1,14, 7, 4,10, 8,13,15,12, 9, 0, 3, 5, 6,11};

    // decrypt=0 : encrypt,  decrypt=1 : decrypt
    function automatic logic [1:64] des_crypt(input logic [1:64] blk,
                                              input logic [1:64] k,
                                              input bit          decrypt);
        logic [1:56] cd;
        logic [1:28] c, d;
        logic [1:56] cd2;
        logic [1:48] sub [1:16];
        logic [1:64] ip, pre, res;
        logic [1:32] l, r, nl, sout, pf;
        logic [1:48] ex;
        logic [1:6]  b6;
        logic [3:0]  val;
        int          row, col, idx;
        begin
            // ---- key schedule
            for (int i = 1; i <= 56; i++) cd[i] = k[PC1_T[i]];
            c = cd[1:28];
            d = cd[29:56];
            for (int rnd = 1; rnd <= 16; rnd++) begin
                for (int s = 0; s < SHIFT_T[rnd]; s++) begin
                    c = {c[2:28], c[1]};
                    d = {d[2:28], d[1]};
                end
                cd2 = {c, d};
                for (int i = 1; i <= 48; i++) sub[rnd][i] = cd2[PC2_T[i]];
            end

            // ---- data path
            for (int i = 1; i <= 64; i++) ip[i] = blk[IP_T[i]];
            l = ip[1:32];
            r = ip[33:64];
            for (int rnd = 1; rnd <= 16; rnd++) begin
                for (int i = 1; i <= 48; i++) ex[i] = r[E_T[i]];
                ex = ex ^ sub[decrypt ? (17 - rnd) : rnd];
                for (int sb = 0; sb < 8; sb++) begin
                    b6  = ex[sb*6+1 +: 6];
                    row = {b6[1], b6[6]};
                    col = {b6[2], b6[3], b6[4], b6[5]};
                    idx = sb*64 + row*16 + col;
                    val = SBOX_T[idx];
                    sout[sb*4+1 +: 4] = val;
                end
                for (int i = 1; i <= 32; i++) pf[i] = sout[P_T[i]];
                nl = r;
                r  = l ^ pf;
                l  = nl;
            end
            pre = {r, l};
            for (int i = 1; i <= 64; i++) res[i] = pre[FP_T[i]];
            return res;
        end
    endfunction
    // END DES MODEL

    // ------------------------------------------------------------- scoreboard
    typedef struct {
        logic [1:64] pt;
        logic [1:64] key;
        logic [1:64] exp_ct;   // from the reference model
        int          cyc;
    } txn_t;

    txn_t enc_q [$];
    txn_t dec_q [$];

    int errors       = 0;
    int sent         = 0;
    int lost         = 0;    // in flight when a reset flushed the pipeline
    int enc_checked  = 0;
    int dec_checked  = 0;
    int dec_lat      = -1;   // total enc+dec latency, learned from first output
    int max_inflight = 0;
    int resets       = 0;
    bit mon_en       = 0;

    // coverage counters (what kind of stimulus was actually generated)
    int cov_pt_rand = 0, cov_pt_zero = 0, cov_pt_ones = 0, cov_pt_sparse = 0,
        cov_pt_dense = 0, cov_pt_pattern = 0;
    int cov_key_rand = 0, cov_key_weak = 0, cov_key_parity = 0, cov_key_special = 0;
    int cov_idle_cycles = 0;

    function void err(input string s);
        errors++;
        if (errors <= MAX_ERR_PRINT)
            $display("[%0t] ERROR: %s", $time, s);
        if (errors == MAX_ERR_PRINT)
            $display("[%0t] (further errors suppressed)", $time);
    endfunction

    // ---------------------------------------------------------------- monitor
    txn_t te, td;

    always @(negedge clk) begin
        if (mon_en && rst === 1'b1) begin

            // ---------------- encryptor output ----------------
            if (enc_valid_out === 1'b1) begin
                if (enc_q.size() == 0) begin
                    err("enc: unexpected valid_out (no transaction in flight)");
                end
                else begin
                    te = enc_q.pop_front();
                    enc_checked++;
                    if ((^enc_ct) === 1'bx)
                        err($sformatf("enc: X/Z on ciphertext (PT=%016h KEY=%016h CT=%016h)",
                                      te.pt, te.key, enc_ct));
                    else if (enc_ct !== te.exp_ct)
                        err($sformatf("enc: ciphertext mismatch PT=%016h KEY=%016h EXP=%016h GOT=%016h",
                                      te.pt, te.key, te.exp_ct, enc_ct));
                    if ((cyc - te.cyc) != enc_lat)
                        err($sformatf("enc: latency %0d, expected %0d (PT=%016h)",
                                      cyc - te.cyc, enc_lat, te.pt));
                end
            end
            else if (enc_valid_out !== 1'b0) begin
                err("enc: valid_out is X/Z");
            end

            // ---------------- decryptor output ----------------
            if (dec_valid_out === 1'b1) begin
                if (dec_q.size() == 0) begin
                    err("dec: unexpected valid_out (no transaction in flight)");
                end
                else begin
                    td = dec_q.pop_front();
                    dec_checked++;
                    if ((^dec_pt) === 1'bx)
                        err($sformatf("dec: X/Z on output (PT=%016h KEY=%016h OUT=%016h)",
                                      td.pt, td.key, dec_pt));
                    else if (dec_pt !== td.pt)
                        err($sformatf("dec: MISMATCH PT=%016h KEY=%016h CT=%016h GOT=%016h",
                                      td.pt, td.key, td.exp_ct, dec_pt));

                    if (dec_lat < 0) begin
                        dec_lat = cyc - td.cyc;
                        if (dec_lat <= enc_lat)
                            err($sformatf("dec: total latency %0d not larger than enc latency %0d",
                                          dec_lat, enc_lat));
                    end
                    else if ((cyc - td.cyc) != dec_lat)
                        err($sformatf("dec: latency %0d, expected %0d (PT=%016h)",
                                      cyc - td.cyc, dec_lat, td.pt));
                end
            end
            else if (dec_valid_out !== 1'b0) begin
                err("dec: valid_out is X/Z");
            end
        end
    end

    // ================================================== stimulus generators
    function automatic logic [1:64] rand64();
        return {$urandom(), $urandom()};
    endfunction

    // Weak (4) and semi-weak (12) DES keys
    localparam logic [1:64] WEAK_KEYS [0:15] = '{
        64'h0101010101010101, 64'hFEFEFEFEFEFEFEFE, 64'hE0E0E0E0F1F1F1F1, 64'h1F1F1F1F0E0E0E0E,
        64'h01FE01FE01FE01FE, 64'hFE01FE01FE01FE01, 64'h1FE01FE00EF10EF1, 64'hE01FE01FF10EF10E,
        64'h01E001E001F101F1, 64'hE001E001F101F101, 64'h1FFE1FFE0EFE0EFE, 64'hFE1FFE1FFE0EFE0E,
        64'h011F011F010E010E, 64'h1F011F010E010E01, 64'hE0FEE0FEF1FEF1FE, 64'hFEE0FEE0FEF1FEF1};

    logic [1:64] last_key = 64'h133457799BBCDFF1;

    // data/plaintext generator: mostly random, sometimes "interesting"
    function automatic logic [1:64] gen_data();
        logic [1:64] r;
        logic [31:0] w;
        logic [7:0]  b;
        int sel;
        begin
            if ($urandom_range(99) < 55) begin
                cov_pt_rand++;
                return rand64();
            end
            sel = $urandom_range(7);
            case (sel)
                0: begin cov_pt_zero++;    return 64'h0; end
                1: begin cov_pt_ones++;    return ~64'h0; end
                2: begin cov_pt_sparse++;  return (64'h1 << $urandom_range(63)); end
                3: begin cov_pt_dense++;   return ~(64'h1 << $urandom_range(63)); end
                4: begin cov_pt_sparse++;  return rand64() & rand64() & rand64() & rand64(); end
                5: begin cov_pt_dense++;   return rand64() | rand64() | rand64() | rand64(); end
                6: begin cov_pt_pattern++; b = $urandom(); return {8{b}}; end
                default: begin cov_pt_pattern++; w = $urandom(); return {w, ~w}; end
            endcase
        end
    endfunction

    // key generator: random, weak/semi-weak, special, parity-bit-only change
    function automatic logic [1:64] gen_key();
        logic [1:64] k;
        int sel;
        begin
            sel = $urandom_range(99);
            if (sel < 70) begin
                cov_key_rand++;
                k = rand64();
            end
            else if (sel < 80) begin
                cov_key_weak++;
                k = WEAK_KEYS[$urandom_range(15)];
            end
            else if (sel < 90) begin
                cov_key_parity++;           // only the (ignored) parity bits change
                k = last_key ^ (rand64() & 64'h0101010101010101);
            end
            else begin
                cov_key_special++;
                case ($urandom_range(3))
                    0: k = 64'h0;
                    1: k = ~64'h0;
                    2: k = 64'h1 << $urandom_range(63);
                    default: k = ~(64'h1 << $urandom_range(63));
                endcase
            end
            last_key = k;
            return k;
        end
    endfunction

    // ------------------------------------------------------------ driver tasks
    int max_inflight_chk;

    // Drive one cycle. v=0 gives a bubble (data is don't-care garbage).
    task automatic send(input logic [1:64] pt,
                        input logic [1:64] k,
                        input bit          v);
        txn_t t;
        begin
            @(negedge clk);
            plaintext = pt;
            key       = k;
            valid_in  = v;
            if (v) begin
                t.pt     = pt;
                t.key    = k;
                t.exp_ct = des_crypt(pt, k, 1'b0);
                t.cyc    = cyc;
                enc_q.push_back(t);
                dec_q.push_back(t);
                sent++;
                if (dec_q.size() > max_inflight) max_inflight = dec_q.size();
            end
            else
                cov_idle_cycles++;
        end
    endtask

    task automatic send_rand();
        send(gen_data(), gen_key(), 1'b1);
    endtask

    task automatic idle(input int n);
        begin
            repeat (n) send(rand64(), rand64(), 1'b0);
        end
    endtask

    task automatic drain();
        begin
            idle(4*enc_lat + 20);
        end
    endtask

    // Reset (active-low). Clears the scoreboard and checks valid_out drops.
    // hold_valid=1 keeps valid_in high with garbage data during reset (must be ignored).
    task automatic do_reset(input bit hold_valid = 1'b0, input int len = 3);
        begin
            @(negedge clk);
            #1;
            lost += dec_q.size();
            resets++;
            rst = 1'b0;
            if (hold_valid) begin
                valid_in  = 1'b1;
                plaintext = rand64();
                key       = rand64();
            end
            else
                valid_in = 1'b0;
            enc_q.delete();
            dec_q.delete();
            repeat (len) @(negedge clk);
            #1;
            if (mon_en) begin
                if (enc_valid_out !== 1'b0) err("enc: valid_out not 0 during reset");
                if (dec_valid_out !== 1'b0) err("dec: valid_out not 0 during reset");
            end
            valid_in = 1'b0;
            rst      = 1'b1;
        end
    endtask

    // Measure the encryptor latency with a single transaction.
    task automatic calibrate();
        int  c0;
        bit  found;
        begin
            mon_en = 1'b0;
            do_reset();

            @(negedge clk);
            c0        = cyc;
            plaintext = 64'h0123456789ABCDEF;
            key       = 64'h133457799BBCDFF1;
            valid_in  = 1'b1;

            found = 1'b0;
            for (int i = 0; i < 200 && !found; i++) begin
                @(negedge clk);
                if (i == 0) valid_in = 1'b0;
                if (enc_valid_out === 1'b1) begin
                    found   = 1'b1;
                    enc_lat = cyc - c0;
                end
            end

            if (!found) begin
                $display("FATAL: encryptor valid_out never asserted during calibration");
                $fatal(1, "calibration failed");
            end
            if (enc_lat < 1 || enc_lat > 64) begin
                $display("FATAL: measured encryptor latency %0d out of supported range 1..64", enc_lat);
                $fatal(1, "calibration failed");
            end

            idle(2*enc_lat + 30);      // let everything flush
            do_reset();                // clean state for the real tests
            mon_en = 1'b1;
        end
    endtask

    // ------------------------------------------------------- traffic patterns
    // Fixed duty cycle: prob = percent chance (0..100) that a cycle carries valid data.
    task automatic random_phase(input int n, input int prob);
        int sent_now;
        begin
            sent_now = 0;
            while (sent_now < n) begin
                if ($urandom_range(99) < prob) begin
                    send_rand();
                    sent_now++;
                end
                else
                    send(rand64(), rand64(), 1'b0);
            end
        end
    endtask

    // Bursts of 1..max_burst transactions separated by 0..max_gap idle cycles.
    task automatic bursty_phase(input int n, input int max_burst, input int max_gap);
        int sent_now, blen, glen;
        begin
            sent_now = 0;
            while (sent_now < n) begin
                blen = $urandom_range(1, max_burst);
                for (int i = 0; i < blen && sent_now < n; i++) begin
                    send_rand();
                    sent_now++;
                end
                glen = ($urandom_range(2) == 0) ? 0 : $urandom_range(0, max_gap);
                idle(glen);
            end
        end
    endtask

    // Periodic pattern: 'on' valid cycles followed by 'off' idle cycles.
    task automatic periodic_phase(input int n, input int on_c, input int off_c);
        int sent_now;
        begin
            sent_now = 0;
            while (sent_now < n) begin
                for (int i = 0; i < on_c && sent_now < n; i++) begin
                    send_rand();
                    sent_now++;
                end
                idle(off_c);
            end
        end
    endtask

    // One transaction at a time: next one only after the previous has left the pipeline.
    task automatic isolated_phase(input int n);
        int gap;
        begin
            for (int i = 0; i < n; i++) begin
                send_rand();
                gap = ((dec_lat > 0) ? dec_lat : 2*enc_lat) + $urandom_range(0, 3);
                idle(gap);
            end
        end
    endtask

    // Single-bit avalanche: base + all 64 single-bit plaintext flips, then key flips.
    task automatic avalanche_phase(input int n);
        logic [1:64] p, k;
        begin
            for (int i = 0; i < n; i++) begin
                p = gen_data();
                k = gen_key();
                send(p, k, 1'b1);
                for (int b = 0; b < 64; b++) send(p ^ (64'h1 << b), k, 1'b1);
                for (int b = 0; b < 64; b++) send(p, k ^ (64'h1 << b), 1'b1);
            end
        end
    endtask

    // Randomized resets in the middle of traffic.
    task automatic reset_phase(input int iters);
        int L, prob;
        begin
            for (int it = 0; it < iters; it++) begin
                L    = $urandom_range(1, 2*enc_lat + 6);   // covers fill / first-output / full pipe
                prob = $urandom_range(40, 100);
                random_phase(L, prob);
                do_reset($urandom_range(1), $urandom_range(2, 5));
                if ($urandom_range(1))
                    idle($urandom_range(1, 2*enc_lat + 10));   // nothing may come out
                random_phase($urandom_range(1, 24), 100);      // recovery traffic
            end
        end
    endtask

    // ---------------------------------------------------------- known vectors
    typedef struct packed {
        logic [1:64] plaintext;
        logic [1:64] key;
        logic [1:64] expected_ciphertext;
    } des_txn_t;

    des_txn_t test_vectors [0:15] = '{
        '{64'h0123456789ABCDEF, 64'h133457799BBCDFF1, 64'h85E813540F0AB405},
        '{64'h0000000000000000, 64'h0000000000000000, 64'h8CA64DE9C1B123A7},
        '{64'hFFFFFFFFFFFFFFFF, 64'hFFFFFFFFFFFFFFFF, 64'h7359B2163E4EDC58},
        '{64'h0000000000000000, 64'hFFFFFFFFFFFFFFFF, 64'hCAAAAF4DEAF1DBAE},
        '{64'hFFFFFFFFFFFFFFFF, 64'h0000000000000000, 64'h355550B2150E2451},
        '{64'h3000000000000000, 64'h0000000000000000, 64'h6087C2023624230A},
        '{64'h1111111111111111, 64'h1111111111111111, 64'hF40379AB9E0EC533},
        '{64'h0123456789ABCDEF, 64'h0123456789ABCDEF, 64'h56CC09E7CFDC4CEF},
        '{64'hFEDCBA9876543210, 64'h0123456789ABCDEF, 64'h12C626AF058B433B},
        '{64'h7CA110454A1A6E57, 64'h01A1D6D039776742, 64'h3B569409D0FF5DA7},
        '{64'h0131D9619DC1376E, 64'h5CD54CA83DEF57DA, 64'h2C41CFC89FA55187},
        '{64'h07A1133E4A0B2686, 64'h0248D43806F67172, 64'h0B00D574CB636F79},
        '{64'h3849674C2602319E, 64'h51454B582DDF440A, 64'h2ECC30527EF22582},
        '{64'h04B915BA43FEB5B6, 64'h42FD443059577FA2, 64'h2AA7CD48FE964D4B},
        '{64'h0113B970FD34F2CE, 64'h059B5E0851CF143A, 64'h0AA4796846D8096E},
        '{64'h0170F175468FB5E6, 64'h0756D8E0774761D2, 64'h8D3C438B57D05E5B}
    };

    // ------------------------------------------------------ phase bookkeeping
    string ph_name [$];
    int    ph_txn  [$];
    int    ph_err  [$];
    int    ph_sent0, ph_err0;

    task automatic begin_phase(input string nm);
        begin
            ph_name.push_back(nm);
            ph_sent0 = sent;
            ph_err0  = errors;
            $display("--- %s ---", nm);
        end
    endtask

    task automatic end_phase();
        begin
            drain();
            ph_txn.push_back(sent - ph_sent0);
            ph_err.push_back(errors - ph_err0);
        end
    endtask

    // ------------------------------------------------------------------- main
    logic [1:64] fixed_key, fixed_pt, mp, mk;
    int          dump_n;

    initial begin
        // initial values
        rst       = 1'b0;
        valid_in  = 1'b0;
        plaintext = '0;
        key       = '0;
        for (int i = 0; i < 64; i++) key_dly[i] = '0;

        void'($value$plusargs("SEED=%d",  seed));
        void'($value$plusargs("SCALE=%d", scale_pct));
        void'($urandom(seed));

        // optional: dump model results so they can be cross-checked with another DES implementation
        if ($value$plusargs("DUMP_MODEL=%d", dump_n)) begin
            for (int i = 0; i < dump_n; i++) begin
                mp = rand64();
                mk = rand64();
                $display("MODEL %016h %016h %016h", mp, mk, des_crypt(mp, mk, 1'b0));
            end
            $finish;
        end

        $display("==================================================");
        $display("  Pipelined DES enc -> dec self-checking testbench v2");
        $display("  seed = %0d, scale = %0d%%", seed, scale_pct);
        $display("==================================================");

        // ---- reference model self-test ----------------------------------
        foreach (test_vectors[i]) begin
            if (des_crypt(test_vectors[i].plaintext, test_vectors[i].key, 1'b0)
                    !== test_vectors[i].expected_ciphertext) begin
                $display("FATAL: reference model self-test failed on known vector %0d", i);
                $fatal(1, "model self-test");
            end
            if (des_crypt(test_vectors[i].expected_ciphertext, test_vectors[i].key, 1'b1)
                    !== test_vectors[i].plaintext) begin
                $display("FATAL: reference model decrypt self-test failed on known vector %0d", i);
                $fatal(1, "model self-test");
            end
        end

        // ---- calibration -------------------------------------------------
        calibrate();
        $display("Measured encryptor latency: %0d cycles", enc_lat);

        // ---- 1) known-answer vectors, back-to-back -----------------------
        begin_phase("P1 known-answer vectors, back-to-back");
        foreach (test_vectors[i])
            send(test_vectors[i].plaintext, test_vectors[i].key, 1'b1);
        end_phase();

        // ---- 2) known-answer vectors with bubbles between each -----------
        begin_phase("P2 known-answer vectors, random bubbles");
        foreach (test_vectors[i]) begin
            send(test_vectors[i].plaintext, test_vectors[i].key, 1'b1);
            idle($urandom_range(3));
        end
        end_phase();

        // ---- 3) directed corner cases ------------------------------------
        begin_phase("P3 directed corner cases + weak/semi-weak keys");
        send(64'h0000000000000000, 64'h0000000000000000, 1'b1);
        send(64'hFFFFFFFFFFFFFFFF, 64'hFFFFFFFFFFFFFFFF, 1'b1);
        send(64'h0000000000000000, 64'hFFFFFFFFFFFFFFFF, 1'b1);
        send(64'hFFFFFFFFFFFFFFFF, 64'h0000000000000000, 1'b1);
        send(64'hAAAAAAAAAAAAAAAA, 64'h5555555555555555, 1'b1);
        send(64'h5555555555555555, 64'hAAAAAAAAAAAAAAAA, 1'b1);
        send(64'h00000000FFFFFFFF, 64'hFFFFFFFF00000000, 1'b1);
        send(64'hFFFFFFFF00000000, 64'h00000000FFFFFFFF, 1'b1);
        send(64'hDEADBEEFCAFEBABE, 64'h0F1571C947D9E859, 1'b1);
        foreach (WEAK_KEYS[i]) begin
            send(64'h0123456789ABCDEF, WEAK_KEYS[i], 1'b1);
            send(64'h0000000000000000, WEAK_KEYS[i], 1'b1);
            send(64'hFFFFFFFFFFFFFFFF, WEAK_KEYS[i], 1'b1);
            send(rand64(),             WEAK_KEYS[i], 1'b1);
        end
        end_phase();

        // ---- 4) walking ones/zeros, back-to-back -------------------------
        begin_phase("P4 walking ones/zeros on plaintext and key");
        fixed_key = 64'h133457799BBCDFF1;
        for (int b = 0; b < 64; b++) begin
            send(64'h1 << b,    fixed_key, 1'b1);
            send(~(64'h1 << b), fixed_key, 1'b1);
        end
        fixed_pt = 64'h0123456789ABCDEF;
        for (int b = 0; b < 64; b++) begin
            send(fixed_pt, 64'h1 << b,    1'b1);
            send(fixed_pt, ~(64'h1 << b), 1'b1);
        end
        for (int b = 0; b < 64; b++) begin       // walking key, all-zero / all-one data
            send(64'h0,  64'h1 << b, 1'b1);
            send(~64'h0, ~(64'h1 << b), 1'b1);
        end
        end_phase();

        // ---- 5) single-bit avalanche -------------------------------------
        begin_phase("P5 single-bit avalanche (plaintext and key flips)");
        avalanche_phase(sc(60));
        end_phase();

        // ---- 6) random back-to-back --------------------------------------
        begin_phase("P6 random back-to-back");
        random_phase(sc(30000), 100);
        end_phase();

        // ---- 7) random with different duty cycles ------------------------
        begin_phase("P7 random with duty cycles 95/75/50/25/10/2 %");
        random_phase(sc(5000), 95);
        random_phase(sc(5000), 75);
        random_phase(sc(5000), 50);
        random_phase(sc(4000), 25);
        random_phase(sc(3000), 10);
        random_phase(sc(500),  2);
        end_phase();

        // ---- 8) bursty traffic -------------------------------------------
        begin_phase("P8 bursty traffic (random burst lengths and gaps)");
        bursty_phase(sc(10000), 8,  8);
        bursty_phase(sc(10000), 40, 40);
        bursty_phase(sc(5000),  2,  60);
        end_phase();

        // ---- 9) periodic valid patterns ----------------------------------
        begin_phase("P9 periodic valid patterns");
        periodic_phase(sc(2000), 1, 1);
        periodic_phase(sc(2000), 2, 1);
        periodic_phase(sc(2000), 1, 2);
        periodic_phase(sc(2000), 3, 5);
        periodic_phase(sc(1000), 1, enc_lat);
        periodic_phase(sc(1000), 1, enc_lat + 1);
        end_phase();

        // ---- 10) isolated transactions -----------------------------------
        begin_phase("P10 isolated transactions (one in flight at a time)");
        isolated_phase(sc(400));
        end_phase();

        // ---- 11) same key / same plaintext / key every cycle -------------
        begin_phase("P11 same-key, same-plaintext, key-every-cycle streams");
        for (int rep = 0; rep < sc(10); rep++) begin
            fixed_key = rand64();
            for (int n = 0; n < 300; n++) send(gen_data(), fixed_key, 1'b1);
            fixed_pt = gen_data();
            for (int n = 0; n < 300; n++) send(fixed_pt, rand64(), 1'b1);
            for (int n = 0; n < 200; n++) send(64'h0123456789ABCDEF, rand64(), 1'b1);
            for (int n = 0; n < 200; n++) send(fixed_pt, fixed_key, 1'b1);   // identical back-to-back
        end
        end_phase();

        // ---- 12) mixed stimulus (generator modes) ------------------------
        begin_phase("P12 mixed corner-biased stimulus, back-to-back and with bubbles");
        for (int n = 0; n < sc(20000); n++) send_rand();
        random_phase(sc(10000), 60);
        end_phase();

        // ---- 13) randomized resets in the middle of traffic --------------
        begin_phase("P13 randomized mid-stream resets and recovery");
        reset_phase(sc(120));
        end_phase();

        // ---- 14) final long random burst after all the resets ------------
        begin_phase("P14 final random back-to-back after resets");
        random_phase(sc(10000), 100);
        end_phase();

        // ---- summary -----------------------------------------------------
        idle(10);
        $display("==================================================");
        $display("  Per-phase results (transactions sent / errors)");
        foreach (ph_name[i])
            $display("    %-62s %7d / %0d", ph_name[i], ph_txn[i], ph_err[i]);
        $display("--------------------------------------------------");
        $display("  Transactions sent (total)      : %0d", sent);
        $display("  Lost to resets (flushed)       : %0d", lost);
        $display("  Encryptor outputs checked      : %0d (every one vs. reference model)", enc_checked);
        $display("  Decryptor outputs checked      : %0d", dec_checked);
        $display("  Encryptor latency              : %0d cycles", enc_lat);
        $display("  Enc+Dec total latency          : %0d cycles", dec_lat);
        $display("  Max transactions in flight     : %0d", max_inflight);
        $display("  Resets applied                 : %0d", resets);
        $display("  Idle (bubble) cycles           : %0d", cov_idle_cycles);
        $display("  PT kinds   rand/zero/ones/sparse/dense/pattern : %0d/%0d/%0d/%0d/%0d/%0d",
                 cov_pt_rand, cov_pt_zero, cov_pt_ones, cov_pt_sparse, cov_pt_dense, cov_pt_pattern);
        $display("  Key kinds  rand/weak/parity-only/special       : %0d/%0d/%0d/%0d",
                 cov_key_rand, cov_key_weak, cov_key_parity, cov_key_special);
        $display("  Left in enc/dec queues         : %0d / %0d", enc_q.size(), dec_q.size());
        $display("  Errors                         : %0d", errors);

        if (sent != dec_checked + lost + dec_q.size())
            err("accounting: sent != decrypted + lost + in-queue");

        if (errors == 0 && enc_q.size() == 0 && dec_q.size() == 0 && dec_checked > 0) begin
            $display("  RESULT: *** ALL TESTS PASSED ***");
            $display("==================================================");
            $stop;
        end
        else begin
            $display("  RESULT: *** TEST FAILED ***");
            $display("==================================================");
            $fatal(1, "TEST FAILED");
        end
    end

endmodule