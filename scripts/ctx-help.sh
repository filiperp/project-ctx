#!/usr/bin/env sh
# ctx-help.sh — Helper manual, dicionario de comandos, inventario/atualizador 3rd-party e diagnostico do project-ctx.
# Uso:
#   bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh                  # resumo geral (ctx + impeccable + 3rd-party)
#   bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh ctx              # dicionario de comandos do project-ctx
#   bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh impeccable       # dicionario completo dos 28 comandos do impeccable correlacionados
#   bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh sintomas         # receituario rapido "sintoma -> comando exato"
#   bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh 3rd-party        # lista todas as skills/plugins 3rd-party usados e versoes instaladas
#   bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh update           # verifica e atualiza as skills/plugins 3rd-party instalados
#   bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh status [dir]     # diagnostico ao vivo do projeto atual (ctx/ + PRODUCT.md + DESIGN.md)
#   bash ~/.gemini/config/skills/project-ctx/scripts/ctx-help.sh <termo>          # pesquisa estilo dicionario (ex.: polish, harden, adr, flaky, mobile)

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DICT_FILE=$(CDPATH= cd -- "$SCRIPT_DIR/../references" && pwd)/commands-dictionary.md
CONFIG_ROOT="${HOME}/.gemini/config"

read_impeccable_ver() {
  imp_md="$CONFIG_ROOT/skills/impeccable/SKILL.md"
  if [ -f "$imp_md" ]; then
    awk '/^version:/ { print $2; exit }' "$imp_md"
  else
    echo "nao-instalado"
  fi
}

read_plugin_ver() {
  pjson="$1"
  if [ -f "$pjson" ]; then
    awk -F'"' '/"version"[[:space:]]*:/ { print $4; exit }' "$pjson"
  else
    echo "nao-instalado"
  fi
}

show_overview() {
  imp_v=$(read_impeccable_ver)
  sp_v=$(read_plugin_ver "$CONFIG_ROOT/plugins/superpowers/plugin.json")
  as_v=$(read_plugin_ver "$CONFIG_ROOT/plugins/agent-skills/plugin.json")

  cat <<EOF
================================================================================
  PROJECT-CTX + IMPECCABLE — GUIA RAPIDO DE COMANDOS (MANUAL / DICIONARIO)
================================================================================

[1] COMANDOS DO PROJECT-CTX (peca no chat "ctx <comando>" ou rode os scripts):
  ctx help [termo]     Pesquisa no dicionario por comando, fase ou sintoma
  ctx init             Cria/completa ctx/ (init-ctx.sh) + checa PRODUCT.md/DESIGN.md
  ctx status           Radar da sessao: tarefa ativa, handoff, floor-guard e UI
  ctx map              Atualiza ctx/map.md (modulos, entrypoints, helpers e DESIGN.md)
  ctx plan <escopo>    Fatia em ctx/tasks/backlog/TASK-NNN (+ /impeccable shape se UI)
  ctx start <TASK>     Move p/ active/, grava base_commit e carrega contexto seletivo
  ctx guard            Roda floor-guard.sh no diff (+ impeccable detect em UI web)
  ctx verify           Gate completo: testes multicamada + build + /impeccable audit
  ctx done <TASK>      Fecha tarefa em done/ apos gates verdes e sincroniza ctx/
  ctx adr <titulo>     Cria ADR formal em ctx/adrs/ vinculado a modulos e testes
  ctx decision <nota>  Registra decisao tatica rapida em ctx/decisions.md
  ctx gotcha <erro>    Registra causa raiz de bug/flake/SDK em ctx/gotchas.md
  ctx handoff          Salva checkpoint em ctx/handoff.md p/ nova sessao ou /compact
  ctx doctor           Audita integridade de ctx/ (+ /impeccable doctor para UI)
  ctx 3rd-party        Lista skills/plugins 3rd-party integrados e versoes locais
  ctx update           Verifica e atualiza todas as skills 3rd-party instaladas

[2] CORRELACAO RAPIDA COM IMPECCABLE (uso permanente em toda tarefa com UI):
  Fundacao & Sistema : /impeccable init (PRODUCT.md) | document (DESIGN.md)
                       /impeccable shape (brief UX)  | extract (tokens -> map.md)
                       /impeccable foundations       | doctor | hooks | pin
  Avaliacao & Gate   : /impeccable critique (UX score) | audit (a11y/perf P0-P3)
  Direcao & Refino   : /impeccable bolder | quieter | distill | harden | onboard | polish
  Foco Visual        : /impeccable typeset | layout | colorize | animate | delight | overdrive
  Correcao & Browser : /impeccable clarify | adapt | optimize | live | generate

[3] ECOSSISTEMA 3RD-PARTY USADO PELA PROJECT-CTX:
  Ativos instalados  : pbakaus/impeccable (${imp_v}) — Design, UX, detector & DESIGN.md
                       obra/superpowers (${sp_v}) — Brainstorming, Plans, TDD, Subagents
                       addyosmani/agent-skills (${as_v}) — 26 skills SDLC + 5 auditores
  Opcionais          : upstash/context7 (docs oficiais SDKs) | Graphify-Labs/graphify (>50 mods)
  Absorvidos nativos : DietrichGebert/ponytail (YAGNI) | SpillwaveSolutions/project-memory
                       skillrecordings/adr-skill (ADRs testaveis) | garrytan/gstack (gates QA)

[4] CONSULTAS DETALHADAS NESTE HELPER:
  ... ctx-help.sh ctx          -> Tabela completa dos comandos ctx
  ... ctx-help.sh impeccable   -> Os 28 comandos do Impeccable e impacto em ctx/
  ... ctx-help.sh sintomas     -> Receituario "Sintoma -> Qual comando rodar"
  ... ctx-help.sh 3rd-party    -> Detalhes, links, caminhos e versoes das 3rd-party
  ... ctx-help.sh update       -> Atualizar skills/plugins 3rd-party para a ultima versao
  ... ctx-help.sh status [dir] -> Diagnosticar projeto atual (ctx/ + Impeccable)
  ... ctx-help.sh <palavra>    -> Buscar verbete (ex.: harden, polish, flaky, adr)
EOF
}

