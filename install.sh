#!/bin/bash

set -e

echo "🚀 Running dotfiles installation..."

# Determine the dotfiles directory
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Symlink .zshrc from dotfiles repo to home directory
echo "📝 Installing .zshrc..."
if [ -f "$DOTFILES_DIR/.zshrc" ]; then
    ln -sf "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"
    echo "✅ .zshrc symlinked"
else
    echo "⚠️  .zshrc not found in dotfiles directory"
fi

# Change default shell to zsh first
if [ "$SHELL" != "$(which zsh)" ]; then
    echo "🔧 Setting zsh as default shell..."
    sudo chsh -s $(which zsh) $(whoami) 2>/dev/null || chsh -s $(which zsh)
    echo "✅ Default shell changed to zsh (reconnect to apply)"
else
    echo "ℹ️  zsh is already the default shell"
fi

# Install Antigen if not already installed
if [ ! -f "$HOME/antigen.zsh" ]; then
    echo "📦 Installing Antigen..."
    curl -L git.io/antigen > "$HOME/antigen.zsh"
    echo "✅ Antigen installed"
else
    echo "ℹ️  Antigen already installed"
fi

# Install fzf for command and history search
if command -v fzf >/dev/null 2>&1; then
    echo "ℹ️  fzf is already installed"
elif command -v brew >/dev/null 2>&1; then
    echo "📦 Installing fzf..."
    brew install fzf
    echo "✅ fzf installed"
else
    echo "⚠️  Homebrew is not installed; skipping fzf installation"
fi

# Install iTerm2 Shell Integration
echo "📦 Installing iTerm2 Shell Integration..."
if [ ! -f "$HOME/.iterm2_shell_integration.zsh" ]; then
    curl -L https://iterm2.com/shell_integration/zsh -o "$HOME/.iterm2_shell_integration.zsh"
    echo "✅ iTerm2 Shell Integration installed"
else
    echo "ℹ️  iTerm2 Shell Integration already installed"
fi

# Load iTerm2 preferences from the dotfiles repo (macOS only)
if [ "$(uname)" = "Darwin" ] && [ -f "$DOTFILES_DIR/iterm2/com.googlecode.iterm2.plist" ]; then
    echo "🔧 Configuring iTerm2 to load preferences from dotfiles..."
    defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$DOTFILES_DIR/iterm2"
    defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
    echo "✅ iTerm2 preferences configured (restart iTerm2 to apply)"
fi

# Private agent instructions (skills + Claude Code instructions): clone (or update),
# symlink ~/.copilot/skills and ~/.copilot/copilot-instructions.md, and import
# claude/CLAUDE.md from ~/.claude/CLAUDE.md
# Clone over the github-personal SSH alias if this machine has one; otherwise over HTTPS,
# which works when git's credential helper (gh) is signed in as hectorsector
if grep -qE '^[[:space:]]*Host([[:space:]]+[^[:space:]]+)*[[:space:]]+github-personal([[:space:]]|$)' "$HOME/.ssh/config" 2>/dev/null; then
    GITHUB_PREFIX="git@github-personal:"
else
    GITHUB_PREFIX="https://github.com/"
fi
AGENT_REPO="${GITHUB_PREFIX}hectorsector/agent-instructions.git"
AGENT_DIR="$HOME/hectorsector/agent-instructions"
SKILLS_DIR="$AGENT_DIR"
echo "🧠 Installing private agent instructions..."
if [ -d "$AGENT_DIR/.git" ]; then
    git -C "$AGENT_DIR" pull --ff-only --quiet || echo "⚠️  Could not update $AGENT_DIR"
else
    mkdir -p "$(dirname "$AGENT_DIR")"
    if ! git clone --quiet "$AGENT_REPO" "$AGENT_DIR" 2>/dev/null; then
        echo "⚠️  Could not clone $AGENT_REPO (no access?); skipping agent instructions"
    fi
fi

