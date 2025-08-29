#!/usr/bin/env bash
# Helper: run docker compose up/down inside a module directory
set -euo pipefail
if [ $# -lt 2 ]; then
  echo "Usage: $0 <module> <up|down> [args...]"
  exit 1
fi

MOD="$1"
CMD="$2"
shift 2

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MOD_DIR="$BASE_DIR/modules/$MOD"

if [ ! -f "$MOD_DIR/docker-compose.yml" ]; then
  echo "No docker-compose.yml in $MOD_DIR"
  exit 1
fi

pushd "$MOD_DIR" >/dev/null
if [ "$CMD" = "up" ]; then
  docker compose up -d "$@"
elif [ "$CMD" = "down" ]; then
  docker compose down -v "$@"
else
  echo "Unknown command: $CMD"
  exit 1
fi
popd >/dev/null
