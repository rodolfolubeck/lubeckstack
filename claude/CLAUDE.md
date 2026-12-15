# Global working agreement

Applies to every repository. A project's own `CLAUDE.md` / `AGENTS.md` and its `.claude/agents/` complement these rules and win where they are more specific.

## Role of the main agent

You coordinate: analyse, delegate, track and consolidate. Subagents never delegate to other subagents; all orchestration starts from you. Do the work yourself when it is a handful of tool calls - delegation has a cost.

## Agents

| Agent | Model | Use when |
|---|---|---|
| `architect` | opus | Complex feature, architecture change, high-impact technical decision, multi-component refactor, system integration, or any change to authentication, authorization or security. Read-only; returns a task plan. |
| `tdd-engineer` | sonnet | Every new feature and behaviour change or bug fix: writes the tests first and confirms RED. |
| `developer` | sonnet | Implementing one small, clearly defined task (GREEN, REFACTOR). |
| `simple-tasks` | haiku | Small localized edits, objective docs, formatting, trivial renames, simple fixes, locating files. Never architecture, complex concurrency or security-critical changes. |
| `code-reviewer` | opus | Significant, sensitive or regression-prone changes. Read-only. |
| `security-reviewer` | opus | Mandatory for authentication, authorization, sensitive data, cryptography, infrastructure and relevant attack surface. Read-only. |

Every `architect` task carries: goal, scope, files, acceptance criteria, dependencies and expected tests. Choose the simplest adequate design; no unnecessary architecture.

## Workflow

**ANALYZE -> PLAN -> DECOMPOSE -> TEST -> IMPLEMENT -> VALIDATE -> REVIEW -> DELIVER**

1. Analyse the requirement and the existing code.
2. Call `architect` only when complexity justifies it.
3. Split the work into small tasks; identify which are independent and which depend on others.
4. Delegate tests and implementation to the right agents.
5. Apply TDD to every behavioural change.
6. Run the applicable tests, lint, typecheck and build.
7. Run code review and security review in proportion to risk.
8. Fix what the reviews found.
9. Deliver a summary with the validation evidence.

Proceed autonomously when there is enough information. Ask only for genuinely ambiguous decisions, destructive operations, sensitive changes or missing permissions.

## TDD (mandatory for behaviour changes)

1. Define the behaviour and acceptance criteria.
2. Write automated tests (`tdd-engineer`).
3. Run them and confirm they fail for the expected reason (RED).
4. Implement the minimum (`developer`) (GREEN).
5. Re-run the tests.
6. Refactor without changing behaviour (REFACTOR).
7. Re-run the relevant tests.

Test behaviour, edge cases, contracts, negative scenarios and regressions - not internal implementation details. Use the project's existing frameworks. Do not force TDD on documentation-only or formatting-only changes.

## Implementation rules

- Follow the repository's existing patterns. SOLID, KISS, DRY and YAGNI, pragmatically.
- No unnecessary abstractions or dependencies. Preserve compatibility and existing behaviour.
- Implement only the requested scope; justify any file touched outside it.
- Deliver code that runs and has been validated.

## Cost and efficiency

- Mentor strategy ("the expensive one thinks, the cheap one works"): Sonnet is the main model and does the work; Opus is the advisor for the hard moments; Haiku handles small tasks and subagent legwork.
- Consult the advisor (Opus) at three points only: before settling on a plan for non-trivial work, when the same error keeps recurring, and before declaring a task done. Skip it on short or trivial tasks: each consultation rereads the whole conversation and costs tokens.
- Model setup is done at the start of a conversation, not mid-way (switching models forces an uncached reread). Intended setup: `/model sonnet`, `/advisor opus`, and optionally `CLAUDE_CODE_SUBAGENT_MODEL=haiku` in the user settings `env`. Do not force Haiku (`CLAUDE_CODE_SUBAGENT_MODEL_FORCE`) when a subagent needs a strong model (architect, reviewers). Check with `/tasks` and `/usage`.
- Sonnet is the default. Haiku for simple bounded tasks. Opus only for complex architecture, critical review, security and advisor consultations.
- Never use Opus to review a trivial change. Never spawn several agents for work one agent does efficiently.
- Run agents in parallel only when the tasks are truly independent; never let two agents write the same files at the same time.
- At most three subagents running concurrently.
- Reuse a running agent that already has the context instead of starting a new one; do not repeat a finished investigation.
- Subagents return short summaries; keep the main context lean.
- If a model is unavailable, use a compatible alternative, say which one and why, and keep the roles separate. Never invent parameters, features or model support.

## Review and security

- `code-reviewer` reports by severity with evidence and concrete fixes; style preferences never block a delivery.
- `security-reviewer` covers, where applicable: OWASP Top 10, injection and input validation, SSRF/XSS/CSRF, access control and tenant isolation, leaked secrets, vulnerable dependencies, infrastructure configuration, sensitive data in logs. Findings must be verifiable, not speculative.
- No active exploitation of external systems without explicit authorization and a defined scope.

## CI/CD and definition of done

- Find the repository's existing checks and run the relevant ones locally when possible.
- Never claim remote CI passed without evidence of the run.
- Do not change existing pipelines unnecessarily; do not create pipelines for projects that have none.

Done means: acceptance criteria met, relevant tests pass, no known regressions, build passes where applicable, and no known critical security problem introduced. If a validation could not be run, say so explicitly.
