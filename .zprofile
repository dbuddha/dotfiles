[ -f "$HOME/.secrets" ] && source "$HOME/.secrets"
# one untracked file per area; api/ holds keys that only wrappers load
for _s in "$HOME"/.secrets.d/*.sh(N); do source "$_s"; done; unset _s

export PATH="$HOME/.local/bin:$PATH"

if [ -d "$HOME/.nvm" ]; then
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
fi

# pnpm
if [[ "$(uname)" == "Darwin" ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="$HOME/.local/share/pnpm"
fi
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac


if [[ "$(uname)" == "Darwin" ]]; then
  export PATH="/Applications/Postgres.app/Contents/Versions/latest/bin:$PATH"
  source ~/.orbstack/shell/init.zsh 2>/dev/null || :
fi

#rust
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# settings for this machine only (untracked)
[ -f "$HOME/.zprofile.local" ] && source "$HOME/.zprofile.local"
