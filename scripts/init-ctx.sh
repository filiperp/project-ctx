#!/usr/bin/env sh
# init-ctx.sh — Inicializa (ou completa sem sobrescrever) a estrutura ctx/ em um projeto.
# Uso: bash ~/.gemini/config/skills/project-ctx/scripts/init-ctx.sh [diretorio-do-projeto]

set -eu

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  sed -n '2,3p' "$0" | sed 's/^# //'
  exit 0
fi

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
TEMPLATES_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/../templates" && pwd)
RAW_TARGET=${1:-.}

if [ ! -d "$RAW_TARGET" ]; then
  echo "init-ctx: diretorio alvo nao existe: $RAW_TARGET" >&2
  exit 1
fi

TARGET_ROOT=$(CDPATH= cd -- "$RAW_TARGET" && pwd)
CTX_DIR="$TARGET_ROOT/ctx"
mkdir -p "$CTX_DIR/adrs" "$CTX_DIR/tasks/backlog" "$CTX_DIR/tasks/active" "$CTX_DIR/tasks/done"

TODAY=$(date +%Y-%m-%d)
NOW=$(date +"%Y-%m-%d %H:%M")
BRANCH=$(git -C "$TARGET_ROOT" symbolic-ref --quiet --short HEAD 2>/dev/null || git -C "$TARGET_ROOT" rev-parse --verify --abbrev-ref HEAD 2>/dev/null || true)
BRANCH=$(printf '%s' "$BRANCH" | head -n 1)
: "${BRANCH:=main}"

CREATED_COUNT=0
copy_if_missing() {
  src="$1"
  dest="$2"
  if [ ! -s "$dest" ]; then
    tmp_dest="$dest.tmp.$$"
    sed -e "s/YYYY-MM-DD HH:MM/$NOW/g" \
        -e "s/YYYY-MM-DD/$TODAY/g" \
        -e "s|{{BRANCH}}|$BRANCH|g" "$src" > "$tmp_dest"
    mv "$tmp_dest" "$dest"
    CREATED_COUNT=$((CREATED_COUNT + 1))
    echo "init-ctx: criado $dest"
  else
    echo "init-ctx: preservado (ja existe) $dest"
  fi
}

for f in index.md handoff.md rules.md map.md testing.md gotchas.md decisions.md; do
  copy_if_missing "$TEMPLATES_DIR/$f" "$CTX_DIR/$f"
done

# So cria TASK-001-bootstrap.md se ainda nao houver nenhuma tarefa em active/, backlog/ ou done/
has_tasks=$(find "$CTX_DIR/tasks" -type f -name 'TASK-*.md' 2>/dev/null | head -n 1 || true)
if [ -z "$has_tasks" ]; then
  copy_if_missing "$TEMPLATES_DIR/bootstrap-task.md" "$CTX_DIR/tasks/active/TASK-001-bootstrap.md"
elif [ "$CREATED_COUNT" -gt 0 ]; then
  echo "init-ctx: aviso — novos arquivos base foram adicionados a um ctx/ existente; preencha os placeholders antes de iniciar novas features."
fi

echo "init-ctx: estrutura ctx/ pronta em $CTX_DIR"
