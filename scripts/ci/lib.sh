#!/usr/bin/env bash
set -euo pipefail
umask 077

OPS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export OPS_ROOT

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

log() {
  printf '%s\n' "$*" >&2
}

require_env() {
  local name
  for name in "$@"; do
    if [[ -z "${!name:-}" ]]; then
      die "required environment variable is not set: $name"
    fi
  done
}

require_sha() {
  local ref="${1:-}"
  if [[ ! "$ref" =~ ^[0-9a-f]{40}$ ]]; then
    die "ref must be a full 40-character lowercase commit SHA"
  fi
}

target_field() {
  local target="$1"
  local path="$2"
  python3 - "$OPS_ROOT/config/targets.json" "$target" "$path" <<'PY'
import json
import sys

path, target, dotted = sys.argv[1], sys.argv[2], sys.argv[3]
with open(path, encoding="utf-8") as fh:
    data = json.load(fh)
cur = data[target]
for key in dotted.split("."):
    cur = cur[key]
print(cur)
PY
}

verify_target_checkout() {
  local target_dir="${TARGET_DIR:?TARGET_DIR is required}"
  local ref="${REF:?REF is required}"
  [[ -d "$target_dir/.git" ]] || die "target checkout is missing: $target_dir"
  local head
  head="$(git -C "$target_dir" rev-parse HEAD)"
  [[ "$head" == "$ref" ]] || die "target checkout HEAD $head does not match $ref"
}

setup_ssh_key() {
  require_env YOLO_SSH_KEY_CONTENT
  SSH_KEY_FILE="$(mktemp)"
  chmod 600 "$SSH_KEY_FILE"
  printf '%s\n' "$YOLO_SSH_KEY_CONTENT" > "$SSH_KEY_FILE"
  export YOLO_SSH_KEY="$SSH_KEY_FILE"
}

write_kamal_secrets() {
  local dir="${1:?kamal directory is required}"
  require_env TWS_USERID TWS_PASSWORD TWS_TOTP_SECRET IBKR_PAPER_ACCOUNT
  mkdir -p "$dir/.kamal"
  KAMAL_SECRETS_FILE="$dir/.kamal/secrets"
  {
    printf 'TWS_USERID=%s\n' "$TWS_USERID"
    printf 'TWS_PASSWORD=%s\n' "$TWS_PASSWORD"
    printf 'TWS_TOTP_SECRET=%s\n' "$TWS_TOTP_SECRET"
    printf 'IBKR_PAPER_ACCOUNT=%s\n' "$IBKR_PAPER_ACCOUNT"
  } > "$KAMAL_SECRETS_FILE"
  chmod 600 "$KAMAL_SECRETS_FILE"
}

cleanup() {
  if [[ -n "${SSH_KEY_FILE:-}" && -f "$SSH_KEY_FILE" ]]; then
    rm -f "$SSH_KEY_FILE"
  fi
  if [[ -n "${KAMAL_SECRETS_FILE:-}" && -f "$KAMAL_SECRETS_FILE" ]]; then
    rm -f "$KAMAL_SECRETS_FILE"
  fi
}
trap cleanup EXIT
