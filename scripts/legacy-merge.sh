#!/bin/bash
# ============================================================
# DEPRECATED — Legacy Directory Merge Script
# ============================================================
# This script was based on the incorrect assumption that
# ccswitch's routing mode uses a separate "Claude-3p" data
# directory. Modern ccswitch does NOT do this; it reuses the
# same ~/Library/Application Support/Claude directory and
# only swaps the provider/profile internally.
#
# Using this script on a modern ccswitch setup will either
# do nothing useful or create incorrect symlink structures.
#
# For current workflows, use:
#   step1-verify.sh       → test feasibility
#   step2-bidirectional.sh → one-time sync
#   realtime-symlink.sh   → permanent sharing
# ============================================================
echo "This script is DEPRECATED and kept for reference only."
echo "See README.md for the recommended modern workflow."
exit 1
