CLASS zcl_trg_orchestrator DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_trg_service.
  PRIVATE SECTION.
    TYPES tt_checks TYPE STANDARD TABLE OF REF TO zif_trg_check WITH EMPTY KEY.
    METHODS build_active_checks
      RETURNING VALUE(rt_checks) TYPE tt_checks.
ENDCLASS.

CLASS zcl_trg_orchestrator IMPLEMENTATION.
  METHOD build_active_checks.
    SELECT * FROM ztrg_check_cfg WHERE is_enabled = 'X' INTO TABLE @DATA(lt_cfg).
    LOOP AT lt_cfg INTO DATA(ls_cfg).
      CASE ls_cfg-check_id.
        WHEN 'DEPENDENCY'.
          APPEND NEW zcl_trg_chk_dependency( ) TO rt_checks.
        WHEN 'COLLISION'.
          APPEND NEW zcl_trg_chk_collision( ) TO rt_checks.
        WHEN 'CLEANCORE'.
          APPEND NEW zcl_trg_chk_cleancore( ) TO rt_checks.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_trg_service~evaluate_transport.
    SELECT SINGLE * FROM ztrg_cts_hdr
      WHERE trkorr = @iv_trkorr
      INTO @DATA(ls_hdr).

    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_trg_error(
        iv_message = |Transport { iv_trkorr } was not found in ZTRG_CTS_HDR.| ).
    ENDIF.

    SELECT * FROM ztrg_cts_obj
      WHERE trkorr = @iv_trkorr
      INTO TABLE @DATA(lt_objs).

    SELECT * FROM ztrg_waiver
      WHERE trkorr = @iv_trkorr
        AND status = 'ACTIVE'
      INTO TABLE @DATA(lt_waivers).

    DATA(lt_checks) = build_active_checks( ).
    DATA lt_all_findings TYPE ztt_trg_findings.

    LOOP AT lt_checks INTO DATA(lo_chk).
      DATA(lt_part) = lo_chk->execute( is_header = ls_hdr it_objects = lt_objs ).
      APPEND LINES OF lt_part TO lt_all_findings.
    ENDLOOP.

    " Apply active waivers & tally severities
    DATA(lv_errors) = 0.
    DATA(lv_warns)  = 0.
    DATA(lv_waived) = 0.
    DATA(lv_score)  = 100.

    LOOP AT lt_all_findings ASSIGNING FIELD-SYMBOL(<ls_f>).
      DATA(lv_is_waived) = abap_false.
      LOOP AT lt_waivers INTO DATA(ls_w)
        WHERE rule_code = <ls_f>-rule_code
          AND ( obj_name = <ls_f>-obj_name OR obj_name = <ls_f>-ref_obj_name ).
        lv_is_waived = abap_true.
        EXIT.
      ENDLOOP.

      IF lv_is_waived = abap_true.
        <ls_f>-waived_flag = 'X'.
        lv_waived = lv_waived + 1.
        CONTINUE.
      ENDIF.

      IF <ls_f>-severity = 'E'.
        lv_errors = lv_errors + 1.
        lv_score  = lv_score - 25.
      ELSEIF <ls_f>-severity = 'W'.
        lv_warns = lv_warns + 1.
        lv_score = lv_score - 10.
      ENDIF.
    ENDLOOP.

    IF lv_score < 0.
      lv_score = 0.
    ENDIF.

    DATA(lv_status) = CONV zde_trg_status( 'G' ).
    DATA(lv_allow)  = CONV char1( 'X' ).
    IF lv_errors > 0.
      lv_status = 'R'.
      lv_allow  = ''.
    ELSEIF lv_warns > 0.
      lv_status = 'Y'.
    ENDIF.

    DATA(lv_run_id) = |RUN_{ iv_trkorr }_{ sy-datum }|.

    " Persist audit header & items
    DATA(ls_run_hdr) = VALUE ztrg_run_hdr(
      run_id         = lv_run_id
      trkorr         = iv_trkorr
      exec_mode      = iv_mode
      overall_status = lv_status
      score          = lv_score
      error_count    = lv_errors
      warn_count     = lv_warns
      created_by     = sy-uname ).
    MODIFY ztrg_run_hdr FROM @ls_run_hdr.

    DATA(lv_item_no) = 0.
    LOOP AT lt_all_findings INTO DATA(ls_find).
      lv_item_no = lv_item_no + 1.
      DATA(ls_item) = VALUE ztrg_run_item(
        run_id       = lv_run_id
        item_no      = lv_item_no
        check_id     = ls_find-check_id
        rule_code    = ls_find-rule_code
        severity     = ls_find-severity
        obj_name     = ls_find-obj_name
        ref_obj_name = ls_find-ref_obj_name
        conflict_tr  = ls_find-conflict_tr
        waived_flag  = ls_find-waived_flag
        message_txt  = ls_find-message_txt ).
      MODIFY ztrg_run_item FROM @ls_item.
    ENDLOOP.

    rs_result = VALUE zts_trg_eval_res(
      run_id          = lv_run_id
      trkorr          = iv_trkorr
      overall_status  = lv_status
      score           = lv_score
      release_allowed = lv_allow
      error_count     = lv_errors
      warn_count      = lv_warns
      waived_count    = lv_waived
      summary_txt     = |TR { iv_trkorr }: Status={ lv_status }, Score={ lv_score }/100, Errors={ lv_errors }, Warns={ lv_warns }, Waived={ lv_waived }| ).
  ENDMETHOD.

  METHOD zif_trg_service~grant_waiver.
    IF iv_trkorr IS INITIAL OR iv_rule_code IS INITIAL OR iv_reason IS INITIAL.
      RAISE EXCEPTION NEW zcx_trg_error(
        iv_message = 'TRKORR, RULE_CODE, and REASON are mandatory to grant a waiver.' ).
    ENDIF.

    rs_waiver = VALUE ztrg_waiver(
      waiver_id   = |WVR_{ iv_trkorr }_{ iv_rule_code }|
      trkorr      = iv_trkorr
      rule_code   = iv_rule_code
      obj_name    = iv_obj_name
      reason_txt  = iv_reason
      approved_by = sy-uname
      status      = 'ACTIVE' ).

    MODIFY ztrg_waiver FROM @rs_waiver.
  ENDMETHOD.

  METHOD zif_trg_service~get_run_findings.
    SELECT check_id, rule_code, severity, obj_name, ref_obj_name, conflict_tr, waived_flag, message_txt
      FROM ztrg_run_item
      WHERE run_id = @iv_run_id
      INTO CORRESPONDING FIELDS OF TABLE @rt_findings.
  ENDMETHOD.
ENDCLASS.
