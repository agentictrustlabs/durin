#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# shellcheck source=/dev/null
source "$ROOT_DIR/.env"

forge build --force

forge script "scripts/DeployL1Resolver.s.sol:DeployL1Resolver" \
    --slow \
    --multi \
    --broadcast \
    --interactives 1 \
    -vvvv
