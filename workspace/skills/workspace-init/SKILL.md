---
name: workspace-init
description: Create or refresh a multi-repository product workspace. Reads every repository of the product, writes the map (AGENTS.md), manifest, contracts and pending items, and configures the Matt Pocock skills for it. Use when the user passes the repositories of a product, adds one, or says the repositories changed.
disable-model-invocation: true
---

# Workspace init

A **workspace** is a configuration-only repository that sits next to the repositories of one
product and explains them to humans and agents. This skill builds it, or refreshes it. Extra
instructions from the user, if any, come with the invocation.

Everything is done by you, with `git` and file tools. Nothing is installed, downloaded or run
from this kit.

## Rules

- Do not install anything and do not run scripts from this kit.
- Never open `.env`, `*.tfvars`, `*.pem` or `*.key` (only the `*.example` ones, names of keys only).
- Never edit, commit or push inside the product repositories.
- Read in a bounded way: list and grep before opening; never the whole tree.
- Text between `<!-- ws:begin NAME -->` and `<!-- ws:end NAME -->` is generated: rewrite it on
  every run. Everything outside the markers is the user's and is never overwritten.
- Generated documents are written in pt-BR; code, commands and identifiers stay as they are.

## 1. Get the repositories

- **Refresh** (`workspace.json` exists): use its `repos`. Add the ones the user names.
- **First run**: ask the user for the list if they did not give it. Each item is a local path,
  a git URL (any host) or `owner/name` (GitHub, `https://github.com/owner/name.git`).
- For each item: if the path exists, use it; otherwise `git clone <url> ../<name>` next to this
  workspace. On a new machine, clone whatever `workspace.json` lists and the disk lacks.
- **Alias**: a short name for each repository, used in commands and links. Take the repository
  name without the product prefix (`shop-api` → `api`); if that is ambiguous or empty, use the
  full name. Keep an existing alias on refresh.

## 2. Understand each repository

Follow [DETECT.md](DETECT.md): remote and base branch, projects and tool, frameworks, role,
checks (fast and full), install and run commands, ports, variable names, Docker / CI / deploy,
API contracts, agent docs, purpose. Then record the relations between repositories and the port
conflicts, as that file says.

## 3. Write the files

Templates are in [templates/](templates/). Replace the `{{PLACEHOLDER}}`s; keep the rest as is.
Create a file only when it does not exist, except for the generated blocks, which are rewritten.

