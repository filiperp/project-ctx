# Matriz de Cobertura e Contrato de Qualidade (`ctx/testing.md`)

> **Instrução ao Agente:** Este arquivo define o piso inegociável de testes do projeto. Nenhuma tarefa vai para `ctx/tasks/done/` sem cumprir as camadas exigidas abaixo e passar no `floor-guard.sh`. Nunca reduza thresholds para fazer uma tarefa passar.

## 1. Comandos Canônicos do Projeto
- **Typecheck:** `[ex.: npm run typecheck / mypy .]`
- **Lint:** `[ex.: npm run lint / ruff check .]`
- **Build:** `[ex.: npm run build / cargo build]`
- **Testes Unitários:** `[ex.: npm run test:unit / pytest tests/unit]`
- **Testes de Integração:** `[ex.: npm run test:integration / pytest tests/integration]`
- **Testes E2E / UI:** `[ex.: npm run test:e2e / npx playwright test]`
- **Coverage (Diff & Global):** `[ex.: npm run test:coverage / pytest --cov]`
- **Floor Guard (Obrigatório pré-done):** `bash ~/.gemini/config/skills/project-ctx/scripts/floor-guard.sh`
- **Gate Visual Impeccable (Obrigatório se houver UI):** `/impeccable audit <alvo>` (0 P0/P1) + `npx impeccable detect <alvo>` (web)

## 2. Regra de Cobertura por Tipo de Mudança (Anti-Mock Superficial)
1. **Regra de negócio pura / cálculo / parser / validador** → **Unitário obrigatório** (caminho feliz, limites/bordas e erros).
2. **Endpoint HTTP, Webhook, Fila, Banco de Dados, Cache ou SDK externo** → **Integração real obrigatória** exercitando serialização/raw-body, validação de assinatura/auth, persistência/transação e invalidação de cache. *Proibido mockar o método do SDK/repositório em memória na própria fronteira integrada (para APIs SaaS externas sem container local, exercite o cliente real do SDK contra um servidor/interceptador HTTP local determinístico ou validador criptográfico real).*
3. **Fluxo crítico de usuário / tela / componente interativo** → **E2E ou teste de componente renderizado** + verificação de acessibilidade básica.
4. **Bug fix ou teste intermitente (*flaky*)** → **Teste determinístico de reprodução da causa raiz** que falha antes da correção. *Proibido rodar até passar ("flake roulette"), adicionar `sleep` arbitrário ou marcar `.skip`.*

## 3. Ratchet de Cobertura (Só Sobe, Nunca Cai)
- **Linhas alteradas no diff:** `>= 85%` (padrão recomendado; `100%` em fluxos críticos de auth/pagamentos/dados).
- **Cobertura global atual (Baseline):** `[Medir no TASK-001 e registrar ex.: 74.2% — proibido cair]`.

## 4. Matriz Viva por Módulo

| Módulo / Domínio | Unitário | Integração | E2E / UI | Fluxos Críticos Cobertos | Gaps / Dívida de Teste |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `[ex.: core/config]` | [ ] | [ ] | N/A | Validação de variáveis de ambiente no boot | Mapear no `TASK-001` |
