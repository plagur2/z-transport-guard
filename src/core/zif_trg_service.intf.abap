INTERFACE zif_trg_service PUBLIC.
  METHODS evaluate_transport
    IMPORTING iv_trkorr        TYPE char20
              iv_mode          TYPE char3 DEFAULT 'SIM'
    RETURNING VALUE(rs_result) TYPE zts_trg_eval_res
    RAISING   zcx_trg_error.

  METHODS grant_waiver
    IMPORTING iv_trkorr        TYPE char20
              iv_rule_code     TYPE char30
              iv_obj_name      TYPE char40
              iv_reason        TYPE char120
    RETURNING VALUE(rs_waiver) TYPE ztrg_waiver
    RAISING   zcx_trg_error.

  METHODS get_run_findings
    IMPORTING iv_run_id          TYPE char32
    RETURNING VALUE(rt_findings) TYPE ztt_trg_findings.
ENDINTERFACE.
