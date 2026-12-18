# desktop; sourced last from ~/.zshrc

# environment{{{
export BROWSER=/usr/bin/firefox
export EDITOR=/usr/bin/vim
[[ -d ~/.secrets ]] && export OPENROUTER_API_KEY=$(< ~/.secrets/openrouter-api-key)
[[ -d ~/.secrets ]] && export BRAVE_API_KEY=$(< ~/.secrets/brave-api-key)

[[ -d ~/.secrets ]] && export PATH="$PATH:$HOME/.secrets/bin"
# }}}

# aliases{{{
alias mv='mv --no-clobber --verbose'
# }}}

# zoxide{{{
eval "$(zoxide init zsh)"
alias cd='z'
# }}}

# launch{{{
# startx needs HOST
export HOST

[[ -z "$DISPLAY" ]] && [[ $(id -u) != 0 ]] && [[ "$XDG_VTNR" -eq 1 ]] && exec startx
# }}}