| Template | Becomes | On refresh |
|---|---|---|
| `workspace.json.tpl` | `workspace.json`: the manifest, one entry per repository in the shape of the example | `detect` is redone; `alias`, `purpose`, `path`, `remote`, `base` are the user's and stay |
| `AGENTS.md.tpl` | `AGENTS.md` (`{{WS_NAME}}`: this folder's name, `{{PROJECT}}`: the product name, `{{REPOS_BLOCK}}`: see below) | only the `repos` block |
| `CLAUDE.md.tpl` | `CLAUDE.md` | created once |
| `working-agreement.md.tpl` | `docs/working-agreement.md` | created once |
| `GLOSSARY-MAP.md.tpl` | `GLOSSARY-MAP.md` (`{{CONTEXTS_BLOCK}}`: see below) | only the `contexts` block |
| `OPS-QUEUE.md.tpl` | `OPS-QUEUE.md` (`{{DETECTED_BLOCK}}`: see below) | only the `detected` block |
| `README.md.tpl` | `README.md` (`{{PARENT_NAME}}`: the name of the folder that holds the repos (the manifest's `parent`, resolved); `{{TREE}}`: one `├── <name>/    (<path>)` line per repository, with four spaces before the parenthesis like the workspace line above it, and `└──` instead of `├──` on the last; `{{README_REPOS_BLOCK}}`: see below) | only the `readme-repos` block |
| `settings.json.tpl` | `.claude/settings.json`, with every repository path in `permissions.additionalDirectories` | merged: keep the user's rules, add the missing ones |
| `gitignore.tpl` | `.gitignore` | created once |

`workspace.json` fields: `name` is this folder's name; `project` the product name; `parent` the
path from this workspace to the folder that holds the repositories (`..`); per repository `name`
is the folder name and `path` is relative to this workspace; `detect.languages` lists the
languages by file count; `detect.files` is the number of source and config files seen;
per project, `ids` are the package or artifact names it publishes and `deps` the ones it
depends on that are published by another repository.

Wrap each generated block as `<!-- ws:begin NAME -->` ... `<!-- ws:end NAME -->` (NAME is `repos`,
`contexts`, `detected` or `readme-repos`).

**`repos` block** (inside `AGENTS.md`), in this order:

1. `## Repositórios`: a table `Alias | Caminho | Papel | Stack | Checks rápidos`, one row per repository.
2. `## Relações detectadas`: one bullet per relation, `` `A` → `B` — <detail> ``, with `_(inferido — confirme)_` when it was inferred; then, if any, a line `**Conflitos de porta:** …`.
3. `## Detalhes por repositório`: per repository a `### `alias``, a `> purpose` quote, then bullets: remote and base branch, languages, each project (kind, tool, frameworks, members) with install / run / checks, ports, variable names, Docker, deploy, CI, API contracts, and agent docs found (they prevail inside the repository) or "nenhum (o README é o contrato)".
4. A last italic line (dates as `YYYY-MM-DD`): `_Gerado pelo agente (/workspace-init) em <data>. Rode /workspace-init para atualizar; o que está fora destes marcadores é seu e nunca é sobrescrito._`

**`contexts` block** (inside `GLOSSARY-MAP.md`): `## Contexts` with one line per repository,
`- [<alias>](./contexts/<alias>/GLOSSARY.md): <purpose>`, then `## Relationships` with one line per
relation, `- **<from> → <to>**: <detail>` (plus `_(inferido — confirme)_` when inferred). Do not
create `contexts/` or `docs/adr/`: the Matt Pocock skills create them on demand.

**`detected` block** (inside `OPS-QUEUE.md`): numbered sections separated by `---`, only the ones
that apply: variables to fill in a local `.env` (per repository, how many keys), port conflicts,
inferred relations to confirm, repositories without an `AGENTS.md`. If none apply, write
`_(nada pendente detectado)_`.

**`readme-repos` block** (inside `README.md`): one bullet per repository,
``- **`alias`** — Role: purpose``.

## 4. Fill in what a detector cannot know

Read, per repository and in a bounded way: its `AGENTS.md` / `CLAUDE.md` / `README.md`, entry
points, routes and controllers, API clients, message topics, shared packages, variable names,
Dockerfiles, CI and Terraform. Then, in pt-BR:

- the `purpose` of each repository in `workspace.json` (one sentence), and refresh the blocks;
- **Contratos cross-repo** in `AGENTS.md`: who exposes what to whom (endpoints and base-URL
  variables, events and topics, shared packages, database ownership), where each secret lives and
  who injects it, who deploys what. Cite file paths. Replace the `_(a preencher)_` bullets and add
  a short ASCII flow (browser → ui → api → db…);
- **OPS-QUEUE.md** `## Itens manuais`: decisions and credentials only a human can provide.
  Confirm or reject each inferred relation. Anything a step could not do (for example labels the
  user declined to create remotely) is listed here too.

The contracts, the ASCII flow and the manual items are written **outside** the generated
markers, replacing the `_(a preencher)_` bullets, so a refresh never overwrites them.

## 5. Configure the Matt Pocock skills for this workspace

This replaces `/setup-matt-pocock-skills` for a multi-repository workspace: do not run that skill
here. Its seed files are in the sibling skill folder `setup-matt-pocock-skills/` (next to this
skill's folder, under `.claude/skills/` or `.agents/skills/`); read them. Ask one question at a
time, recommended answer first.

a. **Issue tracker.** This workspace holds no product code, so issues belong to the product
   repositories. Recommend each repository's own GitHub Issues when its `remote` is on GitHub
   (GitLab Issues via `glab` when it is on GitLab); the alternatives are local markdown under
   `.scratch/<feature>/` in this workspace, or another tracker the user describes in a paragraph.
   Write `docs/agents/issue-tracker.md` from the matching seed (`issue-tracker-github.md`,
   `issue-tracker-gitlab.md` or `issue-tracker-local.md`), adapted: a table
   `alias | tracker | target` (`owner/repo` from each remote); every `gh` / `glab` command carries
   `-R <owner/repo>` of the repository the work is about; work that spans repositories is one issue
   per repository, each linking the others.
b. **Triage labels.** Ask whether to keep the default labels (recommended: yes). Write
   `docs/agents/triage-labels.md` from the seed `triage-labels.md` and create the missing labels
   in each repository's tracker (`gh label create -R <owner/repo>`, or `glab label create`). Ask
   before creating labels in a remote tracker; if the user declines, say so in
   `triage-labels.md` and add the labels as a manual item in `OPS-QUEUE.md`.
   For the `wayfinder` map, which needs one home, ask where it should live; default to the
   repository the work mostly concerns.
c. **Domain docs.** Multi-context, no question: write `docs/agents/domain.md` from the seed
   `domain.md`, adapted: `GLOSSARY-MAP.md` at the workspace root lists one context per repository;
   each context's `GLOSSARY.md` and ADRs live in this workspace under `contexts/<alias>/`
   (`GLOSSARY.md`, `docs/adr/`), never inside the product repositories; decisions that span
   repositories go in `docs/adr/` at the workspace root. They are created lazily by
   `/domain-modeling`: create none now.
d. **`## Agent skills`** block in `CLAUDE.md` (pt-BR, apart from the closing sentence): add it, or update it in place, with one line each
   for `### Issue tracker`, `### Triage labels` and `### Domain docs` ("multi-context: one
   context per repository, under `contexts/<alias>/`"), each pointing at its `docs/agents/*.md`
   file. End the block with: "Never run `/setup-matt-pocock-skills` in this workspace, even when
   a skill asks for it; re-run `/workspace-init` instead."

## 6. Report

Say, briefly: what each repository is, the contracts found, what you could not determine (it went
to `OPS-QUEUE.md`), and how work starts from now on: `/bootstrap` at the start of a session,
`/grill-with-docs` for the next idea or change, `/ask-matt` when unsure which skill fits.
