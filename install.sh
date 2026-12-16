#!/usr/bin/env bash
# Install (or uninstall) the orchestrator + fleet skills and the agent roster into Claude Code.
#
#   ./install.sh                 copy into ~/.claude (skips anything that already exists)
#   ./install.sh --link          symlink instead of copy (git pull updates your install)
#   ./install.sh --force         replace existing files (old ones are kept as *.bak-<timestamp>)
#   ./install.sh --dry-run       show what would happen, change nothing
#   ./install.sh --uninstall     remove what this repo installed (backups are left alone)
#
# Target directory: $CLAUDE_HOME, default ~/.claude
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${CLAUDE_HOME:-$HOME/.claude}"
LINK=0 FORCE=0 DRY=0 UNINSTALL=0
for a in "$@"; do
  case "$a" in
    --link) LINK=1 ;; --force) FORCE=1 ;; --dry-run) DRY=1 ;; --uninstall) UNINSTALL=1 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done

STAMP=$(date +%Y%m%d-%H%M%S)
run() { if [[ $DRY -eq 1 ]]; then echo "  [dry-run] $*"; else "$@"; fi; }

# source (relative to repo) -> target (relative to $DEST)
ITEMS=(skills/orchestrator skills/fleet)
for f in "$SRC"/agents/*.md; do ITEMS+=("agents/$(basename "$f")"); done

installed=0 skipped=0
for item in "${ITEMS[@]}"; do
  src="$SRC/$item" dst="$DEST/$item"
  if [[ $UNINSTALL -eq 1 ]]; then
    if [[ -L "$dst" || -e "$dst" ]]; then echo "remove  $dst"; run rm -rf "$dst"; fi
    continue
  fi
  if [[ -L "$dst" || -e "$dst" ]]; then
    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then echo "ok      $dst (already linked)"; continue; fi
    if [[ $FORCE -eq 0 ]]; then echo "skip    $dst (exists; use --force to replace)"; skipped=$((skipped+1)); continue; fi
    echo "backup  $dst -> $dst.bak-$STAMP"; run mv "$dst" "$dst.bak-$STAMP"
  fi
  run mkdir -p "$(dirname "$dst")"
  if [[ $LINK -eq 1 ]]; then echo "link    $dst -> $src"; run ln -s "$src" "$dst"
  else echo "copy    $dst"; run cp -R "$src" "$dst"; fi
  installed=$((installed+1))
done

if [[ $UNINSTALL -eq 1 ]]; then echo "Uninstalled from $DEST."; exit 0; fi
[[ $DRY -eq 0 && -f "$DEST/skills/fleet/scripts/run-worker.sh" ]] && chmod +x "$DEST/skills/fleet/scripts/run-worker.sh"
echo
if [[ $DRY -eq 1 ]]; then echo "Dry run: $installed would be installed, $skipped skipped -> $DEST (nothing changed)"; exit 0; fi
echo "Done: $installed installed, $skipped skipped -> $DEST"
[[ $skipped -gt 0 ]] && echo "Some items already existed. Re-run with --force to replace them (backups are kept)."
echo "Start a NEW Claude Code session, then type: /orchestrator <your task>"
