# PR #1042 — Migrate Telemetry Schema to v3.2

**Author:** dev-mwilliams  
**Branch:** feature/schema-v3.2-migration → main  
**Merged:** 2025-06-30 at 11:47pm ET  
**Reviewers:** 1 approved (dev-rchen) — 0 QA sign-off  
**Deployment:** Auto-deployed to production at 11:52pm ET  

---

## What This PR Changed

- Upgraded telemetry schema from **v3.1 → v3.2**
- Switched field validation from **lenient → strict**
- **Removed PHEV** from `supported_vehicle_types` (flagged as "temporary — EV migration prep")
- Added `alert_suppression.missing_gps: true` to reduce noise during migration
- Updated `battery_voltage_mv` field mapping for HEV vehicles

---

## Files Changed

| File | Change |
|---|---|
| `telemetry-config.yaml` | Schema version, validation mode, vehicle types, alert suppression |
| `schema/vehicle-events-v3.2.json` | New field definitions for HEV battery data |
| `schema/vehicle-events-v3.1.json` | Marked deprecated |

---

## Review Notes

> **dev-rchen (reviewer):** "Looks good for HEV migration. Did we confirm PHEV fleet is fully migrated before removing support?"  
> **dev-mwilliams (author):** "Checked with fleet team last week — should be fine."  
> *(No follow-up confirmation on record)*

---

## What Was NOT Done Before Merge

- No QA environment test with live PHEV vehicle events
- No rollback plan documented
- No alert threshold review for `missing_gps` suppression impact on emergency-response-svc
- Merged outside business hours (11:47pm) — no on-call notification sent
