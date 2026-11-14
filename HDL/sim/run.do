transcript file run.log

vlib work

vlog -sv ../RTL/expansion_Permutation.sv \
          ../RTL/initial_Permutation.sv \
          ../RTL/inverse_Initial_Permutation.sv \
          ../RTL/left_Shift.sv \
          ../RTL/permutation.sv \
          ../RTL/permutation_Choice_1.sv \
          ../RTL/permutation_Choice_2.sv \
          ../RTL/swap.sv \
          ../RTL/S_Box.sv \
          ../RTL/xor_logic.sv

vlog -sv ../tb/expansion_Permutation_tb.sv \
          ../tb/initial_Permutation_tb.sv \
          ../tb/inverse_Initial_Permutation_tb.sv \
          ../tb/left_Shift_tb.sv \
          ../tb/permutation_tb.sv \
          ../tb/permutation_Choice_1_tb.sv \
          ../tb/permutation_Choice_2_tb.sv \
          ../tb/swap_tb.sv \
          ../tb/S_Box_tb.sv \
          ../tb/xor_logic_tb.sv

proc run_testbench {testbench} {
    puts "========== BEGIN $testbench =========="
    vsim -quiet work.$testbench
    run -all
    quit -sim
    puts "========== END $testbench ==========\n"
}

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