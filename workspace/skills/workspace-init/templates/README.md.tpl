# {{WS_NAME}}

Workspace (repositório só de configuração) de **{{PROJECT}}**. Não contém código de produto —
apenas o mapa, as regras, as skills e os agentes que amarram os repositórios para humanos e agentes.

```
{{PARENT_NAME}}/
├── {{WS_NAME}}/    (este repo)
{{TREE}}
```

{{README_REPOS_BLOCK}}

## Uso

Abra o Claude Code ou o Devin **nesta pasta**: o mapa é o [`AGENTS.md`](AGENTS.md). Tudo o que o
agente precisa já está aqui (nada a instalar ou baixar):

| Pasta | Conteúdo |
|---|---|
| `.claude/skills/`, `.agents/skills/` | as skills (fluxo do Matt Pocock, `no-comments`, `/bootstrap`, `/workspace-init`); `.claude/` é lido pelo Claude Code e `.agents/` pelo Devin |
| `.claude/agents/`, `.devin/agents/` | os subagentes (architect, developer, tdd-engineer, revisores…) no formato de cada ferramenta |
| `docs/working-agreement.md` | como o agente trabalha: papéis, TDD, revisão, definição de pronto |

Na primeira vez, rode `/workspace-init` (completa os contratos e configura as skills do Matt
Pocock). Depois, a cada sessão `/bootstrap`; todo trabalho começa com `/grill-with-docs` e, na
dúvida, `/ask-matt`.

Máquina nova: clone este repositório e rode `/workspace-init`; ele clona os repositórios que
faltarem a partir do `workspace.json`.
