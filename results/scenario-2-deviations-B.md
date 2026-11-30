# Scenario 2 - Variant B - deviations from the spec

| # | Object | Before (spec) | After | Reason |
|---|---|---|---|---|
| 1 (reverted) | DDLS `ZI_PRB_XlsStatusVH` | `as select from ZI_PRC_DomainValues( p_domain_name: 'ZPRB_XLS_STATUS' )` | Same logic directly on `DDCDS_CUSTOMER_DOMAIN_VALUE` + association `DDCDS_CUSTOMER_DOMAIN_VALUE_T` (copy of the body of `ZI_PRC_DomainValues`) | Installer run 1: "The use of CDS ENTITY ZI_PRC_DOMAINVALUES is not permitted". Package `ZABAP_BENCH_B_XU` is in software component `HOME`, the PRC core in `ZLOCAL`; `ZI_PRC_DomainValues` is not C1-released (the PRC demo works because it is in the same software component). Spec section 2 says "software component as in the PRC AC packages" - the installer created the package in `HOME`. |

## Assumptions (not deviations)

- DDLX translation keys (`TLGS/DDLX... 06/<nnnnnn>0005TEXT`): the numbering of the texts is
  assigned by the system. Assumed: header texts first, then elements in alphabetical order,
  annotations in source order (fits the examples `zc_prc_demo_equipment` and mostly
  `zc_prc_demo_br_ppprc`).
- Field serialization for `abap.rawstring(0)` (INTTYPE `y`, DATATYPE `RSTR`) and
  `abap.int1` (INTTYPE `b`): no example in the PRC repos, taken from the abapGit format.
- Data element label lengths: 10 / 20 / 40, heading 10.

| # | Object | Before (spec) | After | Reason |
|---|---|---|---|---|
| 2 | CLAS `ZCL_PRB_XLS_FILE`, method `READ` | `IF condense( val = cell-a ) IS INITIAL AND ...` (4x) | `IF condense( val = cell-a ) = `` AND ...` (4x) | Syntax error on 758: "Unexpected operator IS" - a built-in function cannot be used with the predicate `IS INITIAL`. Same meaning (result of `condense` is a string). |

Deviation 1 reverted in section 2: packages moved to ZLOCAL by the coordinator (b1c0efd), the value help uses `ZI_PRC_DomainValues` as specified.
