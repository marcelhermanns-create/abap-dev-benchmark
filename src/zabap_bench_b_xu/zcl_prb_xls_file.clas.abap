"! <p class="shorttext synchronized">Excel upload: read and write XLSX</p>
"! Columns A-D of the first worksheet; row 1 is the header.
CLASS zcl_prb_xls_file DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    "! One data row; LINE_NUMBER = row number in Excel
    TYPES: BEGIN OF ty_row,
             line_number        TYPE i,
             equipment_id       TYPE c LENGTH 10,
             equipment_category TYPE c LENGTH 10,
             serial_number      TYPE c LENGTH 18,
             install_location   TYPE c LENGTH 30,
           END OF ty_row,
           tt_row TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.

    "! Cell values of one row as text, columns A-D
    TYPES: BEGIN OF ty_cells,
             a TYPE string,
             b TYPE string,
             c TYPE string,
             d TYPE string,
           END OF ty_cells,
           tt_cells TYPE STANDARD TABLE OF ty_cells WITH EMPTY KEY.

    CONSTANTS co_mime_type TYPE string VALUE `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`.

    "! Reads the data rows (from row 2). Empty rows are skipped; IDs and categories in upper case.
    "!
    "! @parameter i_file_content | XLSX file.
    "! @parameter e_rows         | Data rows; initial on error.
    "! @parameter e_error        | Text of the error if the file is no readable XLSX.
    CLASS-METHODS read IMPORTING i_file_content TYPE xstring
                       EXPORTING e_rows         TYPE tt_row
                                 e_error        TYPE string.

    "! Writes the rows into columns A-D of a new XLSX file, starting in row 1.
    CLASS-METHODS write IMPORTING i_cells               TYPE tt_cells
                        RETURNING VALUE(r_file_content) TYPE xstring.

    "! The sample file of the scenario: header and 3 rows.
    CLASS-METHODS sample RETURNING VALUE(r_file_content) TYPE xstring.

ENDCLASS.


CLASS zcl_prb_xls_file IMPLEMENTATION.

  METHOD read.
    DATA cells TYPE tt_cells.

    CLEAR: e_rows, e_error.
    TRY.
        DATA(worksheet) = xco_cp_xlsx=>document->for_file_content( i_file_content
                            )->read_access( )->get_workbook( )->worksheet->at_position( 1 ).
        DATA(pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                          )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                          )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'D' )
                          )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                          )->get_pattern( ).
        worksheet->select( pattern )->row_stream( )->operation->write_to( REF #( cells )
          )->set_value_transformation( xco_cp_xlsx_read_access=>value_transformation->string_value
          )->if_xco_xlsx_ra_operation~execute( ).
      CATCH cx_root INTO DATA(exception).
        e_error = exception->get_text( ).
        RETURN.
    ENDTRY.

    LOOP AT cells INTO DATA(cell).
      DATA(line_number) = sy-tabix + 1.
      IF condense( val = cell-a ) IS INITIAL AND condense( val = cell-b ) IS INITIAL
     AND condense( val = cell-c ) IS INITIAL AND condense( val = cell-d ) IS INITIAL.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( line_number        = line_number
                      equipment_id       = to_upper( condense( val = cell-a ) )
                      equipment_category = to_upper( condense( val = cell-b ) )
                      serial_number      = condense( val = cell-c )
                      install_location   = condense( val = cell-d ) ) TO e_rows.
    ENDLOOP.
  ENDMETHOD.


  METHOD write.
    DATA(cells)        = i_cells.
    DATA(write_access) = xco_cp_xlsx=>document->empty( )->write_access( ).
    DATA(worksheet)    = write_access->get_workbook( )->worksheet->at_position( 1 ).
    DATA(pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                      )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                      )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'D' )
                      )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 1 )
                      )->get_pattern( ).
    worksheet->select( pattern )->row_stream( )->operation->write_from( REF #( cells ) )->execute( ).
    r_file_content = write_access->get_file_content( ).
  ENDMETHOD.


  METHOD sample.
    r_file_content = write( VALUE #( ( a = `Equipment` b = `Category` c = `Serial Number` d = `Installation Location` )
                                     ( a = `EQ-1000`   b = `PUMP`     c = `SN-0001`       d = `PLANT-01/HALL-A` )
                                     ( a = `EQ-1001`   b = `MOTOR`    c = `SN-0002`       d = `` )
                                     ( a = `EQ-1002`   b = ``         c = `SN-0003`       d = `PLANT-01/HALL-B` ) ) ) ##NO_TEXT.
  ENDMETHOD.

ENDCLASS.
