# Scenario 1 – Variant A (on-stack, ARC-1, system 2023) – Log

## Timestamps (Unix / local time)

| Milestone | Unix | Time | Elapsed |
|---|---|---|---|
| Start | 1796081173 | 00:26:13 | 0 s |
| All sources written (last write: SRVB create) | 1796081325 | 00:28:45 | 152 s |
| Everything active (SRVB activated + published) | 1796081328 | 00:28:48 | 155 s |
| ABAP Unit green (6/6) | 1796081335 | 00:28:55 | 162 s |

## Counters

- Activation calls: 9 (+1 publish), of which 4 failed:
  1. batch BDEF R + 3 CLAS – failed (BDEF still inactive -> classes could not resolve the BO; BP: parse error, see deviations-A #1)
  2. BDEF ZR_PRA_WF_APPROVALREQ single – ok
  3. batch 3 CLAS – failed (BP parse error, real)
  4. BP single – failed (error text: line 51 "statement before READ not closed")
  5. BP single after fix – failed only because REQUEST/DECISION classes still inactive (expected)
  6. batch 3 CLAS – ok
  - plus: batch_create 1 (MSAG, 2 TABL, 2 DDLS, inline activation) ok; batch_create 3 (BDEF C, DDLX, SRVD, activateAtEnd) ok; SRVB activate ok
- Correction loops: 1 (ZBP_R_PRA_WF_APPROVALREQ, method DECIDE signature – deviations-A #1)
- Syntax checks (SAPDiagnose) for diagnosis: 3 (returned no errors on inactive versions – not helpful)
- Non-SAP retries: 0

## Build steps

1. batch_create (inline activation): MSAG ZPRA_WF (13 messages), TABL ZPRA_WFRQ, ZPRA_WFRQ_D, DDLS ZR_/ZC_PRA_WF_APPROVALREQ – ok
2. create BDEF ZR_PRA_WF_APPROVALREQ; create CLAS ZBP_R_PRA_WF_APPROVALREQ, ZCL_PRA_WF_REQUEST_PROC, ZCL_PRA_WF_DECISION_PROC + implementations (+ testclasses) includes – 9 writes
3. activate BDEF R alone, fix BP, activate 3 classes together – ok
4. batch_create (activateAtEnd): BDEF ZC_PRA_WF_APPROVALREQ, DDLX ZC_PRA_WF_APPROVALREQ, SRVD ZUI_PRA_WF_APPR_O4 – ok
5. SRVB ZUI_PRA_WF_APPR_O4 (OData V4 UI, 0001): created, activated, **published** (publish_srvb)
6. ABAP Unit DEVC ZABAP_BENCH_A_WF: 6 passed, 0 failed

## Objects (12 + package) – status

| # | Object | Type | Status |
|---|---|---|---|
| 1 | ZABAP_BENCH_A_WF | DEVC | existed before |
| 2 | ZPRA_WF | MSAG | saved (13 messages, EN) |
| 3 | ZPRA_WFRQ | TABL | active |
| 4 | ZPRA_WFRQ_D | TABL | active |
| 5 | ZR_PRA_WF_APPROVALREQ | DDLS | active, syntax ok (1 warning: CAST INT1 to identical type) |
| 6 | ZC_PRA_WF_APPROVALREQ | DDLS | active, syntax ok |
| 7 | ZR_PRA_WF_APPROVALREQ | BDEF | active, syntax ok |
| 8 | ZC_PRA_WF_APPROVALREQ | BDEF | active, syntax ok |
| 9 | ZC_PRA_WF_APPROVALREQ | DDLX | active |
| 10 | ZUI_PRA_WF_APPR_O4 | SRVD | active |
| 11 | ZUI_PRA_WF_APPR_O4 | SRVB | active, published |
| 12 | ZBP_R_PRA_WF_APPROVALREQ | CLAS | active, syntax ok |
| 13 | ZCL_PRA_WF_REQUEST_PROC | CLAS | active, syntax ok, 3/3 unit |
| 14 | ZCL_PRA_WF_DECISION_PROC | CLAS | active, syntax ok, 3/3 unit |

Inactive objects of the user (SAPRead INACTIVE_OBJECTS): 0.

## Acceptance (section 2)

| AC | Result |
|---|---|
| AC1 all 12 active, syntax clean | yes |
| AC2 ABAP Unit 6/6 | yes |
| AC3 SRVB published | published yes; FE preview not opened -> manual check by Marcel open |
| AC4 flow test | not executed (functional check, outside the measurement) |
