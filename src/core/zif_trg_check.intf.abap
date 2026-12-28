INTERFACE zif_trg_check PUBLIC.
  METHODS get_check_id
    RETURNING VALUE(rv_id) TYPE char20.

  METHODS execute
    IMPORTING is_header          TYPE ztrg_cts_hdr
              it_objects         TYPE ztt_trg_cts_obj
    RETURNING VALUE(rt_findings) TYPE ztt_trg_findings.
ENDINTERFACE.
