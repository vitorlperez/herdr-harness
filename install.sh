#!/usr/bin/env bash
# install.sh — installs the hh harness layer on top of an ALREADY INSTALLED official Herdr.
# Idempotent: safe to run many times. Never overwrites your files silently.
#
#   ./install.sh [--dry-run] [--force] [--full-skills] [--no-skills]
#
#   --dry-run      print what would happen, change nothing
#   --force        overwrite files that differ (a .bak-<timestamp> copy is kept)
#   --full-skills  use templates/harness.full.json (roles reference the third-party skills
#                  the author uses) instead of templates/harness.json (no skills)
#   --no-skills    do not install skills/herdr-pilot
#
# It does NOT install Herdr itself: see README.md for the official commands.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HH_BIN_DIR:-$HOME/.local/bin}"
CONF_DIR="${HH_CONFIG_DIR:-$HOME/.config/herdr-core}"
SKILLS_DIR="${HH_SKILLS_DIR:-$HOME/.claude/skills}"
STAMP="$(date +%Y%m%d-%H%M%S)"

DRY=0; FORCE=0; FULL=0; SKILLS=1
for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    --force) FORCE=1 ;;
    --full-skills) FULL=1 ;;
    --no-skills) SKILLS=0 ;;
    -h|--help) sed -n '2,13p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done

say()  { printf '  %s\n' "$*"; }
warn() { printf '  ! %s\n' "$*" >&2; }
run()  { if [ "$DRY" -eq 1 ]; then say "[dry-run] $*"; else "$@"; fi; }

# install_file <src> <dst> <mode> [keep]  (keep=1: never overwrite an existing file, even with --force)
install_file() {
  local src="$1" dst="$2" mode="$3" keep="${4:-0}"
  if [ -e "$dst" ]; then
    if cmp -s "$src" "$dst"; then say "ok       $dst (unchanged)"; return 0; fi
    if [ "$keep" -eq 1 ] || [ "$FORCE" -ne 1 ]; then
      say "kept     $dst (differs; use --force to replace, a backup is made)"; return 0
    fi
    run cp -p "$dst" "$dst.bak-$STAMP"
    say "backup   $dst.bak-$STAMP"
  fi
  run mkdir -p "$(dirname "$dst")"
  run install -m "$mode" "$src" "$dst"
  say "installed $dst"
}

echo "herdr-harness: checking prerequisites"
command -v python3 >/dev/null 2>&1 || { echo "python3 is required (3.9+)." >&2; exit 1; }
python3 - <<'PY' || { echo "python 3.9+ is required." >&2; exit 1; }
import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)
PY
command -v git >/dev/null 2>&1 || warn "git not found (needed for lanes/worktrees)"
command -v claude >/dev/null 2>&1 || warn "Claude Code ('claude') not found on PATH: install it and log in yourself"
command -v hc >/dev/null 2>&1 || warn "'hc' (Herdr Core) not found on PATH: install the official Herdr first (README.md)"
command -v herdr-app >/dev/null 2>&1 || warn "'herdr-app' not found on PATH: needed by 'hh pilot' and 'hh lane'; see README.md"

echo "herdr-harness: hh"
install_file "$SRC/bin/hh" "$BIN_DIR/hh" 755

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) warn "$BIN_DIR is not on PATH. Add to your shell profile:  export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac

echo "herdr-harness: global config and roles"
if [ "$FULL" -eq 1 ]; then CFG="$SRC/templates/harness.full.json"; else CFG="$SRC/templates/harness.json"; fi
# harness.json holds YOUR settings: only created when missing, never overwritten (not even with --force).
install_file "$CFG" "$CONF_DIR/harness.json" 644 1
for f in "$SRC"/templates/roles/*.md; do
  install_file "$f" "$CONF_DIR/harness/roles/$(basename "$f")" 644
done

if [ "$SKILLS" -eq 1 ]; then
  echo "herdr-harness: skill herdr-pilot"
  while IFS= read -r f; do
    rel="${f#"$SRC"/skills/}"
    install_file "$f" "$SKILLS_DIR/$rel" 644
  done < <(find "$SRC/skills/herdr-pilot" -type f | sort)
fi

echo
echo "done. Next:"
echo "  hh --help          # the CLI"
echo "  hh config          # resolved roles"
echo "  # optional, per repo:  mkdir -p <repo>/.herdr/roles"
echo "  #   cp $SRC/templates/space/pilot.md   <repo>/.herdr/roles/pilot.md"
echo "  #   cp $SRC/templates/space/mission.md <repo>/.herdr/mission.md"
