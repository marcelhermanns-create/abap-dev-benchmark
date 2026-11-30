# Scenario 3 – Variant A – Deviations from the spec

| # | Object | Before | After | Reason |
|---|---|---|---|---|
| 1 | `ZCL_PRA_EE_INBOUND`, method `TO_UUID` | `r_uuid = cl_system_uuid=>convert_uuid_c36_static( lv_c36 ).` | `cl_system_uuid=>convert_uuid_c36_static( EXPORTING uuid = lv_c36 IMPORTING uuid_x16 = r_uuid ).` | Syntax error on 758: "The method CONVERT_UUID_C36 does not have a RETURNING parameter. It cannot be called in expressions." (`IF_SYSTEM_UUID_STATIC~CONVERT_UUID_C36` has EXPORTING `UUID_X16`). Same behavior. Spec section 10 marked this API as "assumed". |

## Not deviations, but noted

- Section 9 (event consumption model) not built, as instructed.
- Acceptance criterion 5 (F9 run of the simulator) not executed – outside the measurement.
