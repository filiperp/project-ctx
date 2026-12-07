---
id: TASK-001
title: "Bootstrap de contexto, mapa de arquitetura e baseline de testes"
status: active
priority: high
depends_on: []
modules: ["root"]
affected_files: ["ctx/rules.md", "ctx/map.md", "ctx/testing.md", "ctx/index.md", "ctx/handoff.md"]
related_adrs: []
---

# TASK-001: Bootstrap de Contexto, Mapa e Baseline de Testes

## 1. Objetivo e Escopo Cirúrgico
Mapear a arquitetura real do repositório em `ctx/map.md`, registrar stack e regras invioláveis em `ctx/rules.md` e estabelecer os comandos canônicos e a linha de base (ratchet) de cobertura em `ctx/testing.md`.

## 2. Plano de Execução
- [ ] Detectar stack, gerenciador de pacotes, linters, typecheck e test runners existentes (`package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`, CI)
- [ ] Preencher `ctx/rules.md` com stack real, convenções e regras de negócio críticas
- [ ] Mapear todos os módulos/domínios, entrypoints, integrações, utilitários compartilhados e pastas de teste em `ctx/map.md` (< 120 linhas)
- [ ] Se o projeto tiver UI/frontend, verificar `PRODUCT.md` (`/impeccable init`) e `DESIGN.md` (`/impeccable document`) e registrar componentes/tokens base na Seção 3 de `ctx/map.md`
- [ ] Rodar a suíte de testes atual uma vez, registrar comandos canônicos, baseline de coverage e gaps por módulo em `ctx/testing.md`
- [ ] Mover esta tarefa para `ctx/tasks/done/TASK-001-bootstrap.md` e atualizar `ctx/index.md` e `ctx/handoff.md`

## 3. Critérios de Verificação
- [ ] `ctx/rules.md`, `ctx/map.md` e `ctx/testing.md` preenchidos sem placeholders `[A definir]` nos itens existentes do projeto
- [ ] `ctx/index.md` (< 80 linhas) e `ctx/handoff.md` refletem o próximo passo real do projeto
