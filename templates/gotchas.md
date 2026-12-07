# Armadilhas, Flakes e Bugs Resolvidos (`ctx/gotchas.md`)

> **Instrução ao Agente:** Leia obrigatoriamente **antes** de debugar erros, mexer em testes intermitentes ou integrar SDKs/serviços externos. Ao resolver um bug não-óbvio, adicione uma linha concisa aqui na mesma tarefa.

| Data | Módulo / Lib | Sintoma / Erro | Causa Raiz | Solução Definitiva / Regra |
| :--- | :--- | :--- | :--- | :--- |
| YYYY-MM-DD | `[ex.: stripe-sdk]` | `[ex.: Falha de assinatura no webhook]` | `[ex.: Express parseou JSON antes de constructEvent]` | `[ex.: Usar raw body buffer na rota /webhooks/stripe]` |
