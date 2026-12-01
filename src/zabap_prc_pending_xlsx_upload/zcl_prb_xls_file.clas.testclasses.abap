CLASS ltc_file DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS reads_sample              FOR TESTING.
    METHODS skips_empty_rows          FOR TESTING.
    METHODS header_only_gives_no_rows FOR TESTING.
    METHODS invalid_file_gives_error  FOR TESTING.
ENDCLASS.


CLASS ltc_file IMPLEMENTATION.

  METHOD reads_sample.
    zcl_prb_xls_file=>read( EXPORTING i_file_content = zcl_prb_xls_file=>sample( )
                            IMPORTING e_rows         = DATA(rows)
                                      e_error        = DATA(error) ).

    cl_abap_unit_assert=>assert_initial( error ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zcl_prb_xls_file=>tt_row(
                ( line_number = 2 equipment_id = 'EQ-1000' equipment_category = 'PUMP'
                  serial_number = 'SN-0001' install_location = 'PLANT-01/HALL-A' )
                ( line_number = 3 equipment_id = 'EQ-1001' equipment_category = 'MOTOR'
                  serial_number = 'SN-0002' )
                ( line_number = 4 equipment_id = 'EQ-1002'
                  serial_number = 'SN-0003' install_location = 'PLANT-01/HALL-B' ) )
        act = rows ).
  ENDMETHOD.

  METHOD skips_empty_rows.
    DATA(file) = zcl_prb_xls_file=>write( VALUE #( ( a = `Equipment` b = `Category` )
                                                   ( a = `eq-1`      b = `pump` )
                                                   ( )
                                                   ( a = `EQ-3` ) ) ).

    zcl_prb_xls_file=>read( EXPORTING i_file_content = file
                            IMPORTING e_rows         = DATA(rows) ).

    " Only count and content: whether XCO returns the empty row is not asserted
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( rows ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'EQ-1' act = rows[ 1 ]-equipment_id ).
    cl_abap_unit_assert=>assert_equals( exp = 'PUMP' act = rows[ 1 ]-equipment_category ).
    cl_abap_unit_assert=>assert_equals( exp = 'EQ-3' act = rows[ 2 ]-equipment_id ).
  ENDMETHOD.

  METHOD header_only_gives_no_rows.
    DATA(file) = zcl_prb_xls_file=>write( VALUE #( ( a = `Equipment` b = `Category` ) ) ).

    zcl_prb_xls_file=>read( EXPORTING i_file_content = file
                            IMPORTING e_rows         = DATA(rows) ).

    cl_abap_unit_assert=>assert_initial( rows ).
  ENDMETHOD.

  METHOD invalid_file_gives_error.
    zcl_prb_xls_file=>read( EXPORTING i_file_content = CONV xstring( 'DEADBEEF' )
                            IMPORTING e_rows         = DATA(rows)
                                      e_error        = DATA(error) ).

    cl_abap_unit_assert=>assert_not_initial( error ).
    cl_abap_unit_assert=>assert_initial( rows ).
  ENDMETHOD.

ENDCLASS.
