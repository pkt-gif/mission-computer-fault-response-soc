<p align="center">
  <img src="./assets/repo-banner.svg" alt="Mission Computer Fault-Response SoC" width="100%">
</p>

<div align="center">

`TEAM OF 3` · `COMPLETED 2026.08.10` · `EDUCATIONAL PROTOTYPE`

### FPGA는 고장을 판단하고 출력을 차단하며, 펌웨어는 설정·관찰·기록을 담당합니다.

3개 하위 장치의 Heartbeat와 오류를 FPGA Custom IP가 병렬 감시하고,<br>
고장 중요도와 지속시간에 따라 `NORMAL / WARNING / DEGRADED / SAFE_MODE`로 전환하는<br>
**Basys 3 기반 HW/SW Co-design 프로젝트**입니다.

<a href="https://www.youtube.com/watch?v=G8UkcHLjhrM"><img src="https://img.shields.io/badge/Demo-Watch_on_YouTube-FF0000?style=flat-square&logo=youtube&logoColor=white" alt="Demo video"></a>
<a href="./docs/verification.md"><img src="https://img.shields.io/badge/RTL-4%2C533_checks_%2F_0_errors-0F766E?style=flat-square" alt="RTL verification"></a>
<a href="./dashboard"><img src="https://img.shields.io/badge/Dashboard-202_tests_passed-2563EB?style=flat-square" alt="Dashboard tests"></a>

</div>

> 이 프로젝트는 고장 감시·출력 격리 원리를 검증하기 위한 교육용 프로토타입입니다. 실제 항공·군용 시스템이나 안전 인증 제품이 아닙니다.

<p align="center">
  <a href="https://www.youtube.com/watch?v=G8UkcHLjhrM">
    <img src="https://img.youtube.com/vi/G8UkcHLjhrM/hqdefault.jpg" alt="Mission Computer Fault-Response SoC demo" width="620">
  </a>
</p>

<p align="center">
  영상 이미지를 누르면 실제 Fault Injection · 출력 격리 · SAFE_MODE · Manual Recovery 시연을 볼 수 있습니다.
</p>

---

## System at a glance

| MONITOR | CLASSIFY | RESPOND | OBSERVE |
|:---:|:---:|:---:|:---:|
| `Heartbeat ×3`<br>`Timeout` | `Severity`<br>`Persistence` | `4-State FSM`<br>`Output Gate` | `IRQ` `UART`<br>`PC Dashboard` |

```text
heartbeat[2:0]
      │
      ▼
Heartbeat Monitor ── timeout ──▶ Fault Manager ── level/device/code ──▶ Safety Controller
                                      ▲                                      │
                              error / critical                      output_enable[2:0]
                                                                             │
                                                                             ▼
                                                                      Device Output Gate
```

런타임 고장 분류와 출력 차단은 MicroBlaze를 거치지 않는 FPGA 직접 연결 경로에서 수행합니다. MicroBlaze V와 PC Dashboard는 AXI4-Lite 설정, Fault Injection, IRQ 처리, UART 상태 전송과 로그 저장을 담당합니다.

<p align="center">
  <img src="./assets/system-architecture.svg" alt="Mission SoC system architecture" width="100%">
</p>

---

## Hardware / Firmware boundary

| FPGA RTL Safety Path | MicroBlaze V Firmware | PC Dashboard |
|---|---|---|
| 3채널 Heartbeat Timeout 판정 | 세 IP의 안전한 Boot Sequence | 상태·이벤트 시각화 |
| 고장 원인·장치·등급 분류 | AXI4-Lite 설정·상태 조회 | Fault Injection 명령 |
| 4-State FSM과 출력 격리 | AXI INTC·W1C IRQ 처리 | 설정·복구·CSV 기록 |
| SAFE_MODE Latch | UART 명령·응답·Snapshot 전송 | Mock Device 기반 오프라인 검증 |

### Direct safety path

- Heartbeat Monitor는 비동기 입력을 2FF로 동기화하고, 장치별 Counter로 Alive/Timeout을 판정합니다.
- Fault Manager는 Timeout/Error/Critical 입력을 우선순위와 지속 횟수에 따라 Level 0–3으로 분류합니다.
- Safety Controller는 Fault Level을 상태로 변환하고, 단일 장치 고장은 선택적으로 격리하며 Critical·다중 고장에서는 전체 출력을 차단합니다.
- MicroBlaze나 Dashboard가 정지해도 이미 구성된 RTL의 고장 판단·출력 차단 경로는 계속 동작합니다.

### Fault response policy

| Fault Level | System State | Output policy | Recovery |
|:---:|:---:|---|---|
| `0` | `NORMAL` | `111` · 전체 허용 | 정상 운용 |
| `1` | `WARNING` | `111` · 관찰 유지 | 연속 정상 조건 확인 |
| `2` | `DEGRADED` | 고장 장치만 OFF | `eval_tick` 기반 복구 확인 |
| `3` | `SAFE_MODE` | `000` · 전체 차단 | Fault 제거 후 Manual Reset |

