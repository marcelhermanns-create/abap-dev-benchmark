# Demo run – Scenario 2 (Excel upload with staging, variant B)

System: S/4HANA 2023 (A4H, client 001). Objects: package `ZABAP_PRC_PENDING_XLSX_UPLOAD`, prefix `PRB`,
PRC process `PRB_XLS_EQUI`. Spec: `specs/scenario-2-excel-staging.md`.

## Prerequisites

| Item | State on 2023 (01.12.2026) |
|---|---|
| ABAP-PRC core, PRC Fiori apps (`ZUIPRCPROCOBJ`, `ZUIPRCPROCMSG`, `ZUIPRCRUN`) | installed (checked: BSPs exist) |
| bgPF (background processing of new PRC objects) | works – the 3 objects were processed < 1 s after the commit (checked) |
| PRC retry job | **not scheduled** (checked: no released/scheduled PRC job in TBTCO). Only matters for `EQ-1002`: it stays in `START` with retry count 1 and is not retried automatically. |
| Service binding `ZUI_PRB_XLSUPL_O4` | published (checked) |
| Launchpad app (BSP `ZPRBXLSUPL`) | does not exist (spec open point 1) – use the Fiori Elements preview |

## Start the demo

Option A – sample data in one step (no UI):

1. ADT → class `ZCL_PRB_XLS_INIT` → Run as → ABAP Application (Console) (F9).
2. Output: `Sample upload <uuid> created, processing started`. Earlier uploads with
   description `Sample upload` are deleted (their PRC objects stay).

Option B – like a user, in the app:

1. ADT → service binding `ZUI_PRB_XLSUPL_O4` → entity `Upload` → **Preview**.
2. **Create**, enter a description, upload `specs/scenario-2-sample.xlsx` in the file field.
   The draft shows 3 staging lines, status `Ready` (lines are editable in the draft).
3. **Save**, then **Start processing**. Status changes to `Processing started`.

## Where to see the result

- App object page (preview of `ZUI_PRB_XLSUPL_O4`): the line table shows the PRC state and
  message per line (association `_ProcessedObject`).
- Launchpad, ABAP Processing Center → **Processed Objects** (`#ABAP_PRC_ProcessedObject-show`),
  filter process name `PRB_XLS_EQUI`; steps and messages on the object page;
  **Processed Messages** (`#ABAP_PRC_ProcessedMessage-show`) for the detail messages.
- Tables/views: `ZPRB_XU` (upload), `ZPRB_XL` (lines), `ZR_PRC_ProcessedObjectTP`
  (`ProcessName = 'PRB_XLS_EQUI'`), `ZR_PRC_ProcessedStepTP`, `ZI_PRC_ProcessedMessage`.

Expected (AC6):

| Line | PRC state | Steps | Last message |
|---|---|---|---|
| EQ-1000 | FINISHED | START → CREATE_EQUI → CHECK_INSTALL → INSTALL_EQUI → FINISHED | `Equipment EQ-1000 installed at PLANT-01/HALL-A (simulated)` |
| EQ-1001 | FINISHED | START → CREATE_EQUI → CHECK_INSTALL → FINISHED | `Equipment EQ-1001 needs no installation` |
| EQ-1002 | START, retry 1 | failed in START | header `ZPRB_XLS/004` "Row data of equipment EQ-1002 could not be validated", detail `ZPRB_XLS/003` "Equipment category is missing" |

## What was actually run and seen (01.12.2026, ~00:40 CET)

Run by the agent via ARC-1 with throw-away ABAP Unit wrappers in `$TMP` (deleted afterwards):

| Check | Result |
|---|---|
| `ZCL_PRB_XLS_INIT=>initialize( )` (option A) | checked: upload status `P`, `LINE_COUNT = 3`, 3 rows in `ZPRB_XL` (AC5) |
| PRC run of option A | checked: 3 objects of `PRB_XLS_EQUI`, exactly as in the table above, incl. `ZPRB_XLS/003` (AC6) |
| Draft path like the app (EML: create draft → update `Attachment` → `Activate` → `startProcessing`) | checked: draft status `R` with 3 draft lines; after activation `R`, 3 lines; after start `P`; same 3 PRC results |
| `specs/scenario-2-sample.xlsx` parsed by `ZCL_PRB_XLS_FILE=>read` | checked: no error, 3 rows with the expected values |
| Projection `ZC_PRB_XlsLine` joined with `ZC_PRC_ProcessedObject` | checked: states visible per line |
| Fiori Elements preview, file upload in the browser, PRC Fiori apps | **not checked** (no browser session) |
| German texts (AC7) | not checked in this run |

Data left in the system: upload `Sample upload` and upload `E2E draft upload` (3 lines each)
and their 6 PRC objects – usable as demo data.