# skills/cflya-pr-review links into a clone of cflya/.github
CFLYA_DIR="$HOME/hectorsector/cflya/.github"
if [ -L "$AGENT_DIR/skills/cflya-pr-review" ]; then
    if [ -d "$CFLYA_DIR/.git" ]; then
        git -C "$CFLYA_DIR" pull --ff-only --quiet || echo "⚠️  Could not update $CFLYA_DIR"
    else
        mkdir -p "$(dirname "$CFLYA_DIR")"
        git clone --quiet "${GITHUB_PREFIX}cflya/.github.git" "$CFLYA_DIR" 2>/dev/null \
            || echo "⚠️  Could not clone cflya/.github; the cflya-pr-review skill won't load"
    fi
fi

if [ -f "$AGENT_DIR/claude/CLAUDE.md" ]; then
    CLAUDE_IMPORT="@~/hectorsector/agent-instructions/claude/CLAUDE.md"
    mkdir -p "$HOME/.claude"
    touch "$HOME/.claude/CLAUDE.md"
    if ! grep -qxF "$CLAUDE_IMPORT" "$HOME/.claude/CLAUDE.md"; then
        printf '\n%s\n' "$CLAUDE_IMPORT" >> "$HOME/.claude/CLAUDE.md"
        echo "✅ ~/.claude/CLAUDE.md imports claude/CLAUDE.md"
    fi
fi

# Machine-specific Claude Code notes, imported only on the machine they're named for
MACHINE_NOTES="claude/machines/$(hostname -s).md"
if [ -f "$AGENT_DIR/$MACHINE_NOTES" ]; then
    MACHINE_IMPORT="@~/hectorsector/agent-instructions/$MACHINE_NOTES"
    if ! grep -qxF "$MACHINE_IMPORT" "$HOME/.claude/CLAUDE.md"; then
        printf '\n%s\n' "$MACHINE_IMPORT" >> "$HOME/.claude/CLAUDE.md"
        echo "✅ ~/.claude/CLAUDE.md imports $MACHINE_NOTES"
    fi
fi

