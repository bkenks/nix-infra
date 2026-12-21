#!/usr/bin/env bash
set -euo pipefail

# SSH_KEY="/Users/briankenkel/.ssh/pub.d/infra.pub"
# SSH_CONFIG="ssh -i $SSH_KEY"

# USER="rootish"
HOST="000-0jw"
# ADDR="$USER@$HOST"
ADDR="$HOST"

nix run nixpkgs#nixos-rebuild -- switch \
    --flake '.#000-0jw' \
    --target-host "$ADDR" \
    --build-host "$ADDR" \
    --sudo
