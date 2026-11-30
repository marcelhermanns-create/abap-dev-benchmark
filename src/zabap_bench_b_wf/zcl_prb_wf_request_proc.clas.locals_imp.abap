"! Opens the approval: the request goes from New to Pending, the approver sees it
"! in the approval app. Fails if the request is not New any more.
CLASS lcl_request_approval DEFINITION INHERITING FROM zcl_prc_transition_handlr_base.
  PROTECTED SECTION.
    METHODS perform_transition         REDEFINITION.
    METHODS get_success_message        REDEFINITION.
    METHODS get_failure_message        REDEFINITION.
    METHODS get_message_prefix_for_log REDEFINITION.

  PRIVATE SECTION.
    DATA mv_equipment_id TYPE string.
    DATA mv_approver     TYPE string.
ENDCLASS.


CLASS lcl_request_approval IMPLEMENTATION.

  METHOD perform_transition.
    mv_equipment_id = i_processed_object_ext_id.

    SELECT SINGLE FROM zr_prb_wf_approvalreq
           FIELDS Approver
           WHERE RequestUUID = @i_processed_object_ext_uuid
           INTO @DATA(lv_approver).
    IF sy-subrc <> 0.
      " Approval request for equipment &1 not found
      MESSAGE e009(zprb_wf) WITH i_processed_object_ext_id INTO DATA(lv_dummy_message) ##NEEDED.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.
    mv_approver = lv_approver.

    MODIFY ENTITIES OF zr_prb_wf_approvalreq
           ENTITY ApprovalRequest
           EXECUTE markPending
           FROM VALUE #( ( %is_draft = if_abap_behv=>mk-off RequestUUID = i_processed_object_ext_uuid ) )
           FAILED DATA(ls_failed)
           REPORTED DATA(ls_reported).

    " FAILED or an error in REPORTED fails the step
    get_message_handler( )->add_eml_modify_result( i_failed   = ls_failed
                                                   i_reported = ls_reported ).
  ENDMETHOD.


  METHOD get_success_message.
    " Approval of equipment &1 requested from &2
    MESSAGE s002(zprb_wf) WITH mv_equipment_id mv_approver INTO DATA(lv_dummy_message) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.


  METHOD get_failure_message.
    " Approval of equipment &1 could not be requested
    MESSAGE e003(zprb_wf) WITH mv_equipment_id INTO DATA(lv_dummy_message) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.


  METHOD get_message_prefix_for_log.
    " Equipment &1:
    MESSAGE i001(zprb_wf) WITH i_processed_object_ext_id INTO DATA(lv_dummy_message) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.

ENDCLASS.
