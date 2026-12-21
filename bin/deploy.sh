#!/usr/bin/env bash
set -euo pipefail

nix run nixpkgs#nixos-rebuild -- switch --flake '.#000-0jw' \
  --target-host rootish@<ip> --build-host rootish@<ip> --sudo
