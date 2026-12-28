CLASS zcx_trg_error DEFINITION PUBLIC INHERITING FROM cx_static_check FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    DATA mv_message TYPE string READ-ONLY.
    METHODS constructor IMPORTING iv_message TYPE string OPTIONAL.
    METHODS if_message~get_text REDEFINITION.
ENDCLASS.

CLASS zcx_trg_error IMPLEMENTATION.
  METHOD constructor.
    super->constructor( ).
    mv_message = iv_message.
  ENDMETHOD.

  METHOD if_message~get_text.
    result = mv_message.
  ENDMETHOD.
ENDCLASS.
