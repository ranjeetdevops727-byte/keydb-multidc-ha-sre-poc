#!/usr/bin/env bash
set -e

docker compose -f docker-compose.yml -f docker-compose.monitoring.yml down
docker compose -f docker-compose.yml -f docker-compose.monitoring.yml up -d

# intra-DC failover
docker stop keydb-dc1-primary && ./healthcheck_failover.sh
docker exec keydb-dc2-primary keydb-cli INFO replication | grep -E 'role|master_host|master_link'
