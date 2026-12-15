# workspace: configure a product with lubeckstack

A **workspace** is one configuration-only repository per **product**. It sits next to the product's
repositories (API, UI, infra…) so that one session sees all of them, and it carries everything the
agent needs: the map of the product, the working rules, the skills and the subagents. Nothing is
installed or downloaded, and nothing is shared with the global setup, so it works on a machine
that has no global configuration at all.

```
projects/
├── meuproduto-workspace/   ← created from this folder
├── meuproduto-api/
├── meuproduto-ui/
└── meuproduto-infra/
```

Claude Code and/or Devin must already be installed. The workspace works with both.

## Ask an agent to create it

Open Claude Code or Devin in the folder that will hold the workspace and its repositories, and paste
(replace the list with your product's repositories: local paths, git URLs or `owner/name`):

```text
Create a product workspace with lubeckstack. Repositories: <repo 1>, <repo 2>, <repo 3>. Product name: <name>.
1. Clone https://github.com/rodolfolubeck/lubeckstack into a temporary folder (or use REBUILD.md if I give you the file) and read workspace/README.md.
2. Create the folder <name>-workspace next to the repositories and run `git init` in it.
3. Ask me which tool(s) I use (Claude Code, Devin, or both). For Devin, ask which preset to use (devin, anthropic or free) and check `devin models`.
4. Copy the files exactly as the "What goes where" table says, only for the tool(s) I use.
5. Open the new folder and follow its skills/workspace-init/SKILL.md (under .claude/skills/ or .agents/skills/) to read the repositories and write the map, manifest, contracts and pending items.
6. Do not install anything, do not touch credentials, and do not edit, commit or push inside the product repositories.
7. Tell me what you created and anything you could not determine.
```

## What goes where

Copy the files of this repository into the workspace folder as follows. Everything is plain text.

| From (this repository) | To (the workspace) | For |
|---|---|---|
| `skills/*` (28 skills) | `.claude/skills/` | Claude Code |
| `skills/*` (28 skills) | `.agents/skills/` | Devin |
| `workspace/skills/*` (`workspace-init`, `bootstrap`) | `.claude/skills/` and `.agents/skills/` | the same tools as above |
| `claude/agents/*.md` (7 subagents) | `.claude/agents/` | Claude Code |
| `devin/presets/<preset>/agents/*.md` (7 subagents) | `.devin/agents/` | Devin (one preset) |

The map (`AGENTS.md`), manifest (`workspace.json`), `CLAUDE.md`, `GLOSSARY-MAP.md`,
`OPS-QUEUE.md`, `README.md`, `.gitignore`, `.claude/settings.json` and
`docs/working-agreement.md` are **not** copied: the `workspace-init` skill writes them from its
`templates/` folder, filled in with what it learns about your repositories.

## Day to day

| When | Run |
|---|---|
| Start of a session | `/bootstrap`: fetch and state of every repository |
| New idea or change | `/grill-with-docs`, then `/to-spec`, `/to-tickets`, `/implement`, `/pr`, `/retro` (`/ask-matt` when unsure) |
| A repository was added or changed | `/workspace-init` again: it rewrites only the generated blocks |
| New machine | clone the workspace, open it, run `/workspace-init`: it clones the repositories that are missing |

## Notes

- **Both tools, one folder.** Claude Code reads `.claude/`; Devin reads `.agents/skills/`, `.devin/agents/` and `AGENTS.md`. The skills are therefore stored twice. Devin can also be told to read `.claude/` (its `read_config_from.claude` setting, on by default); on a machine where that is on, its skill list will show the skills twice, which is harmless. This repository's own `devin/config.json` turns that import off.
- **Global and workspace together.** On a machine that also has the global setup from the main README, Devin lists the skills and subagents twice (once from your home folder, once from the workspace); the copies are the same files if you chose the same preset. Which one wins if you edit only one of them was not verified, so change both or use only one layer.
- **Devin trusts a folder once.** The first session in the workspace asks you to trust it; project configuration is not loaded before that.
- **The workspace settings** (`.claude/settings.json`) set the model defaults (Sonnet, Haiku subagents), deny reading secrets and force-pushing, and ask before `terraform apply`, `terraform destroy` and `git push`. They never set the permission mode.
- **Languages.** The generated map and rules are in Portuguese (pt-BR); code, commit messages and PR titles stay in English.
- **Devin cloud** does not read your home folder, but it does read a repository's `.agents/skills/` and `AGENTS.md`. Push the workspace to a repository and the cloud agent gets the same skills there.
- **No ws.py.** This replaces the stand-alone `generic-workspace` kit without its Python tool: what `ws status`, `ws worktree` and `ws verify` did is written out as `git` steps in the generated `AGENTS.md`, and `/workspace-init` does the detection by reading the repositories.
