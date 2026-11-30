"! Common base: log prefix "Equipment X:"
CLASS lcl_root DEFINITION INHERITING FROM zcl_prc_transition_handlr_base ABSTRACT.
  PROTECTED SECTION.
    METHODS get_message_prefix_for_log REDEFINITION.
ENDCLASS.


CLASS lcl_root IMPLEMENTATION.
  METHOD get_message_prefix_for_log.
    MESSAGE i001(zprb_xls) WITH i_processed_object_ext_id INTO DATA(dummy) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.
ENDCLASS.


"! START -> CREATE_EQUI: equipment ID and category are mandatory
CLASS lcl_validate DEFINITION INHERITING FROM lcl_root.
  PROTECTED SECTION.
    METHODS perform_transition  REDEFINITION.
    METHODS get_success_message REDEFINITION.
    METHODS get_failure_message REDEFINITION.
ENDCLASS.


CLASS lcl_validate IMPLEMENTATION.
  METHOD perform_transition.
    DATA(row) = zcl_prb_xls_proc=>from_payload( c_payload_json ).
    IF row-equipment_id IS INITIAL.
      MESSAGE e014(zprb_xls) INTO DATA(dummy) ##NEEDED.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.
    IF row-equipment_category IS INITIAL.
      MESSAGE e003(zprb_xls) INTO dummy.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.
  ENDMETHOD.

  METHOD get_success_message.
    MESSAGE s002(zprb_xls) WITH i_processed_object_ext_id INTO DATA(dummy) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.

  METHOD get_failure_message.
    get_processed_object( IMPORTING e_processed_object_ext_id = DATA(equipment) ).
    MESSAGE e004(zprb_xls) WITH equipment INTO DATA(dummy) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.
ENDCLASS.


"! CREATE_EQUI -> CHECK_INSTALL: creation is simulated
CLASS lcl_create_equi DEFINITION INHERITING FROM lcl_root.
  PROTECTED SECTION.
    METHODS perform_transition  REDEFINITION.
    METHODS get_success_message REDEFINITION.
ENDCLASS.


CLASS lcl_create_equi IMPLEMENTATION.
  METHOD perform_transition.
    " Demo: the equipment is not really created - nothing to do
    RETURN.
  ENDMETHOD.

  METHOD get_success_message.
    MESSAGE s005(zprb_xls) WITH i_processed_object_ext_id INTO DATA(dummy) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.
ENDCLASS.


"! CHECK_INSTALL -> INSTALL_EQUI | FINISHED: fork by the installation location of the payload
CLASS lcl_check_install DEFINITION INHERITING FROM lcl_root.
  PROTECTED SECTION.
    METHODS perform_transition  REDEFINITION.
    METHODS get_success_message REDEFINITION.
  PRIVATE SECTION.
    DATA location TYPE zcl_prb_xls_file=>ty_row-install_location.
ENDCLASS.


CLASS lcl_check_install IMPLEMENTATION.
  METHOD perform_transition.
    location    = zcl_prb_xls_proc=>from_payload( c_payload_json )-install_location.
    r_new_state = COND #( WHEN location IS INITIAL
                          THEN zif_prc_process=>co_finished
                          ELSE zcl_prb_xls_proc=>co_install_equi ).
  ENDMETHOD.

  METHOD get_success_message.
    IF location IS INITIAL.
      MESSAGE s006(zprb_xls) WITH i_processed_object_ext_id INTO DATA(dummy) ##NEEDED.
    ELSE.
      MESSAGE s007(zprb_xls) WITH i_processed_object_ext_id location INTO dummy.
    ENDIF.
    r_message = sy_message( ).
  ENDMETHOD.
ENDCLASS.


"! INSTALL_EQUI -> FINISHED: installation is simulated
CLASS lcl_install_equi DEFINITION INHERITING FROM lcl_root.
  PROTECTED SECTION.
    METHODS perform_transition  REDEFINITION.
    METHODS get_success_message REDEFINITION.
  PRIVATE SECTION.
    DATA location TYPE zcl_prb_xls_file=>ty_row-install_location.
ENDCLASS.


CLASS lcl_install_equi IMPLEMENTATION.
  METHOD perform_transition.
    location = zcl_prb_xls_proc=>from_payload( c_payload_json )-install_location.
  ENDMETHOD.

  METHOD get_success_message.
    MESSAGE s008(zprb_xls) WITH i_processed_object_ext_id location INTO DATA(dummy) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.
ENDCLASS.
