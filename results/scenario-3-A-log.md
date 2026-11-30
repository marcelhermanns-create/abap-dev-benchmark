# Scenario 3 – Variant A (on-stack, ARC-1, system 2023) – Log

## Timestamps (Unix / local time)

| Milestone | Unix | Time | Elapsed |
|---|---|---|---|
| Start | 1796081173 | 00:26:13 | 0 s |
| All sources written (last write: CLAS ZCL_PRA_EE_SIMULATE create) | 1796081213 | 00:26:53 | 40 s |
| Everything active (2nd batch activation of the 3 classes) | 1796081235 | 00:27:15 | 62 s |
| ABAP Unit green (8/8) | 1796081241 | 00:27:21 | 68 s |

## Counters

- Activation calls: 3 (batch_create MSAG+INTF with inline activation – ok; batch activation of the 3
  classes – failed; same batch after fix – ok)
- Failed activations: 1 (ZCL_PRA_EE_INBOUND, method TO_UUID; the batch result showed the error text
  directly, no single activation needed)
- Correction loops: 1 (see scenario-3-deviations-A.md #1), fixed with SAPWrite edit_method
- Non-SAP retries: 0

## Build steps

1. Node script extracts the 7 ABAP blocks of spec section 5 and replaces `{p}`/`{P}` → `pra`/`PRA`.
2. SAPWrite batch_create: MSAG ZPRA_EE (10 messages, EN), INTF ZIF_PRA_EE_EVENT – created, active.
3. SAPWrite create/update: ZCL_PRA_EE_ASSIGN_PROC (main, implementations, testclasses),
   ZCL_PRA_EE_INBOUND (main, testclasses), ZCL_PRA_EE_SIMULATE – written inactive.
4. SAPActivate batch (3 classes) – failed: `CONVERT_UUID_C36` has no RETURNING parameter.
5. SAPWrite edit_method ZCL_PRA_EE_INBOUND~TO_UUID – fixed; SAPActivate batch – all 3 active.
6. SAPDiagnose unittest DEVC ZABAP_BENCH_A_EE – 8/8 passed.
7. SAPDiagnose syntax on the 3 classes – no errors, no warnings.

## Objects (5) – status

| # | Object | Type | Status |
|---|---|---|---|
| 1 | ZPRA_EE | MSAG | saved (10 messages, EN) |
| 2 | ZIF_PRA_EE_EVENT | INTF | active |
| 3 | ZCL_PRA_EE_ASSIGN_PROC | CLAS (+locals_imp, testclasses) | active, syntax ok, 2/2 unit |
| 4 | ZCL_PRA_EE_INBOUND | CLAS (+testclasses) | active, syntax ok, 6/6 unit |
| 5 | ZCL_PRA_EE_SIMULATE | CLAS | active, syntax ok |

Inactive objects of the user (SAPRead INACTIVE_OBJECTS): none of this package (the list contains only
ZPRA_WF_* objects of another scenario/session).

Acceptance criteria: 1 ok, 2 ok, 3 ok (8/8). 4 n/a (variant B). 5 not executed (outside measurement).
