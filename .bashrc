#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# startx, same conditions as ~/.zshrc: real console only, tty6 stays text
if [[ -z $DISPLAY && $EUID != 0 && $(tty) == /dev/tty[0-9]* &&
      $(tty) != /dev/tty6 ]] && command -v startx > /dev/null; then
    exec startx
fi
