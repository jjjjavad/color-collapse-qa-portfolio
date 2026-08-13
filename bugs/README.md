# Verified Defects

Only reproduced failures or conclusive code-path defects belong here. Suspicions and unexecuted risks remain in `RISK_REGISTER.md`.

| Bug | Severity | Found in | Status | Summary |
|---|---|---|---|---|
| [BUG-001](BUG-001-social-count-ray-filter.md) | P1 | Place version 145 | Fixed; retest passed | Social color-count ray could hit characters/scenery because the old ray filter variable no longer existed. |
| [BUG-002](BUG-002-nonpersistent-round-rewards.md) | P1 | Place version 145 | Fixed; unit retest passed | Locked/Offline loaded profiles could enter rounds and receive local rewards that could not save. |

No other observation was promoted to a verified bug during this audit.
