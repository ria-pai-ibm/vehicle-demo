# SiriusXM Connected Vehicle — Demo Repository

This repository contains the configuration, logs, and documentation for the SiriusXM connected vehicle platform.

## Repository Structure

```
├── services/
│   └── telemetry-ingest-svc/
│       └── telemetry-config.yaml    # Service configuration — schema, validation, alert rules
├── logs/
│   └── deployment-error.log         # Production deployment log — release v3.2.0
├── docs/
│   ├── services-overview.md         # Platform services reference
│   └── pr-1042-summary.md           # PR #1042 change summary
```

## Services

| Service | Description | Status |
|---|---|---|
| `telemetry-ingest-svc` | Ingests and validates real-time vehicle telemetry | ❌ Down (v3.2.0) |
| `vehicle-command-svc` | Sends commands to vehicles (remote start, lock/unlock) | ⚠️ Degraded |
| `remote-start-svc` | Manages remote start via SiriusXM Guardian app | ⚠️ Degraded |
| `emergency-response-svc` | Crash detection, stolen vehicle, roadside assistance | ⚠️ Degraded |

## Recent Incidents

**2025-07-01 — Release v3.2.0 failure**
Schema migration in PR #1042 caused a cascade failure across all downstream services.
~1,847 PHEV vehicles unable to send telemetry. 312 vehicles dark with GPS alerts suppressed.
See `logs/deployment-error.log` and `docs/pr-1042-summary.md` for full details.

## AI Tools Connected

- **GitHub MCP** — Bob reads this repo for PRs, diffs, and review history
- **AgentCore Security Scan Agent** — runs compliance checks on config changes
- **AgentCore Test Orchestration Agent** — triggers and monitors test suite runs
