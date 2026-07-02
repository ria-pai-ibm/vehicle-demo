# AgentCore Integrations — Connected Vehicle Platform

This document describes the AWS AgentCore agents connected to Bob for the SiriusXM connected vehicle platform.

---

## Overview

Bob orchestrates two AgentCore agents via MCP alongside the GitHub integration.
Each agent handles a specialised task that Bob can delegate to as part of incident investigation, PR review, and deployment validation.

```
Bob (watsonx Orchestrate)
├── GitHub MCP          — repo, PRs, diffs, review history
├── AgentCore: Security Scan Agent    — compliance + security checks on config
└── AgentCore: Test Orchestration Agent  — test suite triggers + results
```

---

## AgentCore — Security Scan Agent

**Hosted:** AWS AgentCore (us-east-1)  
**Trigger:** On PR merge to `main`, or on-demand via Bob  
**Purpose:** Runs automated security and compliance checks on configuration changes

### What It Checks

| Check | Description |
|---|---|
| Credential exposure | Scans for API keys, tokens, passwords in config files |
| Insecure defaults | Flags dangerous config values (e.g. `strict_field_validation: false` in prod) |
| Alert suppression violations | Flags GPS or safety-critical alert suppression without documented approval |
| Policy violations | Validates changes against platform security policy |
| Schema integrity | Confirms schema changes do not remove required fields without migration plan |

### Example Output — PR #1042

```
SECURITY SCAN REPORT — PR #1042
Agent: AgentCore Security Scan Agent
Run: 2025-06-30 23:47 ET

[VIOLATION] alert_suppression.missing_gps set to true
  → GPS alert suppression on emergency-response-svc requires VP-level approval
  → No approval record found
  → Policy: CONNECTED-VEHICLE-SEC-007

[WARNING] supported_vehicle_types: PHEV removed
  → No fleet migration confirmation on record
  → 340,000 PHEV vehicles still active in fleet

[PASS] No credentials or tokens exposed
[PASS] Endpoints use internal cluster DNS only

RESULT: 1 VIOLATION, 1 WARNING — merge blocked pending review
```

> ⚠️ This scan was not run before PR #1042 was merged. The violation would have blocked the merge.

---

## AgentCore — Test Orchestration Agent

**Hosted:** AWS AgentCore (us-east-1)  
**Trigger:** On PR open/update, or on-demand via Bob  
**Purpose:** Triggers test suites against QA environment and reports results

### Test Suites Managed

| Suite | Description |
|---|---|
| `schema-validation` | Validates config changes against all vehicle event schemas |
| `vehicle-type-coverage` | Runs event ingestion tests for ICE, HEV, and PHEV event payloads |
| `downstream-integration` | Tests telemetry-ingest-svc → downstream service data flow |
| `emergency-response-smoke` | Confirms GPS data reaches emergency-response-svc within SLA |
| `dlq-behaviour` | Validates dead letter queue behaviour on schema rejection |

### Example Output — PR #1042

```
TEST ORCHESTRATION REPORT — PR #1042
Agent: AgentCore Test Orchestration Agent
Run: NOT EXECUTED

No test run triggered for PR #1042.
Schema and vehicle-type-coverage suites were not executed.

Had suites run, the following failures would have been detected:
  ✗ vehicle-type-coverage   PHEV event payloads rejected by v3.2 strict schema
  ✗ downstream-integration  emergency-response-svc received 0 GPS updates for PHEV vehicles
  ✗ dlq-behaviour           DLQ filled to 94% capacity within 13 minutes of deployment

RESULT: Suites not run — required for all schema changes per platform policy
```
