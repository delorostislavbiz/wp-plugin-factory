# WP Plugin Team

A Claude Code framework that spawns a team of 5 AI agents to collaboratively build WordPress plugins.

## How It Works

1. Run `/wp-team` in Claude Code
2. Describe your plugin idea
3. The team plans, builds, tests, and packages your plugin
4. You approve at key checkpoints

## Team Roles

| Role | Responsibility |
|------|---------------|
| **Architect** (Lead) | Planning, task decomposition, code review |
| **Backend Dev** | PHP, WP hooks, database, REST API |
| **Frontend Dev** | JS, CSS, Gutenberg blocks, Interactivity API |
| **QA Engineer** | PHPUnit, integration tests, E2E |
| **DevOps** | Build, packaging, CI, WP Playground |

## Installation

### Quick Install (symlinks)

```bash
git clone https://github.com/delorostislavbiz/wp-plugin-factory.git
cd wp-plugin-team
chmod +x install.sh
./install.sh
```

### Manual Install

Copy `skill.md` to `~/.claude/skills/wp-team.md` and all files from `agents/` to `~/.claude/agents/`.

## Workflow

```
Phase 1: Planning (Architect)
    -> CHECKPOINT: approve plan
Phase 2: Implementation (Backend + Frontend in parallel)
    -> CHECKPOINT: review scaffold
Phase 3: Testing and Review (QA + Architect)
    -> CHECKPOINT: confirm tests pass
Phase 4: Packaging (DevOps)
    -> CHECKPOINT: plugin ready
```

## Requirements

- Claude Code with Agent Teams enabled
- `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` in settings

## License

MIT
