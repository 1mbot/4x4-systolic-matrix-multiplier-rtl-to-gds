# 4×4 Systolic Matrix Multiplier — RTL to GDS

A learning-based digital hardware project implementing a **4×4 output-stationary systolic array for matrix multiplication**, using Verilog HDL. The project progresses from individual processing elements and systolic dataflow to an integrated, memory-mapped accelerator, followed by functional simulation and an RTL-to-GDS physical-design flow using OpenLane 2 and the SKY130A PDK.

> **Important:** This is an educational and self-learning project, not a commercial product, production-ready IP, or tapeout-ready chip. It was developed as part of my learning process with assistance from GPT. The implementation, debugging, simulations, and physical-design experiments are intended to build practical understanding of digital hardware design and the RTL-to-GDS workflow.

## 1. Project Overview

The project implements a 4×4 systolic array containing 16 processing elements (PEs). Each PE performs a multiply-accumulate (MAC) operation while forwarding operands to neighbouring processing elements.

The array uses an **output-stationary dataflow**, in which partial sums remain within their respective processing elements while input operands propagate through the array.

The design uses:
- Signed 8-bit matrix operands (INT8).
- 32-bit accumulators and output values.
- A 4×4 mesh of processing elements.
- Input skewing to align operands at the appropriate processing elements.
- A controller to sequence the computation.
- Input and output buffering.
- A memory-mapped interface for loading matrices and reading results.

The project was developed incrementally, beginning with the systolic array itself and progressing towards a complete accelerator interface.

## 2. Architecture and Dataflow

### Processing Element (PE)

Each processing element performs the following operations:

- Receives an input operand from the left.
- Receives another input operand from above.
- Multiplies the two operands.
- Adds the product to its local accumulator.
- Forwards the operands to its neighbouring processing elements.

Conceptually:

`accumulator = accumulator + (A × B)`

The processing elements operate concurrently, allowing multiple multiply-accumulate operations to take place across the array.

### Systolic Data Movement

The array follows an output-stationary arrangement:

- Matrix A operands propagate from left to right.
- Matrix B operands propagate from top to bottom.
- Partial sums remain inside their respective PEs.

For computing C = A × B, the input schedule must account for the position of each PE.

For reduction index k:

- Inject A[i][k] into row i at cycle k+i.
- Inject B[k][j] into column j at cycle k+j.

This skewed injection schedule aligns the corresponding operands at PE(i,j), accounting for their respective propagation delays through the array.

The testbench for the standalone systolic array demonstrates this input schedule.

### Architecture Reference and Acknowledgement

This project was developed with reference to William Zhang's [ECE298A-TPU repository](https://github.com/WilliamZhang20/ECE298A-TPU).

The reference implementation was studied to understand the organization of processing elements and their interconnections in a systolic-array-based matrix multiplication accelerator. Its structural approach, including the two-dimensional PE mesh, horizontal and vertical operand propagation, and local multiply-accumulate processing, influenced the architecture developed in this project.

Building on these concepts, this project implements a 4×4 output-stationary systolic array with signed INT8 operands, 32-bit accumulators, explicit enable control, and asynchronous active-low reset. The design was further developed with an integrated controller, input-skewing logic, memory-mapped interface, functional testbenches, and an RTL-to-GDS physical-design flow.

The Verilog implementation was written for this project, while acknowledging the architectural influence of the referenced work.

I thank William Zhang for making the ECE298A-TPU project publicly available as a learning resource.

## 3. Project Components

The implementation is organised into the following modules:

| Module | Purpose |
|---|---|
| `mac_pe.v` | Processing element implementing multiply-accumulate operations |
| `systolic_array_4x4.v` | Connects the 16 processing elements into a 4×4 mesh |
| `input_skew.v` | Handles operand timing and skewing |
| `systolic_controller.v` | Controls the accelerator's computation sequence |
| `output_buffer.v` | Captures and stores computation results |
| `address_decoder.v` | Decodes memory-mapped addresses |
| `systolic_accelerator.v` | Integrates the array, controller, buffers and bus interface |

