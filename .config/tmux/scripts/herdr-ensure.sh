#!/usr/bin/env bash
# Ensure a Herdr TUI window is open: if no herdr client is running, spawn a
# dedicated Alacritty window running herdr directly (no tmux underneath).
# -g keeps the new window from stealing focus.

[[ ${TMUX_HERDR:-0} == 1 ]] || exit 0

if ! ps ax -o command | grep -Eq '(^|/)herdr$'; then
    open -gna Alacritty --args -T herdr -q -e /opt/homebrew/bin/herdr
fi
