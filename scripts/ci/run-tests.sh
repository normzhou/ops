#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

log "checking target checkout for $TARGET@$REF"
verify_target_checkout
log "target checkout verified; full target CI gate is owned by S6"
