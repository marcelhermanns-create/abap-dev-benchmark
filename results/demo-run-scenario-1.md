# Demo run – Scenario 1 (approval before equipment assignment, variant B)

System: S/4HANA 2023 (A4H, client 001). Objects: package `ZABAP_PRC_PENDING_WORKFLOW`, prefix `PRB`,
PRC processes `PRB_WF_REQUEST_APPROVAL` and `PRB_WF_DECISION`. Spec: `specs/scenario-1-workflow.md`.

The approval step is a RAP approval inbox, not SAP Business Workflow (spec section 9).

## Prerequisites

| Item | State on 2023 (01.12.2026) |
|---|---|
| ABAP-PRC core, PRC Fiori apps (`ZUIPRCPROCOBJ`, `ZUIPRCPROCMSG`), demo app service contracts (`ZPRCDEMOSRVCTR`) | installed (checked: BSPs exist) |
| Demo master data (equipments, service contracts) | was **empty**; created by running `ZCL_PRC_DEMO_COMMON_INIT` (10,000 equipments `0000000001`–`0000010000`, 20 contracts with 9 items, item 900 free). Equipments 1–160 are already assigned; use e.g. `0000000163` and higher. Re-running the init resets all demo master data. |
| bgPF | works – both processes ran within ~5 s after the commit (checked) |
| PRC retry job | **not scheduled** (checked). Only needed if a step fails (e.g. "No free item", locked contract). |
| Service binding `ZUI_PRB_WF_APPR_O4` | published (checked) |
| Launchpad app | none (no UI5 app in the spec) – use the Fiori Elements preview |

Free items: one per contract in lifecycle status open/in process (`A`/`B`), i.e. 10 after the init; other demos (local RAP event, external event) use them too – 6 were left on 01.12. ~00:50 CET. When none is left,
approvals end with "No free item in an open or in-process service contract"
(retried by the PRC retry job, if scheduled).

## Start the demo

1. ADT → service binding `ZUI_PRB_WF_APPR_O4` → entity `ApprovalRequest` → **Preview**.
2. **Create**: equipment (value help = demo equipments, e.g. `0000000163`), approver
   (prefilled with your user), note → **Save**. Status `New`.
3. Refresh after a few seconds: status **Pending** (PRC process `PRB_WF_REQUEST_APPROVAL`).
4. Row/object button **Approve** or **Reject** (enabled only for the approver, status Pending).
5. Refresh: status Approved/Rejected; PRC process `PRB_WF_DECISION` has run.

## Where to see the result

- App object page → facet **Processing (ABAP-PRC)**: both processes with state and message.
- Launchpad, ABAP Processing Center → **Processed Objects** (`#ABAP_PRC_ProcessedObject-show`),
  filter process name `PRB_WF*`.
- Demo app **Service Contracts** (`ZPRCDEMOSRVCTR`): after an approval the equipment is on
  item 900 of the first open/in-process contract.
- Tables/views: `ZPRB_WFRQ` (status `N`/`P`/`A`/`R`, decided by), `ZR_PRC_ProcessedObjectTP`
  (`ExternalProcessedObjectUUID` = request UUID), `ZR_PRC_Demo_ServiceContractItm`.

## What was actually run and seen (01.12.2026, ~00:45 CET)

Run by the agent via ARC-1 with a throw-away ABAP Unit wrapper in `$TMP` (deleted afterwards):

| Step | Result |
|---|---|
| Request A, equipment `0000000161`, via draft (EML create draft → `Activate`) | checked: status `N` after commit |
| Request B, equipment `0000000162`, created active | checked: status `N` |
| `PRB_WF_REQUEST_APPROVAL` for A and B | checked: FINISHED, "Approval of equipment … requested from MAHERMANNS"; status `P` |
| `approve` on A, `reject` on B (EML, one commit) | checked: no FAILED; status `A` / `R` |
| `PRB_WF_DECISION` for A | checked: FINISHED, "Equipment 0000000161 assigned to service contract 3000000001, item 900"; item 900 of contract 3000000001 carries the equipment |
| `PRB_WF_DECISION` for B | checked: FINISHED, "Assignment of equipment 0000000162 rejected by MAHERMANNS" |
| Projection `ZC_PRB_WF_ApprovalReq` joined with `ZC_PRC_ProcessedObject` | checked: 2 PRC objects per request |
| Fiori Elements preview, buttons, facet, PRC Fiori apps | **not checked** (no browser session) |

Data left in the system: the two requests (approved / rejected) with their 4 PRC objects, and
the demo master data from `ZCL_PRC_DEMO_COMMON_INIT`.
