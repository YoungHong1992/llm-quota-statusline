#!/bin/bash
# LLM Quota Statusline — main entry point
# Displays quota/usage for configured LLM providers in Claude Code's status bar.
# Configuration: ~/.claude/llm-quota.conf
# See: https://github.com/yanghong/llm-quota-statusline

# Consume stdin (Claude Code session data — not used here, but must be read)
input=$(cat)

# Resolve script directory (handles symlinks)
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0" 2>/dev/null || echo "$0")")" && pwd)"

# Source shared utilities
source "$SCRIPT_DIR/lib/common.sh"

# Load user configuration
load_config

# Discover and run all providers
for _pf in "$SCRIPT_DIR/lib/providers"/[a-z]*.sh; do
    [ -f "$_pf" ] || continue
    source "$_pf"
    _pname=$(basename "$_pf" .sh)
    "provider_${_pname}_run" "$CACHE_DIR" "$CACHE_TTL"
done