상태 악화는 현재 Fault를 즉시 반영하지만, 복구는 `eval_tick`에서 연속 정상 조건을 확인한 뒤 허용합니다. `SAFE_MODE`는 Fault가 사라져도 자동 해제되지 않습니다.

---

## My ownership — Safety Controller

본 프로젝트에서 **Safety Controller Core/AXI와 검증을 담당**했고, Vivado·Vitis·Dashboard 통합은 3인이 함께 수행했습니다.

| 영역 | 구현 내용 | Source |
|---|---|---|
| 4-State FSM | `NORMAL / WARNING / DEGRADED / SAFE_MODE` 전이와 상태 악화 우선 정책 | [`safety_controller_core.v`](./rtl/safety_controller/safety_controller_core.v) |
| Output isolation | 단일 Fault Device 선택 차단, 미특정 고장용 `DEGRADE_MASK`, 전체 차단 | [`safety_controller_core.v`](./rtl/safety_controller/safety_controller_core.v) |
| Recovery | `eval_tick` 기반 Recovery Count, SAFE_MODE Latch, 조건부 Manual Recovery | [`safety_controller_core.v`](./rtl/safety_controller/safety_controller_core.v) |
| AXI4-Lite | Register Map, W1P Manual Reset, W1C Pending, Level IRQ | [`safety_controller_axi.v`](./rtl/safety_controller/safety_controller_axi.v) |
| Verification | 상태 전이·출력·Recovery 경계조건과 AXI Handshake/Backpressure 검증 | [`Core TB`](./tb/tb_safety_controller_core.v) · [`AXI TB`](./tb/tb_safety_controller_axi.v) |

```text
fault_level / fault_device / fault_valid
                    │
                    ▼
          ┌──────────────────┐
          │  Safety FSM      │──▶ system_state
          │  Recovery Count  │──▶ state_change_event / IRQ
          │  Output Policy   │──▶ output_enable / actuator_enable
          └──────────────────┘
                    ▲
      AXI config / Manual Reset / eval_tick
```

---

## Firmware design

### 1. Global boot sequence

```text
All IP Disable
  → IRQ Disable
  → Register Configuration
  → Pending Clear
  → AXI INTC Register
  → Fault Manager / Safety Controller Enable
  → Heartbeat Monitor Enable
  → IP IRQ Enable
  → Global Interrupt Enable
```

CPU만 재시작되고 주변 IP 상태가 유지되는 경우에도 설정 중 순간 Fault가 발생하지 않도록, 세 IP를 개별적으로 바로 켜지 않고 전역 순서로 초기화합니다. 구현은 [`main.c`](./firmware/src/main.c)와 각 `*_regs.c`에서 확인할 수 있습니다.

### 2. IRQ-time snapshot ring

5 ms Polling 사이에 잠깐 나타나는 `WARNING` 전이를 놓치지 않도록 ISR에서 Fault/State 레지스터 Snapshot을 깊이 16 Ring Buffer에 저장합니다. 문자열 출력과 UART 전송은 ISR 밖의 Main Loop에서 수행합니다.

- [`mission_intr.c`](./firmware/src/mission_intr.c) — W1C 처리, Snapshot 저장, ISR Flag
- [`mission_intr.h`](./firmware/src/mission_intr.h) — Snapshot 구조와 Ring API

### 3. UART backpressure handling

9600 bps Blocking 송신 중 RX 처리와 Heartbeat 생성까지 멈추는 문제를 줄이기 위해 RX Ring Buffer와 경량 `PROTO_Printf`를 구성하고, 긴 송신 중에도 `HBGEN_Pump`를 호출합니다.

- [`uart_proto.c`](./firmware/src/uart_proto.c) — RX Buffer, 명령 Parser, 경량 출력
- [`hb_gen.c`](./firmware/src/hb_gen.c) — 장치별 Heartbeat 생성/중단

---

## Troubleshooting

| Problem | Root cause | Resolution |
|---|---|---|
| GUI 명령 유실·의도하지 않은 Timeout | 9600 bps Blocking TX가 RX 처리와 Heartbeat 생성을 지연 | RX Ring Buffer, `PROTO_Printf`, 송신 중 `HBGEN_Pump` 호출 |
| 짧은 WARNING 이벤트 누락 | 상태 유지 시간이 Main Loop Polling 주기보다 짧음 | IRQ 시점 Snapshot Ring에 전이 상태 저장 후 Main Loop에서 `$EVENT` 전송 |
| CPU 재시작 중 순간 Fault | 주변 IP 상태가 남은 채 설정을 하나씩 바꾸면 불완전한 조합이 잠시 노출 | 전체 Disable부터 시작하는 Global Boot Sequence 적용 |

