# Scenario 2 - Variant B - build log

- Start: 1796080260 (2026-12-01 00:11:00)
- All files written: 1796080706 (+446s), 70 files for 24 objects
- Push 1 (2244379, all files): 1796080716
- Installer run 1: 1796080725-1796080751 (26 s) - DDLS ZI_PRB_XlsStatusVH: use of ZI_PRC_DomainValues not permitted (software component), CDS chain not active
- Push 2 (d1da66b, VH on DDCDS_CUSTOMER_DOMAIN_VALUE): ~1796080820
- Installer run 2: 1796080826-1796080872 (46 s) - all CDS active; ENHO: use of BAdI ZAIK_FIORI_APP_DEPLOYMENT not permitted; activation cancelled
- Diagnosis: ZCL_PRB_XLS_PROC / ZBP_R_PRB_XLSUPLOAD: "use of ... not permitted" for ZIF_PRC_PROCESS, ZCL_PRC_TRANSITION_HANDLR_BASE/_TEST, ZCX_PRC_UNIT_OF_WORK_FAILED, ZPRC_* data elements, ZI_PRC_ProcessedObject, ZCL_PRC_PROCESSING_API; ZCL_PRB_XLS_FILE: syntax error "Unexpected operator IS"
- Extra step (logged): SAPActivate BDEF ZR_PRB_XLSUPLOAD, BDEF ZC_PRB_XLSUPLOAD, SRVD ZUI_PRB_XLSUPL_O4 succeeded (1796080900); DDLX activation refused ("not locked in a transport request"). Next installer run set them inactive again (pull rewrites them, activation cancelled by the ENHO error)
- Installer run 3: 1796080928-1796080970 (42 s) - same result
- Push 3 (9a27f94, IS INITIAL fix): ~1796081000
- Installer run 4: 1796081008-1796081050 (42 s) - ZCL_PRB_XLS_FILE active, its 4 unit tests green; remaining errors only "not permitted" (software component)
- End: 1796081073 (total 813 s)
- Cycles: 3 pushes with sources + 1 log push, 4 installer runs

## Result

**Blocked:** package ZABAP_BENCH_B_XU is in software component HOME (derived by ZAIK from the
root package), ABAP-PRC core and ZAIK are in ZLOCAL. ABAP Cloud forbids non-released objects of
another software component. The PRC API (ZIF_PRC_PROCESS, ZCL_PRC_PROCESSING_API,
ZCL_PRC_TRANSITION_HANDLR_BASE/_TEST, ...) and the ZAIK BAdI are not C1-released. Spec section 2
requires "software component as in the PRC AC packages" (ZLOCAL). Not fixable in the files
without changing behavior; needs the package in ZLOCAL (coordinator / installer descriptor).

- "Alles aktiv": no (not reached)
- "Unit grün": partly - ZCL_PRB_XLS_FILE 4/4 green; ZCL_PRB_XLS_PROC 12 tests not runnable (syntax errors from the software component)

| Object | Type | Status after run 4 |
|---|---|---|
| ZPRB_XU, ZPRB_XU_D, ZPRB_XL, ZPRB_XL_D | TABL | active |
| ZPRB_XLS_STATUS | DOMA, DTEL | active |
| ZPRB_XLS | MSAG | active |
| ZI_PRB_XlsStatusVH, ZR_PRB_XlsUpload, ZR_PRB_XlsLine, ZC_PRB_XlsUpload, ZC_PRB_XlsLine | DDLS | active |
| ZCL_PRB_XLS_FILE | CLAS | active, syntax clean, 4/4 unit tests green |
| ZCL_PRB_XLS_INIT | CLAS | active, syntax clean (depends on BO - not runnable) |
| ZCL_PRB_DEPL_APP_XLS | CLAS | active, syntax clean |
| ZCL_PRB_XLS_PROC | CLAS | syntax errors: PRC objects "not permitted" (software component) |
| ZBP_R_PRB_XLSUPLOAD | CLAS | syntax error: ZCL_PRC_PROCESSING_API "not permitted" |
| ZR_PRB_XlsUpload, ZC_PRB_XlsUpload | BDEF | inactive (activation cancelled; activate fine by hand) |
| ZC_PRB_XlsUpload, ZC_PRB_XlsLine | DDLX | inactive (activation cancelled) |
| ZUI_PRB_XLSUPL_O4 | SRVD | inactive (activation cancelled; activates fine by hand) |
| ZUI_PRB_XLSUPL_O4 | SRVB | inactive, not published |
| ZPRB_DEPL_APP_XLS | ENHO | inactive: BAdI ZAIK_FIORI_APP_DEPLOYMENT "not permitted" |

Translations: installer reports "17 translation file(s) differ - not importable here" (follow-up of the cancelled activation; AC7 not verified).

## Section 2 (after blocker fix b1c0efd: packages in ZLOCAL)

- Start section 2: 1796081150
- Push 5 (79673b6, deviation 1 reverted): 1796081153
- Installer run 5: 1796081159-1796081186 (27 s) - REPO_PULL status S, 0 warnings; ATC 0 prio 1/2; 16 unit tests passed; SU24 default written; SRVB published by the pull (no extra publish step)
- All active: 1796081190 (inactive objects of the user: 0; DWINACTIV for *PRB*: 0)
- Unit green: 1796081202 (ABAP Unit DEVC ZABAP_BENCH_B_XU: 16 tests, 0 failures)
- Syntax check: ZCL_PRB_XLS_PROC, ZBP_R_PRB_XLSUPLOAD, ZCL_PRB_XLS_FILE, ZCL_PRB_XLS_INIT, ZCL_PRB_DEPL_APP_XLS clean
- Section 2: 1 push, 1 installer run, 52 s from section start to "unit green"
- Totals: 4 pushes with sources, 5 installer runs

### Object status after run 5

All 24 objects active: TABL ZPRB_XU, ZPRB_XU_D, ZPRB_XL, ZPRB_XL_D; DOMA/DTEL ZPRB_XLS_STATUS;
MSAG ZPRB_XLS; DDLS ZI_PRB_XlsStatusVH, ZR_PRB_XlsUpload, ZR_PRB_XlsLine, ZC_PRB_XlsUpload,
ZC_PRB_XlsLine; BDEF ZR_/ZC_PRB_XlsUpload; DDLX ZC_PRB_XlsUpload, ZC_PRB_XlsLine;
SRVD/SRVB ZUI_PRB_XLSUPL_O4 (published); CLAS ZBP_R_PRB_XLSUPLOAD, ZCL_PRB_XLS_FILE,
ZCL_PRB_XLS_PROC, ZCL_PRB_XLS_INIT, ZCL_PRB_DEPL_APP_XLS; ENHO ZPRB_DEPL_APP_XLS.

Not checked in this section: AC4 FE preview (manual), AC5/AC6 (classrun ZCL_PRB_XLS_INIT and
PRC run not executed - not part of the task), AC7 (installer: "5 translation file(s) differ -
not importable here"; German texts not verified in logon language DE).
