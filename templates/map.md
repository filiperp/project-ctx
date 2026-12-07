# Mapa Vivo de Arquitetura e Domínios (`ctx/map.md`)

> **Instrução ao Agente:** Mantenha abaixo de 120 linhas. Consulte este mapa antes de fazer buscas amplas no repositório e **atualize-o na mesma tarefa** sempre que criar/mover módulos, rotas, schemas, filas ou integrações. Se o projeto tiver >50 módulos e existir `graphify-out/GRAPH_REPORT.md`, consulte-o para dependências profundas.

## 1. Visão Geral e Fronteiras
- **Estilo Arquitetural:** `[Ex.: Monólito Modular / Clean Architecture / Fullstack Next.js]`
- **Fluxo Principal:** `[Ex.: HTTP/Webhook -> Controllers -> UseCases -> Repositories (Postgres) + Cache (Redis)]`
- **Fronteiras Proibidas:** `[Ex.: Domínio nunca importa infra/HTTP diretamente; UI nunca acessa banco sem passar pela camada de serviço]`

## 2. Mapa de Módulos, Entrypoints e Testes

| Módulo / Domínio | Responsabilidade | Entrypoints / Arquivos-Chave | Integrações / Estado | ADRs | Suíte de Testes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `[ex.: core/config]` | Bootstrap, env vars, middlewares globais | `src/index.ts`, `src/config.ts` | Env | `ADR-001` | `tests/core/` |
| `[ex.: billing]` | Assinaturas, cobranças e webhooks | `src/modules/billing/` | Stripe SDK, DB `subscriptions`, Redis `sub:*` | `ADR-002` | `tests/billing/` (unit + int) |

## 3. Helpers e Utilitários Compartilhados (Reusar Antes de Criar)
- **Erros / Result:** `[caminho]`
- **Auth / Sessão:** `[caminho]`
- **Cliente HTTP / SDKs / Cache:** `[caminho]`
- **Design System / Tokens (`DESIGN.md` — Impeccable):** `[caminho de tokens, tema e componentes base]`
- **Helpers de Teste / Fixtures / Factories:** `[caminho]`
