#!/usr/bin/env bash
# Run on the Mac: copy agent config and chosen secret files to a box.
# Usage: push-config.sh <ssh-host> [federato] [research] [competitions]
# Logins, SSH keys and ~/.secrets.d/mac.sh are never copied.
set -euo pipefail
host=${1:?usage: push-config.sh <ssh-host> [federato] [research] [competitions]}
shift
rs() { rsync -a --chmod=go-rwx "$@"; }

ssh "$host" 'mkdir -p ~/.secrets.d/api ~/.claude/skills ~/.codex/rules \
  ~/.gemini/antigravity-cli ~/.agents/skills ~/dev/competitions ~/dev/personal &&
  chmod 700 ~/.secrets.d ~/.secrets.d/api'

for area in "$@"; do
  case $area in
    federato|research) src=~/.secrets.d/$area.sh; dst=.secrets.d/$area.sh ;;
    competitions) src=~/.secrets.d/api/competitions.sh; dst=.secrets.d/api/competitions.sh ;;
    *) echo "unknown area: $area" >&2; exit 2 ;;
  esac
  if [ -f "$src" ]; then rs "$src" "$host:$dst"; echo "secrets: $area"
  else echo "secrets: $area skipped ($src does not exist)"; fi
done

for f in .claude/settings.json .claude/statusline-command.sh \
         .codex/config.toml .codex/rules/default.rules \
         .gemini/settings.json .gemini/antigravity-cli/settings.json \
         .agents/.skill-lock.json dev/AGENTS.md dev/competitions/AGENTS.md; do
  [ -f "$HOME/$f" ] && rs "$HOME/$f" "$host:$f" && echo "config: $f"
done

# real skill folders are copied; links are made again with the same target
for dir in .claude/skills .agents/skills; do
  for s in "$HOME/$dir"/*; do
    n=$(basename "$s")
    [ "$n" = archify.previous ] && continue
    if [ -L "$s" ] && [ ! -e "$s" ]; then
      echo "skill link: $dir/$n skipped (dead link on the Mac)"
    elif [ -L "$s" ]; then
      t=$(readlink "$s"); t=${t/#$HOME/\~}
      ssh "$host" "ln -sfn $t ~/$dir/$n"; echo "skill link: $dir/$n -> $t"
    elif [ -d "$s" ]; then
      rs --delete "$s/" "$host:$dir/$n/"; echo "skill copy: $dir/$n"
    fi
  done
done
rs --delete --exclude .DS_Store ~/dev/personal/academic_skills/ \
  "$host:dev/personal/academic_skills/" && echo "skills repo: academic_skills"
ssh "$host" 'touch ~/dev/.agents-root; chmod 600 ~/.secrets.d/*.sh ~/.secrets.d/api/*.sh 2>/dev/null; true'
