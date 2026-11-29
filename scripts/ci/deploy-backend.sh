#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_env TARGET_DIR REF TARGET
verify_target_checkout
"$OPS_ROOT/scripts/ci/require-target-ci.sh" "$TARGET" "$REF"

backend_dir="$TARGET_DIR/$(target_field "$TARGET" backend.directory)"
backend_config="$(target_field "$TARGET" backend.config)"
[[ -d "$backend_dir" ]] || die "backend directory is missing: $backend_dir"

require_env HOST_IP SSH_KEY_CONTENT TWS_USERID TWS_PASSWORD TWS_TOTP_SECRET IBKR_PAPER_ACCOUNT
setup_ssh_key
write_kamal_secrets "$backend_dir"

export VERSION="$REF"
export YOLO_HOST_IP="$HOST_IP"

cd "$backend_dir"
log "deploying backend $TARGET@$REF"
bundle exec kamal deploy -c "$backend_config"
