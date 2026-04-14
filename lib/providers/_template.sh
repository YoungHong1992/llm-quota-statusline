#!/bin/bash
# Provider template — copy this file to <provider_name>.sh and implement.
#
# Contract:
#   1. File name must be lowercase letters only, e.g. "deepseek.sh"
#   2. Must define: provider_<name>_run(cache_dir, cache_ttl)
#   3. Read API keys from variables loaded by load_config (see llm-quota.conf.example)
#   4. If key is empty, return immediately with no output
#   5. Use cached_fetch() for HTTP caching, separate raw fetch from formatting
#   6. Use i18n("中文","English") for all display labels
#   7. Output 0+ lines to stdout (one per instance), each rendered by Claude Code
#   8. Use 256-color ANSI: $'\033[38;5;Nm' for foreground
#
# Example:
#
#   _myprov_fetch_raw() {
#       local api_url="$1" api_key="$2"
#       curl -sf --max-time 5 "$api_url" \
#           -H "Authorization: Bearer $api_key" 2>/dev/null
#   }
#
#   _myprov_format() {
#       local label="$1" color="$2" raw_json="$3"
#       echo "$raw_json" | python3 -c "
#   import sys, json
#   try:
#       data = json.load(sys.stdin)
#       # ... parse and format ...
#       print('${color}${label} | ...')
#   except Exception:
#       pass
#   " 2>/dev/null
#   }
#
#   provider_myprov_run() {
#       local cache_dir="$1" cache_ttl="$2"
#       [ -z "${MYPROV_KEY:-}" ] && return 0
#       local raw
#       raw=$(cached_fetch "$cache_dir/myprov.json" "$cache_ttl" \
#           _myprov_fetch_raw "https://api.example.com/quota" "$MYPROV_KEY")
#       [ -n "$raw" ] && _myprov_format \
#           "$(i18n "我的平台" "My Platform")" $'\033[38;5;120m' "$raw"
#   }
