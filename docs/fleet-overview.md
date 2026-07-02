# SiriusXM Connected Vehicle — Fleet Overview

**Last updated:** 2025-06-15  
**Source:** Fleet Analytics Team

---

## Fleet Composition

| Vehicle Type | Description | Count | % of Fleet |
|---|---|---|---|
| ICE | Internal Combustion Engine | 1,020,000 | ~54% |
| HEV | Hybrid Electric Vehicle | 530,000 | ~28% |
| **PHEV** | **Plug-in Hybrid Electric Vehicle** | **~340,000** | **~18%** |
| EV | Electric Vehicle | — | Planned Q3 2025 |
| **Total** | | **~1,890,000** | |

---

## PHEV Fleet — Key Facts

- ~340,000 PHEV vehicles active in the connected platform
- PHEV vehicles transmit additional telemetry fields not present in ICE/HEV:
  - `phev_charge_level_pct` — high-voltage battery charge percentage
  - `battery_voltage_mv` — uses a different voltage range than HEV
- PHEV vehicles were **not migrated** to v3.2 schema before PR #1042 was merged
- As of 2025-07-01 deployment, **~1,847 PHEV vehicles** in the active batch were unable to send telemetry due to schema mismatch

---

## GPS & Emergency Services Coverage

- All connected vehicles transmit GPS coordinates every **15 seconds** under normal conditions
- `emergency-response-svc` requires GPS data current within **30 seconds** for emergency dispatch
- As of the v3.2.0 incident: **312 vehicles** had GPS alerts suppressed — emergency dispatch could not locate these vehicles

---

## EV Migration Roadmap

| Milestone | Target Date | Status |
|---|---|---|
| EV schema design complete | 2025-07-31 | In progress |
| PHEV → EV migration tooling | 2025-08-31 | Not started |
| PHEV fleet fully migrated | 2025-Q4 | Not started |
| PHEV removed from supported_vehicle_types | Post-migration only | **Premature in PR #1042** |

> ⚠️ PHEV support must remain active until the full fleet migration is confirmed by the Fleet Analytics Team.
> Do not remove PHEV from `supported_vehicle_types` without written sign-off from Fleet Analytics.
