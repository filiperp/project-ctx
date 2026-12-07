# Manual e Dicionário de Comandos (`project-ctx` + `impeccable`)

Este documento funciona como **manual de referência e dicionário de consulta rápida** para operar a gestão do projeto (`ctx/`) em conjunto permanente com o **Impeccable** (`PRODUCT.md`, `DESIGN.md` e seus comandos de design/qualidade) e as skills de engenharia instaladas.

> **Consulta rápida via terminal ou agente:**
> `bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh` *(visão geral + 3rd-party)*
> `bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh 3rd-party` *(lista completa + versões instaladas das skills 3rd-party)*
> `bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh update` *(atualiza as skills/plugins 3rd-party instalados)*
> `bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh status` *(diagnóstico ao vivo do projeto atual)*
> `bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh <termo>` *(busca no dicionário, ex.: `polish`, `adr`, `flaky`, `mobile`)*

---

## Parte 1 — Dicionário de Comandos do `project-ctx`

Você pode acionar estes comandos pedindo no chat (ex.: *"ctx init"*, *"ctx status"*, *"ctx plan checkout"*, *"ctx done TASK-004"*) ou executando os scripts correspondentes.

| Comando `ctx` | O que faz (Definição) | Quando usar | Correlação Automática com `impeccable` & Artefatos |
| :--- | :--- | :--- | :--- |
| **`ctx help [termo]`** | Exibe o manual resumido ou pesquisa verbetes por comando, categoria ou sintoma via `scripts/ctx-help.sh`. | Quando quiser lembrar qual comando do `ctx` ou do `impeccable` resolve uma dor específica. | Lista o comando exato do `impeccable` correspondente ao termo pesquisado. |
| **`ctx init`** | Inicializa ou completa a pasta `ctx/` sem sobrescrever arquivos existentes (`scripts/init-ctx.sh`) e abre o `TASK-001-bootstrap.md`. | Ao iniciar um repositório novo ou adotar `ctx/` em projeto existente. | Em projetos com UI, verifica `PRODUCT.md` e `DESIGN.md`: recomenda `/impeccable init` (contexto de produto) e `/impeccable document` (design system atual). |
| **`ctx status`** | Lê `ctx/index.md` + `ctx/handoff.md`, checa o `floor-guard.sh` e informa a tarefa ativa e o próximo passo exato. | No início do dia, ao retomar uma conversa ou checar o estado do projeto. | Reporta também se `PRODUCT.md` / `DESIGN.md` existem e sugere os próximos 2-3 passos visuais se houver UI alterada. |
| **`ctx map`** | Cria ou sincroniza `ctx/map.md` (< 120 linhas) mapeando módulos, entrypoints, integrações, helpers compartilhados, ADRs e pastas de teste. | Após criar/mover módulos, rotas, tabelas, componentes base ou ao entrar em base legada. | Sincroniza tokens e componentes do `DESIGN.md` (gerados por `/impeccable document` ou `/impeccable extract`) na Seção 3 de `ctx/map.md`. |
| **`ctx plan <escopo>`** | Quebra uma feature ou spec em tarefas atômicas `ctx/tasks/backlog/TASK-NNN-slug.md` com matriz de testes preenchida e atualiza `ctx/index.md`. | Antes de codar qualquer feature ou refatoração multi-arquivo (`writing-plans`). | Se o escopo tiver interface, roda/incorpora `/impeccable shape <escopo>` antes de fechar o plano e define o Modo da Superfície (`Persuade`, `Operate`, `Read`, `Experience`). |
| **`ctx start <TASK-NNN>`** | Move a tarefa de `backlog/` para `active/`, grava `status: active` e `base_commit` (`git rev-parse HEAD`), e carrega apenas os ADRs/`gotchas.md` relevantes. | Ao puxar a próxima tarefa para implementação focada. | Se a tarefa tocar UI, carrega `PRODUCT.md`, `DESIGN.md` e o `craft-floor.md` do Impeccable antes de editar componentes/estilos. |
| **`ctx guard`** | Executa `scripts/floor-guard.sh --base <base_commit>` para barrar `@ts-ignore`, `as any`, `.skip`, deleção de testes/asserts, `TODO`s e queda de metas. | Durante o desenvolvimento (pós-GREEN/refactor) e antes de commitar. | Em projetos web com UI alterada, combina com o detector determinístico do Impeccable (`impeccable detect` / hook pós-edição). |
| **`ctx verify`** | Roda todos os comandos canônicos de `ctx/testing.md` (Typecheck + Lint + Unit + Integração + E2E + Build + Coverage Ratchet) + `floor-guard.sh`. | Antes de abrir PR ou mover uma tarefa ativa para `done/`. | Em tarefas de UI, inclui `/impeccable audit <alvo>` (acessibilidade, performance, responsivo, anti-patterns P0–P3). |
| **`ctx done <TASK-NNN>`** | Audita o Gate Mecânico de 4 pontos, sincroniza `map.md`/`testing.md`/`gotchas.md`, move a tarefa para `ctx/tasks/done/` e atualiza `index.md` + `handoff.md`. | Somente quando todos os testes multicamada e o `ctx verify` passaram com zero regressões. | Para entregas visuais, exige que P0/P1 de `/impeccable critique` ou `/impeccable audit` estejam zerados e recomenda `/impeccable polish` no passe final. |
| **`ctx adr <título>`** | Cria `ctx/adrs/ADR-NNN-slug.md` usando `adr-template.md`, vinculando a decisão a módulos e testes verificáveis, e atualiza `index.md` e `map.md`. | Ao escolher arquitetura, biblioteca, schema, estratégia de auth ou mudança de design system. | Mudanças estruturais de UI/tokens atualizam tanto o ADR em `ctx/adrs/` quanto o `DESIGN.md` (`/impeccable document`). |
| **`ctx decision <nota>`** | Registra uma decisão tática rápida em `ctx/decisions.md` (`DEC-NNN`) sem precisar abrir um ADR completo. | Escolha pontual de utilitário, convenção interna, ajuste de rota ou micro-padrão visual. | Pode registrar exceções visuais conscientes ou decisões de microcopy/componentes locais. |
| **`ctx gotcha <erro>`** | Registra sintoma, causa raiz e solução definitiva em `ctx/gotchas.md`. | Imediatamente após resolver um bug difícil, teste *flaky* ou armadilha de SDK/CSS/browser. | Registra peculiaridades de renderização/SSR/hidratação/CSS descobertas durante `/impeccable harden` ou `/impeccable adapt`. |
| **`ctx handoff`** | Atualiza `ctx/handoff.md` com o que foi feito, arquivo/linha atual, status dos testes/floor-guard e próximo passo exato. | Ao encerrar sessão, trocar de tarefa ou antes de usar `/compact`. | Preserva o modo da superfície e qual comando do Impeccable deve rodar na retomada (ex.: retomar com `/impeccable polish`). |
| **`ctx doctor`** | Audita saúde de `ctx/`: arquivos faltantes, placeholders `[A definir]` esquecidos, `index.md` > 80 linhas, `map.md`/`rules.md` > 120 linhas e tarefas sem `base_commit`. | Quando o contexto parecer desatualizado ou após grandes refatorações. | Pareado com `/impeccable doctor` para detectar e corrigir drift em `PRODUCT.md`, `DESIGN.md`, surface briefs e hooks. |
| **`ctx 3rd-party`** | Lista todas as skills, plugins e referências 3rd-party integradas ao `project-ctx`, mostrando versão instalada e status local (`ctx-help.sh 3rd-party`). | Quando quiser auditar quais pacotes externos compõem o ecossistema do agente. | Mostra versão da skill e do engine do `impeccable`, além de `superpowers`, `agent-skills`, `context7` e `graphify`. |
| **`ctx update`** | Verifica e atualiza as skills/plugins 3rd-party instalados para a última versão (`ctx-help.sh update`). | Periodicamente para manter `impeccable`, `agent-skills` e `superpowers` sincronizados com o upstream. | Executa `impeccable update --global -y`, sincroniza `addyosmani/agent-skills` e checa `obra/superpowers`. |

