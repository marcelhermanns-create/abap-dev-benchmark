"! <p class="shorttext synchronized">Excel upload: sample data</p>
"! Creates the sample upload from ZCL_PRB_XLS_FILE=>SAMPLE and starts its processing.
CLASS zcl_prb_xls_init DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    CONSTANTS co_description TYPE c LENGTH 80 VALUE 'Sample upload' ##NO_TEXT.

    "! Replaces earlier sample uploads, creates a new one and starts the processing.
    "!
    "! @parameter r_upload_uuid | UUID of the new upload.
    CLASS-METHODS initialize RETURNING VALUE(r_upload_uuid) TYPE sysuuid_x16.

ENDCLASS.


CLASS zcl_prb_xls_init IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    DATA(upload_uuid) = initialize( ).
    out->write( |Sample upload { upload_uuid } created, processing started| ).
  ENDMETHOD.


  METHOD initialize.
    " Earlier sample uploads (their lines are deleted with them; PRC objects stay)
    SELECT UploadUUID FROM zr_prb_xlsupload
      WHERE Description = @co_description
      INTO TABLE @DATA(old_uploads).
    IF old_uploads IS NOT INITIAL.
      MODIFY ENTITIES OF zr_prb_xlsupload
             ENTITY Upload DELETE FROM VALUE #( FOR old IN old_uploads ( UploadUUID = old-UploadUUID ) ).
      COMMIT ENTITIES.
    ENDIF.

    " Active instance directly; the determination DESERIALIZE creates the lines
    MODIFY ENTITIES OF zr_prb_xlsupload
           ENTITY Upload
           CREATE FIELDS ( Description FileName MimeType Attachment )
           WITH VALUE #( ( %cid        = 'SAMPLE'
                           Description = co_description
                           FileName    = 'equipment-sample.xlsx'
                           MimeType    = zcl_prb_xls_file=>co_mime_type
                           Attachment  = zcl_prb_xls_file=>sample( ) ) )
           MAPPED DATA(mapped).
    COMMIT ENTITIES.
    r_upload_uuid = mapped-upload[ 1 ]-UploadUUID.

    MODIFY ENTITIES OF zr_prb_xlsupload
           ENTITY Upload EXECUTE startProcessing
           FROM VALUE #( ( UploadUUID = r_upload_uuid ) ).
    COMMIT ENTITIES.
  ENDMETHOD.

ENDCLASS.
