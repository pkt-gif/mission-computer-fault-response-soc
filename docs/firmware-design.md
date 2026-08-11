# MicroBlaze V Firmware Design

## Responsibility boundary

The firmware does not calculate the authoritative Fault Level or System State. Those decisions remain in the FPGA RTL path. Firmware configures the IPs, handles interrupts, controls test injection, and reports observed state to the host.

## Boot sequence

The initialization order is global rather than per-IP:

```text
1. Disable HB / FM / SC
2. Disable every IP IRQ
3. Program Timeout, Critical Mask, Persist Limit, Recovery Count and Degrade Mask
4. Clear pending status
5. Clear injection GPIO and initialize Heartbeat generation
6. Register AXI INTC handlers
7. Enable Fault Manager and Safety Controller
8. Enable Heartbeat Monitor
9. Enable IP IRQs
10. Enable global interrupts
```

Starting from all-disabled prevents transient combinations when the CPU restarts but peripheral state remains. Source: [`main.c`](../firmware/src/main.c).

## Register drivers

| File | Responsibility |
|---|---|
| [`hb_regs.c`](../firmware/src/hb_regs.c) | Heartbeat configuration, status and W1C |
| [`fm_regs.c`](../firmware/src/fm_regs.c) | Fault policy, status, ID self-check and W1C |
| [`sc_regs.c`](../firmware/src/sc_regs.c) | State/output status, Recovery and Manual Reset |
| [`mission_ip_regs.h`](../firmware/src/mission_ip_regs.h) | Shared addresses, offsets, encodings and defaults |

## Interrupt path and snapshot ring

```text
IP pending bit → level IRQ → xlconcat → AXI INTC → ISR
                                             ├─ read cause
                                             ├─ W1C pending
                                             ├─ capture state snapshot
                                             └─ set lightweight flag
```

UART output is prohibited inside the ISR. The ISR stores a compact snapshot in a 16-entry ring; the main loop later converts snapshots into `$EVENT` messages. This preserves short transitions such as a 5 ms WARNING that could otherwise disappear between polling samples.

Source: [`mission_intr.c`](../firmware/src/mission_intr.c).

## Heartbeat generation

The demo creates three Heartbeat streams through AXI GPIO. `INJECT,TIMEOUT,n,ON` disables only the selected generator; the Heartbeat Monitor's real counter then asserts Timeout. Firmware does not directly overwrite the Timeout result.

The generator uses the hardware `LAST_COUNTn` values as a time base, so Heartbeat scheduling stays tied to the same counter that performs Timeout detection. Source: [`hb_gen.c`](../firmware/src/hb_gen.c).

## UART handling

At 9600 bps a long status line can block transmission for tens of milliseconds. The implementation therefore:

- receives characters into a ring buffer;
- parses complete lines in the main loop;
- uses a small formatter instead of the heavier default print path;
- calls `HBGEN_Pump()` before and during long output paths;
- reports status periodically and state changes through queued snapshots.

Source: [`uart_proto.c`](../firmware/src/uart_proto.c).
