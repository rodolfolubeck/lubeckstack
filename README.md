# lubeckstack

Portable AI-engineering setup for **Claude Code** and **Devin**. Self-contained: plain text only (Markdown, JSON, YAML). No installer, no binaries, no downloads, no plugin marketplace, no dependencies. Copy the folders and you are done, even on a locked-down machine.

## Layout

| Folder | Goes to | Contents |
|---|---|---|
| `skills/` | `~/.claude/skills/` (Claude Code) and `~/.agents/skills/` (Devin) | 28 skills: the 27 [mattpocock skills](https://github.com/mattpocock/skills) plus [pstack](https://github.com/backnotprop/pstack) `no-comments`. Same `SKILL.md` format for both tools. |
| `claude/` | `~/.claude/` | `CLAUDE.md`, `agents/` (7 subagents), `settings.json`. |
| `devin/` | `~/.config/devin/` (Windows: `%APPDATA%\devin\`) | `AGENTS.md`, `config.json`, and `presets/` with the same 7 subagents in Devin format, once per model preset (`devin`, `anthropic`, `free`). You install **one** preset. |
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

Pick **one** model preset (see "Model presets" below): `devin`, `anthropic` or `free`.

macOS / Linux / WSL:

```bash
PRESET=devin   # or: anthropic | free
mkdir -p ~/.config/devin/agents ~/.agents
cp devin/AGENTS.md devin/config.json ~/.config/devin/
cp -r devin/presets/$PRESET/agents/. ~/.config/devin/agents/
cp -r skills ~/.agents/
```

Windows PowerShell:

```powershell
$preset = 'devin'   # or: anthropic | free
New-Item -ItemType Directory -Force "$env:APPDATA\devin\agents", "$HOME\.agents" | Out-Null
Copy-Item devin\AGENTS.md, devin\config.json "$env:APPDATA\devin\" -Force
Copy-Item "devin\presets\$preset\agents\*" "$env:APPDATA\devin\agents\" -Force
Copy-Item skills "$HOME\.agents\" -Recurse -Force
```

Already have a `config.json`? Merge the keys instead of overwriting. Changing preset later is the same copy with another name; the files in `agents/` are overwritten.

## Model presets (Devin)

Rules and agents talk about three **tiers**; the preset decides which model each tier means.

| Tier | Roles | `devin` preset | `anthropic` preset | `free` preset |
|---|---|---|---|---|
| strong | `architect`, `code-reviewer`, `security-reviewer` | `swe-2-1-high` | `opus` | `swe-2-flash-medium` |
| standard | `developer`, `tdd-engineer`, `comment-sicko` | `swe-2-medium` | `sonnet` | `swe-2-flash-medium` |
| fast | `simple-tasks` | `swe-2-flash-medium` | `claude-haiku-5-5-low` | `swe-2-flash-medium` |

- **devin**: Devin's own SWE models. Needs a paid or corporate plan.
- **anthropic**: Claude models through Devin (`opus` and `sonnet` are aliases; Haiku has none, so its model id is used). Needs a plan that allows them.
- **free**: everything on `swe-2-flash-medium`, the only family a Devin Free account can run.

Nothing detects your plan: the installed files are static, so pick the preset that matches your account. A subagent whose model your plan does not allow fails with an error (it does not fall back).

**These are only defaults.** The model of each subagent is the `model:` line in its file under `agents/` (`%APPDATA%\devin\agents\` on Windows). Edit it to any model or alias that `devin models` lists for your account. The main model is `agent.model` in `config.json` (commented out by default). The same applies to Claude Code: the `model:` line of `~/.claude/agents/*.md` and `model` in `settings.json`.

## How the two tools differ

| | Claude Code | Devin |
|---|---|---|
| Global rules | `~/.claude/CLAUDE.md` | `~/.config/devin/AGENTS.md` (also reads `~/.claude/CLAUDE.md`) |
| Skills | `~/.claude/skills/` | `~/.agents/skills/` or `~/.config/devin/skills/` |
| Subagents | `~/.claude/agents/*.md` (`tools: Read, Bash...`, `model: haiku`) | `~/.config/devin/agents/*.md` (`allowed-tools: read, exec...`, `model:` from your preset) |
| Settings | `~/.claude/settings.json` | `~/.config/devin/config.json` |
| Model strategy | Sonnet main, Opus via `/advisor opus`, Haiku subagents | strong / standard / fast tiers, mapped by the preset you install |

`devin/config.json` turns off Devin's import of Claude files (`read_config_from.claude = false`) so `AGENTS.md` and `CLAUDE.md` are not both loaded. If you want Devin to also read a repo's `.claude/` folder, remove that key.

## Devin cloud (app.devin.ai)

The cloud agent runs in its own VM and does not read your home folder. Account-level pieces (Playbooks, Knowledge, Secrets, Blueprints) live in the web app, not in files. Skills, however, are discovered per repo: to give the cloud agent these skills, commit `skills/` into a repository as `.agents/skills/` (and `AGENTS.md` at its root, under 16 KiB). Devin's CLI does not read Knowledge, Playbooks or Secrets from your account.

## Verified / not verified

Checked on Windows with Devin CLI 3000.17 (bundled with Devin Desktop; it is not on PATH, run `...\Programs\Devin\resources\app\extensions\windsurf\devin\bin\devin.exe`) and Claude Code:
- `devin doctor` loads all 7 subagent profiles; `devin rules list` shows `devin/AGENTS.md`; `devin skills list` shows all 28 skills.
- With `read_config_from.claude = false`, Devin stops reading `~/.claude/CLAUDE.md` and `~/.claude/skills` (observed). With it on (default), it reads both, so installing the skills in `~/.claude/skills` alone would already serve Devin.
- Claude Code: repo agents, `CLAUDE.md` and `settings.json` are identical to the live config; all `SKILL.md` and agent frontmatter parse.

On a Devin **Free** account `swe-2-medium` and `swe-2-1-high` answer "Upgrade to Pro", and a subagent using them fails with "This model is no longer available for your account" (seen with `code-reviewer`); use the `free` preset there. `devin/config.json` leaves `agent.model` unset (the Free plan rejects `sonnet`).

Seen working: a subagent run on `swe-2-flash-medium` using the tool name `read`. Models were checked with `devin models`: `opus` and `sonnet` are aliases, Haiku has no alias, so the `anthropic` preset uses the model UID `claude-haiku-5-5-low`.

Not verified:
- The `devin` and `anthropic` presets in execution (they need a paid or corporate plan), and the tool names `grep`, `glob`, `edit`, `exec`.
- Whether Devin ignores unknown `SKILL.md` keys at run time (they load without errors).

## Contents notes

Two vendored skills ship text templates for shell scripts (`skills/wizard/template.sh`, `skills/diagnosing-bugs/scripts/hitl-loop.template.sh`). They are source files the skills use to generate scripts, never run by this repo.

Credentials, MCP configs, hooks and status lines are machine-specific and deliberately excluded.
