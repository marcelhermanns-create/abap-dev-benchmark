# Scenario 1 - Variant B: deviations and findings

## Serialization choices (not specified in detail by the spec)

- Draft table ZPRB_WFRQ_D: client field serialized as built-in CLNT field
  `CLIENT` (as in the spec source), not as `MANDT` with data element like
  the scenario-2 draft table; EXCLASS 1, no LANGDEP.
- `.ddls.baseinfo` files added for both views (pattern has them).
- No `.po` files and no German DESCRIPTIONS_CLASS (spec: English only).
- SRVB serialized like zui_prb_xlsupl_o4.srvb.xml (PUBLISHED true);
  abapGit does not publish - publish would be a separate step.

## Blocker (system, outside the scenario-1 files)

The installer pull of ZABAP_BENCH_B aborts before any object is created:
abapGit wants to delete SUSH object C50104C7CE804A6673799D2ADC7062HT
(SU24 data of the scenario-2 app ZUI_PRB_XLSUPL_O4 in ZABAP_BENCH_B_XU,
created in the system, never serialized in the repo). Deletion is refused:
"Application R3TR G4BA ZUI_PRB_XLSUPL_O4 still exists in system".
Result: "Error during uninstall", 29 objects differ, package
ZABAP_BENCH_B_WF stays empty. Reproduced in two runs.

Possible resolutions (decision needed, not done by the build agent):
1. Serialize the SUSH object (and any other system-only objects of
   scenario 2) into src/zabap_bench_b_xu/ so abapGit no longer deletes it.
2. Remove the SU24/G4BA objects of scenario 2 from the system.
3. Installer: do not abort the pull on a failed deletion of an object
   outside the changed set (installer finding).
