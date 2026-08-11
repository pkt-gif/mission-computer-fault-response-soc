# Design source notes

일부 RTL·Firmware·Dashboard 소스 주석에는 팀 개발 당시 사용한 내부 명세 식별자가 남아 있습니다. 공개 저장소에서는 구현·검증에 필요한 문서만 다시 정리했으며, 원본 작업 문서는 팀 통합 저장소의 이력으로 보존합니다.

| Source comment label | Archived team document |
|---|---|
| `00_TEAM_COMMON_SPEC` / `00 문서` | [Common system specification](https://github.com/LDdd130/SOC_Project/blob/main/00_TEAM_COMMON_SPEC_3MEMBERS_RECOVERY_FIXED.md) |
| `01_MEMBER_A` | [Heartbeat Monitor specification](https://github.com/LDdd130/SOC_Project/blob/main/01_MEMBER_A_HEARTBEAT_MONITOR.md) |
| `02_MEMBER_B` / `02 문서` | [Fault Manager specification](https://github.com/LDdd130/SOC_Project/blob/main/02_MEMBER_B_FAULT_MANAGER.md) |
| `03_MEMBER_C` | [Safety Controller specification](https://github.com/LDdd130/SOC_Project/blob/main/03_MEMBER_C_SAFETY_CONTROLLER_RECOVERY_FIXED.md) |
| `04_TEAM_SHARED` / `04 체크리스트` | [Integration checklist](https://github.com/LDdd130/SOC_Project/blob/main/04_TEAM_SHARED_INTEGRATION_CHECKLIST_RECOVERY_FIXED.md) |

이 링크들은 설계 의도와 코드 주석의 출처를 추적하기 위한 기록입니다. 현재 공개본의 실제 재현 범위와 실행 결과는 [Verification](./verification.md), 인터페이스 정의는 [Register Map](./register-map.md)과 [UART Protocol](./uart-protocol.md)을 기준으로 확인합니다.
