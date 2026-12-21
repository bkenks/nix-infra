#!/usr/bin/env bash

set -euo pipefail

SSH_KEY="/Users/briankenkel/.ssh/pub.d/infra.pub"
SSH_CONFIG="ssh -i $SSH_KEY"

USER="rootish"
HOST="192.168.30.26"
ADDR="$USER@$HOST"


SRC="./sync/"
DEST="/etc/nixos/"


DEST_ADDR="$ADDR:$DEST"
rsync -av \
--delete \
--rsync-path="sudo rsync" \
-e "$SSH_CONFIG" \
"$SRC" "$DEST_ADDR"


ssh -t "$ADDR" sudo nixos-rebuild switch
