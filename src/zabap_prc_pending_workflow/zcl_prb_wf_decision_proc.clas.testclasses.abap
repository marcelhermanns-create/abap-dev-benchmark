CLASS ltc_process DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_prc_process.

    METHODS setup.
    METHODS graph_is_start_to_finished FOR TESTING.
    METHODS start_has_handler          FOR TESTING.
    METHODS other_state_has_no_handler FOR TESTING.
ENDCLASS.


CLASS ltc_process IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_prb_wf_decision_proc( ).
  ENDMETHOD.


  METHOD graph_is_start_to_finished.
    cl_abap_unit_assert=>assert_equals(
        act = cut->get_transitions( )
        exp = VALUE zif_prc_process=>tt_transition( ( start_state = zif_prc_process=>co_start
                                                      end_state   = zif_prc_process=>co_finished ) ) ).
  ENDMETHOD.


  METHOD start_has_handler.
    cl_abap_unit_assert=>assert_bound(
        cut->get_transition_handler( i_start_state      = zif_prc_process=>co_start
                                     i_processed_object = '4711' ) ).
  ENDMETHOD.


  METHOD other_state_has_no_handler.
    cl_abap_unit_assert=>assert_not_bound(
        cut->get_transition_handler( i_start_state      = zif_prc_process=>co_finished
                                     i_processed_object = '4711' ) ).
  ENDMETHOD.

ENDCLASS.
