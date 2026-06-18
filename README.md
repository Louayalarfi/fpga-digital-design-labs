# FPGA Digital Design Labs (Intel Quartus / DE1-SoC)

Foundational FPGA digital-design lab work in **Verilog** on **Intel Quartus Prime**, targeting the
**DE1-SoC** (Cyclone V) — building up the digital-logic and HDL skills used in the
[AES hardware-coprocessor SoC project](https://github.com/Louayalarfi/engg4560-de1soc-aes-coprocessor).

## Contents

### `lab2-part1/` — "My First FPGA"
The classic Terasic/Intel introductory design:
- `simple_counter.v` — a binary counter
- `counter_mux.v` / `counter_bus_mux*.v` — speed-select multiplexers
- `pll.v` — a phase-locked loop clock source
- `my_first_fpga.{bdf,qpf,qsf,sdc}` — Quartus project, block diagram, and timing constraints

### `lab2/` — Counter / display / AES building block
- `simple_counter.v`, `switchto7seg.v` — counter driving a **7-segment** display
- `Button_Edge.v` — push-button edge detection (debounce)
- `aes_encrypt.v` — an **AES encryption** block (foundation for the AES coprocessor project)
- `lab2_top.v` + block diagrams — top-level integration

## Tools / target

Intel Quartus Prime 17.1, Verilog, Intel/Terasic **DE1-SoC** (Cyclone V).

> The bundled ModelSim install, Quartus build databases, and generated `*_bb.v`/`*_inst.v` wrappers
> have been removed — only the HDL source, project files, constraints, and schematic/block files remain.

---
B.Eng., University of Guelph
