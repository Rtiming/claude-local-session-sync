#!/bin/bash
# ============================================================
# Claude Local Session Sync — Step 1: Minimum Viable Verify
# ============================================================
# Purpose: Copy ONE session from the route account to the
#          subscription account to confirm cross-account loading.
# Safety:  Full backup + copy of 1 file only. No deletion.
# ============================================================
set -euo pipefail

# ─── CONFIGURATION: EDIT THESE VALUES ──────────────────────
# Find your UUIDs with:
#   ls ~/Library/Application\ Support/Claude/local-agent-mode-sessions/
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

echo "=== Claude Session Sync — Step 1: Minimum Verify ==="
echo ""

# 1) Claude must be fully quit
if pgrep -x "Claude" >/dev/null 2>&1; then
  echo "Claude Desktop is still running. Please press Cmd+Q to fully quit Claude.app first."
  echo "   (ccswitch / CC Switch can stay open — it does not matter.)"
  exit 1
fi

# 2) Validate directories exist
[ -d "$SUB" ] || { echo "Subscription directory not found: $SUB"; echo "   The account UUID may have changed. Check with: ls $SUP"; exit 1; }
[ -d "$RT"  ] || { echo "Route directory not found: $RT";        echo "   The account UUID may have changed. Check with: ls $SUP"; exit 1; }

# 3) Full backup of the sessions directory
echo "Backing up entire sessions directory:"
echo "   $BK"
cp -a "$SUP" "$BK"
echo "   Done."
echo ""

# 4) Copy 1 session from route → subscription
SESS_JSON=$(find "$RT" -maxdepth 1 -name 'local_*.json' | head -1)
[ -n "$SESS_JSON" ] || { echo "No sessions found in route account to verify."; exit 1; }
SID=$(basename "$SESS_JSON" .json)

if [ -e "$SUB/$SID.json" ]; then
  echo "Session $SID already exists in subscription directory. Skipping copy."
else
  echo "Selected verification session: $SID"
  cp -a "$RT/$SID.json" "$SUB/$SID.json"
  [ -d "$RT/$SID" ] && cp -a "$RT/$SID" "$SUB/$SID"
  echo "   Copied to subscription directory."
fi

echo ""
echo "   Subscription sessions: $(find "$SUB" -maxdepth 1 -name 'local_*.json' | wc -l | tr -d ' ')"
echo "   Route sessions:        $(find "$RT"  -maxdepth 1 -name 'local_*.json' | wc -l | tr -d ' ')"
echo ""
echo "============================================================"
echo "Next steps — manual verification:"
echo "  1) Open ccswitch, switch to SUBSCRIPTION mode, launch Claude Desktop."
echo "  2) Open Cowork (local agent mode) history list."
echo "  3) Check if a session that originally belonged to ROUTE mode appears."
echo ""
echo "  YES — visible and openable  → Cross-account sync is feasible."
echo "  NO  — invisible / error     → Please roll back and report the symptom."
echo "============================================================"
echo ""
echo "Rollback (undo this verify, restore pre-run state):"
echo "    First Cmd+Q quit Claude.app, then run:"
echo "    rm -rf \"$SUP\" && mv \"$BK\" \"$SUP\""
echo ""
echo "Backup location: $BK"
