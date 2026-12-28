CLASS zcl_trg_unit_tests DEFINITION PUBLIC FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS test_clean_transport_passes    FOR TESTING RAISING zcx_trg_error.
    METHODS test_tmp_and_missing_dep_block FOR TESTING RAISING zcx_trg_error.
    METHODS test_overtaker_and_cleancore   FOR TESTING RAISING zcx_trg_error.
    METHODS test_waiver_reduces_errors     FOR TESTING RAISING zcx_trg_error.
ENDCLASS.

CLASS zcl_trg_unit_tests IMPLEMENTATION.
  METHOD test_clean_transport_passes.
    DATA(lo_cut) = NEW zcl_trg_orchestrator( ).
    DATA(ls_res) = lo_cut->zif_trg_service~evaluate_transport( iv_trkorr = 'DEVK900101' ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-overall_status  exp = 'G' ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-release_allowed exp = 'X' ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-score           exp = 100 ).
  ENDMETHOD.

  METHOD test_tmp_and_missing_dep_block.
    DATA(lo_cut) = NEW zcl_trg_orchestrator( ).
    DATA(ls_res) = lo_cut->zif_trg_service~evaluate_transport( iv_trkorr = 'DEVK900102' ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-overall_status  exp = 'R' ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-release_allowed exp = '' ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-error_count     exp = 2 ).
  ENDMETHOD.

  METHOD test_overtaker_and_cleancore.
    DATA(lo_cut) = NEW zcl_trg_orchestrator( ).
    DATA(ls_res) = lo_cut->zif_trg_service~evaluate_transport( iv_trkorr = 'DEVK900103' ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-overall_status  exp = 'R' ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-error_count     exp = 3 ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-warn_count      exp = 2 ).
  ENDMETHOD.

  METHOD test_waiver_reduces_errors.
    DATA(lo_cut) = NEW zcl_trg_orchestrator( ).
    lo_cut->zif_trg_service~grant_waiver(
      iv_trkorr    = 'DEVK900102'
      iv_rule_code = 'DEP_MISSING_TARGET'
      iv_obj_name  = 'ZDE_EXT_TAX_CODE'
      iv_reason    = 'Emergency release approved by Lead' ).

    DATA(ls_res) = lo_cut->zif_trg_service~evaluate_transport( iv_trkorr = 'DEVK900102' ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-waived_count exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = ls_res-error_count  exp = 1 ).
  ENDMETHOD.
ENDCLASS.