print_section() {
  start_pat="$1"
  end_pat="$2"
  awk -v s="$start_pat" -v e="$end_pat" '
    $0 ~ s { printing = 1 }
    printing && e != "" && $0 ~ e && seen_start { exit }
    printing {
      print
      seen_start = 1
    }
  ' "$DICT_FILE"
}

show_third_party() {
  print_section "^## Parte 5" ""
  echo ""
  echo "=== ESTADO INSTALADO NESTA MAQUINA ($CONFIG_ROOT) ==="
  imp_v=$(read_impeccable_ver)
  imp_eng="n/a"
  if [ -f "$CONFIG_ROOT/skills/impeccable/scripts/VERSION" ]; then
    imp_eng=$(cat "$CONFIG_ROOT/skills/impeccable/scripts/VERSION" | tr -d '[:space:]')
  fi
  sp_v=$(read_plugin_ver "$CONFIG_ROOT/plugins/superpowers/plugin.json")
  as_v=$(read_plugin_ver "$CONFIG_ROOT/plugins/agent-skills/plugin.json")

  echo "1. pbakaus/impeccable       : v${imp_v} (engine ${imp_eng}) -> $CONFIG_ROOT/skills/impeccable"
  echo "2. obra/superpowers         : v${sp_v} -> $CONFIG_ROOT/plugins/superpowers"
  echo "3. addyosmani/agent-skills  : v${as_v} -> $CONFIG_ROOT/plugins/agent-skills"

  c7_dir=$(find "$CONFIG_ROOT/plugins" -maxdepth 2 -name 'plugin.json' -exec grep -l '"context7"' {} + 2>/dev/null | head -n 1 || true)
  if [ -n "$c7_dir" ]; then
    echo "4. upstash/context7         : instalado ($(dirname "$c7_dir"))"
  else
    echo "4. upstash/context7         : opcional (disponivel no Agent Marketplace: antigravity-plugins-partners/plugin/context7)"
  fi

  if command -v graphify >/dev/null 2>&1; then
    echo "5. Graphify-Labs/graphify   : instalado ($(command -v graphify))"
  else
    echo "5. Graphify-Labs/graphify   : opcional para repos >50 modulos (pipx install graphifyy)"
  fi
}

