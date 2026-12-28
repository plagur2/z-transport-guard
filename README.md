# Z_TRANSPORT_GUARD — Automated Transport & Clean-Core Pre-Release Gatekeeper

abapGit / ADT project pre-configured for **SAP Blue Crystal ABAP Viewer** (`SE80` / `SE24` / `SE38` / `SE37` / `SE11` / `SE16N`) and in-browser `F8` execution with local HANA seed data (`sandbox/hana-seed.json`).

## Overview

`Z_TRANSPORT_GUARD` is a native ABAP OO pre-release quality, dependency, and collision gatekeeper for SAP transports. Before a transport request is released from DEV, the orchestrator executes pluggable `ZIF_TRG_CHECK` rules:

1. **Dependency Check (`ZCL_TRG_CHK_DEPENDENCY`):**
   - Detects references to `$TMP` (local) objects (`DEP_TMP`).
   - Detects referenced custom objects missing from both the current transport and QAS (`DEP_MISSING_TARGET`).
2. **Collision & Overtaker Check (`ZCL_TRG_CHK_COLLISION`):**
   - Detects parallel open transports modifying the same object (`COL_OPEN_TR`).
   - Detects sequence overtakers where an older released TR is not yet imported into PRD (`COL_OVERTAKER`).
   - Detects dangerous wildcard (`*`) customizing table keys (`CUST_WILDCARD_KEY`).
3. **Clean-Core & Hygiene Check (`ZCL_TRG_CHK_CLEANCORE`):**
   - Detects Tier-3 classic API regressions inside Tier-1 cloud-ready packages (`CC_TIER_VIOLATION`).
   - Enforces ticket ID prefix in transport descriptions (`HYG_MISSING_TICKET`).
4. **Auditable Waivers & Release Scoring (`ZCL_TRG_ORCHESTRATOR`):**
   - Persists every evaluation run (`ZTRG_RUN_HDR`, `ZTRG_RUN_ITEM`), computes a `0–100` release readiness score, and supports auditable waivers (`ZTRG_WAIVER`).

## Ready-to-Run Blue Crystal Sandbox Scenarios (`F8`)

- **`trg-eval-clean`**: Evaluates `DEVK900101` (Clean Tier-1 feature transport) → `GREEN`, Score `100`, Release Allowed.
- **`trg-eval-dep-block`**: Evaluates `DEVK900102` (References `$TMP` helper & missing QAS DDIC object) → `RED`, Release Blocked.
- **`trg-eval-collision`**: Evaluates `DEVK900103` (Overtaker conflict + Wildcard customizing key + Clean-Core violation) → `RED`, Release Blocked.
- **`trg-grant-waiver`**: Grants an approved waiver on `DEVK900102` (`DEP_MISSING_TARGET`) and persists it to `ZTRG_WAIVER`.