---

## Parte 2 — Modos de Superfície do `impeccable` nas Tarefas `ctx/`

Toda tarefa `TASK-NNN-slug.md` que toca frontend/UI deve declarar um dos **4 Modos de Superfície** do Impeccable (escolhido pela superfície sendo editada, não pelo produto inteiro):

| Modo | Objetivo do Usuário na Superfície | Exemplos de Superfície | Postura de Design & Testes em `ctx/` |
| :--- | :--- | :--- | :--- |
| **`Persuade`** | Decidir e agir; o design *é* o produto. | Landing pages, marketing, campanhas, página de preços. | Ambição visual máxima, ponto de vista autoral forte, imagens reais + E2E de conversão, LCP/CLS (`/impeccable optimize`) e contraste. |
| **`Operate`** | Completar uma tarefa com eficiência e zero atrito. | Dashboards, CRUDs, editores, admin, configurações, apps SaaS. | Precisão, escaneabilidade, estados vazios/erro/loading (`/impeccable onboard` + `/impeccable harden`) + testes de integração/componentes e teclado/a11y. |
| **`Read`** | Compreender informação com clareza e conforto. | Documentação, artigos, guias, changelogs, central de ajuda. | Hierarquia tipográfica impecável (`/impeccable typeset`), ritmo de leitura (`/impeccable layout`) e semântica HTML/a11y. |
| **`Experience`** | Estar imerso na obra/conteúdo principal. | Portfólios, galerias, showcases interativos, players. | A interface recua e o artefato lidera desde a primeira dobra; performance 60fps (`/impeccable animate` / `overdrive`). |

