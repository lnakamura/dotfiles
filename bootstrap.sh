#!/usr/bin/env bash
#
# Symlink the dotfiles in this repo into $HOME.
#
# Anything already at the destination is moved into a timestamped backup
# directory rather than deleted, and re-running is safe: files already pointing
# at this repo are left alone.
#
#   ./bootstrap.sh --dry-run   show what would happen, change nothing
#   ./bootstrap.sh             link the dotfiles
#   ./bootstrap.sh --brew      also run `brew bundle` against the Brewfile

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d%H%M%S)"

# Repo machinery, not dotfiles. Never linked into $HOME.
EXCLUDE=(.git .gitignore .gitmodules .github bootstrap.sh Brewfile README.md)

DRY_RUN=false
RUN_BREW=false

info()    { printf "  \033[00;34m..\033[0m %s\n" "$1"; }
success() { printf "  \033[00;32mok\033[0m %s\n" "$1"; }
warn()    { printf "  \033[00;33m!!\033[0m %s\n" "$1"; }
fail()    { printf "  \033[00;31mfail\033[0m %s\n" "$1"; exit 1; }

usage() {
  sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^#\s\?//'
  exit 0
}

is_excluded() {
  local needle=$1 item
  for item in "${EXCLUDE[@]}"; do
    [[ $item == "$needle" ]] && return 0
  done
  return 1
}

link_file() {
  local src=$1
  local name dest
  name=$(basename "$src")
  dest="$HOME/$name"

  if [[ -L $dest && $(readlink "$dest") == "$src" ]]; then
    success "$name (already linked)"
    return
  fi

  if [[ -e $dest || -L $dest ]]; then
    if $DRY_RUN; then
      warn "$name would be backed up, then linked"
    else
      mkdir -p "$BACKUP_DIR"
      mv "$dest" "$BACKUP_DIR/$name"
      warn "$name backed up to ${BACKUP_DIR/#$HOME/\~}"
    fi
  fi

  if $DRY_RUN; then
    info "$name -> ${src/#$HOME/\~} (dry run)"
  else
    ln -s "$src" "$dest"
    success "$name -> ${src/#$HOME/\~}"
  fi
}

main() {
  while (($#)); do
    case $1 in
      --dry-run) DRY_RUN=true ;;
      --brew)    RUN_BREW=true ;;
      -h|--help) usage ;;
      *)         fail "unknown option: $1" ;;
    esac
    shift
  done

  $DRY_RUN && info "DRY RUN - nothing will be changed"
  info "Linking from ${DOTFILES_DIR/#$HOME/\~}"

  shopt -s nullglob
  local entry name
  for entry in "$DOTFILES_DIR"/.[!.]* "$DOTFILES_DIR"/*; do
    name=$(basename "$entry")
    is_excluded "$name" && continue
    link_file "$entry"
  done
  shopt -u nullglob

  if $RUN_BREW; then
    command -v brew >/dev/null 2>&1 || fail "brew not found; install Homebrew first"
    if $DRY_RUN; then
      info "would run: brew bundle --file=$DOTFILES_DIR/Brewfile"
    else
      info "brew bundle"
      brew bundle --file="$DOTFILES_DIR/Brewfile"
    fi
  fi

  echo
  if $DRY_RUN; then
    info "Dry run complete. Re-run without --dry-run to apply."
  else
    success "Done. Open a new shell to pick up the changes."
    [[ -d $BACKUP_DIR ]] && info "Replaced files are in ${BACKUP_DIR/#$HOME/\~}"
  fi
}

main "$@"
