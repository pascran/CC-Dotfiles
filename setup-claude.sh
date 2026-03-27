#!/bin/bash
# Claude Code 환경 자동 셋업
# 사용법: curl -fsSL https://raw.githubusercontent.com/pascran/dotfiles/main/setup-claude.sh | bash

set -e

echo "=== Claude Code Setup ==="

# 1. Claude Code 설치
if ! command -v claude &> /dev/null; then
    echo "[1/4] Installing Claude Code..."
    if command -v npm &> /dev/null; then
        npm install -g @anthropic-ai/claude-code
    else
        curl -fsSL https://claude.ai/install.sh | sh
    fi
else
    echo "[1/4] Claude Code already installed: $(claude --version 2>/dev/null | head -1)"
fi

# 2. settings.json
echo "[2/4] Configuring settings..."
mkdir -p ~/.claude
cat > ~/.claude/settings.json << 'SETTINGS'
{
  "extraKnownMarketplaces": {
    "everything-claude-code": {
      "source": {
        "source": "github",
        "repo": "affaan-m/everything-claude-code"
      }
    }
  },
  "enabledPlugins": {
    "everything-claude-code@everything-claude-code": true
  },
  "permissions": {
    "allow": [
      "Read",
      "Write",
      "Edit",
      "Glob",
      "Grep",
      "Bash",
      "Agent",
      "Skill",
      "WebFetch",
      "WebSearch",
      "ToolSearch",
      "NotebookEdit"
    ]
  }
}
SETTINGS

# 3. Rules
echo "[3/4] Installing rules..."
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
if [ -d "$DOTFILES_DIR/claude/rules" ]; then
    mkdir -p ~/.claude/rules
    cp -r "$DOTFILES_DIR/claude/rules/"* ~/.claude/rules/
    echo "  Rules installed"
else
    echo "  Downloading rules from GitHub..."
    TEMP=$(mktemp -d)
    git clone --depth 1 https://github.com/pascran/dotfiles.git "$TEMP/dotfiles" 2>/dev/null
    if [ -d "$TEMP/dotfiles/claude/rules" ]; then
        mkdir -p ~/.claude/rules
        cp -r "$TEMP/dotfiles/claude/rules/"* ~/.claude/rules/
        echo "  Rules installed"
    fi
    rm -rf "$TEMP"
fi

# 4. Done
echo "[4/4] Plugin installs on first Claude launch."
echo ""
echo "=== Setup Complete ==="
echo "Run 'claude login' to authenticate, then 'claude' to start."
