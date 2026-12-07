---
id: TASK-NNN
title: "[Título curto da tarefa]"
status: backlog # backlog | active | blocked | done
priority: high # low | medium | high
ui_mode: N/A # N/A | Persuade | Operate | Read | Experience (Modo de Superfície Impeccable)
base_commit: "" # preencher com `git rev-parse HEAD` ao mover para active/
depends_on: []
modules: []
affected_files: []
related_adrs: []
---

# TASK-NNN: [Título da Tarefa]

## 1. Objetivo e Escopo Cirúrgico
- **Resultado esperado:** [Descreva de forma objetiva o que muda]
- **Fora de escopo (Anti-Overengineering):** [O que NÃO criar — sem wrappers/helpers extras]

## 2. Contexto Arquitetural e Regras
- **Módulos em `ctx/map.md`:** `[listar módulos e utilitários existentes a reusar]`
- **ADRs e Gotchas consultados:** `[ADR-XXX / entradas relevantes de ctx/gotchas.md]`
- **Fontes de API/SDK verificadas:** `[tipos instalados .d.ts / docs oficiais / Context7]`
- **Design & UX (Impeccable — se `ui_mode != N/A`):** `[PRODUCT.md + DESIGN.md lidos | comandos planejados: ex. shape, harden, onboard, polish, audit]`

## 3. Matriz Obrigatória de Testes da Tarefa
> Marque cada camada exigida por `ctx/testing.md`. Só use `N/A` com justificativa técnica verificável (ex.: mudança puramente CLI sem UI). Proibido mockar a própria fronteira sendo integrada.

| Camada | Obrigatória? | Arquivo(s) de Teste | Cenários Cobertos (Feliz, Bordas, Erros, Idempotência) |
| :--- | :---: | :--- | :--- |
| **Unitário** | `[Sim / N/A]` | `[tests/...]` | `[descrever]` |
| **Integração (HTTP/DB/Cache/SDK)** | `[Sim / N/A]` | `[tests/...]` | `[descrever — sem mockar DB/Cache/assinatura real da fronteira]` |
| **E2E / UI / A11y** | `[Sim / N/A]` | `[tests/...]` | `[descrever]` |

## 4. Plano de Implementação (Fatias Finas TDD)
- [ ] Fatia 1: escrever teste falhando (RED) → código mínimo (GREEN) → refatorar
- [ ] Fatia 2: `[próxima fatia verificável]`
- [ ] Atualizar `ctx/map.md` e `ctx/testing.md` se novos endpoints/módulos/fluxos foram criados

## 5. Notas de Execução e Descobertas
- *Registre decisões táticas tomadas durante a execução (e promova para `ctx/decisions.md` ou `ctx/gotchas.md` se afetarem outras tarefas).*

## 6. Matriz de Testes e Evidência TDD (Obrigatório antes de `done/`)
- **Ciclo(s) RED (falhou pelo motivo certo antes do código):**
  - `[Comando executado -> resumo do erro esperado]`
- **Ciclo(s) GREEN (passou com implementação mínima):**
  - `[Comando executado -> resumo dos testes aprovados por camada]`
- **Floor Guard (Zero skips, supressões, casts inseguros, metas reduzidas ou asserts removidos):**
  - `[Output de: bash ~/.gemini/config/skills/project-ctx/scripts/floor-guard.sh --base <base_commit>]`
- **Quality Gate Completo (Typecheck + Lint + Suíte Completa + Build):**
  - `[Comandos de ctx/testing.md executados -> 0 erros, 0 warnings, ratchet de coverage mantido]`
- **Gate Visual Impeccable (obrigatório quando `ui_mode != N/A`):**
  - `[Resultado de /impeccable audit (0 P0/P1), impeccable detect (web) e /impeccable polish]`
- **Revisão Pré-Fechamento (Code Review / Auditoria):**
  - `[Veredito de code-review-and-quality / code-reviewer / test-engineer]`

## 7. Checklist de Fechamento
- [ ] Todas as camadas aplicáveis na Seção 3 têm testes reais passando
- [ ] `floor-guard.sh` retornou `0` (clean)
- [ ] Quality Gate completo (Typecheck + Lint + Suíte + Build + Ratchet) passou com 0 erros e 0 warnings
- [ ] `ctx/map.md`, `ctx/testing.md` (e `ctx/gotchas.md` / `ctx/decisions.md`, se aplicável) sincronizados
- [ ] `ctx/index.md` e `ctx/handoff.md` atualizados
