#!/bin/bash
# GLM provider — domestic (open.bigmodel.cn) + international (api.z.ai)
# Config keys: GLM_CN_KEY, GLM_INTL_KEY

# Fetch raw JSON from GLM quota API (no formatting, for caching)
_glm_fetch_raw() {
    local api_url="$1" api_key="$2"
    curl -sf --max-time 5 "$api_url" \
        -H "Authorization: Bearer $api_key" \
        -H "Content-Type: application/json" 2>/dev/null
}

# Format cached JSON into a statusline line
_glm_format() {
    local label="$1" color="$2" lbl_token="$3" lbl_mcp="$4" raw_json="$5"
    echo "$raw_json" | python3 -c "
import sys, json
from datetime import datetime

try:
    limits = json.load(sys.stdin).get('data', {}).get('limits', [])
    token_limits = [x for x in limits if x.get('type') == 'TOKENS_LIMIT']
    time_limits  = [x for x in limits if x.get('type') == 'TIME_LIMIT']

    parts = []
    if token_limits:
        items = []
        for i, lim in enumerate(token_limits):
            pct = f'{lim[\"percentage\"]}%'
            reset = datetime.fromtimestamp(lim['nextResetTime'] / 1000)
            if i == 0:
                items.append(pct + ' ' + reset.strftime('%H:%M'))
            else:
                items.append(pct + ' ' + reset.strftime('%m/%d %H:%M'))
        parts.append('${lbl_token}: ' + ' | '.join(items))

    if time_limits:
        parts.append('${lbl_mcp}: ' + ' | '.join(f'{x[\"percentage\"]}%' for x in time_limits))

    if parts:
        print('${color}${label} | ' + ' | '.join(parts) + '\033[0m')
except Exception:
    pass
" 2>/dev/null
}

provider_glm_run() {
    local cache_dir="$1" cache_ttl="$2"

    if [ -n "${GLM_CN_KEY:-}" ]; then
        local raw
        raw=$(cached_fetch "$cache_dir/glm_cn.json" "$cache_ttl" \
            _glm_fetch_raw \
            "https://open.bigmodel.cn/api/monitor/usage/quota/limit" \
            "$GLM_CN_KEY")
        [ -n "$raw" ] && _glm_format \
            "$(i18n "GLM国内" "GLM CN")" $'\033[38;5;208m' \
            "$(i18n "词元" "Token")" "$(i18n "调用" "MCP")" "$raw"
    fi

    if [ -n "${GLM_INTL_KEY:-}" ]; then
        local raw
        raw=$(cached_fetch "$cache_dir/glm_intl.json" "$cache_ttl" \
            _glm_fetch_raw \
            "https://api.z.ai/api/monitor/usage/quota/limit" \
            "$GLM_INTL_KEY")
        [ -n "$raw" ] && _glm_format \
            "$(i18n "GLM国际" "GLM INTL")" $'\033[38;5;45m' \
            "$(i18n "词元" "Token")" "$(i18n "调用" "MCP")" "$raw"
    fi
}
