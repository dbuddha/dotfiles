#!/usr/bin/env bash
# One-time setup of an Ubuntu box. Run as the box user (passwordless sudo).
# Safe to run again: each step skips what is already there.
set -euo pipefail
step() { printf '\n== %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
DEB_ARCH=$(dpkg --print-architecture)
# installers skip shell-file edits when this dir is already on PATH
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
mkdir -p "$HOME/.local/bin"

step "apt packages and login shell"
sudo apt-get update -qq
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
  zsh git tmux build-essential curl unzip jq ripgrep fd-find rsync \
  python3 python3-venv ca-certificates >/dev/null
[ "$(getent passwd "$USER" | cut -d: -f7)" = /usr/bin/zsh ] ||
  sudo chsh -s /usr/bin/zsh "$USER"

step "8 GB swap file"
if ! swapon --show | grep -q /swapfile; then
  sudo fallocate -l 8G /swapfile && sudo chmod 600 /swapfile
  sudo mkswap /swapfile >/dev/null && sudo swapon /swapfile
  grep -q '^/swapfile' /etc/fstab ||
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi

step "dotfiles"
cfg() { git --git-dir="$HOME/dots" --work-tree="$HOME" "$@"; }
if [ ! -d "$HOME/dots" ]; then
  git clone -q --bare https://github.com/dbuddha/dotfiles.git "$HOME/dots"
  cfg config --local status.showUntrackedFiles no
  cfg checkout || { echo "move the files above aside, then run again"; exit 1; }
fi

step "nvm and Node LTS in /usr/local/nvm (shared with project setup scripts)"
export NVM_DIR=/usr/local/nvm
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  sudo mkdir -p "$NVM_DIR" && sudo chown "$USER:" "$NVM_DIR"
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh |
    PROFILE=/dev/null bash >/dev/null
fi
[ -e "$HOME/.nvm" ] || ln -s "$NVM_DIR" "$HOME/.nvm"
set +u; . "$NVM_DIR/nvm.sh"
nvm install --lts >/dev/null && nvm alias default 'lts/*' >/dev/null
# Node 25 and later ship without corepack
have corepack || npm install -g corepack >/dev/null
corepack enable; set -u

step "uv in /usr/local/bin, Python 3.12"
have uv || curl -LsSf https://astral.sh/uv/install.sh |
  sudo env UV_INSTALL_DIR=/usr/local/bin UV_NO_MODIFY_PATH=1 sh >/dev/null
uv python install 3.12 >/dev/null

step "rustup"
have rustup || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs |
  sh -s -- -y --no-modify-path >/dev/null

step "gh (prebuilt release, checksum checked)"
if ! have gh; then
  v=$(curl -fsSL https://api.github.com/repos/cli/cli/releases/latest | jq -r .tag_name)
  v=${v#v}; t=$(mktemp -d); a="gh_${v}_linux_${DEB_ARCH}.tar.gz"
  base="https://github.com/cli/cli/releases/download/v$v"
  curl -fsSL -o "$t/$a" "$base/$a"
  curl -fsSL "$base/gh_${v}_checksums.txt" | grep " $a\$" | (cd "$t" && sha256sum -c -)
  tar -xzf "$t/$a" -C "$t" && install -m 0755 "$t/gh_${v}_linux_${DEB_ARCH}/bin/gh" "$HOME/.local/bin/gh"
  rm -rf "$t"
fi

step "agent CLIs (official installers)"
have claude || curl -fsSL https://claude.ai/install.sh | bash
have codex || curl -fsSL https://chatgpt.com/codex/install.sh | sh
have agy || curl -fsSL https://antigravity.google/cli/install.sh | bash
have grok || curl -fsSL https://x.ai/cli/unified/install.sh | bash
# agy appends a PATH line to tracked shell files even when PATH has it
cfg diff --quiet -- .zprofile .zshrc || cfg checkout -- .zprofile .zshrc

step "Docker Engine (get.docker.com)"
if ! have docker; then
  curl -fsSL https://get.docker.com | sudo sh >/dev/null
fi
id -nG "$USER" | grep -qw docker || sudo usermod -aG docker "$USER"

step "versions"
for c in zsh tmux git node pnpm uv rustc gh claude codex agy grok docker; do
  printf '%-7s %s\n' "$c" "$($c --version 2>/dev/null | head -1 || echo missing)"
done
echo
echo "Next: from the Mac, run push-config.sh. Then log in here:"
echo "  claude   codex login --device-auth   agy   grok login   gh auth login"
