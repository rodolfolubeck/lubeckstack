# AGENTS.md — {{WS_NAME}}

Um mapa, não um manual. Este repositório agrupa os repositórios de **{{PROJECT}}** para que uma
sessão enxergue todos de uma vez. Ele não contém código de produto. Cada repositório mantém o
seu próprio `AGENTS.md`/`README.md`, que prevalece quando se trabalha dentro dele.

Como o agente trabalha (papéis dos subagentes, TDD, revisão, definição de pronto):
[`docs/working-agreement.md`](docs/working-agreement.md). Leia-o antes de qualquer trabalho que
não seja trivial.

{{REPOS_BLOCK}}

## Contratos cross-repo

<!-- Mudados pelo dono, lidos pela review. Preencha à mão ou rode /workspace-init no agente. -->
- _(a preencher)_ Quem expõe o quê, para quem (endpoints, eventos, pacotes, variáveis).
- _(a preencher)_ Onde mora cada segredo e quem o injeta (nunca em commit/imagem).
- _(a preencher)_ Quem faz o deploy de quê.

## Regras de ouro

1. **Nunca ler ou editar segredos** (`.env`, `*.tfvars`, chaves). Os `*.example` podem ser lidos.
2. **Leia o contrato do repo antes de editá-lo** (`<repo>/AGENTS.md`; senão o `README.md`).
3. **Uma mudança por repo.** A mudança correspondente em outro repo é o seu próprio PR.
4. **Código, commits e títulos de PR em inglês** (`type(scope): description`); conversa e corpo do PR podem ser em pt-BR.
5. **Sem commit/push direto em `main`/`master`, sem `--force` e sem merge pelo agente.**
6. **Deploy, `terraform apply/destroy` e migrações em produção são decisão humana.**
7. **Rode os checks do repo antes de declarar pronto:** os comandos "checks" de cada repositório em **Detalhes por repositório**, dentro do worktree; guarde a saída em `evidence/verify/<alias>-<data>/`.

## Como o trabalho flui

O trabalho segue o **fluxo principal das skills do Matt Pocock**, que já estão neste workspace
(`.claude/skills/` e `.agents/skills/`; nada a instalar). Na dúvida sobre qual skill usar, digite `/ask-matt`.

**Início de sessão:** `/bootstrap` — `git fetch` em todos os repositórios e o estado de cada um
(branch, alterações locais, atrás/à frente de `origin`).

**Fluxo principal — da ideia à entrega:**

1. **`/grill-with-docs`** — afia a ideia em entrevista antes de qualquer código. O que se decide
   fica registrado: termos no glossário do repositório afetado (`contexts/<alias>/GLOSSARY.md`,
   indexado pelo `GLOSSARY-MAP.md`) e decisões difíceis de reverter em ADR — `docs/adr/` quando
   cruzam repositórios, `contexts/<alias>/docs/adr/` quando são de um só.
   Pergunta que só se responde rodando código → `/handoff`, `/prototype` numa sessão nova e
   `/handoff` de volta com o que se aprendeu.
2. **Cabe numa sessão?** Sim → `/implement` aqui mesmo. Não → **`/to-spec`** e **`/to-tickets`**
   (tickets com bloqueios, no rastreador de `docs/agents/issue-tracker.md`) → **`/implement`**
   por ticket, com `/clear` entre eles.
3. **Dentro do `/implement`**, em cada repositório tocado:
   - **worktree** antes da primeira edição:
     `git -C <caminho-do-repo> fetch origin <base>` e
     `git -C <caminho-do-repo> worktree add -b feat/<slug> <este-workspace>/.worktrees/<alias>/<slug> origin/<base>`.
     O trabalho acontece em `.worktrees/<alias>/<slug>`, nunca no checkout principal. A sessão roda
     no workspace, então edições, commits e diffs são feitos **no worktree**
     (`git -C .worktrees/<alias>/<slug> ...`), nunca no próprio workspace;
   - **`/tdd`** — uma fatia vermelho → verde por vez;
   - **checks completos** do repo (regra de ouro 7) rodando no worktree: só segue com tudo verde;
   - **`/code-review`** — Standards + Spec, sobre o diff do worktree contra `origin/<base>`.
4. **`/pr`** — monta o corpo do PR. Um PR por repositório; a mudança correspondente em outro
   repositório é outro PR, citando o primeiro.
5. **`/retro`** — fecha o ciclo melhorando o ambiente (este `AGENTS.md`, checks, padrões), não o
   código.

**Entradas laterais:** issue ou pedido que chegou de fora → `/triage`; algo quebrado →
`/diagnosing-bugs` (depois `/retro`); esforço grande e nebuloso, que não cabe numa sessão →
`/wayfinder` e depois `/to-spec`. Passo que só um humano faz (credencial, painel, migração) →
`/wizard`; decisões e credenciais pendentes → `OPS-QUEUE.md`.

## Contexto e tokens

- Do `/grill-with-docs` ao `/to-tickets`, uma janela só: não limpe no meio. Se a sessão se
  aproximar de ~150k tokens antes do `/to-tickets`, `/compact` na troca de fase mais próxima.
  Cada `/implement` começa limpo (`/clear`), a partir do ticket.
- Na troca de fase, escolha entre continuar, `/clear`, subagente, `/handoff` (para outro
  diretório, ferramenta ou pessoa, ou para separar uma tarefa lateral) e `/compact` — o
  `/ask-matt` explica quando usar cada um.
- Leia de forma limitada (grep antes de abrir, nunca a árvore inteira); saída longa vai para
  arquivo em `evidence/`, não para a conversa.
