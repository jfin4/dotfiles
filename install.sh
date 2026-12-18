#!/bin/sh

# Installs my home environment: the dotfiles and scripts that make a new machine
# feel like the old one. They live in a git repo whose working directory is
# $HOME itself, so the files are tracked in place, with no links or copies to
# keep in step.
#
# usage: sh install.sh [branch]
#
# A repo normally keeps its history in a .git directory next to its files. In
# $HOME that would make every directory below look like part of the repo, so the
# history goes in a bare repo, ~/.home.git, and git is told about the two places
# on each call. The `home` function below does that here, and an alias of the
# same name does it in ~/.zshrc.
#
# The one danger is that a new machine already has some of these files. They are
# moved to ~/home.bak, never overwritten, and the script won't start if it finds
# an earlier install or backup in the way.
#
# This is plain sh, since it runs before anything else is installed: bash isn't
# on openbsd, and zsh may not be anywhere yet. It is meant to be read top down,
# main first, then each step in the order main takes them.

# stop at the first failure, or unset variable, rather than carry on with half
# an install. a failure inside $( ) only counts when it's assigned on its own,
# so anything that can fail is captured that way first
set -eu

# settings -------------------------------------------------------------

repo_url='https://github.com/jfin4/home'
git_dir=$HOME/.home.git
backup_dir=$HOME/home.bak
fzf_tab_dir=$HOME/software/fzf-tab

# main -----------------------------------------------------------------

main() {
  branch=${1:-main}

  check_ready
  clone "$branch"
  back_up_existing "$branch"
  check_out "$branch"
  print_programs
}

# git, pointed at the two halves of the repo
home() {
  git --git-dir="$git_dir" --work-tree="$HOME" "$@"
}

# check ----------------------------------------------------------------

# Everything that can be ruled out is ruled out here, before any file is
# touched. An existing repo may hold commits that were never pushed, and an
# existing backup may be the only copy of something, so neither is removed.
check_ready() {
  if ! command -v git > /dev/null; then
    print_programs
    fail 'git is needed to continue; see above'
  fi
  if [ -e "$git_dir" ]; then
    fail "$git_dir exists; update it with \`home pull\`, or move it away"
  fi
  if [ -e "$backup_dir" ]; then
    fail "$backup_dir exists; move it away"
  fi
}

#   $1  message
fail() {
  printf 'install.sh: %s\n' "$1" >&2
  exit 1
}

# clone ----------------------------------------------------------------

# Naming the branch makes a misspelled one fail here, while nothing has changed.
#
# Two settings are needed before the first checkout:
#   - git on windows may convert line endings. ~/.gitconfig turns that off, but
#     it's one of the files about to be checked out, so it can't help yet
#   - a bare clone doesn't track the remote's branches, so git couldn't say
#     whether this machine is ahead or behind
#
#   $1  branch
clone() {
  git clone --bare --branch "$1" "$repo_url" "$git_dir"
  home config core.autocrlf false
  home config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
  home fetch --quiet origin
  home branch --quiet --set-upstream-to="origin/$1" "$1"
}

# back up --------------------------------------------------------------

# Moves only the files the checkout would replace, at the same paths under the
# backup directory. Their neighbors, like the rest of ~/.config, stay put.
#
# The list comes from the repo, not from git's complaints about a failed
# checkout, whose wording isn't meant to be parsed.
#
#   $1  branch
back_up_existing() {
  # quotePath would print unusual names in quotes, with escapes
  files=$(home -c core.quotePath=false ls-tree -r --name-only --full-tree "$1")

  printf '%s\n' "$files" |
    while IFS= read -r file; do
      # -L catches broken links, which -e doesn't
      if [ -e "$HOME/$file" ] || [ -L "$HOME/$file" ]; then
        mkdir -p "$backup_dir/$(dirname "$file")"
        mv "$HOME/$file" "$backup_dir/$file"
      fi
    done

  if [ -d "$backup_dir" ]; then
    printf 'moved existing files to %s\n' "$backup_dir"
  fi
}

# check out ------------------------------------------------------------

# Without --force, so git still refuses if something was missed above. Git wants
# to be inside the working directory, and the script may be run from anywhere.
#
#   $1  branch
check_out() {
  cd "$HOME"
  home checkout --quiet "$1" ||
    fail "checkout failed. to start over, move $git_dir away, and move any \
files in $backup_dir back"
  printf 'installed %s in %s\n' "$1" "$HOME"
}

# programs -------------------------------------------------------------

# The files configure programs they don't install. The shell works without most
# of these, but not as intended. Installing them is left to the reader: it needs
# root, and a script fetched from the web shouldn't ask for that.
print_programs() {
  printf '\nlikely needed programs:\n\n'
  print_program zsh    'the shell these files are for'
  print_program git    'prompt, updating these files'
  print_program vim    'editor, man pages'
  print_program tmux   'terminal splits'
  print_program fzf    'history, file and completion menus'
  print_program zoxide 'cd by partial name'
  print_program xsel   'clipboard in x, not needed on windows'
  # a plugin, not a command, so look for its file
  if [ -f "$fzf_tab_dir/fzf-tab.plugin.zsh" ]; then
    print_row ok fzf-tab 'fzf menu on tab'
  else
    print_row missing fzf-tab 'fzf menu on tab'
  fi

  # quoted, so it's printed as it should be typed
  cat << 'END'

arch:
  sudo pacman -S --needed zsh git gvim tmux fzf zoxide xsel man-db

msys2, from the ucrt64 shell:
  pacman -S --needed zsh git vim tmux man-db \
    mingw-w64-ucrt-x86_64-fzf mingw-w64-ucrt-x86_64-zoxide

openbsd, where tmux and man are built in, and zoxide comes from cargo:
  doas pkg_add zsh git vim-- fzf xsel rust
  cargo install zoxide

all, for fzf-tab:
  git clone https://github.com/Aloxaf/fzf-tab ~/software/fzf-tab

END
}

#   $1  command
#   $2  what it's for
print_program() {
  if command -v "$1" > /dev/null; then
    print_row ok "$1" "$2"
  else
    print_row missing "$1" "$2"
  fi
}

#   $1  state
#   $2  name
#   $3  what it's for
print_row() {
  printf '  %-8s %-8s %s\n' "$1" "$2" "$3"
}

# run ------------------------------------------------------------------

# Last, so that if the script is piped from the web and cut short, nothing runs.
main "$@"
