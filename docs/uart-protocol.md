# UART Protocol

## Link

| Item | Value |
|---|---|
| Baudrate | `9600` |
| Format | `8N1` |
| Encoding | ASCII-compatible UTF-8 |
| Field delimiter | comma |
| Line terminator | `\n`; `\r\n` accepted |

## FPGA → PC

### Periodic status

```text
$MISSION,timestamp,state,level,device,code,alive,timeout,output_enable,
         actuator_enable,control_valid,state_timer,count0,count1,count2
```

Example:

```text
$MISSION,1250,SAFE_MODE,3,2,3,0x03,0x04,0x00,0,0,3245,0,0,1
```

### Event and interrupt status

```text
$EVENT,timestamp,event_type,arg0,arg1,arg2
$IRQ,irq_enable,hb_pending,fm_pending,sc_pending
```

### Command result

```text
$ACK,command,arg0,arg1
$ERR,error_code,description
```

## PC → FPGA

### Read

```text
GET,STATUS
GET,CONFIG
GET,IRQ
```

### Configure

```text
SET,TIMEOUT,<device>,<clock_count>
SET,CRITICAL_MASK,<mask>
SET,PERSIST_LIMIT,<count>
SET,RECOVERY_COUNT,<count>
SET,DEGRADE_MASK,<mask>
SET,IRQ_EN,<mask>
```

### Control

```text
CMD,MANUAL_RESET
CMD,RESET_FAULT
CMD,CLEAR_IRQ
CMD,CLEAR_HEARTBEAT
```

### Fault injection

```text
INJECT,ERROR,<device>,ON|OFF
INJECT,CRITICAL,<device>,ON|OFF
INJECT,TIMEOUT,<device>,ON|OFF
INJECT,CLEAR,ALL
```

`INJECT,TIMEOUT` stops or restarts the chosen Heartbeat source. The Heartbeat Monitor still performs the Timeout decision.

The dashboard parser accepts the required status fields and the extended fields emitted by the current firmware. The implementation-level reference remains [`dashboard/README_PROTOCOL.md`](../dashboard/README_PROTOCOL.md).
