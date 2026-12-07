#!/usr/bin/env bash
# ============================================================================
# download_models.sh — baixa pesos .gguf para MODELS_DIR
#
#   Lê o catálogo canônico (config/models.json) e baixa o arquivo do modelo
#   informado. Nunca sobrescreve um arquivo existente; se o download falhar,
#   remove o parcial (.part).
#
#   Uso:
#     ./scripts/download_models.sh --list
#     ./scripts/download_models.sh --alias qwen2.5-coder-3b
#     ./scripts/download_models.sh --alias gemma-4-e4b --dest /outro/dir
#     ./scripts/download_models.sh --all          # baixa todos que couberem
#     ./scripts/download_models.sh --file gemma-4-E4B_q4_0-it.gguf \
#         --url https://exemplo/arquivo.gguf
# ============================================================================

# shellcheck source=./lib_models.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib_models.sh"

CATALOG="$BASE/config/models.json"
DEST="$MODELS_DIR"
ALIAS=""
FILE=""
URL=""
ALL=0
LIST=0

while [ $# -gt 0 ]; do
    case "$1" in
        --alias) shift; ALIAS="${1:-}" ;;
        --file)  shift; FILE="${1:-}" ;;
        --url)   shift; URL="${1:-}" ;;
        --dest)  shift; DEST="${1:-}" ;;
        --all)   ALL=1 ;;
        --list)  LIST=1 ;;
        -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
        *) echo "argumento desconhecido: $1" >&2; exit 2 ;;
    esac
    shift
done

command -v python3 >/dev/null 2>&1 || { echo "erro: python3 obrigatório" >&2; exit 1; }
[ -f "$CATALOG" ] || { echo "erro: catálogo não encontrado: $CATALOG" >&2; exit 1; }

if [ "$LIST" = "1" ]; then
    python3 - "$CATALOG" "$DEST" <<'PY'
import json, os, sys
catalog, dest = sys.argv[1], sys.argv[2]
data = json.load(open(catalog, encoding="utf-8"))
print(f"{'alias':24} {'size':>7} {'status':>10}  arquivo")
for m in data.get("models", []):
    f = os.path.join(dest, m.get("file", ""))
    ok = os.path.isfile(f)
    print(f"{m.get('alias',''):24} {m.get('size_gib',0):>6.2f}G {'presente' if ok else 'falta':>10}  {m.get('file','')}")
PY
    exit 0
fi

download() {
    local file="$1" url="$2"
    mkdir -p "$DEST"
    local out="$DEST/$file"
    if [ -f "$out" ]; then
        echo "• já existe: $file"
        return 0
    fi
    if [ -z "$url" ]; then
        echo "⚠️  sem URL para $file (informe --url)" >&2
        return 1
    fi
    local tool=""
    command -v curl >/dev/null 2>&1 && tool="curl"
    [ -z "$tool" ] && command -v wget >/dev/null 2>&1 && tool="wget"
    [ -z "$tool" ] && { echo "erro: curl ou wget obrigatório" >&2; return 1; }

    echo "⬇️  $file"
    if [ "$tool" = "curl" ]; then
        if ! curl -fL --progress-bar -o "$out.part" "$url"; then
            rm -f "$out.part"; echo "❌ falhou: $file" >&2; return 1
        fi
    else
        if ! wget -q --show-progress -O "$out.part" "$url"; then
            rm -f "$out.part"; echo "❌ falhou: $file" >&2; return 1
        fi
    fi
    mv "$out.part" "$out"
    echo "✅ $file ($(du -h "$out" | cut -f1))"
}

if [ -n "$FILE" ]; then
    download "$FILE" "$URL"
    exit $?
fi

if [ -n "$ALIAS" ]; then
    read -r file url < <(python3 - "$CATALOG" "$ALIAS" <<'PY'
import json, sys
catalog, alias = sys.argv[1], sys.argv[2]
data = json.load(open(catalog, encoding="utf-8"))
for m in data.get("models", []):
    if m.get("alias") == alias:
        print(m.get("file", ""), m.get("download_url", ""))
        sys.exit(0)
sys.exit(1)
PY
) || { echo "erro: alias não encontrado no catálogo: $ALIAS" >&2; exit 1; }
    [ -n "$file" ] || { echo "erro: alias sem arquivo no catálogo" >&2; exit 1; }
    download "$file" "$url"
    exit $?
fi

if [ "$ALL" = "1" ]; then
    rc=0
    while IFS=$'\t' read -r file url; do
        [ -n "$file" ] || continue
        download "$file" "$url" || rc=1
    done < <(python3 - "$CATALOG" <<'PY'
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
for m in data.get("models", []):
    if m.get("download_url"):
        print(f"{m.get('file','')}\t{m['download_url']}")
PY
)
    exit "$rc"
fi

sed -n '2,18p' "$0"
