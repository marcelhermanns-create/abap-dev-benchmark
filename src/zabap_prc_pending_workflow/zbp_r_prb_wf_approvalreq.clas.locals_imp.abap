"! Work for the save, collected by the actions. Keys only.
"! Cleared by the saver's CLEANUP - after every save and after ROLLBACK ENTITIES.
CLASS lcl_buffer DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES tt_keys TYPE SORTED TABLE OF sysuuid_x16 WITH UNIQUE KEY table_line.
    "! Requests approved or rejected in this transaction
    CLASS-DATA decided TYPE tt_keys.
    CLASS-METHODS clear.
ENDCLASS.


CLASS lcl_buffer IMPLEMENTATION.
  METHOD clear.
    CLEAR decided.
  ENDMETHOD.
ENDCLASS.


CLASS lhc_approvalrequest DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: BEGIN OF co_status,
                 new      TYPE c LENGTH 1 VALUE 'N',
                 pending  TYPE c LENGTH 1 VALUE 'P',
                 approved TYPE c LENGTH 1 VALUE 'A',
                 rejected TYPE c LENGTH 1 VALUE 'R',
               END OF co_status.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR ApprovalRequest RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR ApprovalRequest RESULT result.

    METHODS setinitialvalues FOR DETERMINE ON MODIFY
      IMPORTING keys FOR ApprovalRequest~setInitialValues.

    METHODS validateequipment FOR VALIDATE ON SAVE
      IMPORTING keys FOR ApprovalRequest~validateEquipment.

    METHODS approve FOR MODIFY
      IMPORTING keys FOR ACTION ApprovalRequest~approve RESULT result.

    METHODS reject FOR MODIFY
      IMPORTING keys FOR ACTION ApprovalRequest~reject RESULT result.

    METHODS markpending FOR MODIFY
      IMPORTING keys FOR ACTION ApprovalRequest~markPending RESULT result.

    TYPES tt_read_keys   TYPE TABLE FOR READ IMPORT zr_prb_wf_approvalreq.
    TYPES tt_read_result TYPE TABLE FOR READ RESULT zr_prb_wf_approvalreq.

    "! Sets the decision, remembers the requests for the save and returns them
    METHODS decide
      IMPORTING i_keys            TYPE tt_read_keys
                i_status          TYPE c
      RETURNING VALUE(r_requests) TYPE tt_read_result.
ENDCLASS.


