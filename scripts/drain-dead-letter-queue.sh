#!/usr/bin/env bash
# =============================================================================
# drain-dead-letter-queue.sh
# SiriusXM Connected Vehicle Platform — Dead Letter Queue Drain Script
#
# Usage:
#   ./scripts/drain-dead-letter-queue.sh              # inspect only
#   ./scripts/drain-dead-letter-queue.sh --drain       # drain without replay
#   ./scripts/drain-dead-letter-queue.sh --replay      # drain and replay events
#   ./scripts/drain-dead-letter-queue.sh --discard     # drain and discard events (data loss)
#
# WARNING: --discard results in permanent data loss. Requires --confirm flag.
# =============================================================================

set -euo pipefail

DLQ_ENDPOINT="${DLQ_ENDPOINT:-http://telemetry-ingest-svc.connected-vehicle.svc.cluster.local/dlq}"
INGEST_ENDPOINT="${INGEST_ENDPOINT:-http://telemetry-ingest-svc.connected-vehicle.svc.cluster.local/ingest}"
SLACK_WEBHOOK="${SLACK_WEBHOOK:-}"
MODE="${1:-inspect}"
CONFIRM="${2:-}"

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] $*"
}

notify_slack() {
  if [[ -n "$SLACK_WEBHOOK" ]]; then
    curl -s -X POST "$SLACK_WEBHOOK" \
      -H 'Content-type: application/json' \
      --data "{\"text\": \"[DLQ Script] $1\"}" > /dev/null
  fi
}

# -----------------------------------------------------------------------
# Inspect: check current DLQ status
# -----------------------------------------------------------------------
inspect() {
  log "Checking DLQ status..."
  DLQ_STATUS=$(curl -sf "$DLQ_ENDPOINT/status")
  CURRENT=$(echo "$DLQ_STATUS" | jq -r '.current_size')
  CAPACITY=$(echo "$DLQ_STATUS" | jq -r '.capacity')
  PCT=$(echo "$DLQ_STATUS" | jq -r '.capacity_pct')
  log "DLQ: $CURRENT / $CAPACITY events ($PCT% capacity)"

  if (( $(echo "$PCT > 90" | bc -l) )); then
    log "CRITICAL: DLQ above 90% — immediate intervention required"
    notify_slack "⚠️ DLQ at $PCT% capacity ($CURRENT/$CAPACITY) — manual drain required"
    exit 2
  elif (( $(echo "$PCT > 80" | bc -l) )); then
    log "WARNING: DLQ above 80%"
    notify_slack "⚠️ DLQ at $PCT% capacity ($CURRENT/$CAPACITY)"
  else
    log "DLQ within normal range"
  fi
}

# -----------------------------------------------------------------------
# Drain: remove events from DLQ
# -----------------------------------------------------------------------
drain() {
  log "Draining DLQ (mode: $MODE)..."
  notify_slack "Starting DLQ drain — mode: $MODE"

  if [[ "$MODE" == "--discard" ]]; then
    if [[ "$CONFIRM" != "--confirm" ]]; then
      echo "ERROR: --discard requires --confirm flag. This will permanently delete all DLQ events."
      exit 1
    fi
    log "Discarding all DLQ events (data loss acknowledged)"
    curl -sf -X DELETE "$DLQ_ENDPOINT/all"
    notify_slack "✅ DLQ drained — events discarded (data loss)"
    return
  fi

  if [[ "$MODE" == "--replay" ]]; then
    log "Replaying DLQ events to ingest endpoint..."
    EVENTS=$(curl -sf "$DLQ_ENDPOINT/events")
    echo "$EVENTS" | jq -c '.[]' | while IFS= read -r event; do
      curl -sf -X POST "$INGEST_ENDPOINT" \
        -H 'Content-Type: application/json' \
        -d "$event" > /dev/null
    done
    curl -sf -X DELETE "$DLQ_ENDPOINT/all" > /dev/null
    log "Replay complete — DLQ drained"
    notify_slack "✅ DLQ drained and replayed to ingest endpoint"
    return
  fi

  # --drain only: remove without replay
  curl -sf -X DELETE "$DLQ_ENDPOINT/all" > /dev/null
  log "DLQ drained (no replay)"
  notify_slack "✅ DLQ drained (no replay)"
}

inspect
if [[ "$MODE" != "inspect" ]]; then
  drain
fi
