# System Architecture

## 1. Design intent

이 프로젝트는 3개 하위 장치의 상태 감시, 고장 분류, 출력 격리를 FPGA 안의 직접 연결 경로로 구성한 교육용 프로토타입이다. CPU와 PC 애플리케이션은 정책을 실행하는 주체가 아니라 설정·관찰·시험·기록 계층이다.

```text
Hardware response plane

heartbeat[2:0]
      ↓
Heartbeat Monitor ── timeout[2:0] ──▶ Fault Manager
                                               │
                     error_flag / critical ────┤
                                               ↓
                                  level / device / code / valid
                                               ↓
                                      Safety Controller
                                               ↓
                              state / output_enable / actuator
```

```text
Software control plane

PC Dashboard ⇄ AXI UARTLite ⇄ MicroBlaze V
                                  ├─ AXI4-Lite register access
                                  ├─ AXI GPIO fault injection
                                  ├─ AXI INTC / W1C handling
                                  └─ status, event and IRQ reporting
```

## 2. Platform

| Item | Configuration |
|---|---|
| FPGA board | Digilent Basys 3 / XC7A35T |
| Toolchain | AMD Vivado 2024.2 · Vitis Unified IDE 2024.2 |
| Processor | MicroBlaze V (`microblaze_riscv:1.0`) |
| System clock | 100 MHz |
| Shared evaluation tick | 1 ms |
| Control bus | AXI4-Lite |
| Interrupts | AXI INTC + `xlconcat` |
| Host link | AXI UARTLite · 9600 8N1 |

## 3. Monitored devices

| Device | Prototype role | Heartbeat | Timeout | Default criticality |
|:---:|---|---:|---:|---|
| `D0` | General sensor-processing unit | 100 ms | 300 ms | General |
| `D1` | Communication unit | 200 ms | 600 ms | General |
| `D2` | Motor / core-control unit | 50 ms | 150 ms | Critical mask enabled |

Timeout values are stored as 100 MHz clock counts and can be changed through AXI registers.

## 4. Custom IP responsibilities

### Heartbeat Monitor

- three asynchronous Heartbeat inputs
- per-channel 2FF synchronizer and rising-edge detection
- per-channel elapsed counter
- Alive / Timeout state
- Timeout pending bits and level IRQ

### Fault Manager

- combines Timeout, Error and Critical inputs
- applies `Critical > Multi-device > Persistent > Temporary > Normal` priority
- counts persistent faults only on the shared `eval_tick`
- emits Fault Level, Device, Code and Valid
- latches change pending and emits a level IRQ

### Safety Controller

- maps Fault Level to `NORMAL / WARNING / DEGRADED / SAFE_MODE`
- applies worsening transitions without waiting for `eval_tick`
- applies recovery only after consecutive valid observations
- isolates a single failed device in DEGRADED
- disables every output in SAFE_MODE
- requires valid Level 0 plus Manual Reset to leave SAFE_MODE

## 5. Address map

| Peripheral | Base address |
|---|---:|
| AXI GPIO 0 · Error/Critical Injection | `0x4000_0000` |
| AXI GPIO 1 · Heartbeat Generation | `0x4001_0000` |
| AXI UARTLite | `0x4060_0000` |
| AXI INTC | `0x4120_0000` |
| Fault Manager | `0x44A0_0000` |
| Heartbeat Monitor | `0x44A1_0000` |
| Safety Controller | `0x44A2_0000` |

Register offsets are documented in [register-map.md](./register-map.md).

## 6. Board outputs

| LED | Signal |
|---|---|
| `LD1:0` | System State |
| `LD4:2` | Output Enable |
| `LD5` | Actuator Enable |
| `LD6` | Control Valid |
| `LD9:7` | Alive mask |
| `LD12:10` | Timeout mask |
| `LD14:13` | Fault Level |
| `LD15` | Fault Valid |

The current top-level uses `sys_clock`, `reset (btnC)`, USB UART and `led[15:0]`. Physical fault-injection switches, FND and RGB LED are not part of the implemented top-level; injection is performed from the dashboard through MicroBlaze and AXI GPIO.

## 7. Source locations

- readable RTL: [`../rtl`](../rtl)
- packaged Vivado IP: [`../fpga/ip_repo`](../fpga/ip_repo)
- block-design snapshot: [`../fpga/block-design/mission_soc.bd`](../fpga/block-design/mission_soc.bd)
- portable reconstruction Tcl: [`../fpga/scripts`](../fpga/scripts)
- firmware: [`../firmware/src`](../firmware/src)
