"! Status of an upload (domain ZPRB_XLS_STATUS) and its criticality
CLASS lcl_status DEFINITION FINAL ABSTRACT.
  PUBLIC SECTION.
    CONSTANTS: BEGIN OF co_status,
                 new        TYPE zprb_xls_status VALUE 'N',
                 ready      TYPE zprb_xls_status VALUE 'R',
                 processing TYPE zprb_xls_status VALUE 'P',
                 error      TYPE zprb_xls_status VALUE 'E',
               END OF co_status.

    CLASS-METHODS criticality IMPORTING i_status        TYPE zprb_xls_status
                              RETURNING VALUE(r_result) TYPE int1.
ENDCLASS.


CLASS lcl_status IMPLEMENTATION.
  METHOD criticality.
    r_result = SWITCH #( i_status WHEN co_status-error      THEN 1
                                  WHEN co_status-ready      THEN 2
                                  WHEN co_status-processing THEN 3
                                  ELSE 0 ).
  ENDMETHOD.
ENDCLASS.


"! Work for the save, collected by the action. Keys only.
"! Cleared by the saver's CLEANUP - after every save and after ROLLBACK ENTITIES.
CLASS lcl_buffer DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES tt_keys TYPE SORTED TABLE OF sysuuid_x16 WITH UNIQUE KEY table_line.
    "! Uploads whose lines are registered as PRC processed objects in the save
    CLASS-DATA start_processing TYPE tt_keys.
    CLASS-METHODS clear.
ENDCLASS.


CLASS lcl_buffer IMPLEMENTATION.
  METHOD clear.
    CLEAR start_processing.
  ENDMETHOD.
ENDCLASS.


CLASS lhc_upload DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS co_msgid TYPE symsgid VALUE 'ZPRB_XLS'.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Upload RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Upload RESULT result.

    METHODS deserialize FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Upload~deserialize.

    METHODS startprocessing FOR MODIFY
      IMPORTING keys FOR ACTION Upload~startProcessing RESULT result.
ENDCLASS.