The project also includes `systolic_top.v`, which provides a standalone integration of the systolic array and controller.

## 4. Memory-Mapped Accelerator Interface

The integrated accelerator provides a memory-mapped interface for loading input matrices, starting computation, checking status and reading the output matrix.

### Address Map

| Address range | Function |
|---|---|
| `0x000–0x03C` | Matrix A elements |
| `0x040–0x07C` | Matrix B elements |
| `0x080` | Start control |
| `0x084` | Status |
| `0x100–0x13C` | Matrix C result elements |

Each matrix element occupies a 32-bit bus word. The signed 8-bit input operand is supplied through `wdata[7:0]`.

The top-level accelerator module is `systolic_accelerator`.

## 5. Project Structure

```text
systolic4x4_rtl_gds/
│
├── rtl/
│   ├── mac_pe.v
│   ├── systolic_array_4x4.v
│   ├── systolic_controller.v
│   ├── address_decoder.v
│   ├── input_skew.v
│   ├── output_buffer.v
│   ├── systolic_top.v
│   └── systolic_accelerator.v
│
├── tb/
│   ├── tb_systolic_array_4x4.v
│   └── tb_systolic_accelerator.v
│
├── constraints/
│   └── clock.sdc
│
├── openlane/
│   └── systolic_accelerator/
│       └── config.json
│
├── results/
│   ├── gds/
│   └── screenshots/
│
├── README_PHASE2_3.md
├── README.md
└── .gitignore
```

Generated OpenLane intermediate run directories and large log files are intentionally excluded from the repository.

Selected final physical-design outputs and layout screenshots may be included under `results/`.

## 6. Functional Verification

The RTL was simulated using **Icarus Verilog**.

Two testbenches are included:

1. `tb_systolic_array_4x4.v` — tests the standalone systolic array and its skewed input schedule.
2. `tb_systolic_accelerator.v` — tests the integrated memory-mapped accelerator.

### Running the standalone systolic-array testbench

From the project root:

```bash
iverilog -g2012 -Wall -s tb_systolic_array_4x4 \
-o sim_array \
rtl/mac_pe.v \
rtl/systolic_array_4x4.v \
tb/tb_systolic_array_4x4.v
```

Run:

```bash
vvp sim_array
```

Expected final line:

```text
TEST PASSED
```

### Running the integrated accelerator testbench

Compile:

```bash
iverilog -g2012 -Wall -s tb_systolic_accelerator \
-o sim_phase23 \
rtl/mac_pe.v \
rtl/systolic_array_4x4.v \
rtl/systolic_controller.v \
rtl/address_decoder.v \
rtl/input_skew.v \
rtl/output_buffer.v \
rtl/systolic_accelerator.v \
tb/tb_systolic_accelerator.v
```

Run:

```bash
vvp sim_phase23
```

### Latest Integration Test Result

```text
Accelerator completed in 13 wait cycles
PHASE 2/3 INTEGRATION TEST PASSED: all 16 signed results match
```

All 16 output elements matched the expected results for the integration test performed.

## 7. RTL-to-GDS Physical Design

The integrated `systolic_accelerator` module was taken through the **OpenLane 2 Classic flow**, targeting the **SKY130A open-source Process Design Kit**.

The flow was executed locally using a Nix-based OpenLane environment.

The physical-design flow covered the major stages involved in transforming RTL into a physical layout, including:

- RTL synthesis.
- Floorplanning.
- Standard-cell placement.
- Clock-tree synthesis.
- Global routing.
- Detailed routing.
- Parasitic extraction.
- Physical verification.

A GDSII layout was successfully generated for the `systolic_accelerator` top-level module.

### Physical-Design Results

