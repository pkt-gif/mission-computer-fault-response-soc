# FPGA

- [`ip_repo`](./ip_repo): packaged Heartbeat Monitor, Fault Manager and Safety Controller IP
- [`block-design/mission_soc.bd`](./block-design/mission_soc.bd): final team Block Design snapshot
- [`scripts/mission_soc_bd.tcl`](./scripts/mission_soc_bd.tcl): portable Block Design reconstruction
- [`scripts/create_project.tcl`](./scripts/create_project.tcl): project creation and wrapper generation
- [`scripts/build_bitstream.tcl`](./scripts/build_bitstream.tcl): synthesis, implementation, Bitstream and XSA handoff
- [`constraints/basys3.xdc`](./constraints/basys3.xdc): active Clock, Reset, UART and LED constraints

Use Vivado 2024.2. Generated runs are written to the ignored `build/` directory.
