# work laptop (windows, msys2); sourced last from ~/.zshrc

# environment{{{
export EDITOR=/usr/bin/vim
[[ -f ~/.secrets-wb/openrouter-api-key ]] && export OPENROUTER_API_KEY=$(< ~/.secrets-wb/openrouter-api-key)
export RCLONE_CONFIG=~/.config/rclone/rclone.conf
# use local time, doesn't recognize 'Americal/Los_Angeles'
export TZ='PST8PDT'

sumatra="$HOME/AppData/Local/SumatraPDF"
r="$HOME/.local/bin/R.exe"
scoop="$HOME/scoop/shims"
secrets="$HOME/.secrets-wb/bin"
PATH="$PATH:$sumatra:$r:$scoop:$secrets"
# }}}

# aliases{{{
alias ssh='/usr/bin/ssh -F ~/.ssh/config'
alias scp='/usr/bin/scp -F ~/.ssh/config'
# }}}

# ssh{{{
# if [[ -z "$SSH_AGENT_PID" ]]; then
#   eval $(ssh-agent -s)
#   ssh-add ~/.ssh/id_ed25519
# fi &> /dev/null
# }}}

# zoxide{{{
# Workaround for zoxide 0.10.0 MSYS2 cygpath bug (missing command substitution)
__zoxide_pwd() {
    \command cygpath -w "$(\builtin pwd -L)"
}
# }}}

# launch{{{
# autohotkey
start ~/.script.ahk

# update and start tmux
if [[ -z $TMUX ]]; then
    tmux
fi
# }}}
