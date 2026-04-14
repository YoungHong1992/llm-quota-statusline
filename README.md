# LLM Quota Statusline

Display real-time quota usage for LLM providers (GLM, MiniMax, Kimi) in Claude Code's status bar.

## Features

- **Multi-provider**: GLM (CN + INTL), MiniMax, Kimi/Moonshot — only shows providers with configured API keys
- **Extensible**: Add new providers by creating a single bash file
- **i18n**: Auto-detects system language, displays Chinese (词元/余额) or English (Token/Balance)
- **Cached**: 60-second file cache avoids redundant API calls (statusline refreshes every ~300ms)
- **Zero dependencies**: Only requires `curl` and `python3`

## Preview

```
GLM CN | Token: 59% 10:19 | MCP: 12%
GLM INTL | Token: 24% 11:49 | 52% 04/15 02:47 | MCP: 1%
MiniMax | MM-M2.7-HS: 75/100 (75%) | MM-Text-01: 50/200 (25%)
Kimi CN | Bal: $49.59 | Voucher: $46.59
```

## Quick Start

### 1. Clone & Install

```bash
git clone https://github.com/yanghong/llm-quota-statusline.git
cd llm-quota-statusline
bash install.sh
```

### 2. Configure API Keys

Edit `~/.claude/llm-quota.conf`:

```ini
# --- GLM (Zhipu) ---
GLM_CN_KEY=your_cn_key_here
GLM_INTL_KEY=your_intl_key_here

# --- MiniMax ---
MINIMAX_CN_KEY=your_cn_key_here
MINIMAX_INTL_KEY=your_intl_key_here

# --- Kimi / Moonshot ---
KIMI_CN_KEY=your_cn_key_here
KIMI_INTL_KEY=your_intl_key_here
```

Only fill in keys for providers you want to monitor. Leave empty to skip.

### 3. Restart Claude Code

Exit and relaunch. The status bar will appear at the bottom.

## Provider Details

| Provider | Config Keys | API Source |
|----------|------------|------------|
| GLM CN | `GLM_CN_KEY` | open.bigmodel.cn |
| GLM INTL | `GLM_INTL_KEY` | api.z.ai |
| MiniMax CN | `MINIMAX_CN_KEY` | api.minimaxi.com |
| MiniMax INTL | `MINIMAX_INTL_KEY` | api.minimax.io |
| Kimi CN | `KIMI_CN_KEY` | api.moonshot.cn |
| Kimi INTL | `KIMI_INTL_KEY` | api.moonshot.ai |

### Where to get API keys

- **GLM CN**: https://open.bigmodel.cn/usercenter/apikeys
- **GLM INTL**: https://api.z.ai/apikeys
- **MiniMax CN**: https://platform.minimaxi.com/
- **MiniMax INTL**: https://platform.minimax.io/
- **Kimi CN**: https://platform.moonshot.cn/console/api-keys
- **Kimi INTL**: https://platform.kimi.ai/

## Add a New Provider

1. Copy `lib/providers/_template.sh` to `lib/providers/<name>.sh`
2. Implement `provider_<name>_run(cache_dir, cache_ttl)`
3. Add your config key to `~/.claude/llm-quota.conf`
4. Restart Claude Code

The main script auto-discovers providers matching `lib/providers/[a-z]*.sh`.

## Configuration

| File | Purpose |
|------|---------|
| `~/.claude/llm-quota.conf` | API keys for each provider |
| `~/.claude/settings.json` | Claude Code statusline config (managed by install.sh) |
| `/tmp/llm-quota-statusline/` | Cache directory (auto-cleaned on restart) |

Cache TTL is 60 seconds by default. To change it, edit `CACHE_TTL` in `lib/common.sh`.

## Uninstall

```bash
bash install.sh --uninstall
```

This removes the statusline config from `settings.json`. Your API keys and cache are preserved.

## License

MIT
