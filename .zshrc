# path -----------------------------------------------------------------

# zsh ties array `path` to string `PATH`; don't reuse `path` as a variable
# -U drops duplicates, (N-/) drops missing directories
typeset -U path

# work machine keeps its secrets separately
secrets=~/.secrets
[[ -d ~/.secrets-wb ]] && secrets=~/.secrets-wb

path=(
    ~/scripts(N-/)
    ~/.local/bin(N-/)
    ~/.cargo/bin(N-/)
    $path
    ~/AppData/Local/SumatraPDF(N-/)
    ~/scoop/shims(N-/)
    $secrets/bin(N-/)
)
# arrays can't be exported
export PATH

# environment ----------------------------------------------------------

export EDITOR=vim
# $+commands[x] is 1 if x is on PATH, else 0; (( )) is true if nonzero
(( $+commands[firefox] )) && export BROWSER=$commands[firefox]

# man
# OSTYPE is set by zsh itself, fixed when zsh was compiled
export MANWIDTH=80
case $OSTYPE in
    openbsd*) export MANPAGER="vim +MANPAGER --not-a-term" ;;
    *)        export MANPAGER="vim +MANPAGER --not-a-term -" ;;
esac

# windows rclone looks elsewhere by default
[[ -f ~/.config/rclone/rclone.conf ]] &&
    export RCLONE_CONFIG=~/.config/rclone/rclone.conf

# windows: use local time, doesn't recognize 'America/Los_Angeles'
# affects anything started from this shell, e.g. ls, git commits, R Sys.time()
[[ $OSTYPE == (msys|cygwin)* ]] && export TZ='PST8PDT'

# for use on the command line, set after TZ
date=$(date +'%Y-%m-%d')

# options and history --------------------------------------------------

setopt extended_glob

setopt hist_ignore_all_dups
setopt share_history
HISTFILE=~/.histfile
HISTSIZE=10000
SAVEHIST=10000

# key bindings ---------------------------------------------------------

# before fzf, which adds its own
bindkey -e
bindkey '^[[H'  beginning-of-line
bindkey '^[[F'  end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[Z'  reverse-menu-complete

# completion -----------------------------------------------------------

autoload -Uz compinit
compinit
# lowercase also matches uppercase, and parts match around . _ -
# e.g. f.b completes to Foo.bar
zstyle ':completion:*' matcher-list 'm:{[:lower:]}={[:upper:]} r:|[._-]=** r:|=*'

# fzf and zoxide -------------------------------------------------------

# https://github.com/junegunn/fzf
# after compinit
if (( $+commands[fzf] )); then
    source <(fzf --zsh)
    # https://github.com/Aloxaf/fzf-tab
    # after fzf, takes over tab
    fzf_tab_plug=~/software/fzf-tab/fzf-tab.plugin.zsh
    [[ -f $fzf_tab_plug ]] && source $fzf_tab_plug
fi

# https://github.com/ajeetdsouza/zoxide
if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
    alias cd='z'
    # workaround for zoxide 0.10.0 msys2 cygpath bug (missing command
    # substitution)
    if (( $+commands[cygpath] )); then
        __zoxide_pwd() {
            \command cygpath -w "$(\builtin pwd -L)"
        }
    fi
fi

# prompt ---------------------------------------------------------------

# mimics the default spaceship prompt, without multiple colors or icons
# https://spaceship-prompt.sh
#   [user at host in ]dir[ on branch [status]][ took 3s]
#   >
setopt prompt_subst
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

# aliases --------------------------------------------------------------

# global
# to expand these inline, see 'magic abbreviation':
# https://web.archive.org/web/20180329223229/http://zshwiki.org:80/home/examples/zleiab
if (( $+commands[xsel] )); then
    alias -g COPY='| xsel --clipboard -i'
else
    alias -g COPY='> /dev/clipboard'
fi
alias -g QUIET='> /dev/null 2>&1 & disown'

# files
alias cp='cp -r'
alias rm='trash'
if command ls --version &> /dev/null; then
    # gnu coreutils
    alias la='ls -lha --group-directories-first'
    alias ll='ls -lh --group-directories-first'
    alias ls='ls -1F --group-directories-first'
    alias mv='mv --no-clobber --verbose'
else
    alias la='ls -lha'
    alias ll='ls -lh'
    alias ls='ls -1F'
fi

# programs
alias lynx='lynx -cfg ~/.lynx/lynx.cfg -lss ~/.lynx/lynx.lss'
alias mpv='mpv --profile=fast --hwdec=auto --sid=no --fullscreen'
alias mutt='cd ~/unsorted; command mutt; cd -'
alias pi='~/.pi/run'
alias rg='rg --colors=path:none --colors=line:none'
if [[ $OSTYPE == (msys|cygwin)* ]]; then
    # msys ssh, not the one that ships with windows
    alias ssh='/usr/bin/ssh -F ~/.ssh/config'
    alias scp='/usr/bin/scp -F ~/.ssh/config'
fi

# shortcuts
alias home='git --git-dir=$HOME/.home.git --work-tree=$HOME'
alias sot='tmux source-file ~/.tmux.conf'
alias soz='source ~/.zshrc'
alias todo='echo; show-todos'
(( $+commands[setxkbmap] )) && alias aw='toggle-alt-win'
[[ -f ~/software/calaters.jnlp ]] &&
    alias calaters='open-file ~/software/calaters.jnlp'
[[ -d ~/software/dwm ]] &&
    alias sod='\cd ~/software/dwm; makepkg -sfic; \cd -'

# short names for ~/scripts, interactive only: other programs need the full name
alias addprinter='add-printer'
alias ahoy='torrent-over-vpn'
alias ask='submit-openrouter-batch'
alias bt='toggle-bluetooth-device'
alias copy='copy-to-clipboard'
alias efistub='create-efi-boot-entry'
alias mime='set-default-app'
alias mve='rename-files'
alias org-files-by-date='organize-files-by-date'
alias prod='show-productivity'
alias pw='copy-password'
alias readline='show-readline-keys'
alias selwindow='select-window'
alias start='open-file'
alias status='print-status'
alias sync='sync-work-dirs'
alias todos='show-todos'
alias wbdl='download-web-dir'
alias win='run-windows-vm'
alias yt='download-youtube-audio'

# power
if (( $+commands[systemctl] )); then
    alias zzz='sudo systemctl suspend'
    (( $+commands[pacman] )) &&
        alias ZZZ='sudo pacman -Syu --noconfirm; sudo shutdown now'
fi

# startup --------------------------------------------------------------

# last, since these can take over the shell
case $OSTYPE in
    linux*)
        # /dev/tty<number> is a real console, ssh and tmux get /dev/pts/*
        # tty6 stays a text console, in case x breaks
        if (( $+commands[startx] && UID != 0 )) &&
           [[ -z $DISPLAY && $TTY == /dev/tty<-> && $TTY != /dev/tty6 ]]; then
            # startx needs HOST
            export HOST
            exec startx
        fi
        ;;
    msys*|cygwin*)
        # autohotkey
        open-file ~/.script.ahk
        [[ -z $TMUX ]] && tmux
        ;;
esac
