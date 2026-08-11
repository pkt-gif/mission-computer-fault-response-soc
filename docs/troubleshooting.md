# Troubleshooting Notes

## 1. UART transmission delayed RX and Heartbeat generation

**Observed**

- GUI commands could be missed during long status output.
- Heartbeat Timeout could appear without an intentional injection.

**Cause**

AXI UARTLite runs at 9600 bps. A long Blocking status line occupies the CPU for tens of milliseconds, delaying RX servicing and software-generated Heartbeats.

**Resolution**

- receive bytes through an RX ring buffer;
- parse only complete lines;
- use the lightweight `PROTO_Printf` path;
- call `HBGEN_Pump()` before and during long output operations.

Relevant source: [`uart_proto.c`](../firmware/src/uart_proto.c), [`hb_gen.c`](../firmware/src/hb_gen.c).

## 2. Polling missed short WARNING transitions

**Observed**

With a 1 ms evaluation tick and `PERSIST_LIMIT=5`, a temporary WARNING could last about 5 ms and disappear before the next main-loop observation.

**Cause**

Polling records the value at sample time, not every intermediate transition.

**Resolution**

Each IP IRQ handler clears the pending source with W1C, captures a compact HB/FM/SC snapshot, and pushes it into a 16-entry ring. The main loop drains the ring and emits ordered `$EVENT` messages outside interrupt context.

Relevant source: [`mission_intr.c`](../firmware/src/mission_intr.c), [`mission_intr.h`](../firmware/src/mission_intr.h).

## 3. Partial initialization exposed transient policy combinations

**Observed risk**

If MicroBlaze restarts while the peripheral IP state remains, changing one IP at a time can temporarily combine old and new settings.

**Cause**

The safety path is hardware-driven and does not automatically pause while firmware reconfigures registers.

**Resolution**

Firmware starts from a global Disable state, disables IRQs, writes every configuration value, clears pending state, connects AXI INTC, and then enables downstream decision IPs before the Heartbeat Monitor and global interrupts.

Relevant source: [`main.c`](../firmware/src/main.c).

## 4. Dashboard baudrate differed from the implemented board

**Observed risk**

The original dashboard defaulted to 115200 while the implemented AXI UARTLite instance used 9600.

**Resolution in this public version**

`DEFAULT_BAUDRATE` now matches the Block Design at 9600. Other generated designs must still keep both endpoints synchronized.

Relevant source: [`constants.py`](../dashboard/mission_dashboard/constants.py).
