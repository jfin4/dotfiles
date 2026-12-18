# environment{{{
# path
[ -z "$initial_path" ] && initial_path="$PATH"
export initial_path PATH

scripts="$HOME/scripts"
local_bin="$HOME/.local/bin"
PATH="$scripts:$local_bin:$initial_path"

# man
export MANWIDTH=80
export MANPAGER="vim +MANPAGER --not-a-term -"

# date
date=$(date +'%Y-%m-%d')
# }}}

# options{{{
setopt extended_glob
# }}}

# history{{{
setopt hist_ignore_all_dups
setopt share_history
HISTFILE=~/.histfile
HISTSIZE=10000
SAVEHIST=10000
# }}}

# completion{{{
autoload -Uz compinit
compinit
zstyle ':completion:*' matcher-list 'm:{[:lower:]}={[:upper:]} r:|[._-]=** r:|=*'
# default compdef for start is for ubuntu's pre-systemd init `upstart`
compdef _files start
# }}}

# keybindings{{{
bindkey -e

# home, end, delete, shift-tab
bindkey  "^[[H"   beginning-of-line
bindkey  "^[[F"   end-of-line
bindkey  "^[[3~"  delete-char
bindkey '^[[Z' reverse-menu-complete

# fzf key bindings and fuzzy completion
# order matters: fzf-tab must load after `fzf --zsh` so it takes over tab
(( $+commands[fzf] )) && source <(fzf --zsh)
fzf_tab_plug=~/software/fzf-tab/fzf-tab.plugin.zsh
[[ -f $fzf_tab_plug ]] && source $fzf_tab_plug
# }}}

# aliases{{{
alias -g COPY='> /dev/clipboard'
alias -g QUIET='> /dev/null 2>&1 & disown'
alias rg='rg --colors=path:none --colors=line:none'
alias ZZZ='sudo pacman -Syu --noconfirm; sudo shutdown now'
alias aw='toggle-alt-win'
alias calaters='start ~/software/calaters.jnlp'
alias cp='cp -r'
alias dot='git --git-dir=$HOME/.dotfiles.git --work-tree=$HOME'
# --group-directories-first is gnu only
ls_group=
ls --group-directories-first / >/dev/null 2>&1 && ls_group=' --group-directories-first'
alias la="ls -lha$ls_group"
alias ll="ls -lh$ls_group"
alias ls="ls -1F$ls_group"
alias lynx='/usr/bin/lynx -cfg ~/.lynx/lynx.cfg -lss ~/.lynx/lynx.lss'
alias mpv='mpv --profile=fast --hwdec=auto --sid=no --fullscreen'
alias mutt='cd ~/unsorted; /usr/bin/mutt; cd -'
alias rm='trash'
alias sig='get-signal-quality'
alias sod='\cd ~/software/dwm; makepkg -sfic; \cd -'
alias sot='tmux source-file ~/.tmux.conf'
alias soz='source ~/.zshrc'
alias todo='echo; Rscript ~/bin/get-todos.r'
alias zzz='sudo systemctl suspend'
alias pi='~/.pi/run'

# zoxide
if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
    alias cd='z'
fi
# }}}

# prompt{{{
setopt prompt_subst

# mimics the default spaceship prompt, without colors or icons:
#   [user at host in ]dir[ on branch [status]][ took 3s]
#   >
zmodload zsh/datetime

__prompt_fmt_time() {
    local t=$1 d h m s
    (( d = t / 86400, h = t / 3600 % 24, m = t / 60 % 60, s = t % 60 ))
    (( d > 0 )) && printf '%dd ' $d
    (( h > 0 )) && printf '%dh ' $h
    (( m > 0 )) && printf '%dm ' $m
    printf '%ds' $s
}

__prompt_git() {
    # sets __prompt_dir and __prompt_git_info
    local info root prefix out header branch l
    local untracked added modified renamed deleted stashed unmerged ab
    __prompt_dir='%3~'
    __prompt_git_info=
    info=$(git rev-parse --show-toplevel --show-prefix 2>/dev/null) || return
    root=${info%%$'\n'*}
    prefix=${${info#*$'\n'}%/}
    [[ $info == *$'\n'* ]] || prefix=
    # repo name plus path within it, like spaceship's dir_trunc_repo
    __prompt_dir=${root:t}${prefix:+/$prefix}
    __prompt_dir=${__prompt_dir//\%/%%}

    out=$(git status --porcelain -b 2>/dev/null) || return
    local -a lines=("${(@f)out}")
    header=${lines[1]#\#\# }
    if [[ $header == 'HEAD (no branch)' ]]; then
        branch=$(git rev-parse --short HEAD 2>/dev/null)
    elif [[ $header == (No commits yet|Initial commit)\ on\ * ]]; then
        branch=${header##* }
    else
        branch=${${header%%...*}%% *}
    fi

    for l in "${(@)lines[2,-1]}"; do
        [[ $l == \?\?\ * ]] && untracked='?'
        [[ $l == (A[\ MDAU]|M[\ MD]|UA)\ * ]] && added='+'
        [[ $l == [\ MARC]M\ * ]] && modified='!'
        [[ $l == R[\ MD]\ * ]] && renamed='>'
        [[ $l == ([MARCDU\ ]D|D[\ UM])\ * ]] && deleted='x'
        [[ $l == (U[UDA]|AA|DD|[DA]U)\ * ]] && unmerged='='
    done
    git rev-parse --verify --quiet refs/stash >/dev/null && stashed='$'
    if [[ $header == *'[ahead '*', behind '* ]]; then
        ab='<>'
    elif [[ $header == *'[ahead '* ]]; then
        ab='^'
    elif [[ $header == *'behind '* ]]; then
        ab='v'
    fi

    local st=$ab$unmerged$stashed$deleted$renamed$modified$added$untracked
    __prompt_git_info=" on ${branch//\%/%%}${st:+ [$st]}"
}

__prompt_preexec() { __prompt_start=$EPOCHSECONDS }

__prompt_precmd() {
    local elapsed user_host=
    __prompt_took=
    if [[ -n $__prompt_start ]]; then
        (( elapsed = EPOCHSECONDS - __prompt_start ))
        unset __prompt_start
        (( elapsed >= 2 )) && __prompt_took=" took $(__prompt_fmt_time $elapsed)"
    fi
    # user only when root, over ssh, or switched user; host only over ssh
    if [[ $UID == 0 || -n $SSH_CONNECTION || $USER != $LOGNAME ]]; then
        user_host='%n'
        [[ -n $SSH_CONNECTION ]] && user_host+=' at %m'
        user_host+=' in '
    fi
    __prompt_git
    __prompt_line="$user_host$__prompt_dir$__prompt_git_info$__prompt_took"
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec __prompt_preexec
add-zsh-hook precmd __prompt_precmd

PROMPT='
%F{#999}${__prompt_line}
%# %f'
# }}}

# host-specific{{{
# kept last: per-host overrides, and may exec startx or tmux
host_rc=~/.zsh/hosts/$HOST.zsh
[[ -f $host_rc ]] && source $host_rc
# }}}

# notes{{{
#
# magic abbreviation
# https://web.archive.org/web/20180329223229/http://zshwiki.org:80/home/examples/zleiab}}}
