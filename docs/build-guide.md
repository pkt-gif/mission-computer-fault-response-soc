# Build Guide

## Requirements

- AMD Vivado 2024.2
- AMD Vitis Unified IDE 2024.2
- Digilent Basys 3 / XC7A35T
- Python 3.11+

The Block Design uses MicroBlaze V and `mdm_riscv` IP available in Vivado 2024.2. The reconstruction script creates the project by FPGA part and does not require a locally installed Basys 3 board file.

## 1. Recreate the Vivado project

From the repository root:

```bash
vivado -mode batch -source fpga/scripts/create_project.tcl
```

Output:

```text
build/vivado/mission_soc.xpr
```

The script registers the three packaged Custom IPs, adds the common Tick RTL, recreates the Block Design, generates a top-level wrapper and applies the Basys 3 constraints.

## 2. Generate Bitstream and XSA

```bash
vivado -mode batch -source fpga/scripts/build_bitstream.tcl
```

Output:

```text
build/hardware-handoff/mission_soc_wrapper.xsa
```

Inspect the generated Timing, Utilization and Methodology reports before treating the build as signed off.

## 3. Build the MicroBlaze V application

In Vitis 2024.2:

1. Create an Embedded Platform from `mission_soc_wrapper.xsa`.
2. Select the `microblaze_riscv_0` standalone domain.
3. Create an Empty Application named `soc_prj`.
4. Replace its source directory with [`firmware/src`](../firmware/src).
5. Build the platform and application.
6. Program the FPGA and launch `soc_prj.elf`.

The tracked XSA in [`firmware/hardware-handoff`](../firmware/hardware-handoff) is the preserved team handoff. Rebuilding it from the current Tcl source is preferable when modifying the hardware.

## 4. Run the dashboard

```bash
cd dashboard
python -m venv .venv
```

Linux/macOS:

```bash
source .venv/bin/activate
python -m pip install -r requirements.txt
python app.py
```

Windows PowerShell:

```powershell
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python app.py
```

Use `9600 8N1` for the current board build. Mock Mode can exercise the UI without hardware.

## 5. Verification

```bash
./scripts/run_rtl_tests.sh
python -m pip install -r dashboard/requirements.txt pytest
./scripts/run_dashboard_tests.sh
```
