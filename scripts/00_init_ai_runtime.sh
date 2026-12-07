#!/usr/bin/env bash
# Inicializa e valida a infraestrutura compartilhada ~/ai-runtime.
#
# Uso:
#   bash init_runtime.sh                # cria a arvore e injeta as variaveis no ~/.bashrc
#   bash init_runtime.sh --check        # apenas valida (nao escreve nada)
#   bash init_runtime.sh --sync-catalog path/para/models.json
#   bash init_runtime.sh --print-env    # imprime o bloco de export para avaliar
#
# Idempotente: nao duplica entradas no ~/.bashrc (usa marcadores) e nao apaga dados.
set -euo pipefail

RUNTIME="${AI_RUNTIME_DIR:-$HOME/ai-runtime}"
BASHRC="${BASHRC:-$HOME/.bashrc}"
BEGIN_MARK="# >>> ai-runtime (gerado por init_runtime.sh) >>>"
END_MARK="# <<< ai-runtime <<<"
CHECK_ONLY=0
PRINT_ENV=0
SYNC_CATALOG=""

while [ $# -gt 0 ]; do
  case "$1" in
    --check) CHECK_ONLY=1 ;;
    --print-env) PRINT_ENV=1 ;;
    --sync-catalog) shift; SYNC_CATALOG="${1:-}"; [ -n "$SYNC_CATALOG" ] || { echo "erro: --sync-catalog exige um caminho" >&2; exit 2; } ;;
    --runtime) shift; RUNTIME="${1:-}"; [ -n "$RUNTIME" ] || { echo "erro: --runtime exige um caminho" >&2; exit 2; } ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "argumento desconhecido: $1" >&2; exit 2 ;;
  esac
  shift
done

DIRS=(
  "$RUNTIME"
  "$RUNTIME/engines/llama-upstream"
  "$RUNTIME/engines/llama-prismml"
  "$RUNTIME/models"
  "$RUNTIME/scripts"
  "$RUNTIME/logs"
  "$RUNTIME/state"
  "$RUNTIME/catalog"
)

ENV_BLOCK=$(cat <<'EOF'
# >>> ai-runtime (gerado por init_runtime.sh) >>>
export AI_RUNTIME_DIR="${AI_RUNTIME_DIR:-$HOME/ai-runtime}"
export MODELS_DIR="${MODELS_DIR:-$AI_RUNTIME_DIR/models}"
export LLAMA_UPSTREAM_BIN="${LLAMA_UPSTREAM_BIN:-$AI_RUNTIME_DIR/engines/llama-upstream/llama-server}"
export LLAMA_PRISMML_BIN="${LLAMA_PRISMML_BIN:-$AI_RUNTIME_DIR/engines/llama-prismml/llama-server}"
export PATH="$AI_RUNTIME_DIR/scripts:$PATH"
# <<< ai-runtime <<<
EOF
)

if [ "$PRINT_ENV" = "1" ]; then
  printf '%s\n' "$ENV_BLOCK"
  exit 0
fi

if [ "$CHECK_ONLY" = "1" ]; then
  status=0
  for d in "${DIRS[@]}"; do
    [ -d "$d" ] || { echo "ausente: $d" >&2; status=1; }
  done
  [ -x "$RUNTIME/engines/llama-upstream/llama-server" ] || { echo "ausente: llama-server (upstream)" >&2; status=1; }
  [ -x "$RUNTIME/engines/llama-prismml/llama-server" ] || { echo "ausente: llama-server (prismml)" >&2; status=1; }
  n_models=$(find "$RUNTIME/models" -maxdepth 1 -name '*.gguf' 2>/dev/null | wc -l)
  echo "modelos: $n_models | runtime: $RUNTIME"
  [ "$status" = "0" ] && echo "runtime ok"
  exit "$status"
fi

for d in "${DIRS[@]}"; do
  mkdir -p "$d"
done

# -- .bashrc idempotente ----------------------------------------------------
if [ -f "$BASHRC" ] && grep -qF "$BEGIN_MARK" "$BASHRC"; then
  # Substitui o bloco existente apenas se estiver diferente.
  current=$(awk -v b="$BEGIN_MARK" -v e="$END_MARK" '
    $0==b{f=1; next} $0==e{f=0; next} f{print}' "$BASHRC")
  if [ "$current" != "$ENV_BLOCK" ]; then
    tmp=$(mktemp)
    awk -v b="$BEGIN_MARK" -v e="$END_MARK" '
      $0==b{skip=1} !skip{print} $0==e{skip=0}' "$BASHRC" >"$tmp"
    printf '%s\n' "$ENV_BLOCK" >>"$tmp"
    cp "$tmp" "$BASHRC"
    rm -f "$tmp"
    echo "bashrc: bloco ai-runtime atualizado"
  else
    echo "bashrc: bloco ai-runtime ja atualizado"
  fi
else
  { printf '\n'; printf '%s\n' "$ENV_BLOCK"; } >>"$BASHRC"
  echo "bashrc: bloco ai-runtime adicionado"
fi

if [ -n "$SYNC_CATALOG" ]; then
  [ -f "$SYNC_CATALOG" ] || { echo "erro: catalogo inexistente: $SYNC_CATALOG" >&2; exit 1; }
  install -m 0644 "$SYNC_CATALOG" "$RUNTIME/catalog/models.json"
  echo "catalogo: sincronizado em $RUNTIME/catalog/models.json"
fi

# -- verificacao ------------------------------------------------------------
status=0
for bin in llama-upstream/llama-server llama-prismml/llama-server; do
  if [ -x "$RUNTIME/engines/$bin" ]; then
    printf '%-34s %s\n' "$bin" "$("$RUNTIME/engines/$bin" --version 2>&1 | head -1)"
  else
    printf '%-34s %s\n' "$bin" "AUSENTE"
    status=1
  fi
done

n_models=$(find "$RUNTIME/models" -maxdepth 1 -name '*.gguf' 2>/dev/null | wc -l)
echo "modelos: $n_models | runtime: $RUNTIME"

case ":$PATH:" in
  *":$RUNTIME/scripts:"*) echo "PATH: scripts disponiveis na sessao atual" ;;
  *) echo "PATH: recarregue o shell (source ~/.bashrc) para expor os scripts" ;;
esac

[ "$status" = "0" ] || { echo "aviso: compile as engines com $RUNTIME/scripts/build_engines.sh" >&2; exit 1; }
