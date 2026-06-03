#!/bin/bash
# ============================================================
# Claude Local Session Sync — Real-time Symlink Solution
# ============================================================
# Purpose: Permanently share sessions between subscription and
#          route accounts. New sessions appear on both sides.
# Mechanism: Replace route-account org directories with symlinks
#            pointing to subscription-account directories.
# Safety: Full backup before any modification.
# ============================================================
set -eo pipefail

# ─── CONFIGURATION: EDIT THESE VALUES ──────────────────────
# "Truth" directories — the real data that both sides will share
CODE_TRUTH="$HOME/Library/Application Support/Claude/claude-code-sessions/<YOUR_SUB_ACCOUNT_UUID>/<YOUR_SUB_ORG_ID>"
WORK_TRUTH="$HOME/Library/Application Support/Claude/local-agent-mode-sessions/<YOUR_SUB_ACCOUNT_UUID>/<YOUR_SUB_ORG_ID>"

# Symlink targets — route-account directories to be replaced
CODE_LINKS=(
  "$HOME/Library/Application Support/Claude/claude-code-sessions/<YOUR_RT_ACCOUNT_UUID>/<YOUR_RT_ORG_ID>"
)
WORK_LINKS=(
  "$HOME/Library/Application Support/Claude/local-agent-mode-sessions/<YOUR_RT_ACCOUNT_UUID>/<YOUR_RT_ORG_ID>"
)

# Optional: also include Claude-3p paths if applicable to your setup
# P3_CODE_LINKS=( ... )
# P3_WORK_LINKS=( ... )
# ────────────────────────────────────────────────────────────

SUP="$HOME/Library/Application Support/Claude"
P3="$HOME/Library/Application Support/Claude-3p"
TS=$(date +%Y%m%d_%H%M%S)

if pgrep -x "Claude" >/dev/null 2>&1; then
  echo "Claude.app is still running. Please press Cmd+Q to fully quit first."
  exit 1
fi

echo "=== Claude Session Sync — Real-time Symlink Solution ==="
echo ""

# Backup
echo "Backing up..."
cp -a "$SUP/claude-code-sessions"          "$SUP/claude-code-sessions.bak-$TS"
cp -a "$SUP/local-agent-mode-sessions"     "$SUP/local-agent-mode-sessions.bak-$TS"
[ -d "$P3/claude-code-sessions" ] && cp -a "$P3/claude-code-sessions" "$P3/claude-code-sessions.bak-$TS" 2>/dev/null || true
echo "   Done (suffix .bak-$TS)"
echo ""

make_link() {
  local target="$1"
  local link="$2"

  # Already correct symlink → skip
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then
    echo "   — Already correct symlink: $(basename "$(dirname "$link")")/$(basename "$link")"
    return
  fi

  # Regular directory → merge contents first, then replace
  if [ -d "$link" ] && [ ! -L "$link" ]; then
    local count=$(find "$link" -maxdepth 1 -name 'local_*.json' 2>/dev/null | wc -l | tr -d ' ')
    if [ "$count" -gt 0 ]; then
      echo "   Merging $count sessions into truth directory..."
      find "$link" -maxdepth 1 \( -name 'local_*.json' -o -type d -name 'local_*' \) | while read -r f; do
        local n=$(basename "$f")
        [ ! -e "$target/$n" ] && cp -a "$f" "$target/$n" && echo "      + $n"
      done
    fi
    rm -rf "$link"
  fi

  # Wrong symlink → remove
  [ -L "$link" ] && rm "$link"

  # Create parent dirs and symlink
  mkdir -p "$(dirname "$link")"
  ln -s "$target" "$link"
  echo "   Symlink created: ${link#$HOME/Library/Application Support/}"
}

echo "Code session symlinks..."
for lk in "${CODE_LINKS[@]}"; do
  make_link "$CODE_TRUTH" "$lk"
done

echo ""
echo "Cowork session symlinks..."
for lk in "${WORK_LINKS[@]}"; do
  make_link "$WORK_TRUTH" "$lk"
done

echo ""
echo "Verification:"
echo "   Code  truth sessions : $(find "$CODE_TRUTH" -maxdepth 1 -name 'local_*.json' | wc -l | tr -d ' ')"
echo "   Cowork truth sessions: $(find "$WORK_TRUTH" -maxdepth 1 -name 'local_*.json' | wc -l | tr -d ' ')"
echo ""
for lk in "${CODE_LINKS[@]}" "${WORK_LINKS[@]}"; do
  [ -L "$lk" ] && echo "   Symlink OK: ${lk#$HOME/Library/Application Support/}" \
               || echo "   Not created: ${lk#$HOME/Library/Application Support/}"
done

echo ""
echo "Done! Re-open Claude.app."
echo "   Sessions are now shared in real time across all provider modes."
echo "   New sessions automatically appear on both sides."
echo ""
echo "Rollback (if issues occur):"
echo "    Cmd+Q quit Claude, then run these three lines:"
echo "    rm -rf \"$SUP/claude-code-sessions\" && mv \"$SUP/claude-code-sessions.bak-$TS\" \"$SUP/claude-code-sessions\""
echo "    rm -rf \"$SUP/local-agent-mode-sessions\" && mv \"$SUP/local-agent-mode-sessions.bak-$TS\" \"$SUP/local-agent-mode-sessions\""
echo "    [ -d \"$P3/claude-code-sessions.bak-$TS\" ] && rm -rf \"$P3/claude-code-sessions\" && mv \"$P3/claude-code-sessions.bak-$TS\" \"$P3/claude-code-sessions\""
