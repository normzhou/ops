#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

log "dry-run task=${TASK:?} target=${TARGET:?} ref=${REF:?}"
if [[ -z "${ARGS_JSON:-}" ]]; then
  ARGS_JSON="{}"
fi
log "args_json=$ARGS_JSON"
log "no deploy or secret access performed"
