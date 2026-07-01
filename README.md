# Asynchronous FIFO Verification Project

This project implements a simple asynchronous FIFO design in SystemVerilog and includes a basic verification environment to test its behavior across separate write and read clock domains.

## Project Overview

The design contains:
- an asynchronous FIFO datapath with separate read and write clock domains
- pointer logic for write and read operations
- gray-code pointer synchronization across clock domains
- a simple testbench with driver, monitor, scoreboard, and reference model

## Key Files

- [design.sv](design.sv) - Top-level DUT module for the asynchronous FIFO
- [testbench.sv](testbench.sv) - Testbench, interface definition, clock generation, and DUT instantiation
- [fifo.sv](fifo.sv) - FIFO memory implementation
- [wr_ptr.sv](wr_ptr.sv) - Write pointer logic
- [rd_ptr.sv](rd_ptr.sv) - Read pointer logic
- [syn.sv](syn.sv) - Synchronizer used for pointer crossing
- [bin2_gray.sv](bin2_gray.sv) - Gray-code conversion and monitoring helpers
- [transaction.sv](transaction.sv) - Transaction class used by the verification environment
- [driver.sv](driver.sv) - Drives write/read transactions to the DUT
- [monitor.sv](monitor.sv) - Observes DUT activity and sends transactions to the scoreboard
- [scoreboard.sv](scoreboard.sv) - Compares monitored behavior with the reference model
- [reference_model.sv](reference_model.sv) - Reference model for expected FIFO behavior
- [env.sv](env.sv) - Environment that connects the verification components
- [test.sv](test.sv) - Top-level test class that runs the simulation
- [run.sh](run.sh) - Helper script to compile and run the simulation

## How to Run

From the project root, run:

```bash
./run.sh
```

This script uses Xcelium to compile and run the design.

You can also run the simulation directly with:

```bash
xrun -Q -unbuffered -timescale 1ns/1ns -sysv -access +rw design.sv testbench.sv
```

## What the Testbench Checks

The verification environment is designed to validate:
- correct write and read pointer updates
- empty/full flag behavior
- correct data storage and retrieval
- synchronization behavior between clock domains

## Notes

- This project expects Xcelium (or a compatible simulator) to be available in the environment.
- The provided script also creates a compressed archive named result.zip after the simulation run.
