# Regras e Convenções do Projeto (`ctx/rules.md`)

> **Aviso aos Agentes:** Mantenha abaixo de 120 linhas. Leia antes de planejar ou editar código. Estas regras têm prioridade sobre preferências padrão.

## 1. Stack e Ambiente
- **Linguagem / Runtime:** `[A definir]`
- **Framework Principal:** `[A definir]`
- **Banco de Dados / Cache / Filas:** `[A definir]`
- **Gerenciador de Pacotes / Runner de Testes:** `[A definir]`

## 2. Regras de Negócio Invioláveis
- `[Ex.: Toda mutação financeira ou de assinatura deve ser idempotente e registrada em transação]`

## 3. Convenções de Código, Minimalismo e Arquitetura
- **Arquitetura:** `[Ex.: Monólito Modular — respeitar fronteiras de ctx/map.md]`
- **Minimalismo Cirúrgico (YAGNI):** Escreva apenas o código estritamente necessário. Proibido criar wrappers, classes base ou abstrações genéricas para um único caso de uso; reuse utilitários listados em `ctx/map.md`.
- **APIs e SDKs baseados em Fonte:** Nunca adivinhe assinaturas de bibliotecas de memória. Verifique os tipos instalados (`.d.ts`/código-fonte) ou documentação oficial atualizada (Context7 / docs oficiais) antes de implementar.
- **Nomenclatura:** `[Ex.: Inglês para código/commits, Português para documentação em ctx/]`

## 4. Proibições Estritas (Verificadas pelo Floor Guard)
- Proibido silenciar erros com `@ts-ignore`, `@ts-expect-error`, `as any`, `as unknown as`, `eslint-disable`, `# noqa`, `# type: ignore`, `# pragma: no cover` ou `// nolint`.
- Proibido usar `.skip`, `.todo`, `.fixme`, deletar testes, remover asserções ou baixar metas de `ctx/testing.md` para ficar verde.

## 5. Governança de Dependências e Dados
- Proibido adicionar dependências externas sem registrar em `ctx/decisions.md` (ou `ctx/adrs/` se estrutural).
- Proibido alterar schemas de banco sem migration reversível.
