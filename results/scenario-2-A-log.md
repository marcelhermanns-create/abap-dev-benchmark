# Scenario 2 – Variant A (on-stack, ARC-1, system 2023) – Log

## Timestamps (Unix / local time)

| Milestone | Unix | Time | Elapsed |
|---|---|---|---|
| Start | 1796080260 | 00:11:00 | 0 s |
| All sources written (last write: ENHO create) | ~1796080470 | ~00:14:30 | ~210 s |
| Everything active (ENHO activated) | 1796080473 | 00:14:33 | 213 s |
| ABAP Unit green (16/16) | 1796080483 | 00:14:43 | 223 s |

## Counters

- Activation calls: 13 (of which 2 failed: terminal activation of batch 2, then single activation of
  `ZCL_PRA_XLS_FILE` to get the error text – hidden by ARC1_MINIMAL_ERRORS in batch result)
- Correction loops: 1 (`ZCL_PRA_XLS_FILE`, see deviations-A #1)
- Non-SAP retries: 1 batch rejected by ARC-1 preflight (DDLS name must be upper case, nothing created);
  1 local script error (wrong file name, nothing sent)

## Build steps

1. batch_create (inline activation): MSAG, DOMA, DTEL, 4 TABL, DDLS ZI_PRA_XLSSTATUSVH – ok
2. batch_create (activateAtEnd): CLAS ZCL_PRA_XLS_FILE, 4 DDLS R/C, 2 DDLX – written, activation failed
   (FILE: syntax error) → R CDS activated, FILE fixed, FILE + testclasses activated, C CDS, DDLX activated
3. CLAS ZCL_PRA_XLS_PROC: create + implementations + testclasses include, activated
4. BDEF ZR_PRA_XLSUPLOAD + CLAS ZBP_R_PRA_XLSUPLOAD (+ locals_imp), activated together
5. batch_create (activateAtEnd): BDEF ZC_PRA_XLSUPLOAD, SRVD, CLAS ZCL_PRA_XLS_INIT, CLAS ZCL_PRA_DEPL_APP_XLS – ok
6. SRVB ZUI_PRA_XLSUPL_O4 (OData V4 UI, 0001): created, activated, **published** via ARC-1 (publish_srvb)
7. ENHO ZPRA_DEPL_APP_XLS (BAdI impl., spot ZAIK_DEPLOYMENT_DESCRIPTORS, filter SERVICE_BINDING = 'ZUI_PRA_XLSUPL_O4') – created, activated

## Objects (24) – status

| # | Object | Type | Status |
|---|---|---|---|
| 1 | ZPRA_XU | TABL | active |
| 2 | ZPRA_XU_D | TABL | active |
| 3 | ZPRA_XL | TABL | active |
| 4 | ZPRA_XL_D | TABL | active |
| 5 | ZPRA_XLS_STATUS | DOMA | active |
| 6 | ZPRA_XLS_STATUS | DTEL | active |
| 7 | ZI_PRA_XLSSTATUSVH | DDLS | active, syntax ok |
| 8 | ZR_PRA_XLSUPLOAD | DDLS | active, syntax ok |
| 9 | ZR_PRA_XLSLINE | DDLS | active, syntax ok |
| 10 | ZC_PRA_XLSUPLOAD | DDLS | active, syntax ok |
| 11 | ZC_PRA_XLSLINE | DDLS | active, syntax ok |
| 12 | ZR_PRA_XLSUPLOAD | BDEF | active, syntax ok |
| 13 | ZC_PRA_XLSUPLOAD | BDEF | active, syntax ok |
| 14 | ZC_PRA_XLSUPLOAD | DDLX | active |
| 15 | ZC_PRA_XLSLINE | DDLX | active |
| 16 | ZUI_PRA_XLSUPL_O4 | SRVD | active |
| 17 | ZUI_PRA_XLSUPL_O4 | SRVB | active, published |
| 18 | ZBP_R_PRA_XLSUPLOAD | CLAS | active, syntax ok |
| 19 | ZCL_PRA_XLS_FILE | CLAS | active, syntax ok (2 warnings: ABAP Doc position), 4/4 unit |
| 20 | ZCL_PRA_XLS_PROC | CLAS | active, syntax ok, 12/12 unit |
| 21 | ZCL_PRA_XLS_INIT | CLAS | active, syntax ok |
| 22 | ZPRA_XLS | MSAG | saved (13 messages, EN) |
| 23 | ZCL_PRA_DEPL_APP_XLS | CLAS | active, syntax ok |
| 24 | ZPRA_DEPL_APP_XLS | ENHO | active |

Inactive objects of the user (SAPRead INACTIVE_OBJECTS): 0.

## Acceptance (section 1)

| AC | Result |
|---|---|
| AC1 all 24 active | yes (inactive list empty) |
| AC2 syntax clean | yes (10 CLAS/DDLS batch check + 2 BDEF: no errors) |
| AC3 ABAP Unit 16/16 | yes (SAPDiagnose unittest DEVC ZABAP_BENCH_A_XU: 16 passed, 0 failed) |
| AC4 SRVB published | published yes; FE preview not opened → manual check by Marcel open |
| AC5 classrun ZCL_PRA_XLS_INIT | not executed (outside the scope of this run: active/syntax/unit only) |
| AC6 PRC run | not executed (depends on AC5) |
| AC7 German translations | not done: ARC-1 offers no translation/logon-language write (SAPWrite has no language parameter) → "not possible" via ARC-1 |
