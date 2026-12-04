#!/usr/bin/env bash
# Fuzzy-find a project directory and create/switch to a tmux session for it.

source ~/.config/tmux/scripts/project-dirs.sh

start_ns=$(date +%s%N)

results=$(list_worktrees)

end_ns=$(date +%s%N)
elapsed_ms=$(( (end_ns - start_ns) / 1000000 ))
count=$(echo "$results" | grep -c .)

selected=$(echo "$results" | fzf --reverse --prompt="project> " --header="found $count projects in ${elapsed_ms}ms")

if [[ -z $selected ]]; then
    exit 0
fi

name=$(basename "$selected" | tr . _)
# Generic repo names like "main" collide across projects (e.g. kp/0.18/main
# vs kp/0.19/main), so include more of the path to keep sessions distinct.
if [[ $name == main || $name == master ]]; then
    name=$(echo "$selected" | rev | cut -d/ -f1-3 | rev | tr ./ __)
fi

if ! tmux has-session -t="$name" 2>/dev/null; then
    tmux new-session -ds "$name" -c "$selected"
fi

# Mirror the session into Herdr so it shows up in the Herdr window too.
~/.config/tmux/scripts/herdr-mirror.sh "$name" "$selected"

tmux switch-client -t "$name"
