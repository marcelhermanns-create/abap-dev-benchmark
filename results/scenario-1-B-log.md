# Scenario 1 - Variant B log

- Start: 1796081252 (2026-12-01 00:27:32)
- Alle Dateien geschrieben: 1796081461 (00:31:01)
- Commit/Push 1: f89b6bf at 1796081470 (00:31:10)
- Installer run 1: 1796081476 - 1796081508 (32 s)
- Installer run 2: 1796081527 - 1796081556 (29 s)
- Result of both runs: REPO_PULL ZABAP_BENCH_B aborted with
  "Error during uninstall": abapGit tries to delete SUSH
  C50104C7CE804A6673799D2ADC7062HT (SU24 data of app ZUI_PRB_XLSUPL_O4,
  scenario 2 / package ZABAP_BENCH_B_XU, exists in the system but has never
  been in the repo) - "Application R3TR G4BA ZUI_PRB_XLSUPL_O4 still exists
  in system; deletion not permitted".
- Package ZABAP_BENCH_B_WF exists in the system but contains 0 objects;
  INACTIVE_OBJECTS: 0. None of the 12 objects of scenario 1 was imported.
- STOPPED: blocker outside the scenario-1 files (system / scenario 2).
- "alles aktiv": not reached. "Unit gruen": not reached.
- Push/installer cycles: 1 push, 2 installer runs.

## Objects (status after run 2)

| Object | Status |
|---|---|
| MSAG ZPRB_WF | not imported |
| TABL ZPRB_WFRQ | not imported |
| TABL ZPRB_WFRQ_D | not imported |
| DDLS ZR_PRB_WF_APPROVALREQ | not imported |
| DDLS ZC_PRB_WF_APPROVALREQ | not imported |
| BDEF ZR_PRB_WF_APPROVALREQ | not imported |
| BDEF ZC_PRB_WF_APPROVALREQ | not imported |
| DDLX ZC_PRB_WF_APPROVALREQ | not imported |
| SRVD ZUI_PRB_WF_APPR_O4 | not imported |
| SRVB ZUI_PRB_WF_APPR_O4 | not imported |
| CLAS ZBP_R_PRB_WF_APPROVALREQ | not imported |
| CLAS ZCL_PRB_WF_REQUEST_PROC | not imported |
| CLAS ZCL_PRB_WF_DECISION_PROC | not imported |

## Section 2 (after blocker fix c64aa4f)

- Start section 2: 1796081718 (00:35:18)
