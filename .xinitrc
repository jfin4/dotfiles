#!/usr/bin/env bash

# common ---------------------------------------------------------------

# breeze theme: qt apps take theirs from ~/.config/qt6ct, and libreoffice draws
# with qt instead of gtk
export QT_QPA_PLATFORMTHEME=qt6ct
export SAL_USE_VCLPLUGIN=qt6

xrdb ~/.Xresources
xset -b
dunst &

# handles dbus for firefox file picker
if [ -d /etc/X11/xinit/xinitrc.d ]; then
  for f in /etc/X11/xinit/xinitrc.d/?*.sh;  do
    [ -x "$f" ] && . "$f"
  done
  unset f
fi

# guest ----------------------------------------------------------------

case $USER in
  jfin|wb) ;;
  *) exec openbox-session ;;
esac

# jfin accounts --------------------------------------------------------

# status bar
while true; do
  xsetroot -name "$(print-status)"
  sleep 60
done &

# keyd layout indicator
if command -v keyd > /dev/null; then
  keyd_layout=/run/keyd-layout
  sudo install -m 666 /dev/null "$keyd_layout"
  while read -r line; do
    if [[ $line == /* ]]; then
      [[ $line == /xwin ]] && echo > $keyd_layout
      [[ $line == /tmux ]] && echo tmux > $keyd_layout
      xsetroot -name "$(print-status)"
    fi
  done < <(keyd listen) &
fi

# window manager, restarts on quit
while true; do
  dwm
done
