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
setopt prompt_subst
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
source <(fzf --zsh)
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
alias la="ls -lha --group-directories-first"
alias ll="ls -lh --group-directories-first"
alias ls="ls -1F --group-directories-first"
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
# }}}

# functions{{{
# prompt helpers, see prompt section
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
# }}}

# prompt{{{
# mimics the default spaceship prompt, without colors or icons:
#   [user at host in ]dir[ on branch [status]][ took 3s]
#   >
autoload -Uz add-zsh-hook
add-zsh-hook preexec __prompt_preexec
add-zsh-hook precmd __prompt_precmd

PROMPT='
%F{#999}${__prompt_line}
%# %f'
# }}}

# host-specific{{{
# kept last: these override the defaults above, and may exec startx or tmux

# wb{{{
if [[ $HOST == WB-102492 ]]; then

    export EDITOR=/usr/bin/vim
    export OPENROUTER_API_KEY=$(< ~/.secrets-wb/openrouter-api-key)
    export RCLONE_CONFIG=~/.config/rclone/rclone.conf
    # use local time, doesn't recognize 'Americal/Los_Angeles'
    export TZ='PST8PDT'

    alias ssh='/usr/bin/ssh -F ~/.ssh/config'
    alias scp='/usr/bin/scp -F ~/.ssh/config'

    # path
    sumatra="$HOME/AppData/Local/SumatraPDF"
    r="$HOME/.local/bin/R.exe"
    scoop="$HOME/scoop/shims"
    secrets="$HOME/.secrets-wb/bin"
    PATH="$PATH:$sumatra:$r:$scoop:$secrets"

    # shh
    # if [[ -z "$SSH_AGENT_PID" ]]; then
    #   eval $(ssh-agent -s)
    #   ssh-add ~/.ssh/id_ed25519
    # fi &> /dev/null

    # zoxide
    eval "$(zoxide init zsh)"
    alias cd='z'
    # Workaround for zoxide 0.10.0 MSYS2 cygpath bug (missing command substitution)
    __zoxide_pwd() {
        \command cygpath -w "$(\builtin pwd -L)"
    }

    # autohotkey
    start ~/.script.ahk

    # update and start tmux
    if [[ -z $TMUX ]]; then
        tmux
    fi
fi # }}}

# server{{{
if [[ $HOST == server ]]; then

    export EDITOR=/usr/local/bin/vim

    alias la="ls -lha"
    alias ll="ls -lh"
    alias ls="ls -1F"

fi # }}}

# desktop{{{
if [[ $HOST == desktop ]]; then

    export BROWSER=/usr/bin/firefox
    export EDITOR=/usr/bin/vim
    [[ -d ~/.secrets ]] && export OPENROUTER_API_KEY=$(< ~/.secrets/openrouter-api-key)
    [[ -d ~/.secrets ]] && export BRAVE_API_KEY=$(< ~/.secrets/brave-api-key)

    [[ -d ~/.secrets ]] && export PATH="$PATH:$HOME/.secrets/bin"

    alias mv='mv --no-clobber --verbose'

    # zoxide
    eval "$(zoxide init zsh)"
    alias cd='z'

    # startx needs HOST
    export HOST

    [[ -z "$DISPLAY" ]] && [[ $(id -u) != 0 ]] && [[ "$XDG_VTNR" -eq 1 ]] && exec startx

fi # }}}
# }}}

# notes{{{
#
# magic abbreviation
# https://web.archive.org/web/20180329223229/http://zshwiki.org:80/home/examples/zleiab}}}
