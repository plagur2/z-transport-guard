CLASS zcl_trg_chk_collision DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_trg_check.
ENDCLASS.

CLASS zcl_trg_chk_collision IMPLEMENTATION.
  METHOD zif_trg_check~get_check_id.
    rv_id = 'COLLISION'.
  ENDMETHOD.

  METHOD zif_trg_check~execute.
    SELECT * FROM ztrg_cts_hdr INTO TABLE @DATA(lt_hdrs).
    SELECT * FROM ztrg_cts_obj INTO TABLE @DATA(lt_all_objs).

    LOOP AT it_objects INTO DATA(ls_obj).
      " 1. Wildcard customizing key check (E071K equivalent)
      IF ls_obj-object = 'TABU' AND ls_obj-tabkey CS '*'.
        APPEND VALUE zts_trg_finding(
          check_id    = 'COLLISION'
          rule_code   = 'CUST_WILDCARD_KEY'
          severity    = 'E'
          obj_name    = ls_obj-obj_name
          message_txt = |Wildcard customizing key '{ ls_obj-tabkey }' on table { ls_obj-obj_name } risks overwriting target rows.|
        ) TO rt_findings.
      ENDIF.

      " 2. Compare against other transports touching the exact same object
      LOOP AT lt_all_objs INTO DATA(ls_other)
        WHERE obj_name = ls_obj-obj_name
          AND trkorr  <> is_header-trkorr.

        READ TABLE lt_hdrs INTO DATA(ls_other_hdr) WITH KEY trkorr = ls_other-trkorr.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.

        " Open modifiable TR collision
        IF ls_other_hdr-trstatus = 'D'.
          APPEND VALUE zts_trg_finding(
            check_id    = 'COLLISION'
            rule_code   = 'COL_OPEN_TR'
            severity    = 'W'
            obj_name    = ls_obj-obj_name
            conflict_tr = ls_other-trkorr
            message_txt = |Object { ls_obj-obj_name } is also modified in open TR { ls_other-trkorr } (Owner: { ls_other_hdr-as4user }).|
          ) TO rt_findings.
        ENDIF.

        " Sequence overtaker: older released TR is not yet in PRD
        IF ls_other_hdr-trstatus = 'R' AND ls_other_hdr-in_prd <> 'X'.
          APPEND VALUE zts_trg_finding(
            check_id    = 'COLLISION'
            rule_code   = 'COL_OVERTAKER'
            severity    = 'E'
            obj_name    = ls_obj-obj_name
            conflict_tr = ls_other-trkorr
            message_txt = |Overtaker risk: Released TR { ls_other-trkorr } also changes { ls_obj-obj_name } and is not yet in PRD.|
          ) TO rt_findings.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
