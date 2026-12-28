FUNCTION z_trg_rfc_get_versions.
*"----------------------------------------------------------------------
*"  IMPORTING
*"     VALUE(IV_SYS_ROLE) TYPE CHAR3
*"     VALUE(IV_OBJ_NAME) TYPE CHAR40
*"  EXPORTING
*"     VALUE(EV_EXISTS)   TYPE CHAR1
*"     VALUE(EV_VERSNO)   TYPE INT4
*"     VALUE(EV_LAST_TR)  TYPE CHAR20
*"----------------------------------------------------------------------
  SELECT SINGLE versno, last_trkorr
    FROM ztrg_remote_ver
    WHERE sys_role = @iv_sys_role
      AND obj_name = @iv_obj_name
    INTO (@ev_versno, @ev_last_tr).

  IF sy-subrc = 0.
    ev_exists = 'X'.
  ELSE.
    ev_exists = ''.
    ev_versno = 0.
    ev_last_tr = ''.
  ENDIF.
ENDFUNCTION.
