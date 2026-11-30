"! <p class="shorttext synchronized">PRC process: carry out decision</p>
"!
"! START --(approved: assign the equipment to the next free service contract item;
"!          rejected: record the rejection)--> FINISHED
"!
"! Same assignment logic as the demo ZCL_PRC_DEMO_EQUI_ASSIGN_PROC: a locked
"! contract fails the step, the retry job assigns the equipment later.
CLASS zcl_prb_wf_decision_proc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_prc_process.

    ALIASES tt_transition FOR zif_prc_process~tt_transition.

    CONSTANTS co_class_name   TYPE zprc_process_impl_class VALUE 'ZCL_PRB_WF_DECISION_PROC'.
    CONSTANTS co_process_name TYPE zprc_process_name       VALUE 'PRB_WF_DECISION'.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_prb_wf_decision_proc IMPLEMENTATION.

  METHOD zif_prc_process~get_transitions.
    r_transitions = VALUE tt_transition( ( start_state = zif_prc_process~co_start end_state = zif_prc_process~co_finished ) ).
  ENDMETHOD.


  METHOD zif_prc_process~get_transition_handler.
    CASE i_start_state.
      WHEN zif_prc_process~co_start.
        r_transition_handler = NEW lcl_carry_out_decision( ).
    ENDCASE.
  ENDMETHOD.


  METHOD zif_prc_process~get_url_for_processed_object.
    " Same target as the demo: the equipment in the demo equipment app
    RETURN |#ABAP_PRC_Demo_Equipment-show&/Equipment(Identifier='{ i_processed_object }',IsActiveEntity=true)|.
  ENDMETHOD.

ENDCLASS.
