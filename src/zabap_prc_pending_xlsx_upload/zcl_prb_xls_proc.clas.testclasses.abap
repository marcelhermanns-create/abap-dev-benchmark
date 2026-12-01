"! Shared arrangement: process, processed object EQ-1000 and a row as payload
CLASS ltc_transition DEFINITION INHERITING FROM zcl_prc_transition_handlr_test ABSTRACT
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PROTECTED SECTION.
    CONSTANTS co_msgid     TYPE symsgid VALUE 'ZPRB_XLS'.
    CONSTANTS co_equipment TYPE zi_prc_processedobject-ExternalProcessedObjectID VALUE 'EQ-1000'.

    METHODS arrange      IMPORTING i_row TYPE zcl_prb_xls_file=>ty_row.
    METHODS complete_row RETURNING VALUE(r_row) TYPE zcl_prb_xls_file=>ty_row.
ENDCLASS.


CLASS ltc_transition IMPLEMENTATION.
  METHOD arrange.
    initialize( i_process_class           = zcl_prb_xls_proc=>co_class_name
                i_process_name            = zcl_prb_xls_proc=>co_process_name
                i_processed_object_ext_id = co_equipment
                i_payload_json            = zcl_prb_xls_proc=>to_payload( i_row ) ).
  ENDMETHOD.

  METHOD complete_row.
    r_row = VALUE #( line_number = 2 equipment_id = 'EQ-1000' equipment_category = 'PUMP'
                     serial_number = 'SN-0001' install_location = 'PLANT-01/HALL-A' ).
  ENDMETHOD.
ENDCLASS.


"! Payload: JSON round trip, PascalCase names
CLASS ltc_payload DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS round_trip           FOR TESTING.
    METHODS names_in_pascal_case FOR TESTING.
ENDCLASS.


