
transcript file run.log

vlib work

vlog -sv ../RTL/*.sv

vlog -sv ../tb/*.sv

proc run_testbench {testbench} {
    puts "========== BEGIN $testbench =========="
    vsim -quiet work.$testbench
    run -all
    quit -sim
    puts "========== END $testbench ==========\n"
}
#  DES_Pipeline_tb DES_tb
foreach testbench {
    expansion_Permutation_tb
    initial_Permutation_tb
    inverse_Initial_Permutation_tb
    left_Shift_tb
    permutation_tb
    permutation_Choice_1_tb
    permutation_Choice_2_tb
    swap_tb
    S_Box_tb
    xor_logic_tb
    single_round_tb
    DES_dec_tb
    DES_enc_tb
    DES_Pipeline_dec_tb
    DES_Pipeline_enc_tb
    Feistel_tb
    key_scheduler_tb
    DES_tb
    DES_Pipeline_tb
} {
    run_testbench $testbench
}

transcript off

proc finish_simulation {} {
    set log_file [open run.log r]
    set log_text [read $log_file]
    close $log_file

    set error_count [regexp -all -line {^\# \*\* Error:} $log_text]

    puts "\n\nDetected simulator errors: $error_count"

    if {$error_count > 0} {
        quit -f -code 1
    } else {
        quit -f -code 0
    }
}

finish_simulation
