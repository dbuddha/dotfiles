# Linux boxes: PATH for non-login shells (ssh host cmd, hc exec).
# The Mac skips it: path_helper in /etc/zprofile reorders PATH afterwards.
if [[ "$(uname)" == "Linux" ]]; then
  typeset -U path
  _node=( "${NVM_DIR:-/usr/local/nvm}"/versions/node/*/bin(Nn) )
  path=("$HOME/.local/bin" "$HOME/.cargo/bin" "$HOME/.local/share/pnpm"
        ${_node[-1]:+$_node[-1]} $path)
  unset _node
fi