CLASS lhc_upload IMPLEMENTATION.

  METHOD get_global_authorizations.
    result = VALUE #( %create                 = if_abap_behv=>auth-allowed
                      %update                 = if_abap_behv=>auth-allowed
                      %delete                 = if_abap_behv=>auth-allowed
                      %action-startProcessing = if_abap_behv=>auth-allowed ).
  ENDMETHOD.


  METHOD get_instance_features.
    " Start: only an active upload that is ready. Edit: not once the processing started.
    READ ENTITIES OF zr_prb_xlsupload IN LOCAL MODE
         ENTITY Upload FIELDS ( Status ) WITH CORRESPONDING #( keys )
         RESULT DATA(uploads)
         FAILED failed.

    result = VALUE #( FOR upload IN uploads
                      ( %tky                    = upload-%tky
                        %action-startProcessing = COND #( WHEN upload-%is_draft = if_abap_behv=>mk-off
                                                           AND upload-Status    = lcl_status=>co_status-ready
                                                          THEN if_abap_behv=>fc-o-enabled
                                                          ELSE if_abap_behv=>fc-o-disabled )
                        %action-Edit            = COND #( WHEN upload-Status = lcl_status=>co_status-processing
                                                          THEN if_abap_behv=>fc-o-disabled
                                                          ELSE if_abap_behv=>fc-o-enabled ) ) ).
  ENDMETHOD.


  METHOD deserialize.
    DATA updates TYPE TABLE FOR UPDATE zr_prb_xlsupload\\Upload.
    DATA creates TYPE TABLE FOR CREATE zr_prb_xlsupload\\Upload\_Line.

    READ ENTITIES OF zr_prb_xlsupload IN LOCAL MODE
         ENTITY Upload FIELDS ( Attachment FileName ) WITH CORRESPONDING #( keys )
         RESULT DATA(uploads).

    " A new file replaces the lines of the previous one
    READ ENTITIES OF zr_prb_xlsupload IN LOCAL MODE
         ENTITY Upload BY \_Line FIELDS ( LineUUID ) WITH CORRESPONDING #( keys )
         RESULT DATA(old_lines).
    IF old_lines IS NOT INITIAL.
      MODIFY ENTITIES OF zr_prb_xlsupload IN LOCAL MODE
             ENTITY Line DELETE FROM VALUE #( FOR old IN old_lines ( %tky = old-%tky ) ).
    ENDIF.

    LOOP AT uploads INTO DATA(upload).
      DATA(rows)  = VALUE zcl_prb_xls_file=>tt_row( ).
      DATA(error) = ``.
      IF upload-Attachment IS NOT INITIAL.
        zcl_prb_xls_file=>read( EXPORTING i_file_content = upload-Attachment
                                IMPORTING e_rows         = rows
                                          e_error        = error ).
      ENDIF.

      DATA(status) = COND zprb_xls_status( WHEN upload-Attachment IS INITIAL          THEN lcl_status=>co_status-new
                                           WHEN error IS NOT INITIAL OR rows IS INITIAL THEN lcl_status=>co_status-error
                                           ELSE lcl_status=>co_status-ready ).

      APPEND VALUE #( %tky              = upload-%tky
                      Status            = status
                      StatusCriticality = lcl_status=>criticality( status )
                      LineCount         = lines( rows ) ) TO updates.

      IF status = lcl_status=>co_status-ready.
        APPEND VALUE #( %tky    = upload-%tky
                        %target = VALUE #( FOR row IN rows INDEX INTO index
                                           ( %cid              = |L{ index }-{ upload-UploadUUID }|
                                             %is_draft         = upload-%is_draft
                                             LineNumber        = row-line_number
                                             EquipmentID       = row-equipment_id
                                             EquipmentCategory = row-equipment_category
                                             SerialNumber      = row-serial_number
                                             InstallLocation   = row-install_location ) ) ) TO creates.
      ENDIF.

      " One message per upload, bound to the file field
      DATA(msg) = COND #(
        WHEN error IS NOT INITIAL
        THEN new_message( id = co_msgid number = '010' severity = if_abap_behv_message=>severity-error v1 = error )
        WHEN status = lcl_status=>co_status-error
        THEN new_message( id = co_msgid number = '011' severity = if_abap_behv_message=>severity-error )
        WHEN status = lcl_status=>co_status-ready
        THEN new_message( id = co_msgid number = '012' severity = if_abap_behv_message=>severity-success
                          v1 = lines( rows ) v2 = upload-FileName ) ).
      IF msg IS BOUND.
        APPEND VALUE #( %tky                = upload-%tky
                        %element-Attachment = if_abap_behv=>mk-on
                        %msg                = msg ) TO reported-upload.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF zr_prb_xlsupload IN LOCAL MODE
           ENTITY Upload
             UPDATE FIELDS ( Status StatusCriticality LineCount ) WITH updates
           ENTITY Upload
             CREATE BY \_Line
             FIELDS ( LineNumber EquipmentID EquipmentCategory SerialNumber InstallLocation ) WITH creates.
  ENDMETHOD.


  METHOD startprocessing.
    " Only remembered - the processed objects are registered in the save sequence
    LOOP AT keys INTO DATA(key).
      INSERT key-UploadUUID INTO TABLE lcl_buffer=>start_processing.
    ENDLOOP.

    MODIFY ENTITIES OF zr_prb_xlsupload IN LOCAL MODE
           ENTITY Upload
           UPDATE FIELDS ( Status StatusCriticality )
           WITH VALUE #( FOR k IN keys
                         ( %tky              = k-%tky
                           Status            = lcl_status=>co_status-processing
                           StatusCriticality = lcl_status=>criticality( lcl_status=>co_status-processing ) ) ).

    READ ENTITIES OF zr_prb_xlsupload IN LOCAL MODE
         ENTITY Upload ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(uploads).
    result = VALUE #( FOR upload IN uploads ( %tky = upload-%tky %param = upload ) ).

    LOOP AT uploads INTO DATA(started).
      APPEND VALUE #( %tky = started-%tky
                      %msg = new_message( id       = co_msgid
                                          number   = '013'
                                          severity = if_abap_behv_message=>severity-success
                                          v1       = started-LineCount ) ) TO reported-upload.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


"! Saver: registers one PRC processed object per staging line. No COMMIT here:
"! the RAP commit saves the processed objects and starts bgPF.
CLASS lsc_zr_prb_xlsupload DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
    METHODS cleanup       REDEFINITION.
ENDCLASS.


CLASS lsc_zr_prb_xlsupload IMPLEMENTATION.

  METHOD save_modified.
    CHECK lcl_buffer=>start_processing IS NOT INITIAL.

    READ ENTITIES OF zr_prb_xlsupload IN LOCAL MODE
         ENTITY Upload BY \_Line ALL FIELDS
         WITH VALUE #( FOR uuid IN lcl_buffer=>start_processing ( UploadUUID = uuid ) )
         RESULT DATA(lines).

    TRY.
        zcl_prc_processing_api=>get_instance( )->create_and_schedule_bgpf(
            VALUE #( FOR line IN lines
                     ( processName         = zcl_prb_xls_proc=>co_process_name
                       factoryClassName    = zcl_prb_xls_proc=>co_class_name
                       processedObject     = COND #( WHEN line-EquipmentID IS INITIAL
                                                     THEN |Row { line-LineNumber }|
                                                     ELSE line-EquipmentID )
                       processedObjectUUID = line-LineUUID
                       payloadJson         = zcl_prb_xls_proc=>to_payload(
                                                 VALUE #( line_number        = line-LineNumber
                                                          equipment_id       = line-EquipmentID
                                                          equipment_category = line-EquipmentCategory
                                                          serial_number      = line-SerialNumber
                                                          install_location   = line-InstallLocation ) ) ) ) ).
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