---

## Parte 3 — Dicionário Completo `impeccable` ↔ `project-ctx` (28 Comandos)

### A. Fundação, Contexto e Sistema de Design
- **`/impeccable init`** *(alias: `teach`)* — Entrevista inicial que captura público, proposta de valor, voz e princípios em `PRODUCT.md`. **Em `ctx/`:** Rode no `TASK-001-bootstrap` (junto com `ctx init`) e referencie `PRODUCT.md` em `ctx/rules.md`.
- **`/impeccable document`** — Extrai cores, tipografia, espaçamentos, raios e padrões existentes do código para gerar `DESIGN.md` (formato compatível Google Stitch). **Em `ctx/`:** Rode após `ctx init` em projetos com código visual existente e referencie os tokens/componentes em `ctx/map.md` §3.
- **`/impeccable shape [feature]`** — Planeja UX e UI antes do código com descoberta rápida e gera um *design brief* confirmado. **Em `ctx/`:** Passo obrigatório dentro de `ctx plan <feature>` antes de criar tarefas de UI novas em `ctx/tasks/backlog/`.
- **`/impeccable extract [alvo]`** — Consolida padrões repetidos em tokens e componentes reutilizáveis do design system. **Em `ctx/`:** Sempre que rodar, atualize `ctx/map.md` §3 para que futuras tarefas e subagentes reutilizem os componentes extraídos (evitando duplicação).
- **`/impeccable foundations [id]`** — Checklist e correção guiada de fundações de produto (segredos, página 404, ícones, metatags, CI). **Em `ctx/`:** Ideal para gerar tarefas de pré-lançamento no backlog antes do deploy.
- **`/impeccable doctor`** — Diagnostica e repara defasagem (*drift*) entre `PRODUCT.md`, `DESIGN.md`, briefs e hooks. **Em `ctx/`:** Rode em conjunto com `ctx doctor`.
- **`/impeccable hooks <on|off|status|...>`** — Gerencia o hook automático que roda o detector de *slop* após edições em arquivos de UI. **Em `ctx/`:** Complementa em tempo real o `ctx guard` (`floor-guard.sh`).
- **`/impeccable pin <pin|unpin> <cmd>`** — Cria/remove atalhos diretos `/<comando>` (ex.: `/audit`, `/polish`).
- *Nota:* **`/impeccable craft`** é apenas um alias legado/depreciado para pedidos normais de construção; prefira `ctx plan` + `/impeccable shape`.

