#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

require_env TARGET_DIR REF TARGET
verify_target_checkout
"$OPS_ROOT/scripts/ci/require-target-ci.sh" "$TARGET" "$REF"

worker_dir="$TARGET_DIR/$(target_field "$TARGET" worker.directory)"
[[ -d "$worker_dir" ]] || die "worker directory is missing: $worker_dir"

require_env CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID
cd "$worker_dir"
log "deploying worker $TARGET@$REF"
npm ci --no-audit --no-fund
npx --no-install wrangler deploy
