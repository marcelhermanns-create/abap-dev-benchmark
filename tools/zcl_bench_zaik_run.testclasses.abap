CLASS ltc_run DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION LONG.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_issue,
             prio     TYPE i,
             status   TYPE c LENGTH 4,
             kind     TYPE c LENGTH 12,
             category TYPE c LENGTH 14,
             object   TYPE trobjtype,
             obj_name TYPE sobj_name,
             devclass TYPE devclass,
             info     TYPE c LENGTH 255,
             action   TYPE c LENGTH 30,
             result   TYPE c LENGTH 255,
             risk     TYPE c LENGTH 8,
             explain  TYPE string,
           END OF ty_issue,
           tt_issue TYPE STANDARD TABLE OF ty_issue WITH EMPTY KEY.
    METHODS run FOR TESTING.
ENDCLASS.
CLASS ltc_run IMPLEMENTATION.
  METHOD run.
    " Real run of the installer for the benchmark repo (SAFE steps only, no dialog).
    " Always fails on purpose: the message carries the findings summary.
    " STATUS is the icon of the findings list, not its text (DONE = @5B@, OK = @01@)
    CONSTANTS: c_done TYPE c LENGTH 4 VALUE '@5B@',
               c_ok   TYPE c LENGTH 4 VALUE '@01@'.
    DATA lt_issues TYPE tt_issue.
    SUBMIT zaik_install_and_repair
      WITH p_url    = 'https://github.com/marcelhermanns-create/abap-dev-benchmark'
      WITH p_test   = abap_false
      WITH p_safe   = abap_true
      WITH p_nodisp = abap_true
      WITH p_trkorr = 'A4HK900464'
      AND RETURN.
    COMMIT WORK.
    IMPORT issues = lt_issues FROM MEMORY ID 'ZAIK_INSTALL_AND_REPAIR'.
    DATA(lv_msg) = |ISSUES={ lines( lt_issues ) }|.
    LOOP AT lt_issues INTO DATA(ls) WHERE status <> c_done AND status <> c_ok.
      lv_msg = |{ lv_msg } \|{ ls-status }/{ ls-kind }/{ ls-category } { ls-object } { ls-obj_name }: { condense( ls-info ) } => { condense( ls-result ) }|.
    ENDLOOP.
    DATA(lv_done) = 0.
    LOOP AT lt_issues TRANSPORTING NO FIELDS WHERE status = c_done.
      lv_done += 1.
    ENDLOOP.
    lv_msg = |{ lv_msg } \|DONE={ lv_done }|.
    cl_abap_unit_assert=>fail( msg = substring( val = lv_msg len = nmin( val1 = strlen( lv_msg ) val2 = 30000 ) ) ).
  ENDMETHOD.
ENDCLASS.