자세한 원인·코드 경로·검증 방법은 [Troubleshooting Notes](./docs/troubleshooting.md)에 정리했습니다.

---

## Verification

아래 결과는 정리된 공개 소스 기준으로 **2026.08.11에 다시 실행**했습니다.

### RTL — Vivado/XSim 2024.2

| Testbench | Checks | Result |
|---|---:|:---:|
| Heartbeat Monitor Core / AXI | 80 / 60 | PASS |
| Fault Manager Core / AXI | 4,146 / 73 | PASS |
| Safety Controller Core / AXI | 44 / 64 | PASS |
| Eval Tick Generator | 5 | PASS |
| 3-IP Integration | 61 | PASS |
| **Total** | **4,533** | **0 errors** |

```bash
./scripts/run_rtl_tests.sh
```

### Dashboard — Python 3.12 / Pytest 8.4

```text
202 collected · 202 passed · 2.01 s
```

```bash
python -m pip install -r dashboard/requirements.txt pytest
./scripts/run_dashboard_tests.sh
```

검증 대상과 결과 해석은 [Verification Notes](./docs/verification.md)에서 확인할 수 있습니다. 원본 `.rpt`가 보존되지 않은 Timing 수치는 성과로 기재하지 않았습니다.

---

## Repository map

```text
rtl/                  사람이 바로 읽을 수 있는 Custom IP 정본
tb/                   단위·AXI·3-IP 통합 Self-checking Testbench
fpga/ip_repo/          Vivado IP Packager용 3개 Custom IP
fpga/block-design/     최종 Block Design 스냅샷
fpga/scripts/          재생성 가능한 Block Design·Project·Bitstream Tcl
fpga/constraints/      Basys 3 Clock·Reset·UART·LED Pin Mapping
firmware/src/          MicroBlaze V 초기화·Driver·IRQ·UART 코드
firmware/hardware-handoff/  보존된 XSA Hardware Handoff
dashboard/             PySide6 GUI·Mock Device·202개 Test
docs/                  Architecture·Register Map·Protocol·검증·문제 해결
scripts/               RTL·Dashboard 검증 실행 스크립트
```

---

## Build & run

### 1. Vivado Project 재생성

```bash
vivado -mode batch -source fpga/scripts/create_project.tcl
```

생성 위치: `build/vivado/mission_soc.xpr`

Bitstream과 XSA까지 생성하려면 다음 스크립트를 사용합니다.

```bash
vivado -mode batch -source fpga/scripts/build_bitstream.tcl
```

### 2. Vitis Firmware

`firmware/hardware-handoff/mission_soc_wrapper.xsa`로 MicroBlaze V Standalone Platform을 만들고, [`firmware/src`](./firmware/src)의 Application Source를 추가합니다. 자세한 순서는 [Build Guide](./docs/build-guide.md)를 참고합니다.

### 3. Dashboard

```bash
cd dashboard
python -m venv .venv
python -m pip install -r requirements.txt
python app.py
```

현재 Block Design의 AXI UARTLite는 `9600 8N1`입니다. 실제 보드에 연결할 때 Dashboard도 9600으로 설정해야 합니다. 보드 없이 확인하려면 Dashboard의 Mock Mode를 사용할 수 있습니다.

---

## Team ownership

| Ownership | Responsibility |
|---|---|
| Member A | Heartbeat Monitor Core · AXI · Unit Testbench |
| Member B | Fault Manager Core · AXI · Fault Policy · Unit Testbench |
| **Park Kitae · Member C** | **Safety Controller Core · AXI · FSM · Output Isolation · Recovery · Unit/AXI Testbench** |
| Shared | Vivado Block Design · MicroBlaze/Vitis · AXI INTC · UART Protocol · Dashboard · Board Integration |

이 저장소는 3인 팀 프로젝트를 박기태의 포트폴리오용으로 정리한 저장소입니다. 원본 팀 커밋 이력을 보존하고 있으며, 통합 원본은 [`LDdd130/SOC_Project`](https://github.com/LDdd130/SOC_Project)에서 확인할 수 있습니다.

팀 동의 하에 소스를 공개했지만 저장소 전체의 재사용 라이선스는 아직 지정하지 않았습니다. AMD/Xilinx 생성 파일의 기존 고지와 Digilent XDC 출처는 유지합니다.

---

## Documentation

- [Architecture](./docs/architecture.md)
- [Firmware Design](./docs/firmware-design.md)
- [Register Map](./docs/register-map.md)
- [UART Protocol](./docs/uart-protocol.md)
- [Verification](./docs/verification.md)
- [Troubleshooting](./docs/troubleshooting.md)
- [Build Guide](./docs/build-guide.md)
- [Team Ownership](./docs/team-ownership.md)
- [Design Source Notes](./docs/design-source-notes.md)
