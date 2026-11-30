# Scenario 2 – Variant A – Deviations from the spec

| # | Object | Before | After | Reason |
|---|---|---|---|---|
| 1 | `ZCL_PRA_XLS_FILE`, method `READ` | `IF condense( val = cell-a ) IS INITIAL AND ...` (4x) | `IF condense( val = cell-a ) = `` AND ...` (4x) | Syntax error on 758: "Unexpected operator IS" – a built-in function call is not allowed as operand of `IS INITIAL`. Same behavior. |

## Not deviations, but noted

- DDIC/CDS object names passed to ARC-1 in upper case (`ZI_PRA_XLSSTATUSVH` etc.); sources keep the mixed-case names of the spec.
- AC7 (German translations): not done – ARC-1 offers no way to write texts in logon language DE. Recorded as "not possible".
- AC5/AC6 (classrun, PRC run): not executed in this run (scope: write, activate, syntax, unit).
