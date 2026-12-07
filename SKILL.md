---
name: project-ctx
description: Use when starting or resuming work in any software repository, invoking ctx commands or the command dictionary, mapping architecture, planning or executing backend or Impeccable UI tasks, fixing bugs or flaky tests, recording ADRs, or enforcing multi-layer test coverage — before scanning code or implementing changes.
---

# Gestão Viva de Contexto, Arquitetura e Cobertura (`ctx/`)

**Princípio central:** Violar a letra destas regras é violar o espírito destas regras. `ctx/` mantém o projeto claro, mapeado e com cobertura multicamada completa sem inflar a janela de contexto.

## Estrutura `ctx/` (Carregamento Progressivo)

- `ctx/index.md` — Radar mestre (< 80 linhas): fase, tarefas ativas/backlog e índice de ADRs com módulos afetados. ([molde](./templates/index.md))
- `ctx/handoff.md` — Estado quente entre sessões: último marco, arquivo/linha atual e próximo passo exato. ([molde](./templates/handoff.md))
- `ctx/rules.md` — Stack, regras de negócio invioláveis, minimalismo e proibições (< 120 linhas). ([molde](./templates/rules.md))
- `ctx/map.md` — Mapa vivo (< 120 linhas): módulos, entrypoints, integrações, helpers reutilizáveis, ADRs e suítes de teste. ([molde](./templates/map.md))
- `ctx/testing.md` — Comandos canônicos, regras de cobertura por camada (Unit/Integração/E2E), ratchet e matriz por módulo. ([molde](./templates/testing.md))
- `ctx/gotchas.md` — Armadilhas conhecidas, causas raiz de flakes/bugs resolvidos e peculiaridades de SDKs. ([molde](./templates/gotchas.md))
- `ctx/decisions.md` — Log rápido de decisões táticas. ([molde](./templates/decisions.md))
- `ctx/adrs/ADR-NNN-slug.md` — Decisões arquiteturais formais vinculadas a módulos e testes. ([molde](./templates/adr-template.md))
- `ctx/tasks/{backlog,active,done}/TASK-NNN-slug.md` — 1 arquivo por tarefa isolada. ([molde](./templates/task-template.md); bootstrap inicial: [bootstrap-task.md](./templates/bootstrap-task.md))

## Comandos `ctx` e Helper Dicionário (`ctx-help.sh`)

Sempre que o usuário pedir `ctx`, `ctx help [termo]`, perguntar quais comandos usar ou buscar a correlação com o `impeccable`, execute o helper ou consulte o dicionário completo em [commands-dictionary.md](./references/commands-dictionary.md):
- `bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh` *(visão geral `ctx` + `impeccable` + `3rd-party`)*
- `bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh <ctx|impeccable|sintomas|3rd-party|update|status|<termo>>` *(consulta por modo, inventário/atualização de skills 3rd-party, diagnóstico ao vivo do projeto ou busca por palavra-chave como `polish`, `harden`, `flaky`, `adr`)*

**Verbos disponíveis:** `ctx help [termo]` · `ctx init` · `ctx status` · `ctx map` · `ctx plan <escopo>` · `ctx start <TASK-NNN>` · `ctx guard` · `ctx verify` · `ctx done <TASK-NNN>` · `ctx adr <título>` · `ctx decision <nota>` · `ctx gotcha <erro>` · `ctx handoff` · `ctx doctor` · `ctx 3rd-party` · `ctx update`.

## 1. Protocolo de Início de Sessão (Economia de Tokens)

1. **Bootstrap:** Se `ctx/` não existir ou faltar qualquer um dos 7 arquivos base, execute:
   `bash ~/.gemini/config/skills/project-ctx/scripts/init-ctx.sh .`
   *(Nunca copie `templates/*` manualmente para `ctx/`). Se `TASK-001-bootstrap.md` estiver ativa **ou** `ctx/rules.md`, `ctx/map.md` ou `ctx/testing.md` ainda contiverem placeholders de molde (`[A definir]`, `[ex.:`, `[Medir no TASK-001`), mapeie o projeto e registre a baseline real antes de iniciar features.*
2. **Leitura base fixa (4 arquivos):** No boot da sessão, leia `ctx/index.md`, `ctx/handoff.md`, `ctx/rules.md` e `ctx/map.md`.
3. **Localização sem varredura cega:** Use `ctx/map.md` para localizar módulos, entrypoints, utilitários existentes e pastas de teste antes de rodar buscas no repositório. *(Em bases >50 módulos onde existir `graphify-out/GRAPH_REPORT.md`, consulte-o antes de explorar diretórios).*
4. **Leitura condicional obrigatória:**
   - Abra apenas a `ctx/tasks/active/TASK-NNN-slug.md` em foco e os ADRs cujo módulo conste em `ctx/index.md` ou `ctx/map.md`.
   - Leia `ctx/gotchas.md` **antes** de debugar erros, investigar testes intermitentes ou integrar SDKs/serviços externos.
   - Leia `ctx/testing.md` **antes** de planejar os testes da tarefa ou validar seu fechamento.
