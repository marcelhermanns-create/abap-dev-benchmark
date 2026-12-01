"! <p class="shorttext synchronized">Excel upload: PRC process</p>
"! One processed object per staging line; the payload is the line as JSON.
"! Validation fails without equipment ID or category; the installation location decides the fork.
CLASS zcl_prb_xls_proc DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_prc_process.

    ALIASES tt_transition FOR zif_prc_process~tt_transition.
    ALIASES ty_state      FOR zif_prc_process~ty_state.

    CONSTANTS co_create_equi   TYPE ty_state VALUE 'CREATE_EQUI'.
    CONSTANTS co_check_install TYPE ty_state VALUE 'CHECK_INSTALL'.
    CONSTANTS co_install_equi  TYPE ty_state VALUE 'INSTALL_EQUI'.

    CONSTANTS co_class_name   TYPE zprc_process_impl_class VALUE 'ZCL_PRB_XLS_PROC'.
    CONSTANTS co_process_name TYPE zprc_process_name       VALUE 'PRB_XLS_EQUI'.

    "! Staging line as payload (JSON, PascalCase names)
    CLASS-METHODS to_payload IMPORTING i_row                 TYPE zcl_prb_xls_file=>ty_row
                             RETURNING VALUE(r_payload_json) TYPE zprc_payload_json.

    "! Payload back to the staging line
    CLASS-METHODS from_payload IMPORTING i_payload_json TYPE zprc_payload_json
                               RETURNING VALUE(r_row)   TYPE zcl_prb_xls_file=>ty_row.

ENDCLASS.


CLASS zcl_prb_xls_proc IMPLEMENTATION.

  METHOD zif_prc_process~get_transitions.
    r_transitions = VALUE tt_transition( ( start_state = zif_prc_process~co_start end_state = co_create_equi )
                                         ( start_state = co_create_equi           end_state = co_check_install )
                                         ( start_state = co_check_install         end_state = co_install_equi )
                                         ( start_state = co_check_install         end_state = zif_prc_process~co_finished )
                                         ( start_state = co_install_equi          end_state = zif_prc_process~co_finished ) ).
  ENDMETHOD.


  METHOD zif_prc_process~get_transition_handler.
    CASE i_start_state.
      WHEN zif_prc_process~co_start.
        r_transition_handler = NEW lcl_validate( ).
      WHEN co_create_equi.
        r_transition_handler = NEW lcl_create_equi( ).
      WHEN co_check_install.
        r_transition_handler = NEW lcl_check_install( ).
      WHEN co_install_equi.
        r_transition_handler = NEW lcl_install_equi( ).
    ENDCASE.
  ENDMETHOD.


  METHOD zif_prc_process~get_url_for_processed_object.
    " No link: the scenario only simulates the creation, the equipments do not exist
    CLEAR r_relative_url.
  ENDMETHOD.


  METHOD to_payload.
    r_payload_json = xco_cp_json=>data->from_abap( i_row )->apply(
                       VALUE #( ( xco_cp_json=>transformation->underscore_to_pascal_case ) ) )->to_string( ).
  ENDMETHOD.


  METHOD from_payload.
    xco_cp_json=>data->from_string( i_payload_json )->apply(
      VALUE #( ( xco_cp_json=>transformation->pascal_case_to_underscore ) ) )->write_to( REF #( r_row ) ).
  ENDMETHOD.

ENDCLASS.
