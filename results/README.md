# Results: on-stack (ARC-1) vs. off-stack (Git + ZAIK installer)

System: S/4HANA 2023 dev trial (SAP_BASIS 758), 2026-12-01 night. One agent per scenario and variant,
same spec, same ARC-1 client. Measured: writing the sources until everything is active and ABAP Unit
is green. Spec writing is excluded. Raw numbers: [metrics-raw.md](metrics-raw.md); decisions:
[assumptions.md](assumptions.md); per run: `scenario-<n>-<A|B>-log.md`, `scenario-<n>-deviations-<A|B>.md`.

## Summary

| Scenario | Objects | A tokens | B tokens | A time to green | B time to green | B install cycles |
|---|---|---|---|---|---|---|
| 1 Approval (RAP inbox + 2 PRC processes) | 12 | 119 k | 168 k ¹ | 162 s | ~380 s ² | 5 (2 blocked, 1 wasted) |
| 2 Excel staging (FE V4 draft, XCO, PRC) | 24 | 149 k | 246 k ¹ | 223 s | ~540 s ² | 5 (4 blocked) |
| 3 External event (adapter, simulator, PRC) | 5 | 110 k | 113 k | 68 s | 208 s | 2 (+1 control run) |
| **Total** | **41** | **378 k** | **527 k** | **453 s** | **~1,130 s** | |

¹ Includes diagnosing a setup/kit blocker (see below); the clean value is lower but was not measured.
² Estimated without the blocker: time to write the files plus the cycles after the fix. Measured wall
clock including the blocker: S1 552 s, S2 930 s.

All six runs reached: all objects active, syntax clean, ABAP Unit green (6/6, 16/16, 8/8 in both
variants). Scenario 3 is the only clean head-to-head without a blocker: same tokens (+3 %), off-stack
2.4 × slower.

## Findings

**Time.** On-stack is 2–3 × faster. One ARC-1 call takes ~0.2 s; one installer run (abapGit pull,
activation, follow-up steps) 26–46 s, and every correction needs commit, push and another run.

**Tokens.** Similar for plain classes (S3). For RAP/DDIC-heavy work (S2) off-stack needs more: abapGit
XML per object (tables, domains, SRVB, translations) is more text than the ADT source, and installer
output has to be read after each cycle.

**Error feedback.** On-stack reports syntax errors at activation. Off-stack, abapGit reported a class
with a syntax error as active (S3); the error only showed in ABAP Unit / ATC. abaplint did not catch it.

**What off-stack does for free.** The pull published the service bindings and wrote SU24 values;
everything lands in the request `P_TRKORR`; the repository is the complete state (reviewable, diffable,
installable in another system). On-stack would need extra steps for each of these.

**Setup and kit findings (off-stack only, all fixed for the benchmark):**
1. The repository packages end up in component `HOME` without parent; ABAP Cloud then refuses the PRC
   objects from `ZLOCAL` ("use of … not permitted"). Root cause (confirmed 2026-12-01): the kit creates
   the packages correctly (parent, `ZLOCAL`), but the abapGit pull deserializes `package.devc.xml` when
   it differs from the system (e.g. the short text) and resets parent and component. The kit does not
   detect this afterwards. Workaround: set parent/component via the package API, then pull again.
2. Without `P_TRKORR` the kit reports a misleading "already exists in the buffer" for packages with
   change recording.
3. Without `manualContent` in the descriptor the SU24 objects (G4BA/SUSH) of an app stay in the
   repository tree; the next pull tries to delete them and aborts the whole pull. Kit could refuse to run
   (or warn early) when `manualContent` is missing and the repository contains service bindings.
4. The kit reads the descriptor from raw.githubusercontent.com, which is cached for a few minutes. A run
   right after a push used the old descriptor and installed into the old packages. Workaround: pass the
   descriptor in `P_DESC`.

**Spec errors on 758 found by both variants** (same minimal fix in A and B): `condense( ) IS INITIAL`;
`cl_system_uuid=>convert_uuid_c36_static` has no RETURNING parameter; `TYPE TABLE FOR READ IMPORT` in a
METHODS statement. ARC-1 cannot write translations (logon language) – German texts exist only in B.

## Recommendation

- **Develop on-stack via ARC-1** (fast inner loop, immediate activation errors), **deliver off-stack**:
  serialize to Git and install with ZAIK into further systems. This keeps the speed and still gives the
  repository as single source of truth.
- If off-stack is the development path, add a fast pre-check before the push (syntax check of the source
  via ARC-1 `SAPDiagnose syntax` with `source=`), so one installer cycle per change is enough.
- Fix the three kit findings above; they cost ~20 minutes of the night.

## Demos (variant B, installed on 2023)

How to start them and where to see the result: [demo-run-scenario-1.md](demo-run-scenario-1.md),
[demo-run-scenario-2.md](demo-run-scenario-2.md), [demo-run-scenario-3.md](demo-run-scenario-3.md).
Result view: ABAP-PRC app *Processed Objects* (`#ABAP_PRC_ProcessedObject-show`).

**Packages since 2026-12-01.** The variant B demos were moved out of the benchmark packages: the kit
uninstalled `ZABAP_BENCH_B_*` and installed the same sources into root `ZABAP_PRC_PENDING`
(repository package `ZABAP_PRC_PENDING_DEMO`, subpackages `ZABAP_PRC_PENDING_WORKFLOW`,
`_XLSX_UPLOAD`, `_EXT_EVENT`; manual content `ZABAP_PRC_PENDING_MANUAL`). They stay outside the
ABAP-PRC demo package `ZABAP_PROCESSING_CENTER_DEMO` until adopted. Run logs keep the old names.
