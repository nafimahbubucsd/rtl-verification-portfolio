# RTL and verification projects

I studied computer engineering at UC San Diego and work on RTL design and design verification in SystemVerilog.

## [9-bit RISC processor](https://github.com/nafimahbubucsd/rtl-verification-portfolio/tree/main/cpu)

I designed a single-cycle processor with a custom 9-bit instruction set. I wrote fixed- and floating-point conversion programs for it and compared execution cycle by cycle against a Python reference model. That comparison exposed an ALU shift amount that was initialized once instead of updating with its input. The source folder has six RTL modules and three program images. It does not include the course top level, sample ALU, or testbenches.

## [Viterbi decoder](https://github.com/nafimahbubucsd/rtl-verification-portfolio/tree/main/viterbi)

I took a SystemVerilog Viterbi design through synthesis. The design computes branch metrics, runs add–compare–select, stores survivor paths, and traces back to recover the decoded bits. In one test, it recovered all 256 data bits with a single corrupted input bit. The source folder contains the encoder, decoder, and supporting RTL.

## [Synchronous FIFO verification](https://github.com/nafimahbubucsd/rtl-verification-portfolio/tree/main/fifo)

I paired the FIFO RTL with a layered SystemVerilog testbench. The driver and monitor exercise the interface, the scoreboard checks output order, and a covergroup tracks stimulus. The source includes the hex input fixture used by the testbench.

## SystemVerilog verification labs

I exercised APB setup and access sequencing, wrote assertion and counter coverage tests, and practiced calling a C function from a SystemVerilog testbench through DPI-C. The lab code is not included here.
