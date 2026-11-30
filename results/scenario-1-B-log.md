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
- Installer run 3: 1796081718 - 1796081749 (31 s): pull OK (status W:
  DDLS ZR_PRB_WF_APPROVALREQ "CAST INT1 to identical type"), all objects
  created; ZBP_R_PRB_WF_APPROVALREQ syntax error (line 51: TYPE TABLE FOR
  READ IMPORT inside METHODS "statement before READ not closed").
- Fix: TYPES tt_read_keys / tt_read_result before METHODS decide.
  Commit 0e90679, pushed with log commit acecd05 at 1796081820.
- Installer run 4: 1796081796 - 1796081810 (14 s) - ran BEFORE the push
  (push had failed: pull --rebase blocked by the unstaged log); no change,
  only MANUAL_CONTENT moves (G4BA/SUSH of ZUI_PRB_WF_APPR_O4 ->
  ZABAP_BENCH_B_MANUAL, done by the installer).
- Installer run 5: 1796081820 - 1796081852 (32 s): 1 object pulled,
  ATC 0 prio 1.
- Alles aktiv: 1796081852 (INACTIVE_OBJECTS 0, syntax of all 9 source
  objects without errors; 1 warning in ZR view, see deviations).
- SRVB ZUI_PRB_WF_APPR_O4: published=true after the pull (no manual
  publish needed; G4BA/SUSH moved to ZABAP_BENCH_B_MANUAL by installer).
- Unit gruen: 1796081887 - ABAP Unit DEVC ZABAP_BENCH_B_WF: 6/6 passed.
- Section 2 cycles: 2 pushes (fix + log), 3 installer runs (1 wasted).
- Total: 3 pushes with source/log content, 5 installer runs.

## Objects (final)

| Object | Status |
|---|---|
| MSAG ZPRB_WF | active |
| TABL ZPRB_WFRQ | active |
| TABL ZPRB_WFRQ_D | active |
| DDLS ZR_PRB_WF_APPROVALREQ | active (warning CAST INT1) |
| DDLS ZC_PRB_WF_APPROVALREQ | active |
| BDEF ZR_PRB_WF_APPROVALREQ | active |
| BDEF ZC_PRB_WF_APPROVALREQ | active |
| DDLX ZC_PRB_WF_APPROVALREQ | active |
| SRVD ZUI_PRB_WF_APPR_O4 | active |
| SRVB ZUI_PRB_WF_APPR_O4 | active, published |
| CLAS ZBP_R_PRB_WF_APPROVALREQ | active |
| CLAS ZCL_PRB_WF_REQUEST_PROC | active, 3/3 tests green |
| CLAS ZCL_PRB_WF_DECISION_PROC | active, 3/3 tests green |

Functional check 4 (flow test): not done (not part of the measurement).
