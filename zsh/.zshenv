# Read by every zsh, including non-interactive `zsh -c` ones (Rex panes, editors),
# so anything that must always be on PATH belongs here, not in .zshrc.
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
