# AXI4-Lite Register Map

All registers are 32-bit and word-aligned. Base addresses are assigned in the Vivado Address Editor; offsets below are part of the project interface.

`W1P` means writing `1` generates a one-clock pulse. `W1C` means writing `1` clears only the selected pending bit. IRQ outputs are level-sensitive while an enabled pending bit remains set.

## Heartbeat Monitor · `0x44A1_0000`

| Offset | Register | Access | Description |
|---:|---|:---:|---|
| `0x00` | `CTRL` | RW/W1P | bit0 Enable · bit1 Clear All · bit2 Auto Recover |
| `0x04` | `STATUS` | R | Alive `[2:0]` · Timeout `[10:8]` |
| `0x08` | `TIMEOUT0` | RW | D0 timeout in clock counts |
| `0x0C` | `TIMEOUT1` | RW | D1 timeout in clock counts |
| `0x10` | `TIMEOUT2` | RW | D2 timeout in clock counts |
| `0x14` | `LAST_COUNT0` | R | D0 elapsed count |
| `0x18` | `LAST_COUNT1` | R | D1 elapsed count |
| `0x1C` | `LAST_COUNT2` | R | D2 elapsed count |
| `0x20` | `IRQ_EN` | RW | Timeout IRQ enable `[2:0]` |
| `0x24` | `IRQ_STATUS` | R/W1C | Timeout pending `[2:0]` |

## Fault Manager · `0x44A0_0000`

| Offset | Register | Access | Description |
|---:|---|:---:|---|
| `0x00` | `CTRL` | RW/W1P | bit0 Enable · bit1 Reset Fault |
| `0x04` | `FAULT_INPUT` | R | Timeout `[2:0]` · Error `[10:8]` · Critical `[18:16]` |
| `0x08` | `CRITICAL_MASK` | RW | Devices treated as Critical; default `0b100` |
| `0x0C` | `PERSIST_LIMIT` | RW | Consecutive `eval_tick` count; default 5 |
| `0x10` | `FAULT_LEVEL` | R | Level 0–3 |
| `0x14` | `FAULT_DEVICE` | R | D0/D1/D2/Multiple |
| `0x18` | `FAULT_CODE` | R | None/Timeout/Error/Critical/Multi |
| `0x1C` | `FAULT_COUNT` | R | D0 `[7:0]` · D1 `[15:8]` · D2 `[23:16]` |
| `0x20` | `IRQ_EN` | RW | Fault-change IRQ enable |
| `0x24` | `IRQ_STATUS` | R/W1C | Fault-change pending |
| `0x2C` | `ID` | R | `0x464D4752` (`FMGR`) |

## Safety Controller · `0x44A2_0000`

| Offset | Register | Access | Description |
|---:|---|:---:|---|
| `0x00` | `CTRL` | RW/W1P | bit0 Enable · bit1 Manual Reset |
| `0x04` | `SYSTEM_STATE` | R | Normal/Warning/Degraded/Safe Mode |
| `0x08` | `OUTPUT_ENABLE` | R | Device output mask `[2:0]` |
| `0x0C` | `DEGRADE_MASK` | RW | Fallback mask when device is not specific |
| `0x10` | `RECOVERY_COUNT` | RW | Required consecutive recovery observations |
| `0x14` | `STATE_TIMER` | R | Cycles elapsed in current state |
| `0x18` | `IRQ_EN` | RW | State-change IRQ enable |
| `0x1C` | `IRQ_STATUS` | R/W1C | State-change pending |

## Control-write rule

Each `CTRL` register combines a stored Enable bit and a W1P command bit. Firmware maintains an Enable shadow and includes the desired Enable value whenever it writes a pulse command. This prevents a Manual Reset, Clear or Reset Fault command from accidentally disabling the corresponding IP.

Canonical C definitions are in [`mission_ip_regs.h`](../firmware/src/mission_ip_regs.h).
