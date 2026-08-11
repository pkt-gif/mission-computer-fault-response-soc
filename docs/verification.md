# Verification

## Reproduced result · 2026.08.11

All RTL results below were rerun from the public-source layout with AMD Vivado/XSim 2024.2.

| Testbench | Scope | Checks | Errors |
|---|---|---:|---:|
| `tb_heartbeat_monitor_core` | 3-channel sync, edge, alive, timeout, recovery | 80 | 0 |
| `tb_heartbeat_monitor_axi` | registers, W1P/W1C, IRQ and AXI behavior | 60 | 0 |
| `tb_fault_manager_core` | directed policy + exhaustive reference-model combinations | 4,146 | 0 |
| `tb_fault_manager_axi` | registers, packing, IRQ and AXI behavior | 73 | 0 |
| `tb_safety_controller_core` | state, output and recovery policy | 44 | 0 |
| `tb_safety_controller_axi` | registers, W1P/W1C, backpressure and protocol monitor | 64 | 0 |
| `tb_eval_tick_generator` | period and reset behavior | 5 | 0 |
| `tb_mission_soc_top` | HB → FM → SC end-to-end state chain | 61 | 0 |
| **Total** | | **4,533** | **0** |

Run the same suite:

```bash
./scripts/run_rtl_tests.sh
```

The script creates isolated XSim work directories, checks each final PASS marker, and writes logs under `build/test-results/rtl/`.

## Dashboard tests

The dashboard suite was rerun with Python 3.12.3, Pytest 8.4.2, PySide6 6.11.1 and PyQtGraph 0.14 in offscreen mode.

```text
collected 202 items
202 passed in 2.01s
```

```bash
python -m pip install -r dashboard/requirements.txt pytest
./scripts/run_dashboard_tests.sh
```

Coverage areas include command construction, protocol parsing, IRQ display/clear behavior, Mock Device policy, state mapping and UI layout logic.

## What the aggregate count means

- The 4,146 Fault Manager Core checks consist of directed checks and exhaustive input/reference-model comparisons.
- The number does not mean the entire physical system was tested in 4,146 hardware scenarios.
- The integration TB validates the three-IP signal chain in RTL; board-level UART and LED demonstrations are shown in the [demo video](https://www.youtube.com/watch?v=G8UkcHLjhrM).

## Evidence policy

The original project documentation mentioned routed Timing values, but the corresponding final `.rpt` files were not preserved and older documents contain conflicting numbers. This public README therefore does not claim Timing Closure metrics. Regenerate reports from [`build_bitstream.tcl`](../fpga/scripts/build_bitstream.tcl) before publishing timing or utilization results.

The project is an educational prototype, not a safety certification artifact. Functional simulations and a board demo do not establish compliance with aviation, automotive or industrial safety standards.
