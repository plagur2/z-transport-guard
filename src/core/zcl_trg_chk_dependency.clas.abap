CLASS zcl_trg_chk_dependency DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_trg_check.
ENDCLASS.

CLASS zcl_trg_chk_dependency IMPLEMENTATION.
  METHOD zif_trg_check~get_check_id.
    rv_id = 'DEPENDENCY'.
  ENDMETHOD.

  METHOD zif_trg_check~execute.
    SELECT * FROM ztrg_obj_ref INTO TABLE @DATA(lt_all_refs).
    SELECT * FROM ztrg_remote_ver WHERE sys_role = 'QAS' INTO TABLE @DATA(lt_qas_ver).

    LOOP AT it_objects INTO DATA(ls_obj).
      LOOP AT lt_all_refs INTO DATA(ls_ref) WHERE obj_name = ls_obj-obj_name.
        " 1. Critical: Reference to local $TMP object
        IF ls_ref-ref_devclass = '$TMP'.
          APPEND VALUE zts_trg_finding(
            check_id     = 'DEPENDENCY'
            rule_code    = 'DEP_TMP'
            severity     = 'E'
            obj_name     = ls_obj-obj_name
            ref_obj_name = ls_ref-ref_obj_name
            message_txt  = |Object { ls_obj-obj_name } references local $TMP object { ls_ref-ref_obj_name }.|
          ) TO rt_findings.
          CONTINUE.
        ENDIF.

        " Only enforce target-existence check for custom Z*/Y* references
        IF ls_ref-ref_obj_name(1) <> 'Z' AND ls_ref-ref_obj_name(1) <> 'Y'.
          CONTINUE.
        ENDIF.

        " 2. Check if referenced custom object is already bundled in current TR
        DATA(lv_in_tr) = abap_false.
        LOOP AT it_objects INTO DATA(ls_peer) WHERE obj_name = ls_ref-ref_obj_name.
          lv_in_tr = abap_true.
          EXIT.
        ENDLOOP.
        IF lv_in_tr = abap_true.
          CONTINUE.
        ENDIF.

        " 3. Check if referenced custom object already exists in QAS
        DATA(lv_in_qas) = abap_false.
        LOOP AT lt_qas_ver INTO DATA(ls_ver) WHERE obj_name = ls_ref-ref_obj_name.
          lv_in_qas = abap_true.
          EXIT.
        ENDLOOP.

        IF lv_in_qas = abap_false.
          APPEND VALUE zts_trg_finding(
            check_id     = 'DEPENDENCY'
            rule_code    = 'DEP_MISSING_TARGET'
            severity     = 'E'
            obj_name     = ls_obj-obj_name
            ref_obj_name = ls_ref-ref_obj_name
            message_txt  = |Referenced custom object { ls_ref-ref_obj_name } is neither in { is_header-trkorr } nor in QAS.|
          ) TO rt_findings.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
