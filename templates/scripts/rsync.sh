#!/usr/bin/env bash

SSH_CONFIG="ssh -i /Users/briankenkel/.ssh/pub.d/infra.pub"
HOST="rootish@192.168.30.26"

# Suffix path with "/" to specify contents of dir
SRC=""


# Suffix path with "/" to specify inside a dir
DEST=""

rsync -avhP \
-e "$SSH_CONFIG" \
"$HOST:$SRC" "$DEST"