update_third_party() {
  echo "=== ATUALIZANDO SKILLS & PLUGINS 3RD-PARTY ==="

  # 1. Impeccable
  IMP_BIN="$CONFIG_ROOT/skills/impeccable/scripts/impeccable"
  if [ -x "$IMP_BIN" ]; then
    echo "[1/3] Atualizando pbakaus/impeccable..."
    (cd "$HOME" && HOME="$HOME" "$IMP_BIN" update --global -y) || echo "Aviso: falha ao rodar impeccable update"
    echo "      -> Impeccable atual: v$(read_impeccable_ver)"
  else
    echo "[1/3] pbakaus/impeccable nao encontrado em $IMP_BIN (instale com: npx impeccable install)"
  fi

  # 2. Addy's Agent Skills
  AS_DIR="$CONFIG_ROOT/plugins/agent-skills"
  if [ -d "$AS_DIR" ]; then
    echo "[2/3] Sincronizando addyosmani/agent-skills do GitHub (main)..."
    tmp_as=$(mktemp -d "${TMPDIR:-/tmp}/agent-skills-upd.XXXXXX")
    if git clone --depth 1 -q https://github.com/addyosmani/agent-skills.git "$tmp_as"; then
      new_ver=$(awk -F'"' '/"version"[[:space:]]*:/ { print $4; exit }' "$tmp_as/plugin.json")
      rm -rf "$AS_DIR/skills" "$AS_DIR/agents" "$AS_DIR/references"
      cp -R "$tmp_as/skills" "$AS_DIR/skills"
      cp -R "$tmp_as/agents" "$AS_DIR/agents"
      cp -R "$tmp_as/references" "$AS_DIR/references"
      cp "$tmp_as/README.md" "$tmp_as/LICENSE" "$AS_DIR/"
      if [ -n "$new_ver" ] && [ -f "$AS_DIR/plugin.json" ]; then
        sed -e "s/\"version\"[[:space:]]*:[[:space:]]*\"[^\"]*\"/\"version\": \"$new_ver\"/" "$AS_DIR/plugin.json" > "$AS_DIR/plugin.json.tmp"
        mv "$AS_DIR/plugin.json.tmp" "$AS_DIR/plugin.json"
      fi
      echo "      -> Addy's Agent Skills sincronizado: v$(read_plugin_ver "$AS_DIR/plugin.json")"
    else
      echo "      -> Aviso: nao foi possivel clonar addyosmani/agent-skills"
    fi
    rm -rf "$tmp_as"
  else
    echo "[2/3] addyosmani/agent-skills nao instalado em $AS_DIR"
  fi

  # 3. Obra Superpowers (gerenciado pelo Marketplace — checa versao upstream sem corromper estado do Marketplace)
  SP_PJSON="$CONFIG_ROOT/plugins/superpowers/plugin.json"
  echo "[3/3] Verificando obra/superpowers..."
  local_sp=$(read_plugin_ver "$SP_PJSON")
  upstream_sp=$(curl -sSL --max-time 6 https://raw.githubusercontent.com/obra/superpowers/main/.antigravity-plugin/plugin.json 2>/dev/null | awk -F'"' '/"version"[[:space:]]*:/ { print $4; exit }' || true)
  if [ -n "$upstream_sp" ]; then
    case "$local_sp" in
      "$upstream_sp"*)
        echo "      -> Superpowers em dia: local v${local_sp} (upstream v${upstream_sp})"
        ;;
      *)
        echo "      -> Nova versao disponivel no upstream: local v${local_sp} vs upstream v${upstream_sp}"
        echo "         Atualize pelo painel customization://superpowers no Antigravity."
        ;;
    esac
  else
    echo "      -> Superpowers local: v${local_sp} (nao foi possivel consultar upstream)"
  fi

  echo "=== Concluido ==="
}

