#!/usr/bin/env bash
# Pick a worktree to open, or a repo group to start a new komrade session in.

if [[ $1 == --preview ]]; then
  kind=$2
  path=$3
  name=$(tmux list-sessions -F $'#{session_path}\t#{session_name}' | awk -F'\t' -v p="$path" '$1 == p { print $2; exit }')
  if [[ $kind == tree && -n $name ]]; then
    tmux capture-pane -t "$name" -p
  elif [[ $kind == tree ]]; then
    git -C "$path" log --oneline -8
    echo
    git -C "$path" status --short | head -20
  else
    ls "$path"
  fi
  exit 0
fi

source ~/.config/tmux/scripts/project-dirs.sh

current_path=$(tmux display -p '#{pane_current_path}')

declare -A live_name
while IFS=$'\t' read -r path name; do
  live_name[$path]=$name
done < <(tmux list-sessions -F $'#{session_path}\t#{session_name}')

mapfile -t worktrees < <(list_worktrees)

declare -A members
declare -A worktree_groups
current_group=""
for wt in "${worktrees[@]}"; do
  if [[ -d $wt/.bare ]]; then
    continue
  fi
  members[${wt%/*}]+="$wt"$'\n'
  if [[ -f $wt/.git ]]; then
    worktree_groups[${wt%/*}]=1
  fi
  if [[ $current_path == "$wt" || $current_path == "$wt"/* ]]; then
    current_group=${wt%/*}
  fi
done

groups=$(printf '%s\n' "${!members[@]}" | sort)
if [[ -n $current_group ]]; then
  groups=$(
    echo "$current_group"
    grep -vxF "$current_group" <<<"$groups"
  )
fi

rows=()
while read -r group; do
  [[ -z $group ]] && continue
  rel=${group#"$HOME"/git/}
  if [[ -n ${worktree_groups[$group]} ]]; then
    rows+=("$(printf 'group\t%s\t%-48s + new session here' "$group" "$rel")")
  fi
  while read -r wt; do
    [[ -z $wt ]] && continue
    marker=""
    if [[ -n ${live_name[$wt]} ]]; then
      marker="● live"
    fi
    rows+=("$(printf 'tree\t%s\t%-48s %s' "$wt" "$rel ▸ ${wt##*/}" "$marker")")
  done < <(sort <<<"${members[$group]}")
done <<<"$groups"

normal_header="j/k move   i new session here   / search   enter open   q quit"
search_header="type to filter   enter open   esc back"
normal_keys="j,k,g,G,i,q,/"

selection=$(printf '%s\n' "${rows[@]}" | fzf --reverse --disabled \
  --delimiter=$'\t' --with-nth=3 \
  --prompt="  " \
  --header="$normal_header" \
  --bind "j:down,k:up,g:first,G:last,q:abort" \
  --bind "i:print(i)+accept" \
  --bind "/:enable-search+change-prompt(/)+change-header($search_header)+unbind($normal_keys)" \
  --bind "esc:disable-search+clear-query+change-prompt(  )+change-header($normal_header)+rebind($normal_keys)" \
  --bind "enter:accept" \
  --preview="$0 --preview {1} {2}" --preview-window=right:60%)

mapfile -t out <<<"$selection"
key=""
row=${out[0]}
if [[ ${out[0]} == i ]]; then
  key=i
  row=${out[1]}
fi
if [[ -z $row ]]; then
  exit 0
fi
IFS=$'\t' read -r kind path _ <<<"$row"

create_session() {
  local group=$1
  local from=$2
  local description
  description=$(fzf --reverse --print-query --prompt="describe> " --header="new session in ${group#"$HOME"/git/}" </dev/null)
  if [[ $? -eq 130 || -z $description ]]; then
    exit 0
  fi
  local out
  if ! out=$(cd "$from" && komrade session start --switch "$description" 2>&1); then
    tmux display-message "komrade session start failed: $(tail -1 <<<"$out")"
    exit 1
  fi
  IFS=$'\t' read -r name path < <(tmux display -p $'#{session_name}\t#{session_path}')
  ~/.config/tmux/scripts/herdr-mirror.sh "$name" "$path"
}

open_worktree() {
  local path=$1
  local name=${live_name[$path]}
  if [[ -n $name ]]; then
    tmux switch-client -t "$name"
    exit 0
  fi
  local id
  id=$(komrade session list -o json --skip-checks | jq -r --arg p "$path" '.[] | select(.path == $p) | .id' | head -1)
  if [[ -n $id ]] && komrade session open "$id" >/dev/null 2>&1; then
    exit 0
  fi
  name=$(tr . _ <<<"${path##*/}")
  if [[ $name == main || $name == master ]]; then
    name=$(rev <<<"$path" | cut -d/ -f1-3 | rev | tr ./ __)
  fi
  if ! tmux has-session -t="$name" 2>/dev/null; then
    tmux new-session -ds "$name" -c "$path"
  fi
  ~/.config/tmux/scripts/herdr-mirror.sh "$name" "$path"
  tmux switch-client -t "$name"
}

if [[ $key == i || $kind == group ]]; then
  if [[ $kind == group ]]; then
    group=$path
    if [[ -d $group/main ]]; then
      from=$group/main
    else
      from=$(sed -n 1p <<<"${members[$group]}")
    fi
  else
    group=${path%/*}
    from=$path
  fi
  create_session "$group" "$from"
else
  open_worktree "$path"
fi
