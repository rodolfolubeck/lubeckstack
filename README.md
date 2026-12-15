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
| Subagents | `~/.claude/agents/*.md` (`tools: Read, Bash...`, `model: haiku`) | `~/.config/devin/agents/*.md` (`allowed-tools: read, exec...`, `model: swe-2-flash-medium`) |
| Settings | `~/.claude/settings.json` | `~/.config/devin/config.json` |
| Model strategy | Sonnet main, Opus via `/advisor opus`, Haiku subagents | Devin's own models: `swe-2-medium` works, `swe-2-1-high` reviews/designs, `swe-2-flash-medium` small tasks |

`devin/config.json` turns off Devin's import of Claude files (`read_config_from.claude = false`) so `AGENTS.md` and `CLAUDE.md` are not both loaded. If you want Devin to also read a repo's `.claude/` folder, remove that key.

## Devin cloud (app.devin.ai)

The cloud agent runs in its own VM and does not read your home folder. Account-level pieces (Playbooks, Knowledge, Secrets, Blueprints) live in the web app, not in files. Skills, however, are discovered per repo: to give the cloud agent these skills, commit `skills/` into a repository as `.agents/skills/` (and `AGENTS.md` at its root, under 16 KiB). Devin's CLI does not read Knowledge, Playbooks or Secrets from your account.

## Verified / not verified

Checked on Windows with Devin CLI 3000.17 (bundled with Devin Desktop; it is not on PATH, run `...\Programs\Devin\resources\app\extensions\windsurf\devin\bin\devin.exe`) and Claude Code:
- `devin doctor` loads all 7 subagent profiles; `devin rules list` shows `devin/AGENTS.md`; `devin skills list` shows all 28 skills.
- With `read_config_from.claude = false`, Devin stops reading `~/.claude/CLAUDE.md` and `~/.claude/skills` (observed). With it on (default), it reads both, so installing the skills in `~/.claude/skills` alone would already serve Devin.
- Claude Code: repo agents, `CLAUDE.md` and `settings.json` are identical to the live config; all `SKILL.md` and agent frontmatter parse.

Model mapping (Claude role -> Devin model):

| Role | Claude Code | Devin |
|---|---|---|
| Main / implementation (`developer`, `tdd-engineer`, `comment-sicko`) | `sonnet` | `swe-2-medium` |
| Design and review (`architect`, `code-reviewer`, `security-reviewer`) | `opus` | `swe-2-1-high` |
| Small tasks (`simple-tasks`) | `haiku` | `swe-2-flash-medium` |

On a Devin **Free** account only the SWE-2 Flash family works (`swe-2-medium` and `swe-2-1-high` answer "Upgrade to Pro"). Subagents with those models then fail with "This model is no longer available for your account" (seen with `code-reviewer`). On a paid or corporate plan they should run; check `devin models` and `devin --model <name> -p "ok"` first. `devin/config.json` leaves `agent.model` unset.

Not verified (needs `devin auth login`, which this repo cannot do for you):
- Runtime behaviour of Devin subagents (tool names `read/grep/glob/edit/exec`). Models were checked with `devin models`: `opus` and `sonnet` are aliases, Haiku has no alias, so the small-task agent uses the model UID `claude-haiku-5-5-low`.
- Whether Devin ignores unknown `SKILL.md` keys at run time (they load without errors).

## Contents notes

Two vendored skills ship text templates for shell scripts (`skills/wizard/template.sh`, `skills/diagnosing-bugs/scripts/hitl-loop.template.sh`). They are source files the skills use to generate scripts, never run by this repo.

Credentials, MCP configs, hooks and status lines are machine-specific and deliberately excluded.
