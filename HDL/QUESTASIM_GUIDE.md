# QuestaSim Verification Guide

## Prerequisites

- QuestaSim/ModelSim is installed and available through the `vsim` command.
- The working directory is the `HDL\sim` directory.
- RTL sources are in `..\RTL`.
- Testbenches are in `..\tb`.

## Open QuestaSim

Open PowerShell and move to the simulation directory:

```powershell
cd "D:\Kolya\Senior-2\First Semester\Security\Project\DES\DES-Assignment-CSE451\HDL\sim"
```

Launch the QuestaSim GUI:

```powershell
vsim
```

In the QuestaSim Transcript window, run the existing batch script:

```tcl
do run.do
```

Alternatively, launch QuestaSim and run the script directly from PowerShell:

```powershell
cd "D:\Kolya\Senior-2\First Semester\Security\Project\DES\DES-Assignment-CSE451\HDL\sim"
vsim -do run.do
```

The script:

1. Creates the `work` library.
2. Compiles all SystemVerilog RTL files.
3. Compiles all SystemVerilog testbenches.
4. Runs each listed testbench sequentially.
5. Writes the transcript to `run.log`.
6. Counts simulator error messages.
7. Exits with status `0` when no errors are found, or status `1` when errors are found.

At the end of the run, verify the transcript contains:

```text
Detected simulator errors: 0
```

## Run a Testbench with Waveforms

After compilation, load an individual testbench with optimization disabled so
internal DUT signals remain visible:

```tcl
vsim -novopt work.DES_tb
view objects
view wave
add wave -r /DES_tb/*
add wave -r /DES_tb/enc_inst/*
add wave -r /DES_tb/dec_inst/*
run -all
```

For the pipelined DES testbench:

```tcl
quit -sim
vsim -novopt work.DES_Pipeline_tb
view objects
view wave
add wave -r /DES_Pipeline_tb/*
add wave -r /DES_Pipeline_tb/enc_inst/*
add wave -r /DES_Pipeline_tb/dec_inst/*
run -all
```

`quit -sim` closes only the active simulation; the QuestaSim GUI remains open.

## Compile a Single Testbench

From the `HDL\sim` directory:

```tcl
vdel -lib work -all
vlib work
vlog -sv ../RTL/*.sv ../tb/DES_tb.sv
vsim -novopt work.DES_tb
```

Replace `DES_tb.sv` and `DES_tb` with the required testbench filename and
top-level module name.

## Useful Commands

```tcl
run 100 ns
run -all
restart -f
view wave
view objects
quit -sim
```

To inspect available top-level designs:

```tcl
vdir work
```