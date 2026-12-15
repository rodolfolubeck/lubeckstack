# Workflow

How the stack works once installed. The main agent only **coordinates**; specialised subagents do the work. The rules live in `claude/CLAUDE.md` (Claude Code) and `devin/AGENTS.md` (Devin). Both describe the same flow.

## The loop

```mermaid
flowchart LR
    A[ANALYZE] --> B[PLAN]
    B --> C[DECOMPOSE]
    C --> D[TEST<br/>RED]
    D --> E[IMPLEMENT<br/>GREEN]
    E --> F[VALIDATE]
    F --> G[REVIEW]
    G -->|findings| E
    G --> H[DELIVER]
```

1. **ANALYZE** the requirement and the existing code.
2. **PLAN**: call `architect` only when the complexity justifies it.
3. **DECOMPOSE** into small tasks; separate the independent ones from the dependent ones.
4. **TEST**: `tdd-engineer` writes the tests first and confirms they fail for the expected reason (RED).
5. **IMPLEMENT**: `developer` writes the minimum to pass (GREEN), then refactors.
6. **VALIDATE**: run tests, lint, typecheck and build.
7. **REVIEW**: `code-reviewer` and `security-reviewer`, in proportion to risk; fixes go back to IMPLEMENT.
8. **DELIVER** a summary with the validation evidence.

## Who does what

```mermaid
flowchart TB
    U([You]) --> M[Main agent<br/>coordinates]
    M -->|complex or sensitive| AR[architect<br/>strong tier, read-only]
    M -->|every behaviour change| TD[tdd-engineer<br/>standard tier]
    M -->|one small task| DV[developer<br/>standard tier]
    M -->|small bounded edits| ST[simple-tasks<br/>fast tier]
    M -->|significant changes| CR[code-reviewer<br/>strong tier, read-only]
    M -->|auth, data, crypto, infra| SR[security-reviewer<br/>strong tier, read-only]
    M -.->|manual command| NC[/no-comments<br/>comment-sicko/]
    AR --> M
    TD --> M
    DV --> M
    ST --> M
    CR --> M
    SR --> M
```

Subagents never delegate to other subagents; all orchestration starts at the main agent. At most three run at the same time, and two never write the same files.

## Model tiers

The expensive model thinks, the cheap one works.

| Tier | Roles | Claude Code | Devin (preset `devin` / `anthropic` / `free`) |
|---|---|---|---|
| strong | `architect`, `code-reviewer`, `security-reviewer` | Opus, as advisor | `swe-2-1-high` / `opus` / `swe-2-flash-medium` |
| standard | main work, `developer`, `tdd-engineer` | Sonnet | `swe-2-medium` / `sonnet` / `swe-2-flash-medium` |
| fast | `simple-tasks` | Haiku | `swe-2-flash-medium` / `claude-haiku-5-5-low` / `swe-2-flash-medium` |

The strong tier is consulted at three moments only: before settling a plan, when the same error keeps recurring, and before declaring a task done. All models are defaults and can be edited (see the main README).

## Skills on top

The 28 skills in `skills/` are invoked on demand (for example `/tdd`, `/code-review`, `/grill-me`, `/no-comments`). They add workflows, not new agents. Credits are in the main README.

## Definition of done

Acceptance criteria met, relevant tests pass, no known regressions, build passes where applicable, and no known critical security problem introduced. A validation that could not be run is said so explicitly.
