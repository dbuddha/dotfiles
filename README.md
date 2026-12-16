# dotfiles

macOS setup for my terminal and dev tools. Bare repo at `~/dots`, work tree
`$HOME`. No Homebrew: official installers or prebuilt binaries only. When a
tool is installed, add it here.

## 1. Basics
```
xcode-select --install
git config --global user.name "<name>"
git config --global user.email "<email>"
ssh-keygen -t ed25519 -C "<email>"
```
Add the public key to GitHub, and to `~/.ssh/config`:
```
Host github.com
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519
```

## 2. GitHub CLI
Prebuilt `gh` from github.com/cli/cli releases (macOS arm64 zip), copied to
`~/.local/bin/gh`. Then `gh auth login` (choose SSH).

## 3. Dotfiles
```
git clone --bare git@github.com:dbuddha/dotfiles.git $HOME/dots
alias config='/usr/bin/git --git-dir=$HOME/dots/ --work-tree=$HOME'
config checkout
config config --local status.showUntrackedFiles no
exec zsh
```
If checkout reports conflicts, move those files aside and run it again.
`~/.gitignore` ignores everything except an allowlist: add a `!path` line
to track a new file.

## 4. Secrets
Keep tokens in an untracked `~/.secrets` (`export NAME=value` lines);
`.zprofile` sources it first. Never put a token in `.zshrc` or `.zprofile`:
both are tracked and this repo is public.

## 5. tmux (built from source)
```
curl -L https://github.com/libevent/libevent/releases/download/release-2.1.12-stable/libevent-2.1.12-stable.tar.gz -o /tmp/libevent.tar.gz
tar xzf /tmp/libevent.tar.gz -C /tmp && cd /tmp/libevent-2.1.12-stable
./configure --prefix=/usr/local --disable-shared && make && sudo make install
```
Then download the latest tmux release tarball from github.com/tmux/tmux,
`./configure --prefix=/usr/local && make && sudo make install`. Check `tmux -V`.

## 6. Editor, terminal, font, theme
- vim: macOS ships 9.1 at `/usr/bin/vim`.
- Font: `cp ~/.config/fonts/JetBrainsMonoNLNerdFont-Regular.ttf ~/Library/Fonts/`
  (family "JetBrainsMonoNL Nerd Font").
- Theme: `~/.config/theme/generate.sh` writes the glitchberry files for vim
  and tmux.

## 7. Languages
- Rust: `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y`
  (`.zprofile` sources `~/.cargo/env` after `path_helper`).
- Node: nvm (`curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash`),
  then `nvm install --lts` and `npm install -g pnpm`.
- bun: `curl -fsSL https://bun.sh/install | bash`.
- uv: `curl -LsSf https://astral.sh/uv/install.sh | sh`, then
  `uv python install 3.12` and `uv tool install modal`.

## 8. Cloud and infra CLIs
- gcloud: Google's installer into `~/.local/share/google-cloud-sdk`. `.zshrc`
  sources its path and completion files and sets `CLOUDSDK_PYTHON` to uv's
  Python 3.12 (macOS Python is too old).
- kubectl, helm, tilt, tectonic: prebuilt binaries in `~/.local/bin`.
- tsh (Teleport): official macOS package, installs `/usr/local/bin/tsh`.
- OrbStack: official app (Docker); `docker` and `orb` live in `~/.orbstack/bin`.
- Postgres.app: official app; `.zprofile` adds its `bin` to `PATH`.
- Netlify CLI: run through npx (`npx -y netlify-cli@27.13.0`), not installed
  globally. `netlify login` stores its token in
  `~/Library/Preferences/netlify/config.json`.

## 9. Agent tools
- Claude Code: official installer (`~/.local/bin/claude`). In
  `~/.claude/settings.json`: `attribution` with empty `commit` and `pr`,
  `pluginConfigs."agents-md@builtin".options.instructionFiles =
  "claude-md-and-agents-md"`, `autoMemoryEnabled: false`.
- Codex: ships with the ChatGPT app. In `~/.codex/config.toml`:
  `project_root_markers = [".agents-root"]` and
  `project_doc_fallback_filenames = ["CLAUDE.md"]`; put an empty
  `.agents-root` at the top of the workspace (`~/dev`).
- Install standalone Grok with `curl -fsSL https://x.ai/cli/unified/install.sh | bash`.
  Run `~/.local/bin/grok` and check for updates with `grok update --check`.

## 10. Check
```
gh --version; config status; tmux -V; vim --version | head -1
cargo -V; node --version; pnpm --version; bun --version; uv --version
gcloud --version | head -1; kubectl version --client; tsh version; docker version
```

- 2026-10-12: installed vLLM 0.26.0 and accelerate 1.13.0 from official PyPI in isolated temporary remote Python environments.
- 2026-11-03: installed Rover 0.26.3 (Apollo GraphQL CLI) to ~/.rover with the official installer.
- 2026-11-05: installed the official gh-stack v0.3.0 extension (`gh extension install github/gh-stack`) for GitHub stacked pull requests.
- 2026-11-08: installed the Scaleway CLI `scw` v2.65.2 (official prebuilt darwin_arm64 binary from GitHub releases, SHA-256 checked against SHA256SUMS) to `~/.local/bin/scw`. Credentials come from `scw init` (`~/.config/scw/config.yaml`).
- 2026-11-08: added the official hosted RunPod MCP server (`claude mcp add --transport http runpod -s user https://mcp.runpod.io/`); it signs in with OAuth, no key on disk.
- 2026-11-09: added the official hosted Notion MCP server (`claude mcp add --transport http --scope user notion https://mcp.notion.com/mcp`); it signs in with OAuth through `/mcp`, no key on disk.
- 2026-11-09: added a community Discord MCP server, SaseQ/discord-mcp (MIT), as a Docker image pinned by digest (`claude mcp add --scope user discord -- docker run --rm -i -e DISCORD_TOKEN -e DISCORD_GUILD_ID saseq/discord-mcp@sha256:0140dea884f13ff5c7c7696050a479c9b147efd24e8593f3daa09e2dcf9b105f`). Discord has no official MCP server. The bot token comes from the `DISCORD_TOKEN` environment variable at launch; it is not stored in the config.
- 2026-12-08: installed the official RunPod Claude Code plugin in the `~/.claude-console` profile (`claude plugin marketplace add runpod/runpod-plugins-official`, `claude plugin install runpod@runpod`, v2.4.4, scope user), per https://agents.runpod.io/setup. It adds RunPod skills; sign-in stays OAuth through `/mcp`.
- 2026-11-10: installed gdb 15.1 with the Ubuntu package manager (`apt-get install -y gdb`) on one remote GPU box, as a diagnostic tool for stack dumps of a hung process. Not a project dependency; nothing on the Mac.
- 2026-12-01: installed Archify v3.3.3 (`archify` and `archify-pr` skills) globally for Cursor via the official installer (`npx -y skills@latest add https://archify.si --skill archify --skill archify-pr --agent cursor --global --copy --yes`, installed under `~/.agents/skills/archify` and `~/.agents/skills/archify-pr`). Verified with `node ~/.agents/skills/archify/bin/archify.mjs doctor`.
- 2026-12-16: removed Alacritty (app, config, terminfo) and Rover (`~/.rover` and its shell lines); both unused.
