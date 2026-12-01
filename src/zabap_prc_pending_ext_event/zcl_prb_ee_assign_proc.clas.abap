"! Process PRB_EXT_EQUI_ASSIGN: assigns the equipment of an external event to the next
"! free service contract item. One transition START -> FINISHED. The step fails - and the
"! retry job repeats it - while the equipment does not exist yet or the contract is locked.
CLASS zcl_prb_ee_assign_proc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_prc_process.

    ALIASES tt_transition FOR zif_prc_process~tt_transition.

    CONSTANTS co_class_name   TYPE zprc_process_impl_class VALUE 'ZCL_PRB_EE_ASSIGN_PROC'.
    CONSTANTS co_process_name TYPE zprc_process_name       VALUE 'PRB_EXT_EQUI_ASSIGN'.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.



CLASS zcl_prb_ee_assign_proc IMPLEMENTATION.


  METHOD zif_prc_process~get_transitions.
    r_transitions = VALUE tt_transition( ( start_state = zif_prc_process~co_start
                                           end_state   = zif_prc_process~co_finished ) ).
  ENDMETHOD.


  METHOD zif_prc_process~get_transition_handler.
    CASE i_start_state.
      WHEN zif_prc_process~co_start.
        r_transition_handler = NEW lcl_assign_to_srv_ctr( ).
      WHEN OTHERS.
        " unexpected state
        ASSERT 1 = 2.
    ENDCASE.
  ENDMETHOD.


  METHOD zif_prc_process~get_url_for_processed_object.
    RETURN |#ABAP_PRC_Demo_Equipment-show&/Equipment(Identifier='{ i_processed_object }',IsActiveEntity=true)|.
  ENDMETHOD.
ENDCLASS.
