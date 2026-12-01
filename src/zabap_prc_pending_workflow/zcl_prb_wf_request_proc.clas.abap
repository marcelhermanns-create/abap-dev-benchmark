"! <p class="shorttext synchronized">PRC process: request approval</p>
"!
"! START --(open the approval: status N -> P)--> FINISHED
"!
"! The step is the place where a real SAP workflow would be started
"! (SAP_WAPI_START_WORKFLOW in a Standard-ABAP adapter, see the scenario description).
CLASS zcl_prb_wf_request_proc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_prc_process.

    ALIASES tt_transition FOR zif_prc_process~tt_transition.

    CONSTANTS co_class_name   TYPE zprc_process_impl_class VALUE 'ZCL_PRB_WF_REQUEST_PROC'.
    CONSTANTS co_process_name TYPE zprc_process_name       VALUE 'PRB_WF_REQUEST_APPROVAL'.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_prb_wf_request_proc IMPLEMENTATION.

  METHOD zif_prc_process~get_transitions.
    r_transitions = VALUE tt_transition( ( start_state = zif_prc_process~co_start end_state = zif_prc_process~co_finished ) ).
  ENDMETHOD.


  METHOD zif_prc_process~get_transition_handler.
    CASE i_start_state.
      WHEN zif_prc_process~co_start.
        r_transition_handler = NEW lcl_request_approval( ).
    ENDCASE.
  ENDMETHOD.


  METHOD zif_prc_process~get_url_for_processed_object.
    " No launchpad app is delivered for the benchmark BO
    CLEAR r_relative_url.
  ENDMETHOD.

ENDCLASS.
