#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

TASK="${TASK:?TASK is required}"
TARGET="${TARGET:?TARGET is required}"
REF="${REF:?REF is required}"
if [[ -z "${ARGS_JSON:-}" ]]; then
  ARGS_JSON="{}"
fi

case "$TASK" in
  dry-run|run-tests|deploy-backend|deploy-worker) ;;
  *) die "unsupported task: $TASK" ;;
esac

require_sha "$REF"

python3 - "$OPS_ROOT/config/targets.json" "$TARGET" "$ARGS_JSON" <<'PY'
import json
import sys

path, target, raw = sys.argv[1], sys.argv[2], sys.argv[3]
with open(path, encoding="utf-8") as fh:
    data = json.load(fh)
if target not in data:
    raise SystemExit(f"unsupported target: {target}")
try:
    args = json.loads(raw)
except json.JSONDecodeError as exc:
    raise SystemExit(f"args_json is not valid JSON: {exc}") from exc
if not isinstance(args, dict):
    raise SystemExit("args_json must be a JSON object")
for key in args:
    if not isinstance(key, str):
        raise SystemExit("args_json keys must be strings")
PY

log "validated task=$TASK target=$TARGET ref=$REF"
