# Assumptions and decisions (max. 15)

Taken autonomously during the overnight run (2026-11-30/12-01). Each one can be revisited.

1. **System 2023** (demo.brandeis.de, SAP_BASIS 758). The project MCP server for 2023 timed out on start
   (npx needs ~29 s, limit 30 s); ARC-1 1.11 runs locally as HTTP server and is called through a small
   Node client (`arc23.mjs`). Both variants use the same client, so the overhead is equal.
2. **Measured = writing sources + activation** (incl. unit tests green). Specs fix every name, field and
   source; agents do not design. Spec writing is excluded from the comparison (reported separately).
3. **Scenario order** 2 → 1 → 3; per scenario A and B run in parallel (same system load), scenarios one
   after the other (B shares one repo and one installer).
4. **Packages** `ZABAP_BENCH_A_*` / `ZABAP_BENCH_B_*` (ABAP for Cloud, ZLOCAL), object prefixes `PRA` / `PRB`.
   Names fit the limits with `PRC_DEMO`, so adoption into `abap-prc-demo` is a rename.
5. **Transport requests**: A `A4HK900462`, B `A4HK900464` (local requests). Packages with change recording
   need a request – the installer reported a misleading "already exists in the buffer" without `P_TRKORR`.
6. **Installer run for B** via a throw-away test class `ZCL_BENCH_ZAIK_RUN` in `$TMP` (SUBMIT with
   `P_NODISP`, findings from memory ID), since ARC-1 cannot run reports.
7. **Scenario 1 without SAP Business Workflow**: approval as RAP approval inbox (Fiori Elements V4, draft)
   with two PRC processes. Classic/flexible workflow needs GUI tools (SWDD/PFTC), which neither variant can
   build. The path to a real workflow (`SAP_WAPI_START_WORKFLOW`, template once in SWDD) is documented.
8. **Scenario 3 without broker**: a simulator class injects the CloudEvent into the inbound adapter. The
   Event Consumption Model (ADT wizard) is an optional step outside the measurement; its handler calls the
   same adapter, so with a broker the demo works the same.
9. **Scenario 2 equipment creation simulated** in the PRC process (no real equipment), to avoid triggering
   the equi-assign event of the existing demo.
10. **No UI5 app** in the benchmark: Fiori Elements preview of the service binding is the app. A launchpad
    app for the demo repo can follow in `fiori/abap-prc`.
11. **Public repo without license file** ("All rights reserved"), owner `marcelhermanns-create`.
12. **Demos = variant B** (in the repository and installed by ZAIK); variant A objects stay in
    `ZABAP_BENCH_A_*` for comparison. For scenario 1 the empty demo master data were created with
    `ZCL_PRC_DEMO_COMMON_INIT`.
13. **Coordinator fixes outside the variants** (not counted against B's cleanness, but in its tokens):
    package component/parent via package API and `manualContent`, SU24 objects of the S2 app moved to
    `ZABAP_BENCH_B_MANUAL`.
