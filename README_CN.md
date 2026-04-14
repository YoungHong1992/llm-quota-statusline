# LLM 配额状态栏

在 Claude Code 底部状态栏实时显示 LLM 服务商的配额用量。

## 功能

- **多平台**: GLM（国内 + 国际）、MiniMax、Kimi/月之暗面 — 仅显示已配置 API Key 的平台
- **可扩展**: 添加新平台只需创建一个 bash 文件
- **国际化**: 自动检测系统语言，显示中文（词元/余额）或英文（Token/Balance）
- **缓存优化**: 60 秒文件缓存，避免冗余 API 调用（状态栏约 300ms 刷新一次）
- **零依赖**: 只需要 `curl` 和 `python3`

## 效果预览

```
GLM国内 | 词元: 59% 10:19 | 调用: 12%
GLM国际 | 词元: 24% 11:49 | 52% 04/15 02:47 | 调用: 1%
MiniMax | MM-M2.7-HS: 75/100 (75%) | MM-Text-01: 50/200 (25%)
Kimi国内 | 余额: $49.59 | 代金券: $46.59
```

## 快速开始

### 1. 克隆并安装

```bash
git clone https://github.com/yanghong/llm-quota-statusline.git
cd llm-quota-statusline
bash install.sh
```

### 2. 配置 API Key

编辑 `~/.claude/llm-quota.conf`：

```ini
# --- GLM（智谱）---
GLM_CN_KEY=你的国内版key
GLM_INTL_KEY=你的国际版key

# --- MiniMax ---
MINIMAX_CN_KEY=你的国内版key
MINIMAX_INTL_KEY=你的国际版key

# --- Kimi / 月之暗面 ---
KIMI_CN_KEY=你的国内版key
KIMI_INTL_KEY=你的国际版key
```

只填写你想监控的平台 Key，留空则跳过。

### 3. 重启 Claude Code

退出并重新启动，底部即可看到状态栏。

## 平台详情

| 平台 | 配置项 | API 来源 |
|------|--------|----------|
| GLM 国内 | `GLM_CN_KEY` | open.bigmodel.cn |
| GLM 国际 | `GLM_INTL_KEY` | api.z.ai |
| MiniMax 国内 | `MINIMAX_CN_KEY` | api.minimaxi.com |
| MiniMax 国际 | `MINIMAX_INTL_KEY` | api.minimax.io |
| Kimi 国内 | `KIMI_CN_KEY` | api.moonshot.cn |
| Kimi 国际 | `KIMI_INTL_KEY` | api.moonshot.ai |

### 获取 API Key

- **GLM 国内**: https://open.bigmodel.cn/usercenter/apikeys
- **GLM 国际**: https://api.z.ai/apikeys
- **MiniMax 国内**: https://platform.minimaxi.com/
- **MiniMax 国际**: https://platform.minimax.io/
- **Kimi 国内**: https://platform.moonshot.cn/console/api-keys
- **Kimi 国际**: https://platform.kimi.ai/

## 添加新平台

1. 复制 `lib/providers/_template.sh` 为 `lib/providers/<平台名>.sh`
2. 实现 `provider_<平台名>_run(cache_dir, cache_ttl)` 函数
3. 在 `~/.claude/llm-quota.conf` 中添加对应的 Key 配置
4. 重启 Claude Code

主脚本会自动发现 `lib/providers/[a-z]*.sh` 文件并加载。

## 配置文件

| 文件 | 用途 |
|------|------|
| `~/.claude/llm-quota.conf` | 各平台 API Key |
| `~/.claude/settings.json` | Claude Code 状态栏配置（install.sh 自动管理） |
| `/tmp/llm-quota-statusline/` | 缓存目录（重启自动清理） |

缓存刷新间隔默认 60 秒。如需修改，编辑 `lib/common.sh` 中的 `CACHE_TTL`。

## 卸载

```bash
bash install.sh --uninstall
```

仅移除 settings.json 中的状态栏配置。API Key 和缓存文件保留。

## 许可证

MIT
