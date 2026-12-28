CLASS zcl_trg_chk_cleancore DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_trg_check.
ENDCLASS.

CLASS zcl_trg_chk_cleancore IMPLEMENTATION.
  METHOD zif_trg_check~get_check_id.
    rv_id = 'CLEANCORE'.
  ENDMETHOD.

  METHOD zif_trg_check~execute.
    " 1. Ticket ID hygiene check in transport description (e.g., JIRA-123)
    IF NOT ( is_header-as4text CS 'JIRA-' OR is_header-as4text CS 'CHG-' OR is_header-as4text CS 'INC-' ).
      APPEND VALUE zts_trg_finding(
        check_id    = 'CLEANCORE'
        rule_code   = 'HYG_MISSING_TICKET'
        severity    = 'W'
        obj_name    = is_header-trkorr
        message_txt = |Transport description '{ is_header-as4text }' does not reference a JIRA-/CHG-/INC- ticket.|
      ) TO rt_findings.
    ENDIF.

    " 2. Clean-Core Tier governance: Tier-1 Cloud packages must not reference Tier-3 classic objects
    SELECT * FROM ztrg_obj_ref INTO TABLE @DATA(lt_all_refs).

    LOOP AT it_objects INTO DATA(ls_obj) WHERE pkg_tier = '1'.
      LOOP AT lt_all_refs INTO DATA(ls_ref)
        WHERE obj_name = ls_obj-obj_name
          AND api_tier = '3'.

        APPEND VALUE zts_trg_finding(
          check_id     = 'CLEANCORE'
          rule_code    = 'CC_TIER_VIOLATION'
          severity     = 'E'
          obj_name     = ls_obj-obj_name
          ref_obj_name = ls_ref-ref_obj_name
          message_txt  = |Clean-Core Violation: Tier-1 object { ls_obj-obj_name } calls Tier-3 classic API/table { ls_ref-ref_obj_name }.|
        ) TO rt_findings.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