run_status() {
  target=${1:-.}
  if [ ! -d "$target" ]; then
    echo "ctx-help: diretorio nao encontrado: $target" >&2
    exit 1
  fi
  root=$(CDPATH= cd -- "$target" && pwd)
  echo "=== DIAGNOSTICO DO PROJETO: $root ==="

  if [ -d "$root/ctx" ]; then
    echo "[OK] Pasta ctx/ encontrada"
    missing=""
    for f in index.md handoff.md rules.md map.md testing.md gotchas.md decisions.md; do
      if [ ! -s "$root/ctx/$f" ]; then
        missing="$missing $f"
      fi
    done
    if [ -n "$missing" ]; then
      echo "[PENDENTE] Arquivos base ausentes/vazios em ctx/:$missing"
      echo "           -> Rode: bash ~/.gemini/config/skills/project-ctx/scripts/init-ctx.sh \"$root\""
    else
      echo "[OK] Todos os 7 arquivos base de ctx/ estao presentes"
    fi

    placeholders=$(grep -lE '\[A definir\]|\[ex\.:|\[Medir no TASK-001' "$root/ctx/rules.md" "$root/ctx/map.md" "$root/ctx/testing.md" 2>/dev/null | sed "s|$root/||g" | tr '\n' ' ' || true)
    if [ -n "$placeholders" ]; then
      echo "[ATENCAO] Placeholders iniciais ainda nao preenchidos em: $placeholders"
    fi

    active_tasks=$(find "$root/ctx/tasks/active" -maxdepth 1 -type f -name 'TASK-*.md' 2>/dev/null | sed "s|$root/ctx/tasks/active/||g" | tr '\n' ' ' || true)
    backlog_count=$(find "$root/ctx/tasks/backlog" -maxdepth 1 -type f -name 'TASK-*.md' 2>/dev/null | wc -l | tr -d ' ')
    done_count=$(find "$root/ctx/tasks/done" -maxdepth 1 -type f -name 'TASK-*.md' 2>/dev/null | wc -l | tr -d ' ')
    echo "[TAREFAS] Ativas: ${active_tasks:-nenhuma} | Backlog: $backlog_count | Concluidas: $done_count"
  else
    echo "[AUSENTE] Pasta ctx/ ainda nao inicializada neste projeto."
    echo "          -> Recomendacao: peca 'ctx init' ou rode init-ctx.sh"
  fi

  echo "--- Estado Impeccable (Design & UI) ---"
  if [ -s "$root/PRODUCT.md" ]; then
    echo "[OK] PRODUCT.md presente (contexto estrategico Impeccable)"
  else
    echo "[AUSENTE] PRODUCT.md -> se o projeto tem UI, rode '/impeccable init'"
  fi

  if [ -s "$root/DESIGN.md" ]; then
    echo "[OK] DESIGN.md presente (sistema visual Impeccable)"
  else
    echo "[AUSENTE] DESIGN.md -> se ja existe UI, rode '/impeccable document' (ou '/impeccable shape' p/ criar)"
  fi
}

MODE=${1:-overview}

case "$MODE" in
  -h|--help|overview|all|--all)
    show_overview
    ;;
  ctx|comandos)
    print_section "^## Parte 1" "^## Parte 2"
    ;;
  impeccable|design|ui|modos)
    print_section "^## Parte 2" "^## Parte 4"
    ;;
  sintomas|receitas|dicionario|fluxo|fluxos)
    print_section "^## Parte 4" "^## Parte 5"
    ;;
  3rd-party|third-party|3rd|deps|plugins|skills)
    show_third_party
    ;;
  update|update-3rd-party|update-deps|upgrade)
    update_third_party
    ;;
  status|diagnostico|check)
    run_status "${2:-.}"
    ;;
  *)
    QUERY="$*"
    echo "=== BUSCA NO DICIONARIO POR: \"$QUERY\" ==="
    matches=$(grep -i -n -C 1 -- "$QUERY" "$DICT_FILE" || true)
    if [ -n "$matches" ]; then
      printf '%s\n' "$matches"
    else
      echo "Nenhum verbete exato para \"$QUERY\". Tente: ctx, impeccable, sintomas, 3rd-party, update, status, polish, harden, audit, adr, flaky."
      exit 1
    fi
    ;;
esac
