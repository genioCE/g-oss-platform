SHELL := /bin/bash

.PHONY: bootstrap up-core up-cdc up-batch up-gov up-obs up-bi up-search up-security up-mft up-stream up-poc down-all seed-cdc

bootstrap:
	@./scripts/bootstrap.sh

up-core:
	@./scripts/run_compose.sh g-oss-core up

up-cdc:
	@./scripts/run_compose.sh g-oss-cdc up

up-batch:
	@./scripts/run_compose.sh g-oss-batch up

up-gov:
	@./scripts/run_compose.sh g-oss-governance up

up-obs:
	@./scripts/run_compose.sh g-oss-observability up

up-bi:
	@./scripts/run_compose.sh g-oss-bi up

up-search:
	@./scripts/run_compose.sh g-oss-search up

up-security:
	@./scripts/run_compose.sh g-oss-security up

up-mft:
	@./scripts/run_compose.sh g-oss-mft up

up-stream:
	@./scripts/run_compose.sh g-oss-stream up

# Common POC combination: Core + CDC + Batch (+ Governance)
up-poc: up-core up-cdc up-batch up-gov
	@echo "POC stack started."

down-all:
	-@./scripts/run_compose.sh g-oss-stream down || true
	-@./scripts/run_compose.sh g-oss-mft down || true
	-@./scripts/run_compose.sh g-oss-security down || true
	-@./scripts/run_compose.sh g-oss-search down || true
	-@./scripts/run_compose.sh g-oss-bi down || true
	-@./scripts/run_compose.sh g-oss-observability down || true
	-@./scripts/run_compose.sh g-oss-governance down || true
	-@./scripts/run_compose.sh g-oss-batch down || true
	-@./scripts/run_compose.sh g-oss-cdc down || true
	-@./scripts/run_compose.sh g-oss-core down || true
	@echo "All modules stopped and volumes removed."

seed-cdc:
	# install Python deps if needed, then run the CDC seeder in the CDC module
	@python3 -m venv .venv || true
	@source .venv/bin/activate && pip install -q psycopg2-binary
	@python - <<'PY'\
import subprocess, os, sys\
base='modules/g-oss-cdc/scripts/load_sample_data.py'\
if not os.path.exists(base):\
    print('Seeder not found at', base)\
    sys.exit(1)\
print('Launching CDC seeder... (Ctrl+C to stop)')\
subprocess.call(['python', base])\
PY