CLASS lhc_approvalrequest IMPLEMENTATION.

  METHOD get_global_authorizations.
    result = VALUE #( %create             = if_abap_behv=>auth-allowed
                      %update             = if_abap_behv=>auth-allowed
                      %delete             = if_abap_behv=>auth-allowed
                      %action-approve     = if_abap_behv=>auth-allowed
                      %action-reject      = if_abap_behv=>auth-allowed
                      %action-markPending = if_abap_behv=>auth-allowed ).
  ENDMETHOD.


  METHOD get_instance_features.
    " Approve / reject: active instance, status Pending, current user is the approver.
    " Mark pending: active instance in status New (called by the PRC step).
    READ ENTITIES OF zr_prb_wf_approvalreq IN LOCAL MODE
         ENTITY ApprovalRequest FIELDS ( Status Approver ) WITH CORRESPONDING #( keys )
         RESULT DATA(requests).

    DATA(user) = cl_abap_context_info=>get_user_technical_name( ).

    LOOP AT requests INTO DATA(request).
      DATA(active)    = xsdbool( request-%is_draft = if_abap_behv=>mk-off ).
      DATA(decidable) = xsdbool( active = abap_true AND request-Status = co_status-pending AND request-Approver = user ).
      DATA(openable)  = xsdbool( active = abap_true AND request-Status = co_status-new ).

      APPEND VALUE #( %tky                = request-%tky
                      %action-approve     = COND #( WHEN decidable = abap_true THEN if_abap_behv=>fc-o-enabled
                                                    ELSE if_abap_behv=>fc-o-disabled )
                      %action-reject      = COND #( WHEN decidable = abap_true THEN if_abap_behv=>fc-o-enabled
                                                    ELSE if_abap_behv=>fc-o-disabled )
                      %action-markPending = COND #( WHEN openable = abap_true THEN if_abap_behv=>fc-o-enabled
                                                    ELSE if_abap_behv=>fc-o-disabled ) ) TO result.
    ENDLOOP.
  ENDMETHOD.


  METHOD setinitialvalues.
    READ ENTITIES OF zr_prb_wf_approvalreq IN LOCAL MODE
         ENTITY ApprovalRequest FIELDS ( Status Approver ) WITH CORRESPONDING #( keys )
         RESULT DATA(requests).

    DELETE requests WHERE Status IS NOT INITIAL.
    CHECK requests IS NOT INITIAL.

    DATA(user) = cl_abap_context_info=>get_user_technical_name( ).

    MODIFY ENTITIES OF zr_prb_wf_approvalreq IN LOCAL MODE
           ENTITY ApprovalRequest UPDATE FIELDS ( Status Approver )
           WITH VALUE #( FOR r IN requests
                         ( %tky     = r-%tky
                           Status   = co_status-new
                           Approver = COND #( WHEN r-Approver IS INITIAL THEN user ELSE r-Approver ) ) ).
  ENDMETHOD.


  METHOD validateequipment.
    READ ENTITIES OF zr_prb_wf_approvalreq IN LOCAL MODE
         ENTITY ApprovalRequest FIELDS ( EquipmentId ) WITH CORRESPONDING #( keys )
         RESULT DATA(requests).
    CHECK requests IS NOT INITIAL.

    SELECT FROM zr_prc_demo_equipment
           FIELDS Identifier
           FOR ALL ENTRIES IN @requests
           WHERE Identifier = @requests-EquipmentId
           INTO TABLE @DATA(existing).

    LOOP AT requests INTO DATA(request).
      APPEND VALUE #( %tky = request-%tky %state_area = 'VALIDATE_EQUIPMENT' ) TO reported-approvalrequest.

      IF NOT line_exists( existing[ Identifier = request-EquipmentId ] ).
        APPEND VALUE #( %tky = request-%tky ) TO failed-approvalrequest.
        " Equipment &1 does not exist
        MESSAGE e011(zprb_wf) WITH request-EquipmentId INTO DATA(text) ##NEEDED.
        APPEND VALUE #( %tky                 = request-%tky
                        %state_area          = 'VALIDATE_EQUIPMENT'
                        %element-EquipmentId = if_abap_behv=>mk-on
                        %msg                 = new_message( id       = sy-msgid
                                                            number   = sy-msgno
                                                            severity = if_abap_behv_message=>severity-error
                                                            v1       = sy-msgv1 ) ) TO reported-approvalrequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD approve.
    DATA(requests) = decide( i_keys = CORRESPONDING #( keys ) i_status = co_status-approved ).
    result = VALUE #( FOR r IN requests ( %tky = r-%tky %param = r ) ).

    LOOP AT requests INTO DATA(request).
      " Equipment &1 approved - the assignment is processed by ABAP-PRC
      MESSAGE s012(zprb_wf) WITH request-EquipmentId INTO DATA(text) ##NEEDED.
      APPEND VALUE #( %tky = request-%tky
                      %msg = new_message( id       = sy-msgid
                                          number   = sy-msgno
                                          severity = if_abap_behv_message=>severity-success
                                          v1       = sy-msgv1 ) ) TO reported-approvalrequest.
    ENDLOOP.
  ENDMETHOD.


  METHOD reject.
    DATA(requests) = decide( i_keys = CORRESPONDING #( keys ) i_status = co_status-rejected ).
    result = VALUE #( FOR r IN requests ( %tky = r-%tky %param = r ) ).

    LOOP AT requests INTO DATA(request).
      " Equipment &1 rejected
      MESSAGE s013(zprb_wf) WITH request-EquipmentId INTO DATA(text) ##NEEDED.
      APPEND VALUE #( %tky = request-%tky
                      %msg = new_message( id       = sy-msgid
                                          number   = sy-msgno
                                          severity = if_abap_behv_message=>severity-success
                                          v1       = sy-msgv1 ) ) TO reported-approvalrequest.
    ENDLOOP.
  ENDMETHOD.


  METHOD markpending.
    MODIFY ENTITIES OF zr_prb_wf_approvalreq IN LOCAL MODE
           ENTITY ApprovalRequest UPDATE FIELDS ( Status )
           WITH VALUE #( FOR k IN keys ( %tky = k-%tky Status = co_status-pending ) ).

    READ ENTITIES OF zr_prb_wf_approvalreq IN LOCAL MODE
         ENTITY ApprovalRequest ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(requests).
    result = VALUE #( FOR r IN requests ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.


  METHOD decide.
    DATA now TYPE tzntstmpl.
    GET TIME STAMP FIELD now.
    DATA(user) = cl_abap_context_info=>get_user_technical_name( ).

    MODIFY ENTITIES OF zr_prb_wf_approvalreq IN LOCAL MODE
           ENTITY ApprovalRequest UPDATE FIELDS ( Status DecidedBy DecidedAt )
           WITH VALUE #( FOR k IN i_keys ( %tky = k-%tky Status = i_status DecidedBy = user DecidedAt = now ) ).

    " Only remembered - the PRC process is registered in the save sequence
    LOOP AT i_keys INTO DATA(key).
      INSERT key-RequestUUID INTO TABLE lcl_buffer=>decided.
    ENDLOOP.

    READ ENTITIES OF zr_prb_wf_approvalreq IN LOCAL MODE
         ENTITY ApprovalRequest ALL FIELDS WITH CORRESPONDING #( i_keys )
         RESULT r_requests.
  ENDMETHOD.

