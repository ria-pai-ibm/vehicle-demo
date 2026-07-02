# SiriusXM Connected Vehicle — Services Overview

This document describes the core services in the connected vehicle platform.
Use this as context when investigating incidents or reviewing changes.

---

## Core Services

### telemetry-ingest-svc
Receives and processes real-time telemetry events from all connected vehicles.
Responsible for parsing, validating, and routing vehicle data downstream.
- Handles ~50,000 vehicle events per minute in production
- Feeds into all other downstream services
- **Critical:** if this service degrades, all downstream services are affected

### vehicle-command-svc
Sends commands to vehicles — remote start, lock/unlock, climate control.
Depends on telemetry-ingest-svc to verify vehicle session state before executing any command.
- Commands are queued if session state is unknown
- Will not execute a command without a confirmed live vehicle session

### remote-start-svc
Manages remote start requests from the SiriusXM Guardian mobile app.
Sits on top of vehicle-command-svc.
- High user-facing visibility — failures appear immediately in the mobile app
- SLA: commands must complete or fail within 10 seconds

### emergency-response-svc
Handles automatic crash detection, stolen vehicle alerts, and roadside assistance.
Depends on real-time GPS coordinates from telemetry-ingest-svc.
- **Safety-critical** — any degradation here must be escalated immediately
- GPS data must be current within 30 seconds for emergency dispatch
- Alert suppression on this service requires VP-level approval

---

## AI Tools Connected to Bob

### GitHub (via MCP)
Connected to the SiriusXM connected vehicle monorepo.
Bob can read PRs, commits, file diffs, and review comments.

### AgentCore — Security Scan Agent (via MCP)
AWS-hosted agent that runs security and compliance checks on config changes.
Flags exposed credentials, insecure defaults, and policy violations.

### AgentCore — Test Orchestration Agent (via MCP)
AWS-hosted agent that triggers and monitors test suite runs.
Can report which test suites passed/failed for a given deployment.

---

## Key Things to Know

- **PHEV vehicles** make up approximately 18% of the connected fleet (~340,000 vehicles)
- **GPS data** feeds directly into emergency-response-svc — suppressing GPS alerts is a safety risk
- **Dead letter queue** stores events that failed processing — if it fills up, events are permanently lost
- All production config changes require QA sign-off and a rollback plan before merge
