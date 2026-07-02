# Pull Request Checklist

> All items below are **required** before merging to `main`.
> PRs that skip steps have caused production incidents. See: PR #1042 (2025-07-01 outage).

---

## What does this PR change?

<!-- Brief description of the change -->

## Checklist

### Testing
- [ ] Changes tested in QA environment with representative vehicle event data
- [ ] If schema changes: tested with **all supported vehicle types** (ICE, HEV, PHEV)
- [ ] AgentCore Test Orchestration Agent run — test suite results linked below
- [ ] No regressions in downstream services (vehicle-command-svc, remote-start-svc, emergency-response-svc)

### Config Changes (if `telemetry-config.yaml` or schema files changed)
- [ ] `supported_vehicle_types` reviewed — no vehicle type removed without fleet migration confirmation
- [ ] `alert_suppression` settings reviewed — GPS suppression changes require **VP-level approval**
- [ ] `strict_field_validation` mode change reviewed and tested with production-representative payloads
- [ ] Schema version bump is backwards-compatible OR migration plan is documented

### Security & Compliance
- [ ] AgentCore Security Scan Agent run — no policy violations flagged
- [ ] No credentials, tokens, or internal endpoints exposed in config files

### Process
- [ ] QA sign-off obtained (required for all production config changes)
- [ ] Rollback plan documented in this PR or linked runbook
- [ ] If merging outside business hours: on-call engineer notified via PagerDuty
- [ ] `#connected-vehicle-alerts` Slack channel notified of planned deployment

---

## Test Results

<!-- Paste AgentCore Test Orchestration Agent output here -->

## Rollback Plan

<!-- Describe how to revert this change if it causes a production issue -->

## Related Issues / PRs

<!-- Link any related issues or previous PRs -->
