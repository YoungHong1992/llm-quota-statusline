#!/bin/bash
# MiniMax provider — domestic (minimaxi.com) + international (minimax.io)
# Config keys: MINIMAX_CN_KEY, MINIMAX_INTL_KEY
# Note: MiniMax uses "remaining" count (not used), so display = used/total

_minimax_fetch_raw() {
    local api_url="$1" api_key="$2"
    curl -sf --max-time 5 "$api_url" \
        -H "Authorization: Bearer $api_key" \
        -H "Content-Type: application/json" 2>/dev/null
}

_minimax_format() {
    local label="$1" color="$2" raw_json="$3"
    echo "$raw_json" | python3 -c "
import sys, json

try:
    models = json.load(sys.stdin).get('model_remains', [])
    if not models:
        raise SystemExit(0)

    items = []
    for m in models:
        total = m.get('current_interval_total_count', 0)
        remaining = m.get('current_interval_usage_count', 0)
        used = total - remaining if total > 0 else 0
        pct = round(used * 100 / total) if total > 0 else 0
        name = m.get('model_name', '?')
        # Abbreviate long names
        short = name.replace('MiniMax-', 'MM-').replace('-highspeed', '-HS')
        items.append(f'{short}: {used}/{total} ({pct}%)')

    if items:
        print('${color}${label} | ' + ' | '.join(items) + '\033[0m')
except Exception:
    pass
" 2>/dev/null
}

provider_minimax_run() {
    local cache_dir="$1" cache_ttl="$2"

    if [ -n "${MINIMAX_CN_KEY:-}" ]; then
        local raw
        raw=$(cached_fetch "$cache_dir/minimax_cn.json" "$cache_ttl" \
            _minimax_fetch_raw \
            "https://api.minimaxi.com/v1/api/openplatform/coding_plan/remains" \
            "$MINIMAX_CN_KEY")
        [ -n "$raw" ] && _minimax_format "$(i18n "MiniMax国内" "MiniMax CN")" $'\033[38;5;183m' "$raw"
    fi

    if [ -n "${MINIMAX_INTL_KEY:-}" ]; then
        local raw
        raw=$(cached_fetch "$cache_dir/minimax_intl.json" "$cache_ttl" \
            _minimax_fetch_raw \
            "https://api.minimax.io/v1/api/openplatform/coding_plan/remains" \
            "$MINIMAX_INTL_KEY")
        [ -n "$raw" ] && _minimax_format "$(i18n "MiniMax国际" "MiniMax INTL")" $'\033[38;5;189m' "$raw"
    fi
}
