REPORT zrep_trg_cockpit.

PARAMETERS: p_trkorr TYPE char20 DEFAULT 'DEVK900103',
            p_mode   TYPE char3  DEFAULT 'SIM'.

START-OF-SELECTION.
  DATA(lo_svc) = NEW zcl_trg_orchestrator( ).

  TRY.
      DATA(ls_res) = lo_svc->zif_trg_service~evaluate_transport(
        iv_trkorr = p_trkorr
        iv_mode   = p_mode ).

      WRITE: / '=== Z_TRANSPORT_GUARD Evaluation Summary ===',
             / ls_res-summary_txt,
             / 'Release Allowed:', ls_res-release_allowed.

      DATA(lt_findings) = lo_svc->zif_trg_service~get_run_findings( iv_run_id = ls_res-run_id ).
      LOOP AT lt_findings INTO DATA(ls_f).
        WRITE: / '[', ls_f-severity, ']', ls_f-rule_code, '-', ls_f-message_txt.
      ENDLOOP.
    CATCH zcx_trg_error INTO DATA(lx_err).
      WRITE: / 'ERROR:', lx_err->if_message~get_text( ).
  ENDTRY.