# Claude Code-only skills: link each one into ~/.claude/skills. The folder can't be linked
# whole because Claude Code writes its own synced/ folder there. Backups go outside it so
# Claude Code doesn't load them as duplicate skills.
if [ -d "$AGENT_DIR/claude/skills" ]; then
    mkdir -p "$HOME/.claude/skills"
    for SKILL in "$AGENT_DIR"/claude/skills/*/; do
        [ -d "$SKILL" ] || continue
        NAME=$(basename "$SKILL")
        DEST="$HOME/.claude/skills/$NAME"
        if [ -e "$DEST" ] && [ ! -L "$DEST" ]; then
            BACKUP="$HOME/.claude/skills-backup/$NAME.$(date +%Y%m%d%H%M%S)"
            mkdir -p "$HOME/.claude/skills-backup"
            mv "$DEST" "$BACKUP"
            echo "ℹ️  Existing ~/.claude/skills/$NAME moved to $BACKUP"
        fi
        ln -sfn "${SKILL%/}" "$DEST"
        echo "✅ ~/.claude/skills/$NAME symlinked"
    done
fi

if [ -d "$SKILLS_DIR/skills" ]; then
    mkdir -p "$HOME/.copilot"
    if [ -d "$HOME/.copilot/skills" ] && [ ! -L "$HOME/.copilot/skills" ]; then
        BACKUP="$HOME/.copilot/skills.backup.$(date +%Y%m%d%H%M%S)"
        mv "$HOME/.copilot/skills" "$BACKUP"
        echo "ℹ️  Existing ~/.copilot/skills moved to $BACKUP"
    fi
    ln -sfn "$SKILLS_DIR/skills" "$HOME/.copilot/skills"
    echo "✅ ~/.copilot/skills symlinked"
fi

if [ -f "$AGENT_DIR/shared/instructions.md" ]; then
    mkdir -p "$HOME/.copilot"
    COPILOT_INSTRUCTIONS="$HOME/.copilot/copilot-instructions.md"
    if [ -f "$COPILOT_INSTRUCTIONS" ] && [ ! -L "$COPILOT_INSTRUCTIONS" ]; then
        BACKUP="$COPILOT_INSTRUCTIONS.backup.$(date +%Y%m%d%H%M%S)"
        mv "$COPILOT_INSTRUCTIONS" "$BACKUP"
        echo "ℹ️  Existing ~/.copilot/copilot-instructions.md moved to $BACKUP"
    fi
    ln -sfn "$AGENT_DIR/shared/instructions.md" "$COPILOT_INSTRUCTIONS"
    echo "✅ ~/.copilot/copilot-instructions.md symlinked"
fi

# gh-as runs one gh command as a stored account without switching the active one
if [ -x "$AGENT_DIR/bin/gh-as" ]; then
    mkdir -p "$HOME/.local/bin"
    ln -sfn "$AGENT_DIR/bin/gh-as" "$HOME/.local/bin/gh-as"
    echo "✅ ~/.local/bin/gh-as symlinked"
fi

# issue-start and issue-finish open and clean up a Herdr space per GitHub issue
for tool in issue-start issue-finish; do
    if [ -x "$AGENT_DIR/bin/$tool" ]; then
        mkdir -p "$HOME/.local/bin"
        if [ -e "$HOME/.local/bin/$tool" ] && [ ! -L "$HOME/.local/bin/$tool" ]; then
            BACKUP="$HOME/.local/bin/$tool.backup.$(date +%Y%m%d%H%M%S)"
            mv "$HOME/.local/bin/$tool" "$BACKUP"
            echo "ℹ️  Existing ~/.local/bin/$tool moved to $BACKUP"
        fi
        ln -sfn "$AGENT_DIR/bin/$tool" "$HOME/.local/bin/$tool"
        echo "✅ ~/.local/bin/$tool symlinked"
    fi
done

# OpenCode reads skills from ~/.config/opencode/skills, global instructions from
# ~/.config/opencode/AGENTS.md, subagents from ~/.config/opencode/agents, and config from
# ~/.config/opencode/opencode.json
OPENCODE_DIR="$HOME/.config/opencode"
for LINK in "skills:$SKILLS_DIR/skills" "AGENTS.md:$AGENT_DIR/shared/instructions.md" "agents:$AGENT_DIR/opencode/agents" "opencode.json:$AGENT_DIR/opencode/opencode.json"; do
    NAME="${LINK%%:*}"
    TARGET="${LINK#*:}"
    [ -e "$TARGET" ] || continue
    mkdir -p "$OPENCODE_DIR"
    if [ -e "$OPENCODE_DIR/$NAME" ] && [ ! -L "$OPENCODE_DIR/$NAME" ]; then
        BACKUP="$OPENCODE_DIR/$NAME.backup.$(date +%Y%m%d%H%M%S)"
        mv "$OPENCODE_DIR/$NAME" "$BACKUP"
        echo "ℹ️  Existing ~/.config/opencode/$NAME moved to $BACKUP"
    fi
    ln -sfn "$TARGET" "$OPENCODE_DIR/$NAME"
    echo "✅ ~/.config/opencode/$NAME symlinked"
done

# The issue-pin OpenCode plugin shows the terminal's issue in the session sidebar. Linked by
# itself because ~/.config/opencode/plugins also holds plugins installed by other tools.
if [ -d "$AGENT_DIR/opencode/plugins/issue-pin" ]; then
    mkdir -p "$HOME/.config/opencode/plugins"
    PIN="$HOME/.config/opencode/plugins/issue-pin"
    if [ -e "$PIN" ] && [ ! -L "$PIN" ]; then
        BACKUP="$PIN.backup.$(date +%Y%m%d%H%M%S)"
        mv "$PIN" "$BACKUP"
        echo "ℹ️  Existing ~/.config/opencode/plugins/issue-pin moved to $BACKUP"
    fi
    ln -sfn "$AGENT_DIR/opencode/plugins/issue-pin" "$PIN"
    echo "✅ ~/.config/opencode/plugins/issue-pin symlinked"
fi

echo "✅ Dotfiles installation complete!"