| Check / Stage | Current status |
|---|---|
| RTL functional simulation | Passed |
| OpenLane flow execution | Completed |
| GDS generation | Completed |
| Design Rule Check (DRC) | Passed |
| Layout Versus Schematic (LVS) | Passed |
| Antenna checks | Violations remain |
| Timing analysis | Further optimization required |
| Maximum slew | Violations remain |
| Maximum capacitance | Violations remain |

The initial physical-design run reported antenna violations, along with setup timing, maximum slew and maximum capacitance issues.

Although DRC and LVS passed, the design is not signoff-clean. The remaining violations are part of the ongoing learning and debugging process.

The generated GDS is an experimental physical implementation and should not be considered ready for manufacturing.

## 8. Inspecting the Physical Layout

The generated GDSII file can be opened using **KLayout**.

The layout contains the physical implementation mapped to SKY130A standard cells, including placement and routing geometries.

The repository may include:
- A full-chip layout screenshot.
- Zoomed-in views of standard-cell placement.
- Detailed views of routing and metal layers.

The actual GDS file is provided separately under `results/gds/`, subject to its file size and repository storage constraints.

KLayout can be used to inspect the GDS interactively and explore the different physical layers.

## 9. Tools and Technologies

| Tool / Technology | Purpose |
|---|---|
| Verilog HDL | RTL design |
| Icarus Verilog | Functional simulation |
| GTKWave | Waveform inspection |
| Yosys | RTL synthesis |
| OpenLane 2 | RTL-to-GDS implementation flow |
| OpenROAD | Physical-design implementation |
| SKY130A | Open-source PDK |
| KLayout | GDSII layout inspection |
| Magic | Layout inspection and physical verification |
| Netgen | LVS comparison |
| Nix | Reproducible tool environment |

## 10. Learning Objectives

The primary objective of this project is to understand the practical relationship between RTL design, architectural decisions and physical implementation.

Topics explored include:

- Understanding systolic dataflow and matrix multiplication.
- Designing and connecting processing elements.
- Implementing multiply-accumulate datapaths.
- Understanding operand propagation and input skewing.
- Building datapath and control logic.
- Writing testbenches and verifying functional behaviour.
- Integrating RTL modules into a memory-mapped accelerator.
- Understanding synthesis and standard-cell mapping.
- Exploring floorplanning, placement, clock-tree synthesis and routing.
- Inspecting GDSII layouts using KLayout.
- Understanding DRC, LVS, antenna checks and timing reports.
- Learning how RTL-level design decisions affect physical implementation.

## 11. Current Limitations and Future Work

This project is still under development.

Planned work includes:

- Investigating and resolving antenna violations.
- Understanding the antenna-diode insertion process.
- Improving timing performance.
- Addressing maximum slew and capacitance violations.
- Reviewing and refining timing constraints.
- Further functional verification using additional test cases.
- Exploring the standard-cell layout and physical implementation in greater detail.
- Understanding the relationship between RTL, mapped standard cells and the resulting physical layout.

The SDC file is an initial timing-constraint file and should not be treated as a signoff constraint set.

The current physical-design results are experimental and are not intended for tapeout or manufacturing.

## 12. Acknowledgements

This project was developed as a self-learning exercise with assistance from **GPT (OpenAI)**.

GPT was used as a learning and development aid for understanding concepts, exploring implementation approaches, writing and reviewing RTL, debugging simulations, and navigating the RTL-to-GDS flow.

The ECE298A-TPU repository by William Zhang was consulted as architectural context while learning about systolic arrays and accelerator design.

The purpose of this repository is to document the learning process, including implementation decisions, successful results, incomplete results, errors and future improvements.

---

**Project status:** Work in Progress  
**Purpose:** Educational / Self-learning  
**Design target:** SKY130A  
**Top-level physical-design module:** `systolic_accelerator`  
**Primary HDL:** Verilog  
**Physical-design flow:** OpenLane 2 Classic
