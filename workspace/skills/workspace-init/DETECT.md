# What to find out about each repository

Read in a bounded way: list and grep before opening, never the whole tree. Never open a real
`.env`, `*.tfvars`, `*.pem` or `*.key`; only the `*.example` / `*.sample` / `*.template` ones, and
record only the key **names**.

| What | Where to look |
|---|---|
| Remote and base branch | `git -C <repo> remote get-url origin`; the base branch is `git -C <repo> symbolic-ref --short refs/remotes/origin/HEAD`, else the repository's current branch, else `main` / `master` |
| Projects and tool | `package.json` (the lockfile decides npm / pnpm / yarn / bun), `pom.xml` (`mvnw`?), `build.gradle(.kts)` (`gradlew`?), `go.mod`, `pyproject.toml` / `requirements.txt`, `Cargo.toml`, `*.csproj`, `pubspec.yaml`, `*.tf`: at the root and up to 3 levels down (skip `node_modules`, `target`, `build`, `dist`, `.venv`, `vendor`) |
| Monorepo | `workspaces`, `pnpm-workspace.yaml`, `turbo.json`, `<modules>` in a POM, `include(...)` in Gradle: subprojects are *members* of the root project |
| Frameworks | declared dependencies: Spring Boot, Kafka, Flyway, NestJS, Express, Fastify, Next.js, React, Angular, Vue, Expo, FastAPI, Django, Flask, Gin, Echo, Terraform providers… |
| Role | **frontend** (React / Angular / Vue / Next / Expo…), **backend** (Spring / Nest / Express / Go / FastAPI…, or Java / Go / Rust with a `main`), **fullstack** (both), **infra** (only Terraform / Helm / K8s / CDK), **library** (package without an app), **docs** (mostly Markdown), **assets** (mostly images). The name breaks ties: `-ui` / `-web` / `-app` → frontend, `-api` / `-service` / `-backend` → backend, `-infra` / `-iac` → infra, `-docs` / `-plano` → docs, `-logo` / `-brand` → assets |
| Checks | when a repository has no full command (for example no `build` script), "full" is the same as "fast". `typecheck` / `lint` / `test` scripts (fast) and `build` / `test:e2e` (full); `mvn -B -q test` / `mvn -B verify` (or `./mvnw`); `./gradlew test` / `./gradlew build`; `go vet ./...` + `go test ./...` / `go build ./...`; `ruff check .`, `mypy .`, `pytest -q` (prefix `uv run` / `poetry run` when there is a lockfile); `cargo check` + `cargo test`; `terraform fmt -check -recursive` + `terraform init -backend=false -input=false` + `terraform validate` |
| Install and run | `npm ci` / `pnpm install --frozen-lockfile` (with no lockfile: `npm install` / `pnpm install`); `mvn ... dependency:go-offline`; `dev` / `start` script; `spring-boot:run` / `bootRun`; `go run .` |
| Ports | `server.port` in `src/main/resources/application*`, `--port` / `PORT=` in scripts, `EXPOSE` in Dockerfiles, `ports:` in compose; else the framework default (Spring 8080, Next 3000, Vite 5173, Angular 4200, Expo 8081, FastAPI / Django 8000) marked "(padrão)" |
| Variables | **names only** of the keys in `.env.example` / `.env.sample` / `.env.template` |
| Docker, CI, deploy | Dockerfiles, compose services and their `build:` / `context:`, `.github/workflows/*`, `.gitlab-ci.yml`, `azure-pipelines.yml`, `Jenkinsfile`, `Chart.yaml`, K8s manifests, `cdk.json`, `serverless.yml` |
| API contracts | `openapi*` / `swagger*` / `asyncapi*`, `*.proto`, HTTP clients in the frontend, topics / queues |
| Agent docs | `AGENTS.md`, `CLAUDE.md`, `.agents/`, `.cursorrules`, `.github/copilot-instructions.md` |
| Purpose | one sentence: what it is for and who uses it (from the README and the code; do not invent it) |

## Relations between repositories

Record `A → B` when: A depends on a package or module published by B; A's compose builds `../B`;
A names B in its README / CI / compose / Terraform; the frontend has an `*_API_URL` variable and
there is a single backend; the infra provisions services of B. Mark everything that is not
declared in a manifest, compose file, CI file or README as **(inferido — confirme)** (`"inferred": true` in `workspace.json`). A link guessed only from a variable name or from how the code uses a URL counts as inferred.

## Port conflicts

Two repositories that use the same port (default ports count, marked as such) are a conflict:
report it in `OPS-QUEUE.md`, do not decide who changes.
