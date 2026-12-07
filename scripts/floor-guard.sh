#!/usr/bin/env sh
# floor-guard.sh — Verificacao mecanica no git diff contra enfraquecimento de testes e qualidade.
# Detecta: supressoes (@ts-ignore/@ts-expect-error/eslint-disable/noqa/nolint/pragma: no cover),
# casts inseguros em TS (as any / as unknown as / : any), testes pulados/deletados (.skip/.todo/fixme),
# assercoes removidas de testes existentes, stubs/TODOs inacabados e reducao de metas/strictness.
# Nunca imprime o texto da linha nos alertas para evitar vazamento de segredos nos logs.
# Codigos de saida: 0 = limpo, 1 = violacao encontrada, 2 = nao foi possivel executar.
# Uso: bash ~/.gemini/config/skills/project-ctx/scripts/floor-guard.sh [--base <git-ref>]

set -eu

BASE_REF=""
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help)
      sed -n '2,8p' "$0" | sed 's/^# //'
      exit 0
      ;;
    --base)
      shift
      BASE_REF=${1:-}
      if [ -z "$BASE_REF" ]; then
        echo "floor-guard: --base exige uma referencia git" >&2
        exit 2
      fi
      shift
      ;;
    --base=*)
      BASE_REF=${1#--base=}
      if [ -z "$BASE_REF" ]; then
        echo "floor-guard: --base exige uma referencia git" >&2
        exit 2
      fi
      shift
      ;;
    *)
      echo "floor-guard: argumento desconhecido: $1" >&2
      exit 2
      ;;
  esac
done

TOP=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [ -z "$TOP" ]; then
  echo "floor-guard: diretorio atual nao e um repositorio git" >&2
  exit 2
fi
cd "$TOP"

AUTO_NOTE=""
if [ -n "$BASE_REF" ]; then
  MERGE_BASE=$(git merge-base "$BASE_REF" HEAD 2>/dev/null || git rev-parse --verify "$BASE_REF" 2>/dev/null || true)
  if [ -z "$MERGE_BASE" ]; then
    echo "floor-guard: nao foi possivel resolver --base $BASE_REF" >&2
    exit 2
  fi
else
  if git rev-parse --verify HEAD >/dev/null 2>&1; then
    HEAD_SHA=$(git rev-parse HEAD)
    MERGE_BASE=""
    BEST_DIST=""
    ORIGIN_HEAD=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || true)
    for candidate in $ORIGIN_HEAD main master origin/main origin/master develop origin/develop; do
      if [ -n "$candidate" ] && git rev-parse --verify "$candidate" >/dev/null 2>&1; then
        mb=$(git merge-base "$candidate" HEAD 2>/dev/null || true)
        if [ -n "$mb" ] && [ "$mb" != "$HEAD_SHA" ]; then
          dist=$(git rev-list --count "$mb..HEAD" 2>/dev/null || echo "")
          if [ -n "$dist" ]; then
            if [ -z "$BEST_DIST" ] || [ "$dist" -lt "$BEST_DIST" ]; then
              BEST_DIST="$dist"
              MERGE_BASE="$mb"
            fi
          fi
        fi
      fi
    done
    if [ -z "$MERGE_BASE" ]; then
      dirty_tracked=$(git status --porcelain --untracked-files=normal 2>/dev/null | head -n 1 || true)
      if [ -z "$dirty_tracked" ] && git rev-parse --verify HEAD~1 >/dev/null 2>&1; then
        MERGE_BASE=$(git rev-parse HEAD~1)
        AUTO_NOTE="arvore limpa; inspecionado ultimo commit HEAD~1..HEAD (passe --base <sha> para multiplos commits)"
      else
        MERGE_BASE="$HEAD_SHA"
      fi
    fi
  else
    MERGE_BASE=$(git hash-object -t tree /dev/null)
  fi
fi

TMP_DIFF=$(mktemp "${TMPDIR:-/tmp}/floor-guard.XXXXXX")
TMP_OUT=$(mktemp "${TMPDIR:-/tmp}/floor-guard-out.XXXXXX")
cleanup() {
  rm -f "$TMP_DIFF" "$TMP_OUT"
}
trap cleanup EXIT
trap 'cleanup; exit 130' INT TERM

