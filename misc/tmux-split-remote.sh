#!/bin/sh
# Split a tmux pane. Over SSH, the new pane connects to the same host in the
# same directory; otherwise it opens a local shell in the pane's directory.
# Usage: tmux-split-remote.sh -h|-v PANE_ID
set -eu

dir=$1
pane=$2

# Single-quote a string for sh, escaping embedded quotes.
sq() {
    printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"
}

ssh_cmd=$(tmux show -pqv -t "$pane" @ssh_cmd)
if [ -z "$ssh_cmd" ]; then
    cwd=$(tmux display -p -t "$pane" '#{pane_current_path}')
    exec tmux split-window "$dir" -t "$pane" -c "$cwd"
fi

# The remote shell reports its directory as "cool:<dir>" in the pane title.
remote_dir=$(tmux display -p -t "$pane" '#{pane_title}' | sed -n 's/^cool://p')
if [ -z "$remote_dir" ]; then
    exec tmux split-window "$dir" -t "$pane" "$ssh_cmd"
fi

remote="cd $(sq "$remote_dir") && exec \$SHELL -l"
exec tmux split-window "$dir" -t "$pane" "$ssh_cmd -t $(sq "$remote")"
