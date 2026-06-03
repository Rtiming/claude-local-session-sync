#!/bin/bash
# ============================================================
# Claude Local Session Sync — Step 2: Bidirectional Sync
# ============================================================
# Purpose: Copy ALL historical sessions in BOTH directions.
# Safety:  Full backup + additive copy only. Never overwrites.
# Prereq:  Step 1 verified that cross-account loading works.
# ============================================================
set -euo pipefail

# ─── CONFIGURATION: EDIT THESE VALUES ──────────────────────
SUB_ACCOUNT="<YOUR_SUBSCRIPTION_ACCOUNT_UUID>"
SUB_ORG="<YOUR_SUBSCRIPTION_ORG_ID>"
RT_ACCOUNT="<YOUR_ROUTE_ACCOUNT_UUID>"
RT_ORG="<YOUR_ROUTE_ORG_ID>"
# ────────────────────────────────────────────────────────────

SUP="$HOME/Library/Application Support/Claude/local-agent-mode-sessions"
SUB="$SUP/$SUB_ACCOUNT/$SUB_ORG"
RT="$SUP/$RT_ACCOUNT/$RT_ORG"
TS=$(date +%Y%m%d_%H%M%S)
BK="$SUP.backup-$TS"

echo "=== Claude Session Sync — Step 2: Bidirectional Sync ==="

if pgrep -x "Claude" >/dev/null 2>&1; then
  echo "Claude Desktop is still running. Please press Cmd+Q to fully quit first."
  exit 1
fi

[ -d "$SUB" ] || { echo "Subscription directory not found: $SUB"; exit 1; }
[ -d "$RT"  ] || { echo "Route directory not found: $RT"; exit 1; }

echo "Backing up entire sessions directory → $BK"
cp -a "$SUP" "$BK"
echo "   Done"
echo ""

sync_one() {
  local src="$1"
  local dst="$2"
  local desc="$3"
  echo "→ Sync: $desc"
  find "$src" -maxdepth 1 -name 'local_*' | while read -r p; do
    local n=$(basename "$p")
    if [ -e "$dst/$n" ]; then
      echo "     skip (exists) $n"
    else
      cp -a "$p" "$dst/$n"
      echo "     copy $n"
    fi
  done
}

sync_one "$RT"  "$SUB" "Route → Subscription"
sync_one "$SUB" "$RT"  "Subscription → Route"

echo ""
echo "Subscription sessions: $(find "$SUB" -maxdepth 1 -name 'local_*.json' | wc -l | tr -d ' ')"
echo "Route sessions:        $(find "$RT"  -maxdepth 1 -name 'local_*.json' | wc -l | tr -d ' ')"
echo ""
echo "Done. Re-open Claude Desktop. Both modes should now see the full history."
echo ""
echo "Note: This syncs EXISTING sessions only. New sessions created after this"
echo "      point are still isolated per account. Use realtime-symlink.sh for"
echo "      automatic sharing of future sessions."
echo ""
echo "Rollback:"
echo "    Cmd+Q quit Claude, then:"
echo "    rm -rf \"$SUP\" && mv \"$BK\" \"$SUP\""
echo "Backup location: $BK"
