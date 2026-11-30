*"* use this source file for your ABAP unit test classes

"! Process graph and the failure for an equipment that does not exist (yet)
CLASS ltc_assign DEFINITION INHERITING FROM zcl_prc_transition_handlr_test FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    CONSTANTS co_msgid             TYPE symsgid VALUE 'ZPRB_EE'.
    CONSTANTS co_missing_equipment TYPE zi_prc_processedobject-ExternalProcessedObjectID VALUE 'ZZ_NO_EQUI'.

    METHODS graph_has_one_transition FOR TESTING.
    METHODS unknown_equipment_fails  FOR TESTING.
ENDCLASS.


CLASS ltc_assign IMPLEMENTATION.
  METHOD graph_has_one_transition.
    DATA(lt_transitions) = NEW zcl_prb_ee_assign_proc( )->zif_prc_process~get_transitions( ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_transitions ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt_transitions[ start_state = zif_prc_process=>co_start
                                                                            end_state   = zif_prc_process=>co_finished ] ) ) ).
  ENDMETHOD.

  METHOD unknown_equipment_fails.
    initialize( i_process_class           = zcl_prb_ee_assign_proc=>co_class_name
                i_process_name            = zcl_prb_ee_assign_proc=>co_process_name
                i_processed_object_ext_id = co_missing_equipment ).

    TRY.
        perform_transition( zif_prc_process=>co_start ).
        cl_abap_unit_assert=>fail( `Transition should have failed` ).
      CATCH zcx_prc_unit_of_work_failed.
    ENDTRY.

    assert_header( i_msgid = co_msgid i_msgty = 'E' i_msgno = '002' ).
    assert_message_exists( i_msgid = co_msgid i_msgty = 'E' i_msgno = '006' ).
  ENDMETHOD.
ENDCLASS.
