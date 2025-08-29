#!/usr/bin/env bash
# Clone all module repos at versions pinned in platform.lock.yaml
set -euo pipefail

LOCK_FILE="platform.lock.yaml"
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODULES_DIR="$BASE_DIR/modules"

command -v yq >/dev/null 2>&1 || { echo "Please install 'yq' (https://github.com/mikefarah/yq)"; exit 1; }

mkdir -p "$MODULES_DIR"

echo "Reading $LOCK_FILE ..."
mapfile -t NAMES < <(yq '.modules | keys | .[]' "$BASE_DIR/$LOCK_FILE")

for name in "${NAMES[@]}"; do
  repo=$(yq -r ".modules[\"$name\"].repo" "$BASE_DIR/$LOCK_FILE")
  ref=$(yq -r ".modules[\"$name\"].ref" "$BASE_DIR/$LOCK_FILE")
  dest="$MODULES_DIR/$name"

  if [ -d "$dest/.git" ]; then
    echo "Updating $name ..."
    git -C "$dest" fetch --all --tags --prune
    git -C "$dest" checkout "$ref" || git -C "$dest" checkout "origin/$ref"
    git -C "$dest" pull || true
  else
    echo "Cloning $name from $repo ..."
    git clone "$repo" "$dest"
    git -C "$dest" checkout "$ref" || true
  fi
done

echo "Done. Modules cloned under $MODULES_DIR"
