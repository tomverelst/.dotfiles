#!/usr/bin/env bash
# Close the Herdr workspace mirroring a destroyed tmux session.
# Usage: herdr-unmirror.sh <session-name>

[[ ${TMUX_HERDR:-0} == 1 ]] || exit 0

name=$1
[[ -z $name || $name == herdr ]] && exit 0

# If the herdr server isn't up there's nothing to clean.
herdr workspace list >/dev/null 2>&1 || exit 0

id=$(herdr workspace list | jq -r --arg l "$name" \
    '.result.workspaces[] | select(.label == $l) | .workspace_id')
[[ -z $id ]] && exit 0

herdr workspace close "$id" >/dev/null 2>&1
