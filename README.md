# RTL and verification projects

I studied computer engineering at UC San Diego and work on RTL design and design verification in SystemVerilog.

## 9-bit RISC processor

I designed a single-cycle processor with a custom 9-bit instruction set. I wrote fixed- and floating-point conversion programs for it and compared execution cycle by cycle against a Python reference model. That comparison exposed an ALU shift amount that was initialized once instead of updating with its input.

## Viterbi decoder

I took a SystemVerilog Viterbi design through synthesis. The design computes branch metrics, runs add–compare–select, stores survivor paths, and traces back to recover the decoded bits. In one test, it recovered all 256 data bits with a single corrupted input bit.

## SystemVerilog verification labs

I exercised APB setup and access sequencing, wrote assertion and counter coverage tests, and practiced calling a C function from a SystemVerilog testbench through DPI-C.

These are project notes. Coursework source, instructor materials, and third-party examples are not included.
