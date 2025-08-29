# g-oss-platform (meta-repo)

**Purpose:** Orchestrate the `genioCE` open-source modules (Core, CDC, Batch/ELT, Governance, Observability, Search, BI, Security, MFT, Streaming) for **local POCs** and **repeatable deployments**. This repo doesn’t duplicate code from the modules; it **pulls them in and starts them in the right order**.

---

## What you can do with this repo

- **POC in one command:** Start **Core + CDC + Batch** locally to validate SLOs (freshness, lineage) and show value fast.
- **Pick & choose:** Start any subset (e.g., Observability only) without touching the rest.
- **Define platform state:** `platform.lock.yaml` pins module git refs/tags so teams run the **same versions**.

> You’ll need: Docker, Docker Compose v2, Git. (Optional: GitHub CLI `gh`.)

---

## Quick start (POC)

```bash
git clone https://github.com/genioCE/g-oss-platform
cd g-oss-platform

# 1) Pull module repos at pinned refs
make bootstrap   # clones into ./modules/

# 2) Configure env (minio/users/etc) once for POC
cp env/.env.core.example .env   # contains defaults used by modules

# 3) Bring up Core + CDC + Batch (the common POC path)
make up-poc

# UIs:
#  - MinIO:        http://localhost:9001
#  - Trino:        http://localhost:8081
#  - Redpanda UI:  http://localhost:8080
#  - Kafka Connect http://localhost:8083
#  - Airflow:      http://localhost:8082
```

> Tip: Run `make seed-cdc` to push random rows into Postgres and watch CDC flow to Iceberg.

To stop and clean volumes:
```bash
make down-all
```

---

## Targets (Makefile)

- **bootstrap** — clones `genioCE` modules under `./modules` at versions in `platform.lock.yaml`  
- **up-core** — run Core (MinIO+Trino+Nessie)  
- **up-cdc** — run CDC (Redpanda + Connect + Apicurio + Postgres)  
- **up-batch** — run Batch/ELT (Airflow + dbt + GE)  
- **up-gov** — run Governance (Marquez)  
- **up-obs** — run Observability (Prometheus, Grafana, Loki, Tempo, OTel)  
- **up-bi** — run Superset for BI  
- **up-search** — run OpenSearch  
- **up-security** — run Vault + Keycloak + OPA (dev mode)  
- **up-mft** — run SFTPGo + NiFi (file ingress)  
- **up-stream** — run Flink streaming demo  
- **up-poc** — Core + CDC + Batch (+ Governance) together  
- **down-all** — stop everything under `./modules/*` and remove volumes  
- **seed-cdc** — insert random rows into CDC demo Postgres (powers the pipelines)

> Ports are the defaults from each module’s README. If you’ve changed ports in a module, update the module’s compose and restart that module.

---

## Version pinning

The file [`platform.lock.yaml`](./platform.lock.yaml) lists the **module repos and refs** to check out. Use tags in client environments (e.g., `v0.1.0`). For internal dev, `main` is acceptable.

---

## K8s (optional)

This repo includes a sample **Argo CD app-of-apps** manifest under `k8s/argo/` that expects Helm charts published for each module (OCI at `ghcr.io/genioCE/charts`). Treat it as a starting point—update `targetRevision` and values to your environment.

---

## Layout

```
g-oss-platform/
  platform.lock.yaml         # pin module refs
  env/.env.core.example      # one .env to reuse in local POC
  scripts/
    bootstrap.sh             # clone + checkout modules
    run_compose.sh           # helper to run docker compose in a module dir
  k8s/argo/
    app-of-apps.yaml         # example for Argo CD (Helm-based)
  Makefile                   # orchestration commands
  modules/                   # populated by bootstrap (git clones)
```

---

## Support

Questions or issues: open a GitHub issue or email **brian@hewesguyen.com**.
