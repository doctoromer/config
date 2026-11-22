# Kyoshi: shameless rip-off of cypher and steeef themes from oh-my-zsh

export VIRTUAL_ENV_DISABLE_PROMPT=1

function virtualenv_info {
    [ $VIRTUAL_ENV ] && echo '('%F{blue}`basename $VIRTUAL_ENV`%f') '
}
setopt prompt_subst

autoload -U add-zsh-hook
autoload -U colors && colors

# use extended color palette if available
if [[ $terminfo[colors] -ge 256 ]]; then
    turquoise="%F{81}"
    orange="%F{166}"
    purple="%F{135}"
    hotpink="%F{161}"
    limegreen="%F{118}"
else
    turquoise="%F{cyan}"
    orange="%F{yellow}"
    purple="%F{magenta}"
    hotpink="%F{red}"
    limegreen="%F{green}"
fi

PR_RST="%f"

typeset -g KYOSHI_GIT=""
typeset -g KYOSHI_GIT_PWD=""

function kyoshi_git_render {
    KYOSHI_GIT=""
    [[ $VCS_STATUS_RESULT == ok-* ]] || return

    local ref=${VCS_STATUS_LOCAL_BRANCH:-${VCS_STATUS_TAG:-@${VCS_STATUS_COMMIT[1,8]}}}
    local markers=""
    (( VCS_STATUS_HAS_UNSTAGED )) && markers+="%F{yellow}*"
    (( VCS_STATUS_HAS_STAGED )) && markers+="%{$limegreen%}+"
    (( VCS_STATUS_HAS_UNTRACKED )) && markers+="%{$hotpink%}?"

    KYOSHI_GIT="(%{$turquoise%}${ref//\%/%%}${markers:+ $markers}${PR_RST})"
    [[ -n $VCS_STATUS_ACTION ]] &&
        KYOSHI_GIT+="(%{$limegreen%}${VCS_STATUS_ACTION//\%/%%}${PR_RST})"
    KYOSHI_GIT+=" "
}

function kyoshi_git_callback {
    # A slow query from a previous prompt must not overwrite the current one
    [[ $PWD == $KYOSHI_GIT_PWD ]] || return
    local previous=$KYOSHI_GIT
    kyoshi_git_render
    [[ $KYOSHI_GIT == $previous ]] && return
    zle && zle reset-prompt && zle -R
}

function kyoshi_precmd {
    # Keep the last known status while refreshing to avoid flicker
    if [[ $PWD != $KYOSHI_GIT_PWD ]]; then
        KYOSHI_GIT=""
        KYOSHI_GIT_PWD=$PWD
    fi
    (( $+functions[gitstatus_query] )) || return
    # Draw the prompt immediately and fill in git status when it is ready
    gitstatus_query -t 0 -c kyoshi_git_callback KYOSHI || return
    [[ $VCS_STATUS_RESULT == tout ]] || kyoshi_git_render
}
add-zsh-hook precmd kyoshi_precmd

(( $+functions[gitstatus_start] )) && gitstatus_stop KYOSHI && gitstatus_start KYOSHI

PROMPT=$'%{$purple%}%n${PR_RST} %{${fg_bold[red]}%}:: %{$limegreen%}%4~${PR_RST} $KYOSHI_GIT$(virtualenv_info)%{${fg[blue]}%}»%{${reset_color}%} '
