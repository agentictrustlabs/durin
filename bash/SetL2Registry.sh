#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Load env if present
if [ -f "$ROOT_DIR/.env" ]; then
  # shellcheck source=/dev/null
  source "$ROOT_DIR/.env"
fi

# Defaults per request:
# - name: agnt.eth
# - targetChainId: Linea Sepolia (59141)
NAME="${1:-agnt.eth}"
TARGET_CHAIN_ID="${2:-59141}"
TARGET_REGISTRY_ADDRESS="${3:-${L2_REGISTRY_ADDRESS:-}}"

RESOLVER_ADDRESS="${L1_RESOLVER_ADDRESS:-0x8A968aB9eb8C084FBC44c531058Fc9ef945c3D61}"
L1_RPC_URL="${L1_RPC_URL:-https://ethereum-sepolia-rpc.publicnode.com}"

if [ -z "$TARGET_REGISTRY_ADDRESS" ]; then
  echo "Error: missing target L2 registry address."
  echo "Usage: bash ./bash/SetL2Registry.sh [name] [targetChainId] <targetRegistryAddress>"
  echo "  Example: bash ./bash/SetL2Registry.sh agnt.eth 59141 0xYourL2Registry"
  exit 1
fi

NODE="$(cast namehash "$NAME")"

echo "Resolver: $RESOLVER_ADDRESS"
echo "Name:     $NAME"
echo "Node:     $NODE"
echo "L2 chain: $TARGET_CHAIN_ID"
echo "L2 reg:   $TARGET_REGISTRY_ADDRESS"

SEND_ARGS=(
  "$RESOLVER_ADDRESS"
  "setL2Registry(bytes32,uint64,address)"
  "$NODE"
  "$TARGET_CHAIN_ID"
  "$TARGET_REGISTRY_ADDRESS"
  --rpc-url "$L1_RPC_URL"
)

if [ -n "${PRIVATE_KEY:-}" ]; then
  cast send "${SEND_ARGS[@]}" --private-key "$PRIVATE_KEY"
else
  cast send "${SEND_ARGS[@]}" --interactive
fi

