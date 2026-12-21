#!/usr/bin/env bash
set -euo pipefail

# Vars
dir_root="$(git rev-parse --show-toplevel)"
dir_hosts="${dir_root}/src/hosts"

# Args
hostname="${1:?usage: $0 <hostname> [user] [ip]}"
user="${2:-root}"
ip="${3:-$hostname}"

# Dependent Vars
hwcfg="${dir_hosts}/${hostname}/hardware-configuration.nix"

validateInputs() {
    # Validate inputs
    # - Checks if not root user
    # - Confirms run with given inputs

    if [[ "$user" != "root" ]]; then
        read -rp "You're using a non-root user. The user must have 'NOPASSWD' sudo or the install will fail partway through. Continue? [y/N] " ans
        [[ $ans == [yY] ]] || return 1
    fi

    # Confirmation
    read -rp "This will WIPE ${user}@${ip} and install '${hostname}'. Continue? [y/N] " ans
    [[ $ans == [yY] ]] || return 1
}

cleanupHwCfg() {
    [[ $created == 1 && ! -s $hwcfg ]] || return 0
    git rm -q --cached "$hwcfg"
    rm -f "$hwcfg"
    rmdir "$(dirname "$hwcfg")" 2>/dev/null || true
}

initHwCfg() {
    # Create hardware config if doesn't exist
    # - Cleans up on failure

    mkdir -p "$(dirname "$hwcfg")"
    created=0
    [[ -e $hwcfg ]] || { touch "$hwcfg"; created=1; }
    git add "$hwcfg"
    # Remove initialized hardware config if install fails
    trap cleanupHwCfg EXIT
}

installNixOS() {
    # Installs NixOS from flake
    nix run github:nix-community/nixos-anywhere -- \
      --generate-hardware-config nixos-generate-config "$hwcfg" \
      --flake ".#${hostname}" \
      --target-host "${user}@${ip}"
}

main() {
    validateInputs
    cd "$dir_root"
    initHwCfg
    installNixOS
}

main "$@"
