# lubeckstack

Portable AI-engineering setup for **Claude Code** and **Devin**. Self-contained: plain text only (Markdown, JSON, YAML). No installer, no binaries, no downloads, no plugin marketplace, no dependencies. Copy the folders and you are done, even on a locked-down machine.

How it works: see [docs/WORKFLOW.md](docs/WORKFLOW.md) (workflow loop, agent roles and model tiers, with diagrams).

No git access on the target machine? [REBUILD.md](REBUILD.md) is a single file that carries every other file of this repo byte for byte, with checksums, so an agent can recreate the whole tree from it. It only recreates the files: applying the setup to Claude Code or Devin and creating a product workspace are separate steps (below).

## Layout

| Folder | Goes to | Contents |
|---|---|---|
| `skills/` | `~/.claude/skills/` (Claude Code) and `~/.agents/skills/` (Devin) | 28 skills: the 27 [mattpocock skills](https://github.com/mattpocock/skills) plus [pstack](https://github.com/backnotprop/pstack) `no-comments`. Same `SKILL.md` format for both tools. |
| `claude/` | `~/.claude/` | `CLAUDE.md`, `agents/` (7 subagents), `settings.json`. |
| `devin/` | `~/.config/devin/` (Windows: `%APPDATA%\devin\`) | `AGENTS.md`, `config.json`, and `presets/` with the same 7 subagents in Devin format, once per model preset (`devin`, `anthropic`, `free`). You install **one** preset. |
| `workspace/` | copied into a **product workspace**, not into your home folder | The multi-repository workspace kit: the `workspace-init` and `bootstrap` skills with their templates, and the instructions. See [Product workspace](#product-workspace-several-repositories-one-product). |
| `third-party/` | not installed | Licenses and notices for vendored skills (MIT). |

## Prerequisites

Claude Code and/or Devin CLI must already be installed and working on the machine (`claude` and `devin` available in a terminal); `git` is only needed to clone this repo. This repo configures them; it does not install them.

## Ask an agent to apply it

With Claude Code or Devin already installed, open it on the target machine and paste:

```text
Apply the lubeckstack setup from https://github.com/rodolfolubeck/lubeckstack to this machine. Claude Code and/or Devin are already installed; do not install or update them.
1. Clone it into a temporary folder and read its README.md first.
2. Ask me which tool(s) to set up (Claude Code, Devin, or both) and, for Devin, which model preset (devin, anthropic or free). Use `devin models` to see what my plan allows.
3. Back up any existing CLAUDE.md, AGENTS.md, settings.json, config.json, agents and skills before copying, and merge settings.json/config.json instead of overwriting them.
4. Copy only what the Layout table says for the chosen tool(s): for Claude Code, claude/* and skills/ into ~/.claude/; for Devin, devin/AGENTS.md and devin/config.json plus the agents of the chosen preset (devin/presets/<preset>/agents/*) into the Devin config folder (~/.config/devin/, on Windows %APPDATA%\devin\), and skills/ into ~/.agents/. Do not touch credentials, .mcp.json, hooks, or any security or trust setting.
5. Verify: for Devin run `devin doctor`, `devin rules list` and `devin skills list`; for Claude Code check that ~/.claude has the agents and skills.
6. Report what you copied, where the backups are, and anything you could not verify. For Claude Code, remind me to run `/advisor opus` once.
```

The agent needs no downloads beyond the `git clone`: the repo is plain text. Every model it sets is only a default; you can ask the agent (or edit the `model:` lines yourself) to use others.

## Getting started

Once applied, nothing else needs to be run. The files are read when a session starts.

1. **Start a new session.** Close any open Claude Code or Devin session and open a fresh one in your project folder. Sessions that were already open keep the old configuration. In Claude Code, run `/advisor opus` once (Claude Code only).
2. **Check it loaded.** Claude Code: `/agents` lists the 7 subagents and `/skills` the 28 skills. Devin: `devin doctor`, `devin rules list` and `devin skills list`.
3. **Just describe the work.** The rules in `CLAUDE.md` / `AGENTS.md` are always active: the agent follows the loop ANALYZE, PLAN, DECOMPOSE, TEST, IMPLEMENT, VALIDATE, REVIEW, DELIVER, applies TDD to behaviour changes, and delegates to the subagents by task size. For example: `Add rate limiting to the login endpoint`. It will plan, write the tests first, implement, and run the reviewers in proportion to the risk.
4. **Call a skill by name when you want one.** Skills are also picked automatically when your request matches their description, but that is the model's choice, so name the skill when it matters. Type `/` and the skill name (`devin skills list` shows them as `/code-review`, `/tdd`…), or ask for it in words (for example `use the grilling skill`).

| You want to | Ask for |
|---|---|
| Stress-test a plan before building | `grilling` (or `grill-me`) |
| Turn an idea into a spec, then tickets | `to-spec`, then `to-tickets` |
| Build or fix test-first | `tdd` |
| Chase a hard bug or a slowdown | `diagnosing-bugs` |
| Review a branch or PR | `code-review` |
| Write the PR description | `pr` |
| Strip noisy comments from code | `no-comments` (or the `comment-sicko` agent) |
| Summarise the conversation so another agent can continue | `handoff` |
| Learn the project's vocabulary and decisions | `domain-modeling` |

The other skills (`wayfinder`, `triage`, `implement`, `teach`, `retro` and more) are in `skills/`; each `SKILL.md` starts with when to use it.

To force a specific subagent, name it: `use the architect to plan this`. Which model each one runs on is in [Model presets](#model-presets-devin) and can be changed.

## Product workspace (several repositories, one product)

The global setup above applies everywhere. For a **product** made of several repositories (API, UI, infra…), the kit can also create a **workspace**: one configuration-only repository next to them that maps the product (roles, stacks, checks, ports, contracts between repositories), holds the pending decisions, and carries its **own copy** of the skills, subagents and working rules. It is self-contained: it needs neither the global setup nor any plugin, and it works for Claude Code and Devin from the same folder.

Open Claude Code or Devin where the repositories live and paste the prompt in [workspace/README.md](workspace/README.md); the agent copies the files, then `/workspace-init` reads the repositories and writes the map. After that, `/bootstrap` starts each session. There is no Python tool: the agent does the detection itself.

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

Nothing detects your plan: the copied files are static, so pick the preset that matches your account. A subagent whose model your plan does not allow fails with an error (it does not fall back).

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

## Credits

Most of the skills are other people's work, vendored unmodified under their MIT licenses (see `third-party/`):

- **[mattpocock/skills](https://github.com/mattpocock/skills)** by Matt Pocock: the 27 skills for TDD, code review, grilling, domain modelling, specs and tickets, handoff and more.
- **[pstack](https://github.com/backnotprop/pstack)** (backnotprop/pstack, copyright Lauren Tan): the `no-comments` skill and the `comment-sicko` agent.

The agents, rules and presets in this repo are my own.

## Contents notes

Two vendored skills ship text templates for shell scripts (`skills/wizard/template.sh`, `skills/diagnosing-bugs/scripts/hitl-loop.template.sh`). They are source files the skills use to generate scripts, never run by this repo.

Credentials, MCP configs, hooks and status lines are machine-specific and deliberately excluded.
