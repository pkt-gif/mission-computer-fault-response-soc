# MicroBlaze V Firmware

The application configures and observes the FPGA Custom IP; authoritative fault classification and output gating remain in RTL.

- [`src/main.c`](./src/main.c): global boot sequence and main loop
- [`src/mission_ip_regs.h`](./src/mission_ip_regs.h): addresses, offsets and encodings
- [`src/mission_intr.c`](./src/mission_intr.c): AXI INTC, W1C and snapshot ring
- [`src/uart_proto.c`](./src/uart_proto.c): RX buffer, command parser and status/event output
- [`src/hb_gen.c`](./src/hb_gen.c): Heartbeat generation and Timeout injection
- [`hardware-handoff/mission_soc_wrapper.xsa`](./hardware-handoff/mission_soc_wrapper.xsa): preserved Vivado hardware handoff

See [Firmware Design](../docs/firmware-design.md) and [Build Guide](../docs/build-guide.md).
