"! Simulates the external system: sends two "equipment assignment requested" events to the
"! inbound adapter - one for the newest demo equipment (assigned at once) and one for
"! equipment EXT0000001, which does not exist yet (the step fails; once the equipment is
"! created, the retry job or "Resume" assigns it). Run with F9 in ADT.
CLASS zcl_prb_ee_simulate DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    "! Equipment that does not exist in the demo data
    CONSTANTS co_missing_equipment TYPE zif_prb_ee_event=>ty_equipment_id VALUE 'EXT0000001'.

    "! Builds a CloudEvent (structured mode, JSON) as an external system sends it.
    "!
    "! @parameter i_equipment_id | Equipment to assign.
    "! @parameter r_json         | The CloudEvent with a new ID.
    CLASS-METHODS build_event_json IMPORTING i_equipment_id TYPE zif_prb_ee_event=>ty_equipment_id
                                   RETURNING VALUE(r_json)  TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.



CLASS zcl_prb_ee_simulate IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    SELECT FROM zr_prc_demo_equipment
           FIELDS Identifier
           ORDER BY CreatedAt DESCENDING
           INTO TABLE @DATA(lt_equipment)
           UP TO 1 ROWS.
    IF lt_equipment IS INITIAL.
      out->write( `No demo equipment found - run ZCL_PRC_DEMO_COMMON_INIT first.` ).
      RETURN.
    ENDIF.

    DATA lt_equipment_ids TYPE STANDARD TABLE OF zif_prb_ee_event=>ty_equipment_id WITH EMPTY KEY.
    lt_equipment_ids = VALUE #( ( lt_equipment[ 1 ]-Identifier ) ( co_missing_equipment ) ).

    DATA(lo_inbound) = NEW zcl_prb_ee_inbound( ).
    LOOP AT lt_equipment_ids INTO DATA(lv_equipment_id).
      DATA(lv_json) = build_event_json( lv_equipment_id ).
      DATA(ls_result) = lo_inbound->handle_json( lv_json ).
      out->write( |{ ls_result-status } { ls_result-message }| ).
      out->write( lv_json ).
    ENDLOOP.

    " Saves the processed objects and starts bgPF
    COMMIT WORK.

    out->write( |Result: app "Processed Objects", process { zcl_prb_ee_assign_proc=>co_process_name }| ).
  ENDMETHOD.


  METHOD build_event_json.
    DATA lv_event_id TYPE string.

    TRY.
        lv_event_id = to_lower( cl_system_uuid=>create_uuid_c36_static( ) ).
      CATCH cx_uuid_error ##NO_HANDLER.
        " No ID: the event is handled without duplicate check
    ENDTRY.

    DATA(lv_now) = utclong_current( ).
    DATA(ls_event) = VALUE zif_prb_ee_event=>ty_event(
                         specversion     = `1.0`
                         id              = lv_event_id
                         source          = zif_prb_ee_event=>co_simulator_source
                         type            = zif_prb_ee_event=>co_event_type
                         time            = |{ lv_now TIMESTAMP = ISO }|
                         datacontenttype = `application/json`
                         data            = VALUE #( equipment_id = i_equipment_id
                                                    requested_by = `SIMULATOR`
                                                    comment      = `Sent by ZCL_PRB_EE_SIMULATE` ) ).

    r_json = xco_cp_json=>data->from_abap( ls_event
               )->apply( VALUE #( ( xco_cp_json=>transformation->underscore_to_camel_case ) )
               )->to_string( ).
  ENDMETHOD.
ENDCLASS.
