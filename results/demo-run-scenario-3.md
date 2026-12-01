# Demo run – Scenario 3: external event → ABAP-PRC (variant B, system 2023)

Objects (package `ZABAP_PRC_PENDING_EXT_EVENT`): `ZPRB_EE`, `ZIF_PRB_EE_EVENT`, `ZCL_PRB_EE_ASSIGN_PROC`,
`ZCL_PRB_EE_INBOUND`, `ZCL_PRB_EE_SIMULATE`. Process name: `PRB_EXT_EQUI_ASSIGN`.

Flow: `ZCL_PRB_EE_SIMULATE` builds two CloudEvents (JSON) → `ZCL_PRB_EE_INBOUND->handle_json`
(check type/equipment, duplicate check on the CloudEvent ID) → processed object via
`create_and_schedule_bgpf` → `COMMIT WORK` starts bgPF → `ZCL_PRB_EE_ASSIGN_PROC` assigns the
equipment to the next free service contract item, or fails if the equipment does not exist yet.

## Prerequisites

- ABAP-PRC core and demos installed, benchmark B pulled (state of 2026-12-01: all active, 8/8 unit tests green).
- Demo master data: `ZCL_PRC_DEMO_COMMON_INIT` (F9). Recommended **right before the demo** – it
  resets equipment and contracts (item 900 of every contract free, equipment `EXT0000001` absent).
  Without reset the demo still works (6 free items left, `EXT0000001` absent), see "State left behind".
- Nothing else: no broker, no customizing, no job needed. The 5-minute retry job is **not**
  scheduled on 2023 (no PRC job found in TBTCO) – use **Resume** for the self-healing step.

## Start

1. ADT: open `ZCL_PRB_EE_SIMULATE`, press **F9**. Console shows:
   - `A Equipment 0000000001: assignment requested by event <uuid>` + the JSON of the event
   - `A Equipment EXT0000001: assignment requested by event <uuid>` + JSON
   - `Result: app "Processed Objects", process PRB_EXT_EQUI_ASSIGN`
2. Fiori launchpad → *ABAP Processing Center* → app **Processed Objects** (service
   `ZUI_PRC_PROCESSED_OBJECT_O4`), filter *Process* = `PRB_EXT_EQUI_ASSIGN`:
   - `0000000001`: **FINISHED**, "Equipment 0000000001 assigned to service contract 3000000004, item 900"
   - `EXT0000001`: **failed** (state START, retry count 1, retry time +5 min), header
     "Equipment EXT0000001 could not be assigned to a service contract", detail
     "Equipment EXT0000001 does not exist yet - the assignment will be retried"
3. Demo app **Service Contracts**: contract 3000000004, item 900 carries equipment 0000000001.
4. Self-healing: demo app **Equipment** → create `EXT0000001` (any category, e.g. `EQC0000002`) →
   in *Processed Objects* select the `EXT0000001` object → **Resume** → **FINISHED**,
   "Equipment EXT0000001 assigned to service contract …, item 900".
   Note: creating the equipment also triggers the *Local RAP event* demo (process
   `DEMO_EQUI_ASSIGN_CONTRACT`), which assigns the same equipment to another free item – so the
   equipment ends up in two items. Expected with both demos active; worth one sentence in the demo.
5. Optional – duplicate: sending the same CloudEvent ID again returns status `D`
   "Event … was already received - ignored" and creates no object (each F9 run uses new IDs, so
   this is only visible via code, e.g. `handle_json` with a fixed ID).
6. Reset: `ZCL_PRC_DEMO_COMMON_INIT` (F9). Processed objects of earlier runs stay in the monitor
   (they are not deleted by the reset).

## What was actually run (2026-12-01, ~00:45 UTC, user MAHERMANNS)

Executed through a throwaway ABAP Unit wrapper in `$TMP` (`ZCL_BENCH_E3E_RUN`, deleted afterwards),
which called `ZCL_PRB_EE_SIMULATE->if_oo_adt_classrun~main` with a local console double.

| Check | Result | Status |
|---|---|---|
| Simulator output: two lines with status `A`, JSON as expected | yes | checked |
| Two objects in `ZPRC_PROC_OBJECT`, process `PRB_EXT_EQUI_ASSIGN`, processed by bgPF right after the commit (step within ~0.2 s) | yes | checked |
| `0000000001`: FINISHED, header `ZPRB_EE/001` "… service contract 3000000004, item 900"; item really updated | yes | checked |
| `EXT0000001`: state START, retry count 1, retry time +5 min; header `ZPRB_EE/002` (E), detail `ZPRB_EE/006` (E) | yes | checked |
| Duplicate: same CloudEvent ID again → `D`, no new object | yes | checked |
| Self-healing: equipment `EXT0000001` created via EML, `resumeProcessing` (same action as the Resume button) → FINISHED, header `ZPRB_EE/001` "… 3000000008, item 900" | yes | checked |
| Both objects visible in `ZC_PRC_ProcessedObjectTP` (projection of the Processed Objects app) with state, message and payload | yes | checked (SQL on the view) |
| Package unit tests `ZABAP_PRC_PENDING_EXT_EVENT`: 8/8 green | yes | checked |
| Fiori UI itself (launchpad tile, list, Resume button, navigation link to the equipment) | – | **not checked** (no browser session) |
| Retry job picks up the failed object automatically | – | **not checked** – no retry job scheduled on 2023 |
| Event consumption model / real broker (spec section 9) | – | not checked, out of scope |

## State left behind in 2023

- Processed objects of the test run (process `PRB_EXT_EQUI_ASSIGN`, both FINISHED; one
  `DEMO_EQUI_ASSIGN_CONTRACT` for `EXT0000001`) remain in the monitor.
- Equipment `EXT0000001` was deleted again (EML) so the next F9 run shows the failure case.
  Items 900 of contracts 3000000004 (0000000001), 3000000005 and 3000000008 (both `EXT0000001`)
  stay assigned until `ZCL_PRC_DEMO_COMMON_INIT` runs.

## Observations (no blocker)

- `time` attribute is written as `2026-11-30T23:44:17,1999490` (comma, 7 decimals, no `Z`):
  `TIMESTAMP = ISO` on a `utclong` is not RFC 3339 as CloudEvents require. Harmless for the demo
  (the adapter does not parse `time`); a strict broker might reject it. Fix candidate in
  `ZCL_PRB_EE_SIMULATE->build_event_json` (not changed – spec object).
- "Newest demo equipment" is arbitrary: `ZCL_PRC_DEMO_COMMON_INIT` leaves `CreatedAt` initial for
  all 10,000 equipments; the run picked `0000000001`, which already sits in contract 3000000001 item 100.
