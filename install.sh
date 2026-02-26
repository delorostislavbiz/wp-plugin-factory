#!/bin/bash
# WP Plugin Team - Installation Script
# Creates symlinks in ~/.claude/ for the skill and agent definitions

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "Installing WP Plugin Team..."
echo ""

# Install skill
mkdir -p "$CLAUDE_DIR/skills"
if [ -L "$CLAUDE_DIR/skills/wp-team.md" ]; then
    rm "$CLAUDE_DIR/skills/wp-team.md"
fi
ln -sf "$SCRIPT_DIR/skill.md" "$CLAUDE_DIR/skills/wp-team.md"
echo "  Skill: /wp-team -> installed"

# Install agents
mkdir -p "$CLAUDE_DIR/agents"
AGENT_COUNT=0
for agent in "$SCRIPT_DIR/agents/"wp-team-*.md; do
    name=$(basename "$agent")
    if [ -L "$CLAUDE_DIR/agents/$name" ]; then
        rm "$CLAUDE_DIR/agents/$name"
    fi
    ln -sf "$agent" "$CLAUDE_DIR/agents/$name"
    echo "  Agent: $name -> installed"
    AGENT_COUNT=$((AGENT_COUNT + 1))
done

echo ""
echo "Done! Installed 1 skill and $AGENT_COUNT agents."
echo ""
echo "Usage: Type /wp-team in Claude Code followed by your plugin description."
echo "Example: /wp-team A reviews plugin with star ratings for WooCommerce"
echo ""
echo "Requirements:"
echo "  - Claude Code with Agent Teams enabled"
echo "  - CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1 in settings"
