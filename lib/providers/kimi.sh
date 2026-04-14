#!/bin/bash
# Kimi / Moonshot provider — domestic (api.moonshot.cn) + international (api.moonshot.ai)
# Config keys: KIMI_CN_KEY, KIMI_INTL_KEY
# Note: Kimi returns balance in CNY, not percentages

_kimi_fetch_raw() {
    local api_url="$1" api_key="$2"
    curl -sf --max-time 5 "$api_url" \
        -H "Authorization: Bearer $api_key" 2>/dev/null
}

_kimi_format() {
    local label="$1" color="$2" label_bal="$3" label_voucher="$4" label_cash="$5" raw_json="$6"
    echo "$raw_json" | python3 -c "
import sys, json

try:
    data = json.load(sys.stdin)
    if not data.get('status', False):
        raise SystemExit(0)
    d = data.get('data', {})
    avail = d.get('available_balance')
    if avail is None:
        raise SystemExit(0)

    parts = [f'${label_bal}: \${avail:.2f}']
    voucher = d.get('voucher_balance', 0)
    cash = d.get('cash_balance', 0)
    if voucher > 0:
        parts.append(f'${label_voucher}: \${voucher:.2f}')
    if cash > 0 and abs(cash - (avail - voucher)) > 0.01:
        parts.append(f'${label_cash}: \${cash:.2f}')

    if parts:
        print('${color}${label} | ' + ' | '.join(parts) + '\033[0m')
except Exception:
    pass
" 2>/dev/null
}

provider_kimi_run() {
    local cache_dir="$1" cache_ttl="$2"

    if [ -n "${KIMI_CN_KEY:-}" ]; then
        local raw
        raw=$(cached_fetch "$cache_dir/kimi_cn.json" "$cache_ttl" \
            _kimi_fetch_raw \
            "https://api.moonshot.cn/v1/users/me/balance" \
            "$KIMI_CN_KEY")
        [ -n "$raw" ] && _kimi_format \
            "$(i18n "Kimi国内" "Kimi CN")" \
            $'\033[38;5;200m' \
            "$(i18n "余额" "Bal")" \
            "$(i18n "代金券" "Voucher")" \
            "$(i18n "现金" "Cash")" \
            "$raw"
    fi

    if [ -n "${KIMI_INTL_KEY:-}" ]; then
        local raw
        raw=$(cached_fetch "$cache_dir/kimi_intl.json" "$cache_ttl" \
            _kimi_fetch_raw \
            "https://api.moonshot.ai/v1/users/me/balance" \
            "$KIMI_INTL_KEY")
        [ -n "$raw" ] && _kimi_format \
            "$(i18n "Kimi国际" "Kimi INTL")" \
            $'\033[38;5;213m' \
            "$(i18n "余额" "Bal")" \
            "$(i18n "代金券" "Voucher")" \
            "$(i18n "现金" "Cash")" \
            "$raw"
    fi
}
