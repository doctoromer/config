# Over SSH, report the working directory as the terminal title ("cool:<dir>").
# tmux keeps it as the pane title, so a split from a remote pane can open
# the same host in the same directory.
if [[ -n $SSH_CONNECTION ]]; then
    autoload -Uz add-zsh-hook
    _cool_report_cwd() { printf '\e]2;cool:%s\a' "$PWD" }
    add-zsh-hook precmd _cool_report_cwd
fi
