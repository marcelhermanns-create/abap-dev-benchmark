# Scenario 3 - Variant B - Deviations from the spec

| # | Object | Spec | Implemented | Reason |
|---|---|---|---|---|
| 1 | `ZCL_PRB_EE_INBOUND`, method `to_uuid` | `r_uuid = cl_system_uuid=>convert_uuid_c36_static( lv_c36 ).` | `cl_system_uuid=>convert_uuid_c36_static( EXPORTING uuid = lv_c36 IMPORTING uuid_x16 = r_uuid ).` | Syntax error on 758: the method has no RETURNING parameter ("cannot be called in expressions"). Found after installer run 1 (class pulled with syntax error, LTC_INBOUND not executable). |

Note: abapGit reported the class as active despite the syntax error (no inactive objects); the error showed up in ABAP Unit / ATC priority 1.