### B. Avaliação, Crítica e Quality Gate de UI
- **`/impeccable critique [alvo]`** — Revisão profunda de UX com pontuação heurística, carga cognitiva, hierarquia visual e prioridades P0–P3. **Em `ctx/`:** Use após o primeiro `GREEN` visual de uma tela nova para alimentar ajustes na `TASK-NNN` ou novas tarefas no `backlog/`.
- **`/impeccable audit [alvo]`** — Auditoria técnica rigorosa (acessibilidade WCAG, performance, temas dark/light, responsividade e anti-patterns) classificada de P0 (bloqueante) a P3. **Em `ctx/`:** Parte oficial do `ctx verify` para tarefas de frontend; itens P0/P1 bloqueiam `ctx done` e alimentam `ctx/testing.md` §4.

### C. Direção Estética e Acabamento Pré-Entrega
- **`/impeccable bolder [alvo]`** — Amplifica interfaces mornas, genéricas ou "seguras demais" com personalidade e impacto visual. **Em `ctx/`:** Use em superfícies `Persuade`/`Experience` quando o resultado parecer template padrão de IA.
- **`/impeccable quieter [alvo]`** — Acalma interfaces barulhentas, cheias de gradientes, badges ou excesso de estímulos. **Em `ctx/`:** Ótimo para superfícies `Operate`/`Read` poluídas.
- **`/impeccable distill [alvo]`** — Remove complexidade visual e elementos supérfluos até sobrar apenas a essência funcional. **Em `ctx/`:** Par visual direto do minimalismo cirúrgico (*Ponytail* / YAGNI) de `ctx/rules.md`.
- **`/impeccable harden [alvo]`** — Prepara a UI para produção real: estados de erro, textos longos/overflow, i18n, latência, offline e dados extremos. **Em `ctx/`:** Gera cenários obrigatórios de borda para os testes de componente/E2E na Seção 3 da `TASK-NNN` e documenta armadilhas em `ctx/gotchas.md`.
- **`/impeccable onboard [alvo]`** — Projeta fluxos de primeiro acesso, *empty states* úteis e momentos de ativação. **Em `ctx/`:** Garante que nenhuma tela em `Operate` vá para `done/` sem tratamento de estado vazio testado.
- **`/impeccable polish [alvo]`** — Passe final cirúrgico de alinhamento, espaçamento, micro-detalhes e consistência antes de entregar. **Em `ctx/`:** Último passo visual antes de rodar `ctx verify` e `ctx done`.

### D. Aprimoramento Focado (Tipografia, Layout, Cor e Movimento)
- **`/impeccable typeset [alvo]`** — Corrige escolha tipográfica, escala, pesos, largura de linha e legibilidade.
- **`/impeccable layout [alvo]`** — Corrige espaçamento, ritmo espacial, grids monótonos e hierarquia de blocos.
- **`/impeccable colorize [alvo]`** — Introduz cor estratégica e intencional em interfaces cinzas ou sem vida, respeitando `DESIGN.md`.
- **`/impeccable animate [alvo]`** — Adiciona transições e micro-interações funcionais (com respeito a `prefers-reduced-motion`).
- **`/impeccable delight [alvo]`** — Adiciona toques memoráveis de personalidade e prazer de uso sem atrapalhar o fluxo.
- **`/impeccable overdrive [alvo]`** — Efeitos técnicos ambiciosos (física de mola, shaders, *scroll-driven animations* a 60fps) para momentos *showcase*.

### E. Correção Técnica e UX Writing
- **`/impeccable clarify [alvo]`** — Reescreve labels confusos, mensagens de erro vagas, botões ambíguos e microcopy. **Em `ctx/`:** Atualize os seletores/textos esperados nos testes E2E/componentes da `TASK-NNN` junto com a melhoria.
- **`/impeccable adapt [alvo] [contexto]`** — Adapta a interface para mobile, tablet, telas pequenas, touch targets ou plataformas nativas. **Em `ctx/`:** Adicione viewports mobile/desktop na matriz E2E de `ctx/testing.md`.
- **`/impeccable optimize [alvo]`** — Diagnostica e corrige gargalos de performance de UI (LCP, CLS, re-renders, imagens, bundle). **Em `ctx/`:** Pareado com o subagente `web-performance-auditor` e métricas de `ctx/testing.md`.

