# Synchronous FIFO verification

- `synchronous_fifo.sv`: FIFO RTL.
- `fifo_tb.sv`: layered SystemVerilog testbench with a generator, driver, monitor, scoreboard, and functional coverage.
- `input_values_for_fifo.txt`: hex stimulus loaded by the testbench.

Compile the RTL and testbench with a SystemVerilog simulator that supports classes and covergroups. Select `tb` as the top and run from this directory so the fixture can be found. This is the original demo; the full check uses a fixed-width pointer expression, so arbitrary FIFO depths are not claimed.
