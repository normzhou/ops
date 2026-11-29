#!/usr/bin/env bash
# Fail-closed placeholder until S6 supplies the target CI/status gate.
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

TARGET="${1:?target is required}"
REF="${2:?full SHA is required}"
require_sha "$REF"
die "target CI gate is not implemented yet (S6); refusing $TARGET@$REF"