### F. Iteração Visual ao Vivo no Navegador (Web com Dev Server Rodando)
- **`/impeccable live`** — Abre overlay interativo no dev server local para clicar em um elemento, testar variantes via HMR e aplicar a escolhida no código.
- **`/impeccable generate [N] [direção] [elemento]`** — Gera `N` variantes ao vivo de um elemento nomeado (ex.: `/impeccable generate 3 bolder pricing cards`) direto no browser sem seleção manual. **Em `ctx/`:** Após aceitar uma variante no `live` ou `generate`, rode `ctx guard` e os testes da `TASK-NNN` para garantir que nenhum contrato ou teste quebrou.

---

## Parte 4 — Receituário Rápido ("Dicionário por Sintoma")

| Sintoma / Situação Atual | Fluxo Exato Recomendado (`ctx` + `impeccable` + Auxiliares) |
| :--- | :--- |
| **Começando projeto do zero** | `ctx init` → `/impeccable init` (`PRODUCT.md`) → `superpowers:brainstorming` → `ctx plan` |
| **Entrando em repositório legado sem contexto** | `ctx init` → preencher `ctx/map.md` e baseline em `ctx/testing.md` → `/impeccable document` (`DESIGN.md`) |
| **Vou criar uma tela ou fluxo novo** | `ctx plan <feature>` + `/impeccable shape <feature>` → `ctx start TASK-NNN` → TDD + build visual → `/impeccable critique` → `/impeccable polish` → `ctx done` |
| **A UI funciona, mas tem "cara de IA genérica"** | `/impeccable critique <alvo>` → `/impeccable bolder` (se sem graça) ou `/impeccable quieter` + `/impeccable typeset` (se poluída) |
| **Tela quebra com dados reais, textos grandes ou erro de API** | `/impeccable harden <alvo>` + escrever testes de borda/erro na `TASK-NNN` + registrar causa em `ctx/gotchas.md` |
| **Tela sem estado vazio ou primeiro uso confuso** | `/impeccable onboard <alvo>` + `/impeccable clarify <alvo>` + teste de componente do empty state |
| **Layout ruim no celular / responsivo quebrado** | `/impeccable adapt <alvo> mobile` + teste E2E em viewport mobile em `ctx/testing.md` |
| **UI lenta, engasgando ou bundle pesado** | `/impeccable optimize <alvo>` + subagente `web-performance-auditor` |
| **Quero experimentar 3 visuais diferentes para um card agora** | Subir dev server → `/impeccable generate 3 bolder <elemento>` (ou `/impeccable live`) → `ctx verify` |
| **Bug estranho ou teste falhando às vezes (*flaky*)** | Ler `ctx/gotchas.md` → `superpowers:systematic-debugging` → teste determinístico RED → fix GREEN → `ctx gotcha` |
| **Erro de TypeScript em SDK externo (Stripe, Prisma, etc.)** | Ler `.d.ts` instalado / **Context7** → corrigir tipo real → `ctx guard` (proibido `as any` ou `@ts-ignore`) |
| **Código duplicado / componentes visuais espalhados** | `/impeccable extract <alvo>` (para UI/tokens) + atualizar `ctx/map.md` §3 + `agent-skills:code-simplification` |
| **Pronto para fechar tarefa e commitar** | `/impeccable polish` (se UI) → `ctx verify` (`floor-guard.sh` + testes + `/impeccable audit`) → `ctx done TASK-NNN` |
| **Conversa ficando longa / trocando de turno** | `ctx handoff` → usar `/compact` ou abrir nova sessão limpa (o próximo agente lerá `index.md` + `handoff.md` + `rules.md` + `map.md`) |

---

## Parte 5 — Ecossistema 3rd-Party (Skills, Plugins e Referências Integradas)

