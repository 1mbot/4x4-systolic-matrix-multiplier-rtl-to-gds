# 4x4 Systolic Accelerator — Phase 2 and Phase 3

This extension adds a simple memory-mapped bus, signed INT8 matrix storage,
input skewing, output capture, and an integrated self-checking testbench.
All RTL is independently authored for this learning project; the linked TPU
repository is an architectural reference, not copied source.

## Added architecture

- `input_skew.v`: injects row A and column B streams at staggered cycles.
- `output_buffer.v`: snapshots the 16 32-bit PE accumulators after the final
  wavefront cycle.
- `address_decoder.v`: separates bus address decoding from the datapath.
- `systolic_accelerator.v`: top-level memory-mapped accelerator and matrix register storage.
- `systolic_controller.v`: controls clear, ten compute cycles, capture and done.
- `tb_systolic_accelerator.v`: loads signed matrices over the bus, computes a
  software reference, starts the accelerator and checks all 16 outputs.

## Memory map

Each matrix element uses one 32-bit bus word. Only `wdata[7:0]` is stored as a
signed 8-bit element. Addresses must be word-aligned.

| Address | Function |
|---|---|
| `0x000`–`0x03C` | A matrix, row-major, 16 elements |
| `0x040`–`0x07C` | B matrix, row-major, 16 elements |
| `0x080` | Write bit 0 = start |
| `0x084` | Read status: bit 0 busy, bit 1 done |
| `0x100`–`0x13C` | C matrix, row-major, signed 32-bit results |

Bus protocol: assert `req=1`; set `we=1` for a write and `we=0` for a read.
Writes are sampled on the rising clock edge. `rdata` is combinational from
`addr`. This is a deliberately small educational bus, not AXI or APB.

## Why ten array cycles?

For output C[i][j], reduction term k reaches PE(i,j) at global cycle
`k+i+j`. The latest term is k=3 at PE(3,3), i.e. cycle 9. Therefore the
controller runs array cycles 0 through 9 inclusive. The input feeder only
injects new matrix elements during cycles 0 through 6; later cycles flush the
wavefront through the mesh.

## Run the integration test

From the project root:

```bash
iverilog -g2012 -Wall -s tb_systolic_accelerator -o sim_phase23 \
  rtl/mac_pe.v \
  rtl/systolic_array_4x4.v \
  rtl/systolic_controller.v \
  rtl/address_decoder.v \
  rtl/input_skew.v \
  rtl/output_buffer.v \
  rtl/systolic_accelerator.v \
  tb/tb_systolic_accelerator.v
vvp sim_phase23
```

Expected final line:

```text
PHASE 2/3 INTEGRATION TEST PASSED: all 16 signed results match
```

For waveforms, add `$dumpfile("phase23.vcd"); $dumpvars(0,tb_systolic_accelerator);`
to the testbench initial block, then open with `gtkwave phase23.vcd`.

## Verification included

- signed positive and negative matrix elements
- bus write and input readback
- start and completion handshake
- all 16 output elements against an independently calculated reference

This is an initial functional verification environment, not exhaustive formal
verification. Before synthesis, extend it with reset-during-operation,
back-to-back runs, unaligned/invalid bus accesses, overflow boundaries and
randomized matrix seeds. The current simple bus has no wait states or bus
backpressure.

## Physical-design note

The design is technology-independent RTL. For RTL-to-GDS, choose a PDK and
flow (for example Sky130 with OpenLane/OpenROAD), add the correct platform
libraries, pin constraints, floorplan and timing constraints, then run
synthesis, floorplan, placement, CTS, routing, extraction, DRC and LVS.
The included SDC is only a starting clock constraint, not a complete signoff
constraint set.
