# Project roots shared by the tmux session scripts.
# Format: "path:depth"

project_dirs=(
  "$HOME/git/cymo:2"
  "$HOME/git/cymo/kannika:3"
  "$HOME/git/cymo/kp:3"
  "$HOME/git/cruxy:2"
  "$HOME/git/other:2"
  "$HOME/git/tomverelst:2"
  "$HOME/git/kannika:2"
)

list_worktrees() {
  {
    for entry in "${project_dirs[@]}"; do
      local dir="${entry%%:*}"
      local depth="${entry##*:}"
      if [[ -d "$dir" ]]; then
        fd '^\.git$' "$dir" -HI --min-depth 1 --max-depth "$depth" -x dirname {} 2>/dev/null &
      fi
    done
    wait
  } | sort -u
}