A `project-ctx` atua como o **cérebro de memória e governança do repositório**, orquestrando pacotes 3rd-party especializados sem duplicar seus prompts internos.

### A. Skills e Plugins 3rd-Party Ativos (Instalados e Orquestrados)

| Pacote 3rd-Party | Repositório Oficial | Tipo / Local no Antigravity | Papel no Fluxo `project-ctx` | Comando de Atualização |
| :--- | :--- | :--- | :--- | :--- |
| **Impeccable** | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Skill global (`~/.gemini/config/skills/impeccable`) + Hook (`~/.gemini/config/hooks.json`) | Direção criativa de UI, `PRODUCT.md`, `DESIGN.md`, 28 comandos visuais (`shape`, `critique`, `audit`, `harden`, `polish`, `live`...) e detector determinístico de *slop* (62 regras). | `cd ~ && ~/.gemini/config/skills/impeccable/scripts/impeccable update --global -y` *(ou `ctx-help.sh update`)* |
| **Superpowers** | [obra/superpowers](https://github.com/obra/superpowers) | Plugin do Agent Marketplace (`~/.gemini/config/plugins/superpowers`) | Metodologia disciplinada com 15 skills: `brainstorming`, `writing-plans`, `executing-plans`, `subagent-driven-development`, `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `using-git-worktrees` e `writing-skills`. | Painel `customization://superpowers` no Antigravity *(ou `agy plugin install https://github.com/obra/superpowers`)* |
| **Addy's Agent Skills** | [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) | Plugin global (`~/.gemini/config/plugins/agent-skills`) | 26 skills de engenharia de produção (`spec-driven-development`, `constraint-driven-development`, `documentation-and-adrs`, `code-review-and-quality`, `source-driven-development`, `security-and-hardening`, `accessibility-engineering`, `performance-optimization`, `interview-me`...) + 5 subagentes auditores (`code-reviewer`, `test-engineer`, `security-auditor`, `accessibility-auditor`, `web-performance-auditor`). | `bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh update` *(ou `agy plugin install https://github.com/addyosmani/agent-skills.git`)* |

### B. Integrações Complementares Opcionais (Sob Demanda)

| Ferramenta | Repositório Oficial | Instalação | Quando a `project-ctx` Aciona |
| :--- | :--- | :--- | :--- |
| **Context7** | [upstash/context7](https://github.com/upstash/context7) | Agent Marketplace (`antigravity-plugins-partners/plugin/context7`) | Antes de integrar SDKs/frameworks externos ou resolver erros de tipagem, puxando documentação oficial da versão exata para evitar alucinações. |
| **Graphify** | [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify) | `pipx install graphifyy` | Em repositórios grandes (> 50 módulos) ou multimodais: se `graphify-out/GRAPH_REPORT.md` existir, o agente consulta o grafo antes de explorar diretórios. |

### C. Metodologias 3rd-Party Absorvidas Nativamente (Zero Overhead Extra)

Para manter a janela de contexto leve, os melhores padrões destas referências foram incorporados diretamente nos templates e scripts da `project-ctx`:
- **[DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail):** Minimalismo cirúrgico (*YAGNI*) em `SKILL.md` e `ctx/rules.md` — proibição de criar wrappers, adapters ou classes base para um único consumidor.
- **[SpillwaveSolutions/project-memory](https://github.com/SpillwaveSolutions/project-memory):** Memória institucional persistente em Markdown evoluída para leitura progressiva em `ctx/` (`index.md`, `handoff.md`, `rules.md`, `gotchas.md`, `decisions.md`, `tasks/`).
- **[skillrecordings/adr-skill](https://github.com/skillrecordings/adr-skill):** ADRs executáveis em `templates/adr-template.md` com vínculo obrigatório entre decisão, módulos em `ctx/map.md` e testes automatizados que verificam o invariante.
- **[garrytan/gstack](https://github.com/garrytan/gstack):** Proteção mecânica contra atalhos destrutivos e fechamento de tarefas com evidências verificáveis (`scripts/floor-guard.sh` + Seção 6 da `TASK-NNN` + subagentes revisores).
