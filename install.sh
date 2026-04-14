#!/bin/bash
# Install script for LLM Quota Statusline
# Usage: bash install.sh [--uninstall]

set -e

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0" 2>/dev/null || echo "$0")")" && pwd)"
CONF_FILE="$HOME/.claude/llm-quota.conf"
OLD_CONF_FILE="$HOME/.claude/glm-keys.conf"
SETTINGS_FILE="$HOME/.claude/settings.json"
STATUSLINE_CMD="$SCRIPT_DIR/statusline.sh"

uninstall() {
    echo "Uninstalling LLM Quota Statusline..."
    if [ -f "$SETTINGS_FILE" ]; then
        python3 -c "
import json, os
path = os.path.expanduser('$SETTINGS_FILE')
with open(path) as f:
    s = json.load(f)
if 'statusLine' in s:
    del s['statusLine']
with open(path, 'w') as f:
    json.dump(s, f, indent=2, ensure_ascii=False)
    f.write('\n')
print('  Removed statusLine from settings.json')
"
    fi
    echo "Done. Config file preserved at $CONF_FILE"
    echo "Cache can be removed with: rm -rf /tmp/llm-quota-statusline"
    exit 0
}

[ "$1" = "--uninstall" ] && uninstall

echo "Installing LLM Quota Statusline..."

# Step 1: Create config file
if [ ! -f "$CONF_FILE" ]; then
    # Migrate from old glm-keys.conf if it exists
    if [ -f "$OLD_CONF_FILE" ]; then
        echo "  Migrating existing GLM keys from $OLD_CONF_FILE"
        python3 -c "
import os, re

old = os.path.expanduser('$OLD_CONF_FILE')
new = os.path.expanduser('$CONF_FILE')

# Read old keys
keys = {}
with open(old) as f:
    for line in f:
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        m = re.match(r'^(\w+)\s*=\s*(.*)', line)
        if m:
            val = m.group(2).strip().strip('\"').strip(\"'\")
            keys[m.group(1)] = val

# Read example config as template
tmpl = os.path.join('$SCRIPT_DIR', 'llm-quota.conf.example')
with open(tmpl) as f:
    content = f.read()

# Replace empty values with migrated keys
for k, v in keys.items():
    if v:
        content = content.replace(f'{k}=', f'{k}={v}')

with open(new, 'w') as f:
    f.write(content)
print(f'  Created {new} with migrated keys')
"
    else
        cp "$SCRIPT_DIR/llm-quota.conf.example" "$CONF_FILE"
        echo "  Created config template at $CONF_FILE"
        echo "  Edit it to add your API keys!"
    fi
else
    echo "  Config already exists at $CONF_FILE (skipped)"
fi

# Step 2: Ensure statusline.sh is executable
chmod +x "$STATUSLINE_CMD"
echo "  Set statusline.sh executable"

# Step 3: Update settings.json
if [ -f "$SETTINGS_FILE" ]; then
    python3 -c "
import json, os

path = os.path.expanduser('$SETTINGS_FILE')
target = '$STATUSLINE_CMD'

with open(path) as f:
    s = json.load(f)

existing = s.get('statusLine', {}).get('command', '')
if existing and existing != target:
    print(f'  WARNING: statusLine already points to: {existing}')
    print(f'  Updating to: {target}')

s['statusLine'] = {'type': 'command', 'command': target}

with open(path, 'w') as f:
    json.dump(s, f, indent=2, ensure_ascii=False)
    f.write('\n')

print('  Updated settings.json')
"
else
    echo "  WARNING: $SETTINGS_FILE not found"
    echo "  Add this to your settings.json manually:"
    echo '  "statusLine": {"type": "command", "command": "'"$STATUSLINE_CMD"'"}'
fi

echo ""
echo "Installation complete!"
echo "Restart Claude Code to see the status line."
echo "Edit $CONF_FILE to configure your API keys."
