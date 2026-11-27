# 4x4 Systolic Array — learning RTL-to-GDS starter

This is an original educational RTL implementation. The linked ECE298A-TPU repository was consulted only as architectural context; this project does not copy its RTL.

## Architecture
- 16 output-stationary MAC PEs, 8-bit signed operands, 32-bit accumulators.
- A moves left-to-right; B moves top-to-bottom.
- Each PE forwards operands one cycle while accumulating their product.
- `systolic_controller.v` is a deliberately small control-FSM exercise.
- `systolic_top.v` integrates the controller and mesh.

## Critical timing contract
The array mesh is a streaming compute core. To compute C=A×B, for reduction index k:
- inject A[i][k] into row i at cycle k+i
- inject B[k][j] into column j at cycle k+j
This makes both operands for PE(i,j) meet after the same number of hops. The testbench demonstrates this skewed schedule. A matrix-memory feeder and bus interface are planned next, not silently hidden in this first RTL drop.

## Simulate (Icarus Verilog)
```sh
iverilog -g2012 -Wall -s tb_systolic_array_4x4 -o simv \
  rtl/mac_pe.v rtl/systolic_array_4x4.v tb/tb_systolic_array_4x4.v
vvp simv
```
Expected final line: `TEST PASSED`.

View waveforms by adding `$dumpfile`/`$dumpvars` to the testbench and running GTKWave.

## RTL-to-GDS roadmap
1. Verify RTL and inspect waveforms.
2. Add self-checking tests for negative values, overflow policy, reset, back-to-back jobs.
3. Add matrix input buffer, skewing feeder, output register bank and bus/register interface.
4. Synthesize with Yosys and inspect cell statistics.
5. Floorplan, place, CTS, route, extract parasitics and run timing checks using an installed PDK/flow (e.g. OpenLane + Sky130).

The SDC is a starting constraint file, not a signoff constraint set. Physical-design configuration is PDK- and tool-version-specific; do not treat this folder as a completed tapeout flow.

## Phase 2 and Phase 3 extension

See `README_PHASE2_3.md` for the memory-mapped accelerator, address map,
input skew, output capture, controller timing, and integration test instructions.
The integrated testbench is `tb/tb_systolic_accelerator.v`.
