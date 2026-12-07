# project-ctx

Skill de **gestão viva de contexto, mapeamento arquitetural, cobertura de testes multicamada e orquestração com Impeccable** para o Google Antigravity (`agy`) e agentes de código compatíveis.

Projetada para manter repositórios claros entre sessões com **consumo mínimo de tokens** (carregamento progressivo em `ctx/`), proteção mecânica contra atalhos de qualidade (`floor-guard.sh`) e integração permanente com design/UX de alto nível via **Impeccable**.

---

## Instalação

Clone diretamente na pasta global de skills do Antigravity:

```bash
git clone https://github.com/filiperp/project-ctx.git ~/.gemini/config/skills/project-ctx
```

Para consultar o manual/dicionário interativo ou verificar/atualizar as skills 3rd-party integradas:

```bash
bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh
bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh 3rd-party
bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh update
```

---

## Arquitetura `ctx/` (Em cada projeto)

Inicialize em qualquer repositório com `bash ~/.gemini/config/skills/project-ctx/scripts/init-ctx.sh .` (ou pedindo `ctx init` ao agente):

```text
ctx/
├── index.md              # Radar mestre (< 80 linhas): fase, tarefas e ADRs por módulo
├── handoff.md            # Estado quente entre sessões e próximo passo exato
├── rules.md              # Stack, regras de negócio invioláveis e minimalismo (< 120 linhas)
├── map.md                # Mapa vivo (< 120 linhas): módulos, entrypoints, helpers, ADRs e testes
├── testing.md            # Comandos canônicos, regras Unit/Integração/E2E, ratchet e matriz por módulo
├── gotchas.md            # Causas raiz de bugs/flakes resolvidos e peculiaridades de SDKs
├── decisions.md          # Log rápido de decisões táticas
├── adrs/
│   └── ADR-NNN-slug.md   # Decisões arquiteturais vinculadas a módulos e testes verificáveis
└── tasks/
    ├── backlog/          # Tarefas planejadas (1 arquivo TASK-NNN-slug.md por tarefa)
    ├── active/           # Tarefa em foco atual (com base_commit e matriz de testes)
    └── done/             # Histórico concluído com evidências TDD + Floor Guard (nunca lido em massa)
```

---

## Comandos Principais (`ctx`)

| Comando | Descrição |
| :--- | :--- |
| `ctx help [termo]` | Pesquisa no dicionário por comando, categoria ou sintoma (`polish`, `harden`, `flaky`, `adr`...) |
| `ctx init` | Inicializa/completa `ctx/` sem sobrescrever arquivos + verifica `PRODUCT.md`/`DESIGN.md` |
| `ctx status` | Diagnóstico rápido da tarefa ativa, handoff, placeholders e artefatos Impeccable |
| `ctx map` | Atualiza `ctx/map.md` (módulos, entrypoints, utilitários e tokens do `DESIGN.md`) |
| `ctx plan <escopo>` | Quebra feature em `ctx/tasks/backlog/TASK-NNN-slug.md` (+ `/impeccable shape` para UI) |
| `ctx start <TASK>` | Move tarefa para `active/`, grava `base_commit` e carrega contexto seletivo |
| `ctx guard` | Executa `floor-guard.sh` no diff (+ detector do Impeccable em UI web) |
| `ctx verify` | Roda Typecheck + Lint + Unit + Integração + E2E + Build + Ratchet + `/impeccable audit` |
| `ctx done <TASK>` | Fecha a tarefa em `done/` após todos os gates verdes e sincroniza `ctx/` |
| `ctx adr <título>` | Cria ADR formal em `ctx/adrs/` vinculado a módulos e testes |
| `ctx decision <nota>` | Registra decisão tática em `ctx/decisions.md` |
| `ctx gotcha <erro>` | Registra causa raiz e solução definitiva em `ctx/gotchas.md` |
| `ctx handoff` | Salva checkpoint completo em `ctx/handoff.md` para retomar em sessão limpa |
| `ctx doctor` | Audita saúde de `ctx/` em par com `/impeccable doctor` |
| `ctx 3rd-party` | Lista todas as skills/plugins 3rd-party integrados e suas versões instaladas |
| `ctx update` | Verifica e atualiza automaticamente as skills/plugins 3rd-party instalados |

Consulte o manual completo em [`references/commands-dictionary.md`](./references/commands-dictionary.md).

---

## Ecossistema 3rd-Party Integrado

### Skills e Plugins Ativos
- **[pbakaus/impeccable](https://github.com/pbakaus/impeccable):** Direção de design/UX, `PRODUCT.md`, `DESIGN.md`, 28 comandos visuais (`shape`, `critique`, `audit`, `harden`, `onboard`, `polish`, `live`, `generate`...) e detector determinístico de anti-padrões.
- **[obra/superpowers](https://github.com/obra/superpowers):** Fluxos disciplinados de `brainstorming`, `writing-plans`, `subagent-driven-development`, `test-driven-development`, `systematic-debugging`, `verification-before-completion` e `writing-skills`.
- **[addyosmani/agent-skills](https://github.com/addyosmani/agent-skills):** 26 skills de engenharia de produção (`spec-driven-development`, `constraint-driven-development`, `documentation-and-adrs`, `code-review-and-quality`, `source-driven-development`, `security-and-hardening`...) e 5 subagentes especialistas (`code-reviewer`, `test-engineer`, `security-auditor`, `accessibility-auditor`, `web-performance-auditor`).

### Opcionais e Referências Absorvidas
- **Opcionais sob demanda:** [upstash/context7](https://github.com/upstash/context7) (documentação oficial atualizada de SDKs) e [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify) (grafo de conhecimento para repositórios > 50 módulos).
- **Padrões absorvidos nativamente:** [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) (minimalismo cirúrgico / YAGNI), [SpillwaveSolutions/project-memory](https://github.com/SpillwaveSolutions/project-memory) (memória persistente em Markdown), [skillrecordings/adr-skill](https://github.com/skillrecordings/adr-skill) (ADRs verificáveis vinculados ao código) e [garrytan/gstack](https://github.com/garrytan/gstack) (gates mecânicos de QA e revisão com evidências).

---

## Estrutura desta Skill

- [`SKILL.md`](./SKILL.md) — Instruções principais e regras invioláveis carregadas pelo agente
- [`references/commands-dictionary.md`](./references/commands-dictionary.md) — Manual e dicionário completo (`ctx` + `impeccable` + receituário por sintoma + 3rd-party)
- [`scripts/init-ctx.sh`](./scripts/init-ctx.sh) — Inicializador idempotente e atômico da pasta `ctx/`
- [`scripts/floor-guard.sh`](./scripts/floor-guard.sh) — Verificador mecânico de diff contra `.skip`, `@ts-ignore`, `as any`, deleção de testes/asserções, `TODO`s e redução de cobertura
- [`scripts/ctx-help.sh`](./scripts/ctx-help.sh) — CLI de consulta ao dicionário, diagnóstico de projeto e inventário/atualização 3rd-party
- [`templates/`](./templates/) — Moldes base para `index.md`, `handoff.md`, `rules.md`, `map.md`, `testing.md`, `gotchas.md`, `decisions.md`, `adr-template.md`, `task-template.md` e `bootstrap-task.md`
