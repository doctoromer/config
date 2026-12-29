# Over SSH, report the working directory as the terminal title ("cool:<dir>").
# tmux keeps it as the pane title, so a split from a remote pane can open
# the same host in the same directory.
if [[ -n $SSH_CONNECTION ]]; then
    autoload -Uz add-zsh-hook
    _cool_report_cwd() { printf '\e]2;cool:%s\a' "$PWD" }
    add-zsh-hook precmd _cool_report_cwd
fi

# While an SSH session runs in a tmux pane, keep its command on the pane, so
# splitting that pane can open the same host again (see misc/tmux-split-remote.sh).
ssh() {
    if [[ -z $TMUX ]]; then
        command ssh "$@"
        return
    fi
    tmux set-option -p @ssh_cmd "ssh ${(j: :)${(q)@}}"
    command ssh "$@"
    local rc=$?
    tmux set-option -p -u @ssh_cmd
    return $rc
}
