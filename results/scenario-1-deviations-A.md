# Scenario 1 – Variant A – Deviations from the spec

| # | Object | Before | After | Reason |
|---|---|---|---|---|
| 1 | `ZBP_R_PRA_WF_APPROVALREQ` (locals_imp), method `DECIDE` | `IMPORTING i_keys TYPE TABLE FOR READ IMPORT zr_pra_wf_approvalreq` / `RETURNING VALUE(r_requests) TYPE TABLE FOR READ RESULT zr_pra_wf_approvalreq` | `TYPES tt_read_import TYPE TABLE FOR READ IMPORT zr_pra_wf_approvalreq.` and `TYPES tt_read_result TYPE TABLE FOR READ RESULT zr_pra_wf_approvalreq.` in the private section; parameters typed `TYPE tt_read_import` / `TYPE tt_read_result` | Activation error on 758: "The statement before "READ ..." was not closed (period missing)" – in a METHODS signature `TYPE TABLE` is read as the generic type, the derived type `TABLE FOR READ ...` is not accepted there. Same behavior. |

## Not deviations, but noted

- Activation order: the BDEF `ZR_PRA_WF_APPROVALREQ` had to be activated **alone before** the three classes. In one mass activation with the classes, `ZCL_PRA_WF_REQUEST_PROC` reported "APPROVALREQUEST is not a subentity of the root entity" (BO not yet known). The spec allows BDEF + 12 together – on 758 via ARC-1 this did not work.
- DDLS `ZR_PRA_WF_APPROVALREQ`: warning "CAST INT1 to identical type" (StatusCriticality) – no error, left unchanged.
- SAPDiagnose syntax on the inactive classes returned no errors, although activation failed – error text only from single activation.
- DDIC/CDS names passed to ARC-1 in upper case; sources keep the mixed-case names of the spec.
