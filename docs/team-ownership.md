# Team Ownership and Source Provenance

This repository is a portfolio-oriented reorganization of a three-person team project. It does not present every file as the repository owner's individual work.

| Owner | Primary responsibility |
|---|---|
| Member A | Heartbeat Monitor Core, AXI wrapper and unit testbench |
| Member B | Fault Manager Core, AXI wrapper, fault policy and unit testbench |
| **Park Kitae · Member C** | **Safety Controller Core, AXI wrapper, FSM, output isolation, recovery and Core/AXI testbenches** |
| Shared | Vivado Block Design, IP connection, AXI INTC, MicroBlaze/Vitis firmware, UART protocol, Dashboard and board integration |

## Provenance

- Team integration repository: [`LDdd130/SOC_Project`](https://github.com/LDdd130/SOC_Project)
- The original two team commits are preserved in this repository's history.
- The portfolio reorganization adds canonical source paths, reconstruction and test scripts, rewritten public documentation, and a dashboard baudrate correction.
- Team code is published with team consent. Teammate real names are intentionally omitted here because permission to publish code and permission to publish personal identity are separate.

## License status

No repository-wide reuse license has been selected. Public visibility allows inspection but does not grant a general right to copy, modify or redistribute the project.

The dashboard's original package metadata declares MIT, while no matching top-level license file was supplied. This is not treated as a license for the FPGA RTL or the repository as a whole.

AMD/Xilinx generated files retain their original notices. Basys 3 pin assignments are derived from the Digilent Master XDC; see [`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md).