ENDCLASS.


"! Saver: registers the PRC processes. No business logic here - opening the approval
"! and carrying out the decision run later in the PRC steps, outside the RAP save.
CLASS lsc_zr_prb_wf_approvalreq DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
    METHODS cleanup       REDEFINITION.
ENDCLASS.


CLASS lsc_zr_prb_wf_approvalreq IMPLEMENTATION.

  METHOD save_modified.
    DATA objects TYPE zcl_prc_processing_api=>tt_create_processed_objects.

    " New requests: open the approval (the place of a real workflow start)
    LOOP AT create-approvalrequest INTO DATA(created).
      APPEND VALUE #( processName         = zcl_prb_wf_request_proc=>co_process_name
                      factoryClassName    = zcl_prb_wf_request_proc=>co_class_name
                      processedObject     = created-EquipmentId
                      processedObjectUUID = created-RequestUUID ) TO objects.
    ENDLOOP.

    " Decided requests: carry out the decision
    IF lcl_buffer=>decided IS NOT INITIAL.
      READ ENTITIES OF zr_prb_wf_approvalreq IN LOCAL MODE
           ENTITY ApprovalRequest FIELDS ( EquipmentId )
           WITH VALUE #( FOR uuid IN lcl_buffer=>decided ( RequestUUID = uuid ) )
           RESULT DATA(decided).
      LOOP AT decided INTO DATA(request).
        APPEND VALUE #( processName         = zcl_prb_wf_decision_proc=>co_process_name
                        factoryClassName    = zcl_prb_wf_decision_proc=>co_class_name
                        processedObject     = request-EquipmentId
                        processedObjectUUID = request-RequestUUID ) TO objects.
      ENDLOOP.
    ENDIF.

    CHECK objects IS NOT INITIAL.

    " No COMMIT here: the RAP commit saves the processed objects and starts bgPF.
    TRY.
        zcl_prc_processing_api=>get_instance( )->create_and_schedule_bgpf( objects ).
      CATCH cx_bgmc ##NO_HANDLER.
        " The processed objects are written anyway: they stay in their start
        " state and the retry job processes them later.
    ENDTRY.
  ENDMETHOD.


  METHOD cleanup.
    " After every save and after ROLLBACK ENTITIES (BDEF: and cleanup)
    lcl_buffer=>clear( ).
  ENDMETHOD.

ENDCLASS.