5. **Proibição de leitura em massa:** Nunca leia toda a pasta `ctx/tasks/done/` nem todos os arquivos de `ctx/adrs/` de uma vez.

## 2. Ciclo de Vida de Tarefas, Minimalismo e APIs

- **Planejamento:** Crie um arquivo `ctx/tasks/backlog/TASK-NNN-slug.md` por tarefa usando [task-template.md](./templates/task-template.md) (preenchendo `modules`, `affected_files`, `related_adrs` e a Seção 3 de camadas de teste) e liste-o em `ctx/index.md`.
- **Ativação:** Ao iniciar, mova para `ctx/tasks/active/TASK-NNN-slug.md`, atualize `status: active` e `base_commit` (`git rev-parse HEAD`) no frontmatter e atualize `ctx/index.md`.
- **Minimalismo Cirúrgico (YAGNI):** Escreva apenas o código estritamente necessário para os requisitos da tarefa. Reutilize os helpers listados na Seção 3 de `ctx/map.md`. Proibido criar wrappers, adapters, classes base ou abstrações genéricas para um único uso durante o refactor.
- **Zero Alucinação de SDKs/APIs:** Ao integrar bibliotecas ou resolver erros de tipagem de SDKs, leia primeiro as definições instaladas (`.d.ts`/código-fonte no ambiente) ou a documentação oficial da versão via Context7 / `agent-skills:source-driven-development`. Proibido adivinhar assinaturas de memória.
- **Despacho de Subagentes (`superpowers:subagent-driven-development`):** Envie ao subagente **exatamente** os caminhos: `ctx/rules.md`, `ctx/map.md`, `ctx/testing.md`, `ctx/gotchas.md`, `ctx/tasks/active/TASK-NNN-slug.md` e os ADRs listados em `related_adrs` da tarefa.
- **Sincronização Viva:** Criou ou alterou módulo, rota, tabela, fila, helper compartilhado ou suíte de teste? Atualize `ctx/map.md` e `ctx/testing.md` **na mesma tarefa**. Registre escolhas táticas em `ctx/decisions.md` e mudanças estruturais/fronteiras em `ctx/adrs/ADR-NNN-slug.md` (sincronizando `ctx/index.md` e `ctx/map.md`).

## 3. Cobertura Multicamada, TDD Estrito e Floor Guard

- **Lei de Ferro do TDD:** Nenhuma linha de código de produção antes de um teste falhando. Escreveu código antes do teste? Delete-o e comece pelo teste. Registre cada ciclo `RED` e `GREEN` na Seção 6 da `TASK-NNN-slug.md`.
- **Cobertura Obrigatória por Camada (alinhada a `ctx/testing.md`):**
  1. **Domínio / Cálculo / Parser / Validação** → Teste **Unitário** (caminho feliz, limites/bordas e erros).
  2. **HTTP / Webhook / Fila / DB / Cache / SDK externo** → Teste de **Integração real** validando serialização/raw-body, assinatura/auth, transação/persistência, idempotência e invalidação de cache. **Proibido** mockar métodos em memória na própria fronteira integrada (para SaaS externos sem emulador, exercite o cliente real do SDK contra stub HTTP local/wire determinístico).
  3. **Fluxo crítico de usuário / UI** → Teste **E2E ou componente renderizado** + verificação básica de acessibilidade.
  4. **Bug ou Teste Intermitente (*Flaky*)** → Investigar causa raiz (`superpowers:systematic-debugging`), reproduzir em teste determinístico que falha antes do fix e registrar causa raiz em `ctx/gotchas.md`.
- **Gate Mecânico de Fechamento (`active/` → `done/`):** É estritamente proibido mover `TASK-NNN-slug.md` para `ctx/tasks/done/` (atualizando `status: done`) sem cumprir **todos** os 4 itens *(exceto `TASK-001-bootstrap.md`, que é puro mapeamento/baseline sem alteração de código)*:
  1. Todas as camadas aplicáveis na Seção 3 da tarefa possuem testes reais passando;
  2. `bash ~/.gemini/config/skills/project-ctx/scripts/floor-guard.sh --base <base_commit>` (ou sem `--base` antes do commit) retorna código `0` (`clean`);
  3. Todos os comandos canônicos de `ctx/testing.md` (typecheck + lint + suíte completa + build + ratchet de coverage) passam com 0 erros e 0 novos warnings frente à baseline;
  4. `ctx/map.md`, `ctx/testing.md`, `ctx/index.md` e `ctx/handoff.md` foram atualizados.

## 4. Correlação Permanente com `impeccable` (Obrigatória em Projetos com UI)

Usamos `impeccable` continuamente em toda superfície visual (web, iOS, Android, adaptive). Consulte [commands-dictionary.md](./references/commands-dictionary.md) (Partes 2–4) para o mapeamento completo dos 28 comandos do Impeccable:

