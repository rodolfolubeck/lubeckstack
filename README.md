# lubeckstack

My portable Claude Code setup for AI engineering: the same behaviour on any machine.

## What it installs

| File | Purpose |
|---|---|
| `claude/CLAUDE.md` | Global working agreement: coordinator role, ANALYZE→DELIVER workflow, mandatory TDD, review/security gates, cost rules. |
| `claude/agents/*.md` | Six specialised subagents: `architect` (opus), `tdd-engineer`, `developer` (sonnet), `simple-tasks` (haiku), `code-reviewer`, `security-reviewer` (opus). |
| `claude/settings.json` | Portable settings: Sonnet as main model, Haiku as default subagent model, auto permission mode, plugins. |

Model strategy ("the expensive one thinks, the cheap one works"): Sonnet works, Opus advises at three points (before settling a plan, on recurring errors, before declaring done), Haiku handles small tasks.

## Install

Windows (PowerShell):

```powershell
git clone git@github.com:rodolfolubeck/lubeckstack.git
cd lubeckstack
.\install.ps1
```

Linux / macOS / WSL / Git Bash (needs `python3`):

```bash
git clone git@github.com:rodolfolubeck/lubeckstack.git
cd lubeckstack
./install.sh
```

Both scripts back up what they overwrite (`*.bak-<timestamp>`) and **merge** `settings.json`: the keys in this repo win, while machine-specific ones (hooks, status line) stay untouched. Pass a different target directory to try it without touching `~/.claude`.

Then start Claude Code and run once:

```
/advisor opus
```

## Not included on purpose

Credentials, `.mcp.json`, hooks and status line (machine-specific), and personal skills/data. Never commit API keys here; `.gitignore` blocks the usual files.

## Updating

Edit the files under `claude/`, commit, push; run the installer on the other machines after `git pull`.
