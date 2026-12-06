# . /usr/local/opt/asdf/asdf.sh
export STARSHIP_CONFIG=~/starship.toml
eval "$(starship init zsh)"

# Nix
if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
  . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
fi

# End Nix

# Completions: znap (sourced via downloads.zsh) runs compinit/bashcompinit
# itself. Don't call compinit here or compdef calls after znap loads are dropped.
[[ -f ~/.zsh/downloads.zsh ]] && source ~/.zsh/downloads.zsh
[[ -f ~/.zsh/exports.zsh ]] && source ~/.zsh/exports.zsh
[[ -f ~/.zsh/export-secret.zsh ]] && source ~/.zsh/export-secret.zsh
[[ -f ~/.zsh/functions.zsh ]] && source ~/.zsh/functions.zsh
[[ -f ~/.zsh/aliases.zsh ]] && source ~/.zsh/aliases.zsh
[[ -f ~/.zsh/gcp.zsh ]] && source ~/.zsh/gcp.zsh
[[ -f ~/.zsh/znap.zsh ]] && source ~/.zsh/znap.zsh

# Source Dynamic gitconfig settings
if [[ -v GITHUB_EMAIL ]]; then
  gse
else
  echo "Be sure to set GITHUB_EMAIL env var and re-source"
fi


eval "$(zoxide init zsh)"

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

# AWS Completions
complete -C '/usr/local/bin/aws_completer' aws

# pnpm
export PNPM_HOME="/Users/alex/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# kubectl completions
# If you get tired of slowness: kubectl completion zsh;
[[ $commands[kubectl] ]] && source <(kubectl completion zsh)

# peon-ping quick controls
alias peon="bash /Users/alex/.claude/hooks/peon-ping/peon.sh"
[ -f /Users/alex/.claude/hooks/peon-ping/completions.bash ] && source /Users/alex/.claude/hooks/peon-ping/completions.bash

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/alex/Downloads/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/alex/Downloads/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/Users/alex/Downloads/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/alex/Downloads/google-cloud-sdk/completion.zsh.inc'; fi

# Weird ignore history workaround thing
setopt HIST_IGNORE_SPACE

. "$HOME/.local/share/../bin/env"

# Rex CLI: inside Rex use the server's own copy, elsewhere fall back to the app bundle.
# Kept last so nothing above reorders it.
REX_APP_BIN="/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS"
if [ -n "$REX_BIN_DIR" ]; then
  export PATH="$REX_BIN_DIR:$PATH"
elif [ -x "$REX_APP_BIN/rex" ]; then
  export PATH="$PATH:$REX_APP_BIN"
fi
unset REX_APP_BIN
