"! Carries out the decision of an approval request.
"! Approved: assigns the equipment to the first item without equipment of a service
"! contract that is open (A) or in process (B), by contract and item number - through
"! the service contract BO, so its lock applies.
"! Rejected: nothing to change; the step reports the rejection.
CLASS lcl_carry_out_decision DEFINITION INHERITING FROM zcl_prc_transition_handlr_base.
  PROTECTED SECTION.
    METHODS perform_transition         REDEFINITION.
    METHODS get_success_message        REDEFINITION.
    METHODS get_failure_message        REDEFINITION.
    METHODS get_message_prefix_for_log REDEFINITION.

  PRIVATE SECTION.
    CONSTANTS: BEGIN OF co_status,
                 approved TYPE c LENGTH 1 VALUE 'A',
                 rejected TYPE c LENGTH 1 VALUE 'R',
               END OF co_status.
    CONSTANTS: BEGIN OF co_lifecycle_status,
                 open       TYPE c LENGTH 1 VALUE 'A',
                 in_process TYPE c LENGTH 1 VALUE 'B',
               END OF co_lifecycle_status.

    DATA mv_equipment_id TYPE string.
    DATA mv_decided_by   TYPE string.
    DATA mv_rejected     TYPE abap_bool.
    DATA mv_contract_id  TYPE string.
    DATA mv_item_number  TYPE string.

    METHODS assign_to_free_item IMPORTING i_equipment_id TYPE ZR_PRC_ProcessedObject-ExternalProcessedObjectID
                                RAISING   zcx_prc_unit_of_work_failed.
ENDCLASS.


CLASS lcl_carry_out_decision IMPLEMENTATION.

  METHOD perform_transition.
    mv_equipment_id = i_processed_object_ext_id.

    SELECT SINGLE FROM zr_prb_wf_approvalreq
           FIELDS Status, DecidedBy
           WHERE RequestUUID = @i_processed_object_ext_uuid
           INTO @DATA(ls_request).
    IF sy-subrc <> 0.
      " Approval request for equipment &1 not found
      MESSAGE e009(zprb_wf) WITH i_processed_object_ext_id INTO DATA(lv_dummy_message) ##NEEDED.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.
    mv_decided_by = ls_request-DecidedBy.

    CASE ls_request-Status.
      WHEN co_status-rejected.
        mv_rejected = abap_true.
      WHEN co_status-approved.
        assign_to_free_item( i_processed_object_ext_id ).
      WHEN OTHERS.
        " Approval request for equipment &1 is not decided yet
        MESSAGE e010(zprb_wf) WITH i_processed_object_ext_id INTO lv_dummy_message ##NEEDED.
        get_message_handler( )->add_message_from_sy( ).
    ENDCASE.
  ENDMETHOD.


  METHOD assign_to_free_item.
    SELECT FROM zr_prc_demo_servicecontractitm AS item
             INNER JOIN zr_prc_demo_servicecontract AS contract ON contract~UUID = item~ParentUUID
           FIELDS item~UUID, item~ItemNumber, contract~ServiceContractID
           WHERE item~EquipmentId         = @space
             AND contract~LifecycleStatus IN ( @co_lifecycle_status-open, @co_lifecycle_status-in_process )
           ORDER BY contract~ServiceContractID, item~ItemNumber
           INTO TABLE @DATA(lt_free_items)
           UP TO 1 ROWS.

    IF lt_free_items IS INITIAL.
      " No free item in an open or in-process service contract
      MESSAGE e007(zprb_wf) INTO DATA(lv_dummy_message) ##NEEDED.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.

    DATA(ls_free_item) = lt_free_items[ 1 ].
    mv_contract_id = |{ ls_free_item-ServiceContractID ALPHA = OUT }|.
    mv_item_number = |{ ls_free_item-ItemNumber ALPHA = OUT }|.

    MODIFY ENTITIES OF zr_prc_demo_servicecontract
           ENTITY ServiceContractItem
           UPDATE FIELDS ( EquipmentId )
           WITH VALUE #( ( UUID = ls_free_item-UUID EquipmentId = i_equipment_id ) )
           FAILED DATA(ls_failed)
           REPORTED DATA(ls_reported).

    IF line_exists( ls_failed-servicecontractitem[ %fail-cause = if_abap_behv=>cause-locked ] ).
      " Service contract &1 is locked - the assignment will be retried
      MESSAGE e008(zprb_wf) WITH mv_contract_id INTO lv_dummy_message ##NEEDED.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.
    " FAILED or an error in REPORTED fails the step
    get_message_handler( )->add_eml_modify_result( i_failed   = ls_failed
                                                   i_reported = ls_reported ).
  ENDMETHOD.


  METHOD get_success_message.
    IF mv_rejected = abap_true.
      " Assignment of equipment &1 rejected by &2
      MESSAGE s005(zprb_wf) WITH mv_equipment_id mv_decided_by INTO DATA(lv_dummy_message) ##NEEDED.
    ELSE.
      " Equipment &1 assigned to service contract &2, item &3
      MESSAGE s004(zprb_wf) WITH mv_equipment_id mv_contract_id mv_item_number INTO lv_dummy_message ##NEEDED.
    ENDIF.
    r_message = sy_message( ).
  ENDMETHOD.


  METHOD get_failure_message.
    " Equipment &1 could not be assigned to a service contract
    MESSAGE e006(zprb_wf) WITH mv_equipment_id INTO DATA(lv_dummy_message) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.


  METHOD get_message_prefix_for_log.
    " Equipment &1:
    MESSAGE i001(zprb_wf) WITH i_processed_object_ext_id INTO DATA(lv_dummy_message) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.

ENDCLASS.
