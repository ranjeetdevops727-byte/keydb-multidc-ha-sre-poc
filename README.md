# KeyDB Multi-DC High-Availability Architecture & SRE PoC

This repository contains the architecture design, Docker Compose Proof of Concept (PoC), monitoring stack, automated failover scripts, operational runbooks, and verification evidence for a **20-node Multi-Data Centre KeyDB High-Availability deployment** (10 nodes per DC, 50 GB/node).

## Repository Structure
- `docker-compose.yml` — 4-node KeyDB Multi-DC topology (DC1 & DC2) + HAProxy master-aware load balancer across 3 isolated networks (`dc1_net`, `dc2_net`, `inter_dc_net`)
- `docker-compose.monitoring.yml` — Prometheus, Grafana, and Redis/KeyDB Exporter stack
- `keydb.conf` — KeyDB server, persistence (RDB + AOF), and replication configuration
- `haproxy.cfg` — Master-aware TCP routing (`INFO replication` health checks)
- `prometheus.yml` & `alerts.yml` — Scrape configs and SRE alerting rules
- `healthcheck_failover.sh` — Automated Intra-DC and Inter-DC DR failover script
- `docs/` — Architecture, Capacity Planning, PoC Deployment Guide, and Operational Runbooks (PDFs)
- `screenshots/` — Live PoC verification evidence (containers, replication, Grafana, and failover tests)

## Quick Start
```bash
docker compose -f docker-compose.yml -f docker-compose.monitoring.yml up -d
docker compose -f docker-compose.yml -f docker-compose.monitoring.yml ps

```
