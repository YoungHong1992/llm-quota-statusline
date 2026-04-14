#!/bin/bash
# Common utilities for LLM Quota Statusline
# Provides: config loading, caching, i18n, stat compatibility

# --- Constants ---
CACHE_DIR="/tmp/llm-quota-statusline"
CACHE_TTL=60
CONF_FILE="$HOME/.claude/llm-quota.conf"
mkdir -p "$CACHE_DIR"

# --- Stat compatibility (GNU vs BSD) ---
if stat --version &>/dev/null 2>&1; then
    _stat_mtime() { stat -c %Y "$1"; }
else
    _stat_mtime() { stat -f %m "$1"; }
fi

# --- Config loading ---
# Reads KEY=VALUE from CONF_FILE. Only whitelisted keys are accepted.
# Comments (#) and blank lines are skipped. Quoted values are unquoted.
_CONFIG_KEYS="GLM_CN_KEY GLM_INTL_KEY MINIMAX_CN_KEY MINIMAX_INTL_KEY KIMI_CN_KEY KIMI_INTL_KEY"

load_config() {
    [ -f "$CONF_FILE" ] || return 0
    while IFS='=' read -r _ckey _cval; do
        # Trim whitespace
        _ckey="${_ckey%% *}" ; _ckey="${_ckey##* }"
        # Skip comments and blank lines
        case "$_ckey" in '#'*|'') continue ;; esac
        # Only accept whitelisted keys
        case " $_CONFIG_KEYS " in
            *" $_ckey "*) ;;
            *) continue ;;
        esac
        # Strip surrounding quotes
        _cval="${_cval%\"}" ; _cval="${_cval#\"}"
        _cval="${_cval%\'}" ; _cval="${_cval#\'}"
        eval "$_ckey=\$_cval"
    done < <(grep -v '^\s*#' "$CONF_FILE" | grep -v '^\s*$')
}

# --- Caching ---
# Usage: cached_fetch <cache_file> <ttl> <callback_command...>
# On cache hit: outputs cached content. On miss: runs callback, caches and outputs result.
cached_fetch() {
    local cache_file="$1" cache_ttl="$2"
    shift 2

    if [ -f "$cache_file" ]; then
        local now mtime
        now=$(date +%s)
        mtime=$(_stat_mtime "$cache_file")
        if [ $(( now - mtime )) -lt "$cache_ttl" ]; then
            cat "$cache_file"
            return 0
        fi
    fi

    local result
    result=$("$@")
    if [ -n "$result" ]; then
        echo "$result" > "$cache_file"
        echo "$result"
    fi
}

# --- i18n ---
# Detect language from LANG environment variable.
# Usage: i18n "Chinese text" "English text"
_detect_lang() {
    case "${LANG:-}" in
        zh_CN*|zh_TW*|zh_HK*|zh_SG*|zh*) echo "zh" ;;
        *) echo "en" ;;
    esac
}
LLM_LANG="$(_detect_lang)"

i18n() {
    [ "$LLM_LANG" = "zh" ] && echo "$1" || echo "${2:-$1}"
}
