# lubeckstack

Portable AI-engineering setup for **Claude Code** and **Devin**. Self-contained: plain text only (Markdown, JSON, YAML). No installer, no binaries, no downloads, no plugin marketplace, no dependencies. Copy the folders and you are done, even on a locked-down machine.

## Layout

| Folder | Goes to | Contents |
|---|---|---|
| `skills/` | `~/.claude/skills/` (Claude Code) and `~/.agents/skills/` (Devin) | 28 skills: the 27 [mattpocock skills](https://github.com/mattpocock/skills) plus [pstack](https://github.com/backnotprop/pstack) `no-comments`. Same `SKILL.md` format for both tools. |
| `claude/` | `~/.claude/` | `CLAUDE.md`, `agents/` (7 subagents), `settings.json`. |
| `devin/` | `~/.config/devin/` (Windows: `%APPDATA%\devin\`) | `AGENTS.md`, `agents/` (same 7 subagents in Devin format), `config.json`. |
| `third-party/` | not installed | Licenses and notices for vendored skills (MIT). |

## Install: Claude Code

macOS / Linux / WSL / Git Bash:

```bash
mkdir -p ~/.claude && cp -r claude/. ~/.claude/ && cp -r skills ~/.claude/
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force "$HOME\.claude" | Out-Null
Copy-Item claude\* "$HOME\.claude\" -Recurse -Force
Copy-Item skills "$HOME\.claude\" -Recurse -Force
```

Already have a `settings.json`? Merge instead of overwriting (it also holds hooks and status line). Then start Claude Code and run `/advisor opus` once.

## Install: Devin (CLI / Devin Local)

macOS / Linux / WSL:

```bash
mkdir -p ~/.config/devin ~/.agents && cp -r devin/. ~/.config/devin/ && cp -r skills ~/.agents/
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force "$env:APPDATA\devin", "$HOME\.agents" | Out-Null
Copy-Item devin\* "$env:APPDATA\devin\" -Recurse -Force
Copy-Item skills "$HOME\.agents\" -Recurse -Force
```

Already have a `config.json`? Merge the keys instead of overwriting.

## How the two tools differ

| | Claude Code | Devin |
|---|---|---|
| Global rules | `~/.claude/CLAUDE.md` | `~/.config/devin/AGENTS.md` (also reads `~/.claude/CLAUDE.md`) |
| Skills | `~/.claude/skills/` | `~/.agents/skills/` or `~/.config/devin/skills/` |
| Subagents | `~/.claude/agents/*.md` (`tools: Read, Bash...`, `model: haiku`) | `~/.config/devin/agents/*.md` (`allowed-tools: read, exec...`, `model: swe`) |
| Settings | `~/.claude/settings.json` | `~/.config/devin/config.json` |
| Model strategy | Sonnet main, Opus via `/advisor opus`, Haiku subagents | Sonnet main, Opus subagents for review/design, `swe` for small tasks |

`devin/config.json` turns off Devin's import of Claude files (`read_config_from.claude = false`) so `AGENTS.md` and `CLAUDE.md` are not both loaded. If you want Devin to also read a repo's `.claude/` folder, remove that key.

## Devin cloud (app.devin.ai)

The cloud agent runs in its own VM and does not read your home folder. Account-level pieces (Playbooks, Knowledge, Secrets, Blueprints) live in the web app, not in files. Skills, however, are discovered per repo: to give the cloud agent these skills, commit `skills/` into a repository as `.agents/skills/` (and `AGENTS.md` at its root, under 16 KiB). Devin's CLI does not read Knowledge, Playbooks or Secrets from your account.

## Not verified

Written from the Devin and Claude Code documentation, not tested on a Devin install:
- Devin subagent tool names (`read, grep, glob, edit, exec`) and the `swe` alias; Claude-style names are not documented there.
- Whether Devin ignores unknown `SKILL.md` keys (for example `disable-model-invocation`) and loads supporting `references/` files.
- Haiku is not a documented Devin alias, so small tasks use `swe` there.

## Contents notes

Two vendored skills ship text templates for shell scripts (`skills/wizard/template.sh`, `skills/diagnosing-bugs/scripts/hitl-loop.template.sh`). They are source files the skills use to generate scripts, never run by this repo.

Credentials, MCP configs, hooks and status lines are machine-specific and deliberately excluded.
