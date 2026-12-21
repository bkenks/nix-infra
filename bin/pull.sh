#!/usr/bin/env bash

SSH_CONFIG="ssh -i /Users/briankenkel/.ssh/pub.d/infra.pub"
SRC="rootish@192.168.30.26:/etc/nixos/"
DEST="./sync/"

rsync -avhP \
-e "$SSH_CONFIG" \
"$SRC" "$DEST"
