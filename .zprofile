# Homebrew. Login shells only; runs after macOS /etc/zprofile path_helper, so
# it prepends onto a complete system PATH. .zshrc has a guarded fallback for
# non-login interactive shells, which never source this file.
eval "$(/opt/homebrew/bin/brew shellenv)"
