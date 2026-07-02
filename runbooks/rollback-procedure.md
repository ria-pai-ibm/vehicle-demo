# Runbook — Production Rollback Procedure

**Scope:** Rolling back a bad deployment to the connected vehicle platform  
**Owner:** Connected Vehicle Platform Team  
**Last updated:** 2025-06-01

---

## When to Rollback

Initiate a rollback when:
- A deployment causes immediate service degradation or failure
- DLQ is filling faster than it can drain
- GPS alert suppression was inadvertently enabled
- Any safety-critical service (emergency-response-svc) is impacted

---

## Pre-Rollback Checklist

- [ ] Confirm which commit/PR introduced the regression (check `git log` and recent PRs)
- [ ] Identify all changed files — especially `telemetry-config.yaml` and schema files
- [ ] Check DLQ status — if >90% capacity, drain before rollback (see `incident-response.md`)
- [ ] Notify #connected-vehicle-alerts before initiating rollback
- [ ] Confirm rollback target (previous stable tag or commit SHA)

---

## Rollback Steps — telemetry-config.yaml

For the v3.2.0 → v3.1.x rollback:

### 1. Revert PHEV support

```yaml
supported_vehicle_types:
  - ICE
  - HEV
  - PHEV   # restore PHEV
```

### 2. Revert schema version and validation mode

```yaml
schema:
  version: v3.1          # revert from v3.2
  strict_field_validation: false  # revert to lenient
```

### 3. Disable GPS alert suppression

```yaml
alert_suppression:
  missing_gps: false     # revert — NEVER suppress in production without VP approval
  low_battery: false
  signal_loss: false
```

### 4. Commit and deploy

```bash
git revert HEAD --no-edit
git push origin main
# Trigger deployment via CI pipeline
```

---

## Post-Rollback Validation

1. Confirm telemetry-ingest-svc is processing PHEV events without errors
2. Confirm GPS coordinates are flowing to emergency-response-svc
3. Check DLQ is draining (not growing)
4. Confirm all downstream services return to healthy state:
   - vehicle-command-svc → ✅ Healthy
   - remote-start-svc → ✅ Healthy
   - emergency-response-svc → ✅ Healthy
5. Monitor pipeline lag — must return below 1,000ms SLA threshold
6. Drain and replay DLQ events if applicable → `scripts/drain-dead-letter-queue.sh --replay`

---

## Rollback Sign-Off

Rollback is complete when:
- All services show healthy status on the Grafana dashboard
- No new ERROR/FATAL entries in the deployment log for 5 consecutive minutes
- On-call engineer confirms resolution in #connected-vehicle-alerts