CLASS ltc_payload IMPLEMENTATION.
  METHOD round_trip.
    DATA(row) = complete_row( ).
    cl_abap_unit_assert=>assert_equals(
        exp = row
        act = zcl_prb_xls_proc=>from_payload( zcl_prb_xls_proc=>to_payload( row ) ) ).
  ENDMETHOD.

  METHOD names_in_pascal_case.
    DATA(json) = zcl_prb_xls_proc=>to_payload( complete_row( ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( json CS `"EquipmentId"` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( json CS `"InstallLocation"` ) ).
  ENDMETHOD.
ENDCLASS.


"! START -> CREATE_EQUI
CLASS ltc_validate DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS complete_row_passes        FOR TESTING RAISING zcx_prc_unit_of_work_failed.
    METHODS missing_category_fails     FOR TESTING.
    METHODS missing_equipment_id_fails FOR TESTING.
ENDCLASS.


CLASS ltc_validate IMPLEMENTATION.
  METHOD complete_row_passes.
    arrange( complete_row( ) ).

    DATA(new_state) = perform_transition( zif_prc_process=>co_start ).

    cl_abap_unit_assert=>assert_equals( exp = zcl_prb_xls_proc=>co_create_equi act = new_state ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '002' ).
  ENDMETHOD.

  METHOD missing_category_fails.
    DATA(row) = complete_row( ).
    CLEAR row-equipment_category.
    arrange( row ).

    TRY.
        perform_transition( zif_prc_process=>co_start ).
        cl_abap_unit_assert=>fail( `Transition should have failed` ).
      CATCH zcx_prc_unit_of_work_failed.
        assert_header( i_msgid = co_msgid i_msgty = 'E' i_msgno = '004' ).
        assert_message_exists( i_msgid = co_msgid i_msgty = 'E' i_msgno = '003' ).
    ENDTRY.
  ENDMETHOD.

  METHOD missing_equipment_id_fails.
    DATA(row) = complete_row( ).
    CLEAR row-equipment_id.
    arrange( row ).

    TRY.
        perform_transition( zif_prc_process=>co_start ).
        cl_abap_unit_assert=>fail( `Transition should have failed` ).
      CATCH zcx_prc_unit_of_work_failed.
        assert_header( i_msgid = co_msgid i_msgty = 'E' i_msgno = '004' ).
        assert_message_exists( i_msgid = co_msgid i_msgty = 'E' i_msgno = '014' ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


"! CREATE_EQUI -> CHECK_INSTALL
CLASS ltc_create_equi DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS success_reports_creation FOR TESTING RAISING zcx_prc_unit_of_work_failed.
ENDCLASS.


CLASS ltc_create_equi IMPLEMENTATION.
  METHOD success_reports_creation.
    arrange( complete_row( ) ).

    DATA(new_state) = perform_transition( zcl_prb_xls_proc=>co_create_equi ).

    cl_abap_unit_assert=>assert_equals( exp = zcl_prb_xls_proc=>co_check_install act = new_state ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '005' ).
  ENDMETHOD.
ENDCLASS.


"! CHECK_INSTALL -> INSTALL_EQUI | FINISHED
CLASS ltc_check_install DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS location_leads_to_install FOR TESTING RAISING zcx_prc_unit_of_work_failed.
    METHODS no_location_finishes      FOR TESTING RAISING zcx_prc_unit_of_work_failed.
ENDCLASS.


CLASS ltc_check_install IMPLEMENTATION.
  METHOD location_leads_to_install.
    arrange( complete_row( ) ).

    DATA(new_state) = perform_transition( zcl_prb_xls_proc=>co_check_install ).

    cl_abap_unit_assert=>assert_equals( exp = zcl_prb_xls_proc=>co_install_equi act = new_state ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '007' ).
  ENDMETHOD.

  METHOD no_location_finishes.
    DATA(row) = complete_row( ).
    CLEAR row-install_location.
    arrange( row ).

    DATA(new_state) = perform_transition( zcl_prb_xls_proc=>co_check_install ).

    cl_abap_unit_assert=>assert_equals( exp = zif_prc_process=>co_finished act = new_state ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '006' ).
  ENDMETHOD.
ENDCLASS.


"! INSTALL_EQUI -> FINISHED
CLASS ltc_install_equi DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS success_reports_install FOR TESTING RAISING zcx_prc_unit_of_work_failed.
ENDCLASS.


CLASS ltc_install_equi IMPLEMENTATION.
  METHOD success_reports_install.
    arrange( complete_row( ) ).

    DATA(new_state) = perform_transition( zcl_prb_xls_proc=>co_install_equi ).

    cl_abap_unit_assert=>assert_equals( exp = zif_prc_process=>co_finished act = new_state ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '008' ).
  ENDMETHOD.
ENDCLASS.


"! Log prefix names the equipment
CLASS ltc_message_prefix DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS prefix_names_equipment FOR TESTING.
ENDCLASS.


CLASS ltc_message_prefix IMPLEMENTATION.
  METHOD prefix_names_equipment.
    arrange( complete_row( ) ).

    DATA(prefix) = get_message_prefix_for_log( zcl_prb_xls_proc=>co_create_equi ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE symsg( msgty = 'I' msgid = co_msgid msgno = '001' msgv1 = co_equipment )
        act = prefix ).
  ENDMETHOD.
ENDCLASS.


"! Paths through the graph (no persistence, not an engine test)
CLASS ltc_path DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS path_with_install    FOR TESTING RAISING zcx_prc_unit_of_work_failed.
    METHODS path_without_install FOR TESTING RAISING zcx_prc_unit_of_work_failed.
    METHODS walk RETURNING VALUE(r_states) TYPE string_table
                 RAISING   zcx_prc_unit_of_work_failed.
ENDCLASS.


CLASS ltc_path IMPLEMENTATION.
  METHOD walk.
    DATA(state) = zif_prc_process=>co_start.
    WHILE state <> zif_prc_process=>co_finished AND lines( r_states ) < 10.
      APPEND CONV string( state ) TO r_states.
      state = perform_transition( state ).
    ENDWHILE.
  ENDMETHOD.

  METHOD path_with_install.
    arrange( complete_row( ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `START` ) ( `CREATE_EQUI` ) ( `CHECK_INSTALL` ) ( `INSTALL_EQUI` ) )
        act = walk( ) ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '008' ).
  ENDMETHOD.

  METHOD path_without_install.
    DATA(row) = complete_row( ).
    CLEAR row-install_location.
    arrange( row ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `START` ) ( `CREATE_EQUI` ) ( `CHECK_INSTALL` ) )
        act = walk( ) ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '006' ).
  ENDMETHOD.
ENDCLASS.
