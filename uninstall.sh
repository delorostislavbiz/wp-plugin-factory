#!/bin/bash
# WP Plugin Team - Uninstall Script
# Removes symlinks from ~/.claude/

set -e

CLAUDE_DIR="$HOME/.claude"

echo "Uninstalling WP Plugin Team..."

# Remove skill
if [ -L "$CLAUDE_DIR/skills/wp-team.md" ]; then
    rm "$CLAUDE_DIR/skills/wp-team.md"
    echo "  Removed skill: wp-team"
fi

# Remove agents
for agent in "$CLAUDE_DIR/agents/"wp-team-*.md; do
    if [ -L "$agent" ]; then
        name=$(basename "$agent")
        rm "$agent"
        echo "  Removed agent: $name"
    fi
done

echo ""
echo "Done! WP Plugin Team has been uninstalled."
