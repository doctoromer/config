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

# The ssh command this pane runs: the one the zsh wrapper recorded, or else
# rebuilt from the live ssh process (covers sessions opened before the wrapper).
ssh_command() {
    recorded=$(tmux show -pqv -t "$pane" @ssh_cmd)
    if [ -n "$recorded" ]; then
        printf '%s\n' "$recorded"
        return
    fi
    pane_pid=$(tmux display -p -t "$pane" '#{pane_pid}')
    for pid in "$pane_pid" $(pgrep -P "$pane_pid" 2>/dev/null); do
        [ -r "/proc/$pid/cmdline" ] || continue
        if [ "$(cat "/proc/$pid/comm" 2>/dev/null)" = ssh ]; then
            # cmdline is NUL-separated; re-quote each argument for sh.
            line=ssh
            first=1
            while IFS= read -r arg; do
                if [ "$first" = 1 ]; then
                    first=0
                    continue
                fi
                line="$line $(sq "$arg")"
            done <<EOT
$(tr '\0' '\n' < "/proc/$pid/cmdline")
EOT
            printf '%s\n' "$line"
            return
        fi
    done
}

ssh_cmd=$(ssh_command || true)
if [ -z "$ssh_cmd" ]; then
    cwd=$(tmux display -p -t "$pane" '#{pane_current_path}')
    exec tmux split-window "$dir" -t "$pane" -c "$cwd"
fi

# The remote shell reports its directory as "cool:<dir>" in the pane title.
remote_dir=$(tmux display -p -t "$pane" '#{pane_title}' | sed -n 's/^cool://p')
if [ -z "$remote_dir" ]; then
    tmux display-message "remote directory unknown; the new pane opens the home directory"
    exec tmux split-window "$dir" -t "$pane" "$ssh_cmd"
fi

remote="cd $(sq "$remote_dir") && exec \$SHELL -l"
exec tmux split-window "$dir" -t "$pane" "$ssh_cmd -t $(sq "$remote")"
