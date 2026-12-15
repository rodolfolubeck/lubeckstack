# CLAUDE.md

@AGENTS.md
@docs/working-agreement.md

<!-- O mapa do workspace mora no AGENTS.md e o acordo de trabalho no docs/working-agreement.md.
     Coloque aqui apenas o que for específico do Claude Code. -->
- Os repositórios ficam fora desta pasta; `.claude/settings.json` já os libera em
  `additionalDirectories`.
- Workspace recém-criado? Rode `/workspace-init`: ele completa os contratos entre os
  repositórios e configura as skills do Matt Pocock (a seção `## Agent skills`).
- **Nunca rode `/setup-matt-pocock-skills` aqui**, mesmo que uma skill peça: ele assume um
  repositório só e sobrescreveria a configuração multi-repositório. Para reconfigurar, rode
  `/workspace-init` de novo.
