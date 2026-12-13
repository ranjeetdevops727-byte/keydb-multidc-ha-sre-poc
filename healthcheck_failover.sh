#!/bin/bash
set -euo pipefail

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Checking KeyDB Multi-DC Health..."

check_node() {
  docker exec "$1" keydb-cli PING 2>/dev/null | grep -q "PONG"
}

if check_node keydb-dc1-primary; then
  echo "OK: keydb-dc1-primary is HEALTHY (DC1 Active)."
  exit 0
fi

echo "ALERT: keydb-dc1-primary is DOWN!"

if check_node keydb-dc1-replica; then
  echo "ACTION: Promoting keydb-dc1-replica to Primary (Intra-DC Failover)..."
  docker exec keydb-dc1-replica keydb-cli REPLICAOF NO ONE
  docker exec keydb-dc2-primary keydb-cli REPLICAOF keydb-dc1-replica 6379
  echo "DONE: Intra-DC Failover complete. HAProxy will auto-route to keydb-dc1-replica."
elif check_node keydb-dc2-primary; then
  echo "ACTION: Complete DC1 Outage detected! Promoting keydb-dc2-primary (Inter-DC DR Failover)..."
  docker exec keydb-dc2-primary keydb-cli REPLICAOF NO ONE
  echo "DONE: DR Failover complete. HAProxy will auto-route traffic to DC2."
else
  echo "CRITICAL: Both DC1 and DC2 primaries unreachable! Escalate to SRE On-Call."
  exit 2
fi
