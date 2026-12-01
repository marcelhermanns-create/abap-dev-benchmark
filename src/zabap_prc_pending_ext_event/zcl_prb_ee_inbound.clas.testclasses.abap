*"* use this source file for your ABAP unit test classes

"! Inbound adapter without database: creation and duplicate check are injected
CLASS ltc_inbound DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    CONSTANTS co_event_id  TYPE string VALUE '0894ef45-7741-1eed-84b1-a1b2c3d4e5f6'.
    CONSTANTS co_equipment TYPE zif_prb_ee_event=>ty_equipment_id VALUE 'EQ4711'.

    DATA cut TYPE REF TO zcl_prb_ee_inbound.

    METHODS setup.
    METHODS valid_event IMPORTING i_equipment_id  TYPE zif_prb_ee_event=>ty_equipment_id DEFAULT co_equipment
                        RETURNING VALUE(r_event) TYPE zif_prb_ee_event=>ty_event.

    METHODS accepts_valid_json        FOR TESTING.
    METHODS rejects_invalid_json      FOR TESTING.
    METHODS rejects_foreign_type      FOR TESTING.
    METHODS rejects_missing_equipment FOR TESTING.
    METHODS ignores_duplicate         FOR TESTING.
    METHODS maps_processed_object     FOR TESTING.
ENDCLASS.


CLASS ltc_inbound IMPLEMENTATION.
  METHOD setup.
    cut = NEW #( ).
  ENDMETHOD.

  METHOD valid_event.
    r_event = VALUE #( specversion     = `1.0`
                       id              = co_event_id
                       source          = zif_prb_ee_event=>co_simulator_source
                       type            = zif_prb_ee_event=>co_event_type
                       time            = `2026-12-01T08:00:00Z`
                       datacontenttype = `application/json`
                       data            = VALUE #( equipment_id = i_equipment_id
                                                  requested_by = `UNIT_TEST`
                                                  comment      = `test` ) ).
  ENDMETHOD.

  METHOD accepts_valid_json.
    TEST-INJECTION create_objects.
    END-TEST-INJECTION.
    TEST-INJECTION duplicate_check.
      r_result = abap_false.
    END-TEST-INJECTION.

    DATA(lv_json) = `{"specversion":"1.0","id":"` && co_event_id
                 && `","source":"/brandeis/prcdemo/simulator","type":"` && zif_prb_ee_event=>co_event_type
                 && `","time":"2026-12-01T08:00:00Z","datacontenttype":"application/json",`
                 && `"data":{"equipmentId":"EQ4711","requestedBy":"UNIT_TEST","comment":"test"}}`.

    DATA(ls_result) = cut->handle_json( lv_json ).

    cl_abap_unit_assert=>assert_equals( exp = zif_prb_ee_event=>co_status-accepted
                                        act = ls_result-status
                                        msg = ls_result-message ).
  ENDMETHOD.

  METHOD rejects_invalid_json.
    DATA(ls_result) = cut->handle_json( `this is not JSON` ).

    cl_abap_unit_assert=>assert_equals( exp = zif_prb_ee_event=>co_status-rejected
                                        act = ls_result-status ).
  ENDMETHOD.

  METHOD rejects_foreign_type.
    DATA(ls_event) = valid_event( ).
    ls_event-type = `sap.s4.beh.equipment.v1.Equipment.Created.v1`.

    DATA(ls_result) = cut->handle( ls_event ).

    cl_abap_unit_assert=>assert_equals( exp = zif_prb_ee_event=>co_status-rejected
                                        act = ls_result-status ).
  ENDMETHOD.

  METHOD rejects_missing_equipment.
    DATA(ls_result) = cut->handle( valid_event( i_equipment_id = '' ) ).

    cl_abap_unit_assert=>assert_equals( exp = zif_prb_ee_event=>co_status-rejected
                                        act = ls_result-status ).
  ENDMETHOD.

  METHOD ignores_duplicate.
    TEST-INJECTION create_objects.
    END-TEST-INJECTION.
    TEST-INJECTION duplicate_check.
      r_result = abap_true.
    END-TEST-INJECTION.

    DATA(ls_result) = cut->handle( valid_event( ) ).

    cl_abap_unit_assert=>assert_equals( exp = zif_prb_ee_event=>co_status-duplicate
                                        act = ls_result-status ).
  ENDMETHOD.

  METHOD maps_processed_object.
    DATA(ls_object) = cut->to_processed_object( valid_event( ) ).

    cl_abap_unit_assert=>assert_equals( exp = co_equipment
                                        act = ls_object-processedobject ).
    cl_abap_unit_assert=>assert_equals( exp = zcl_prb_ee_assign_proc=>co_process_name
                                        act = ls_object-processname ).
    cl_abap_unit_assert=>assert_equals( exp = zcl_prb_ee_assign_proc=>co_class_name
                                        act = ls_object-factoryclassname ).
    cl_abap_unit_assert=>assert_not_initial( ls_object-processedobjectuuid ).
    cl_abap_unit_assert=>assert_char_cp( exp = |*{ co_event_id }*|
                                         act = ls_object-payloadjson ).
  ENDMETHOD.
ENDCLASS.
