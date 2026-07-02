# Runbook — Connected Vehicle Platform Incident Response

**Scope:** Production incidents affecting telemetry-ingest-svc and downstream services  
**Owner:** Connected Vehicle Platform Team  
**Last updated:** 2025-06-01

---

## Severity Levels

| Severity | Criteria | Response SLA |
|---|---|---|
| **P0 — Critical** | telemetry-ingest-svc down, GPS alerts suppressed, >500 vehicles dark | Immediate — page on-call + VP |
| **P1 — High** | Any downstream service degraded, DLQ >50% capacity | 15 minutes |
| **P2 — Medium** | Pipeline lag >1,000ms sustained, <500 vehicles affected | 1 hour |
| **P3 — Low** | Single vehicle anomaly, monitoring noise | Next business day |

---

## Initial Triage Checklist

1. **Check service health dashboard** → `https://grafana.siriusxm-internal/d/telemetry`
2. **Pull the deployment log** → `logs/deployment-error.log`
3. **Check dead letter queue capacity** — if >80%, treat as P0 regardless of other indicators
4. **Check GPS alert suppression status** in `telemetry-config.yaml`
   - If `alert_suppression.missing_gps: true` and vehicles are dark → **immediate P0 escalation**
   - Suppressing GPS alerts on emergency-response-svc requires **VP-level approval**
5. **Identify last deployment** — check git log and recent PRs for config changes
6. **Notify #connected-vehicle-alerts** Slack channel with initial assessment

---

## GPS Alert Suppression — Safety Protocol

> ⚠️ **SAFETY-CRITICAL** — GPS data powers crash detection and emergency dispatch.

- GPS alerts may only be suppressed with explicit VP approval
- If suppression was enabled without approval, disable immediately:
  ```yaml
  alert_suppression:
    missing_gps: false  # restore to default
  ```
- File an incident report within 24 hours

---

## Dead Letter Queue — Intervention Steps

If DLQ capacity exceeds 80%:

1. **Stop the bleeding** — pause ingestion of new events if DLQ is filling faster than it drains
2. **Run the drain script** → `scripts/drain-dead-letter-queue.sh`
3. **Inspect failed events** — determine if they can be replayed or must be discarded
4. If events are replayable: replay after root cause is resolved
5. If events cannot be replayed: document the data loss in the incident report

---

## Deployment Rollback

If a recent deployment caused the incident, refer to `runbooks/rollback-procedure.md`.

---

## Escalation Contacts

| Role | Contact | When to Page |
|---|---|---|
| On-call Engineer | Via PagerDuty | Any P0/P1 |
| Platform Lead | @platform-lead (Slack) | P0 or sustained P1 > 30 min |
| VP Engineering | Direct page | GPS suppression without approval; >1,000 vehicles dark |
| Security Team | #security-alerts (Slack) | Any credential exposure or policy violation flagged by AgentCore |

---

## Post-Incident Requirements

- Incident timeline documented within 4 hours of resolution
- Root cause analysis (RCA) submitted within 5 business days
- All P0 incidents require a blameless postmortem
