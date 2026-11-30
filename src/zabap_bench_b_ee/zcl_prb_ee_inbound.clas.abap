"! Inbound adapter for the external event "equipment assignment requested".
"! Checks the event, ignores duplicates (at-least-once delivery: same CloudEvent ID) and
"! creates one processed object of process PRB_EXT_EQUI_ASSIGN per event; bgPF processes
"! it after the caller's commit. Never commits: the caller owns the LUW (simulator or the
"! handler of an event consumption model).
CLASS zcl_prb_ee_inbound DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    "! Recipient of the error notification (job ZAJT_PRC_ERROR_NOTIFICATION)
    CONSTANTS co_mail_address TYPE zprc_mail_address VALUE 'demo@abap-processing-center.de'.

    "! Handles a CloudEvent in structured mode (JSON, attribute names camelCase).
    "!
    "! @parameter i_cloud_event_json | The CloudEvent as received.
    "! @parameter r_result           | Accepted, duplicate or rejected (with message).
    METHODS handle_json IMPORTING i_cloud_event_json TYPE string
                        RETURNING VALUE(r_result)    TYPE zif_prb_ee_event=>ty_result.

    "! Handles a parsed CloudEvent.
    "!
    "! @parameter i_event  | The CloudEvent.
    "! @parameter r_result | Accepted, duplicate or rejected (with message).
    METHODS handle IMPORTING i_event         TYPE zif_prb_ee_event=>ty_event
                   RETURNING VALUE(r_result) TYPE zif_prb_ee_event=>ty_result.

    "! Maps the event to the processed object to create.
    "!
    "! @parameter i_event  | The CloudEvent.
    "! @parameter r_object | Processed object: equipment as ID, CloudEvent ID as UUID, event as payload.
    METHODS to_processed_object IMPORTING i_event         TYPE zif_prb_ee_event=>ty_event
                                RETURNING VALUE(r_object) TYPE za_prc_createprocessedobject.

  PROTECTED SECTION.

  PRIVATE SECTION.
    METHODS to_uuid IMPORTING i_event_id    TYPE string
                    RETURNING VALUE(r_uuid) TYPE sysuuid_x16.

    METHODS is_duplicate IMPORTING i_uuid          TYPE sysuuid_x16
                         RETURNING VALUE(r_result) TYPE abap_bool.
ENDCLASS.



CLASS zcl_prb_ee_inbound IMPLEMENTATION.


  METHOD handle_json.
    DATA ls_event TYPE zif_prb_ee_event=>ty_event.

    TRY.
        xco_cp_json=>data->from_string( i_cloud_event_json
          )->apply( VALUE #( ( xco_cp_json=>transformation->camel_case_to_underscore ) )
          )->write_to( REF #( ls_event ) ).
      CATCH cx_root INTO DATA(lx_error) ##CATCH_ALL.
        r_result = VALUE #( status  = zif_prb_ee_event=>co_status-rejected
                            message = lx_error->get_text( ) ).
        RETURN.
    ENDTRY.

    r_result = handle( ls_event ).
  ENDMETHOD.


  METHOD handle.
    IF i_event-type <> zif_prb_ee_event=>co_event_type.
      " Event type &1 is not supported
      MESSAGE e007(zprb_ee) WITH i_event-type INTO r_result-message.
      r_result-status = zif_prb_ee_event=>co_status-rejected.
      RETURN.
    ENDIF.

    IF i_event-data-equipment_id IS INITIAL.
      " Event &1 has no equipment ID
      MESSAGE e008(zprb_ee) WITH i_event-id INTO r_result-message.
      r_result-status = zif_prb_ee_event=>co_status-rejected.
      RETURN.
    ENDIF.

    DATA(ls_object) = to_processed_object( i_event ).

    IF is_duplicate( ls_object-processedobjectuuid ) = abap_true.
      " Event &1 was already received - ignored
      MESSAGE i009(zprb_ee) WITH i_event-id INTO r_result-message.
      r_result-status = zif_prb_ee_event=>co_status-duplicate.
      RETURN.
    ENDIF.

    TRY.
        TEST-SEAM create_objects.
          zcl_prc_processing_api=>get_instance( )->create_and_schedule_bgpf( VALUE #( ( ls_object ) ) ).
        END-TEST-SEAM.
      CATCH cx_bgmc ##NO_HANDLER.
        " Same decision as the local RAP event demo: the object is written and stays in its
        " start state; the retry job processes it later.
    ENDTRY.

    " Equipment &1: assignment requested by event &2
    MESSAGE s010(zprb_ee) WITH i_event-data-equipment_id i_event-id INTO r_result-message.
    r_result-status = zif_prb_ee_event=>co_status-accepted.
  ENDMETHOD.


  METHOD to_processed_object.
    r_object = VALUE #(
        processedObject     = i_event-data-equipment_id
        processedObjectUUID = to_uuid( i_event-id )
        processName         = zcl_prb_ee_assign_proc=>co_process_name
        factoryClassName    = zcl_prb_ee_assign_proc=>co_class_name
        mailAddress         = co_mail_address
        payloadJson         = xco_cp_json=>data->from_abap(
                                  VALUE zif_prb_ee_event=>ty_payload( event_id     = i_event-id
                                                                      source       = i_event-source
                                                                      time         = i_event-time
                                                                      requested_by = i_event-data-requested_by
                                                                      comment      = i_event-data-comment )
                                )->apply( VALUE #( ( xco_cp_json=>transformation->underscore_to_camel_case ) )
                                )->to_string( ) ).
  ENDMETHOD.


  METHOD to_uuid.
    " The CloudEvent ID is a UUID in the usual 36-character form; any other ID gives no
    " UUID and therefore no duplicate check.
    DATA lv_c36 TYPE sysuuid_c36.

    lv_c36 = to_upper( i_event_id ).
    TRY.
        cl_system_uuid=>convert_uuid_c36_static( EXPORTING uuid     = lv_c36
                                                 IMPORTING uuid_x16 = r_uuid ).
      CATCH cx_uuid_error.
        CLEAR r_uuid.
    ENDTRY.
  ENDMETHOD.


  METHOD is_duplicate.
    IF i_uuid IS INITIAL.
      RETURN.
    ENDIF.

    TEST-SEAM duplicate_check.
      " Technical check across all users: no authorization check
      SELECT SINGLE FROM zr_prc_processedobjecttp WITH PRIVILEGED ACCESS
             FIELDS @abap_true
             WHERE ProcessName                 = @zcl_prb_ee_assign_proc=>co_process_name
               AND ExternalProcessedObjectUUID = @i_uuid
             INTO @r_result.
    END-TEST-SEAM.
  ENDMETHOD.
ENDCLASS.