1. **Artefatos Compartilhados (Sem Duplicar Tokens):** `PRODUCT.md` (`/impeccable init`) e `DESIGN.md` (`/impeccable document`) ficam na raiz do projeto e são referenciados em `ctx/index.md` e `ctx/map.md` §3 (tokens e componentes reutilizáveis).
2. **Planejamento e Modo da Superfície (`ctx plan` / `ctx start`):** Toda `TASK-NNN-slug.md` com UI define `ui_mode` (`Persuade` | `Operate` | `Read` | `Experience`), usa `/impeccable shape` ao criar novas superfícies e lê `PRODUCT.md` + `DESIGN.md` antes de editar código visual.
3. **Refino, Hardening e Fechamento (`ctx guard` / `ctx verify` / `ctx done`):**
   - Use `/impeccable onboard` (empty states/1º uso), `/impeccable harden` (erros, overflow, i18n, dados reais → alimenta testes da Seção 3 e `ctx/gotchas.md`), `/impeccable distill` (par visual do YAGNI) e `/impeccable bolder`/`quieter`/`typeset`/`layout`/`colorize`/`animate`/`adapt`/`clarify`/`optimize` conforme o sintoma.
   - Padrões visuais consolidados com `/impeccable extract` atualizam `ctx/map.md` §3 na mesma tarefa.
   - Antes de `ctx done` em tarefa com `ui_mode != N/A`, exija zero P0/P1 em `/impeccable audit` (e `impeccable detect` limpo em web) + passe final com `/impeccable polish`.

## 5. Orquestração com Demais Skills e Subagentes Instalados

| Momento | Skill / Subagente a Acionar | Artefato em `ctx/` |
| :--- | :--- | :--- |
| Escopo aberto / nova feature | `superpowers:brainstorming`, `agent-skills:interview-me`, `agent-skills:spec-driven-development`, `/impeccable shape` (UI) | `ctx/adrs/` + `ctx/index.md` |
| Definir piso de qualidade / CI | `agent-skills:constraint-driven-development` | `ctx/testing.md` (`CONSTRAINTS.md`) |
| Quebrar plano em tarefas | `superpowers:writing-plans`, `agent-skills:planning-and-task-breakdown` | `ctx/tasks/backlog/TASK-NNN-slug.md` |
| Executar tarefas isoladas | `superpowers:subagent-driven-development`, `agent-skills:incremental-implementation` | `ctx/tasks/active/TASK-NNN-slug.md` |
| Bug ou falha intermitente | `superpowers:systematic-debugging`, `agent-skills:debugging-and-error-recovery` | `ctx/gotchas.md` |
| Novo ADR ou checagem de drift | `agent-skills:documentation-and-adrs`, `/impeccable document` / `/impeccable doctor` (UI) | `ctx/adrs/ADR-NNN-slug.md` + `ctx/map.md` |
| Interface / UX / Web Perf / A11y | `impeccable` (`/impeccable critique`, `audit`, `harden`, `polish`, `optimize`) + subagentes `accessibility-auditor` e `web-performance-auditor` | `ctx/testing.md` + Seção 6 da tarefa |
| Revisão final antes de `done/` | `agent-skills:code-review-and-quality` + subagentes `code-reviewer`, `test-engineer`, `security-auditor` + `superpowers:verification-before-completion` | Seção 6 de `TASK-NNN-slug.md` |

## 6. Protocolo de Handoff

Ao concluir um marco, trocar de tarefa ou notar sessão longa, atualize `ctx/handoff.md` com: (1) o que acabou de ser concluído, (2) arquivo/linha em trabalho, (3) estado dos testes/floor-guard (e estado visual Impeccable se UI) e (4) próximo passo exato para retomar a frio.

## 7. Red Flags e Anti-Racionalização (PARE Imediatamente)

| Racionalização Sob Pressão | Realidade / Regra Inviolável |
| :--- | :--- |
| "Um teste unitário mockando DB/Redis/SDK já cumpre o RED/GREEN" | Fronteiras de I/O exigem teste de integração real (`ctx/testing.md` §2). Mockar a fronteira esconde bugs reais de payload/assinatura/transação. |
| "O teste antigo é flaky; rodei de novo e passou / coloquei `.skip`" | *Flake roulette* e `.skip` são proibidos (e bloqueados pelo `floor-guard.sh`). Reproduza e corrija a causa raiz + registre em `ctx/gotchas.md`. |
| "Usei `as any` / `as unknown as T` / `@ts-expect-error` para destravar o SDK" | Proibido e bloqueado pelo `floor-guard.sh`. Inspecione os `.d.ts` reais ou docs da versão (Context7) e corrija a tipagem real. |
| "Vou criar um `Adapter`/`BaseHelper` limpo durante o refactor" | Overengineering viola `ctx/rules.md`. Sem segundo consumidor real hoje, escreva a solução direta ou reuse `ctx/map.md` §3. |
| "Vou dar grep nos 40 módulos porque é rápido" | Leia `ctx/map.md` primeiro. Se algo não estiver lá, adicione a `ctx/map.md` assim que descobrir para o próximo turno não pagar o custo de novo. |