GIT_DIFF_FLAGS="--no-color --no-ext-diff --src-prefix=a/ --dst-prefix=b/ --unified=0"
git -c core.quotepath=false diff $GIT_DIFF_FLAGS "$MERGE_BASE" -- > "$TMP_DIFF"

git -c core.quotepath=false ls-files --others --exclude-standard | while IFS= read -r uf; do
  if [ -f "$uf" ] && [ ! -L "$uf" ]; then
    git -c core.quotepath=false diff $GIT_DIFF_FLAGS --no-index -- /dev/null "$uf" >> "$TMP_DIFF" || true
  fi
done

set +e
awk -v auto_note="$AUTO_NOTE" '
function is_ignored_doc(p) {
  if (p ~ /^ctx\// || p ~ /^docs\// || p ~ /^\.agents?\// || p ~ /^\.claude\// || p ~ /^\.gemini\//) return 1
  if (p ~ /(^|\/)floor-guard\.(sh|mjs|js)$/) return 1
  if (p ~ /\.(md|mdx|txt|json|lock|lockb|sum|map|ya?ml|toml|svg|png|jpg|jpeg|gif|webp|ico|woff2?|ttf|pdf|min\.js)$/) return 1
  return 0
}
function is_ts_file(p) {
  return (p ~ /\.(ts|tsx|mts|cts)$/)
}
function is_hash_comment_file(p) {
  return (p ~ /\.(py|rb|sh|bash|zsh|pl|r|R)$/)
}
function has_test_runner_name(p) {
  return (p ~ /(\.|-)((test|spec|e2e-spec))\.[^\/]+$/ || p ~ /_(test|spec)\.[^\/]+$/ || p ~ /(^|\/)test_[^\/]+$/ || p ~ /Test\.(java|kt|scala|cs)$/)
}
function is_test_file(p) {
  if (p ~ /\.(bak|disabled|old|orig|tmp)$/) return 0
  if (p ~ /(^|\/)(fixtures|helpers|mocks|__mocks__|__snapshots__|utils)\//) return 0
  if (has_test_runner_name(p)) return 1
  if (p ~ /(^|\/)(tests?|__tests__|spec|e2e|playwright|cypress)\/.*\.(ts|tsx|mts|cts|js|jsx|mjs|cjs|py|rb|go|rs|java|kt|scala|cs|php|ex|exs)$/) return 1
  return 0
}
function is_tsconfig(p) {
  return (p ~ /(^|\/)tsconfig(\.[^\/]+)?\.json$/)
}
function is_threshold_doc(p) {
  return (p == "ctx/testing.md" || p == "CONSTRAINTS.md")
}
function strip_prefix(s) {
  gsub(/^"|"$/, "", s)
  sub(/^[ab]\//, "", s)
  sub(/^\.\//, "", s)
  sub(/\t.*$/, "", s)
  return s
}
function is_assertion_line(t) {
  if (t ~ /^[[:space:]]*(\/\/|#|\/\*|\*)/) return 0
  if (t ~ /(^|[^[:alnum:]_])expect([[:space:]]*<[^>]+>)?[[:space:]]*\(/) return 1
  if (t ~ /(^|[^[:alnum:]_])(assert|require)(\.[[:alpha:]_][[:alnum:]_]*)?[[:space:]]*\(/) return 1
  if (t ~ /(^|[^[:alnum:]_])(assertEquals|assertEqual|assertTrue|assertFalse|assertRaises|assertRejects|assertThat|assertNotNull)[[:space:]]*\(/) return 1
  if (t ~ /(^|[^[:alnum:]_])assert(_eq|_ne|_matches)?![[:space:]]*\(/) return 1
  if (t ~ /^[[:space:]]*assert[[:space:]]+[^[:space:]]/) return 1
  if (t ~ /\.should\.(be|equal|eql|have|include|match|exist|throw|not|deep)([^[:alnum:]_]|$)|\.should\(/) return 1
  return 0
}
function extract_first_pct(t,   s) {
  s = t
  if (match(s, /[0-9]+(\.[0-9]+)?%/)) {
    return substr(s, RSTART, RLENGTH - 1) + 0
  }
  return -1
}
BEGIN {
  in_header = 0
  file = ""
  old_file = ""
  old_line = 0
  new_line = 0
  removed_count = 0
  violations = 0
  file_WasDeleted = 0
}
/^diff / {
  in_header = 1
  file = ""
  old_file = ""
  file_WasDeleted = 0
  next
}
in_header && /^deleted file mode / {
  file_WasDeleted = 1
  next
}
in_header && /^rename from / {
  old_file = strip_prefix(substr($0, 13))
  next
}
in_header && /^rename to / {
  file = strip_prefix(substr($0, 11))
  if ((is_test_file(old_file) && !is_test_file(file)) || (has_test_runner_name(old_file) && !has_test_runner_name(file))) {
    printf "  [test-deleted] %s -> %s (arquivo de teste renomeado para fora da suite)\n", old_file, file
    violations++
  }
  next
}
/^@@ / {
  in_header = 0
  old_line = 0
  new_line = 0
  header = $0
  sub(/^@@ -/, "", header)
  split(header, parts, " ")
  split(parts[1], o, ",")
  old_line = o[1] + 0
  sub(/^\+/, "", parts[2])
  split(parts[2], n, ",")
  new_line = n[1] + 0
  next
}
in_header && /^--- / {
  old_file = strip_prefix(substr($0, 5))
  next
}
in_header && /^\+\+\+ / {
  raw_new = substr($0, 5)
  sub(/\t.*$/, "", raw_new)
  gsub(/^"|"$/, "", raw_new)
  if (raw_new == "/dev/null") {
    file = old_file
    deleted[file] = 1
    if (is_test_file(file)) {
      printf "  [test-deleted] %s (arquivo de teste deletado)\n", file
      violations++
    }
  } else {
    file = strip_prefix(raw_new)
  }
  next
}
!in_header && /^\+/ {
  text = substr($0, 2)
  loc = sprintf("%s:%d", file, new_line)
  new_line++

  if (is_tsconfig(file) && text ~ /"(strict|noImplicitAny|strictNullChecks)"[[:space:]]*:[[:space:]]*false/) {
    printf "  [config-weakened] %s\n", loc
    violations++
  }
  if (is_threshold_doc(file)) {
    pct = extract_first_pct(text)
    if (pct >= 0) {
      added_pct_count[file]++
      added_pct_val[file, added_pct_count[file]] = pct
      added_pct_loc[file, added_pct_count[file]] = loc
    }
  }

  if (is_ignored_doc(file)) next

  if (text ~ /@ts-ignore|@ts-expect-error|@ts-nocheck|eslint-disable|biome-ignore|# *noqa|# *type: *ignore|# *pyright: *ignore|# *pragma: *no *cover|\/\/ *nolint|istanbul ignore|c8 ignore|v8 ignore|nosemgrep|gitleaks:allow|Stryker disable/) {
    printf "  [silenced-checker] %s\n", loc
    violations++
  }

  if (is_ts_file(file)) {
    code_only = text
    if (code_only !~ /^[[:space:]]*(\/\/|\*|\/\*)/) {
      sub(/\/\/.*$/, "", code_only)
      if (code_only ~ /(^|[^[:alnum:]_])(as|satisfies)[[:space:]]+any([^[:alnum:]_]|$)|(^|[^[:alnum:]_])as[[:space:]]+unknown[[:space:]]+as([^[:alnum:]_]|$)|[[:alnum:]_\)\]\?][[:space:]]*:[[:space:]]*any([^[:alnum:]_]|$)|<any>[[:alnum:]_\(\{]|[<,][[:space:]]*any[[:space:]]*(>|,|\[\])/) {
        printf "  [unsafe-type-cast] %s\n", loc
        violations++
      }
    }
  }

  if (text ~ /@pytest\.mark\.(skip|skipif|xfail)|unittest\.skip|t\.Skip(Now|f)?\(|#\[ignore\]/) {
    printf "  [test-skipped-or-focused] %s\n", loc
    violations++
  } else if (is_test_file(file) && text ~ /(^|[^[:alnum:]_])(it|test|describe|context|suite)\.(skip|skipIf|fixme|todo|only)(\.each)?[[:space:]]*\(|(^|[^[:alnum:]_])(xit|xdescribe|xtest|fit|fdescribe)[[:space:]]*\(/) {
    printf "  [test-skipped-or-focused] %s\n", loc
    violations++
  }

  if (is_test_file(file) && is_assertion_line(text)) {
    added_asserts[file]++
  }

  if (text ~ /throw new (Error|NotImplementedError)[[:space:]]*\([[:space:]]*["'\'']([Nn]ot implemented|TODO)|raise[[:space:]]+NotImplementedError|(todo|unimplemented)!\(|catch[[:space:]]*(\([^)]*\))?[[:space:]]*\{[[:space:]]*\}|\/\/[[:space:]]*(TODO|FIXME|HACK)([^[:alnum:]_]|$)/) {
    printf "  [unfinished-stub-or-todo] %s\n", loc
    violations++
  } else if (is_hash_comment_file(file) && text ~ /(^[[:space:]]*|[[:space:]])[#][[:space:]]*(TODO|FIXME|HACK)([^[:alnum:]_]|$)/) {
    printf "  [unfinished-stub-or-todo] %s\n", loc
    violations++
  }
  next
}
!in_header && /^-/ {
  text = substr($0, 2)
  # Usa "file" (novo caminho em caso de rename, ou old_file em caso de delecao) para reconciliar asserts renomeados
  target_file = (file != "" ? file : old_file)
  if (is_threshold_doc(target_file)) {
    pct = extract_first_pct(text)
    if (pct >= 0) {
      removed_pct_count[target_file]++
      removed_pct_val[target_file, removed_pct_count[target_file]] = pct
    }
  }
  removed_line[ ++removed_count ] = old_line
  removed_path[ removed_count ] = target_file
  removed_text[ removed_count ] = text
  old_line++
  next
}
!in_header && /^ / {
  old_line++
  new_line++
  next
}
END {
  # Detecta arquivo de teste vazio (0 bytes) deletado sem linhas ---/+++
  if (in_header && file_WasDeleted && old_file != "" && !(old_file in deleted)) {
    if (is_test_file(old_file)) {
      printf "  [test-deleted] %s (arquivo de teste vazio deletado)\n", old_file
      violations++
    }
  }
  for (tf in removed_pct_count) {
    rc = removed_pct_count[tf]
    ac = (tf in added_pct_count ? added_pct_count[tf] : 0)
    max_pairs = (rc < ac ? rc : ac)
    for (j = 1; j <= max_pairs; j++) {
      if (added_pct_val[tf, j] < removed_pct_val[tf, j]) {
        printf "  [threshold-lowered] %s (meta reduzida de %.1f%% para %.1f%%)\n", added_pct_loc[tf, j], removed_pct_val[tf, j], added_pct_val[tf, j]
        violations++
      }
    }
  }
  for (i = 1; i <= removed_count; i++) {
    rf = removed_path[i]
    if (!(rf in deleted) && is_test_file(rf) && !is_ignored_doc(rf)) {
      if (is_assertion_line(removed_text[i])) {
        removed_asserts[rf]++
        if (!(rf in first_removed_loc)) {
          first_removed_loc[rf] = sprintf("%s:%d", rf, removed_line[i])
        }
      }
    }
  }
  for (rf in removed_asserts) {
    added_n = (rf in added_asserts ? added_asserts[rf] : 0)
    if (removed_asserts[rf] > added_n) {
      net_drop = removed_asserts[rf] - added_n
      printf "  [assertion-removed] %s (reducao liquida de %d linha(s) de assert em teste existente)\n", first_removed_loc[rf], net_drop
      violations++
    }
  }
  if (violations == 0) {
    if (auto_note != "") {
      printf "floor-guard: clean (0 violacoes — %s)\n", auto_note
    } else {
      print "floor-guard: clean (0 violacoes)"
    }
    exit 0
  } else {
    printf "floor-guard: %d violacao(oes) detectada(s) no diff.\n", violations
    print "Corrija a causa raiz em vez de silenciar tipos, pular testes, reduzir metas ou deixar stubs."
    exit 1
  }
}
' "$TMP_DIFF" > "$TMP_OUT"
AWK_CODE=$?
set -e

if [ "$AWK_CODE" -eq 0 ]; then
  cat "$TMP_OUT"
  exit 0
else
  cat "$TMP_OUT" >&2
  exit "$AWK_CODE"
fi
