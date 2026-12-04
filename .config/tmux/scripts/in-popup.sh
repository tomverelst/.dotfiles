#!/usr/bin/env bash
# Run a command in the popup it was started in, tinting the pane the popup
# was opened from while it runs.
# The popup is opened by tmux itself (see POPUP in tmux.conf), so it is up
# before any process starts and keys typed early wait for the command.
# Usage: in-popup.sh <pane-id> <command> [argument ...]
# Set highlight_style to '' to drop the tint.

highlight_style='bg=#45475a'

pane=$1
shift

if [[ -n $pane && -n $highlight_style ]]; then
  trap 'tmux set-option -pu -t "$pane" window-active-style \; set-option -pu -t "$pane" window-style 2>/dev/null' EXIT
  tmux set-option -p -t "$pane" window-active-style "$highlight_style" \; set-option -p -t "$pane" window-style "$highlight_style"
fi

"$@"
