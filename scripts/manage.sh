#!/usr/bin/env bash
# ============================================================================
# LLM Stack Manager — laboratório local (WSL2)
#
#   A tabela de modelos e a resolução de infraestrutura vivem em lib_models.sh:
#     AI_RUNTIME_DIR   ~/ai-runtime              (infraestrutura compartilhada)
#     MODELS_DIR       ${AI_RUNTIME_DIR}/models  (fallback ./models)
#     LLAMA_UPSTREAM_BIN / LLAMA_PRISMML_BIN     (fallback ./engines/...)
#
#   Bonsai/Ternary exigem o fork PrismML; os demais usam o upstream.
#
#   Uso: ./manage.sh {start|stop|stop-all|status|list|engines} [alvo]
# ============================================================================

# shellcheck source=./lib_models.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib_models.sh"

server_cmd_for() {
    local model="$1"
    [ -n "${MODEL_FILE[$model]:-}" ] || return 0
    local bin; bin=$(engine_bin_for "$model")
    printf '%s -m %s -t %s -c %s -b %s --port %s %s' \
        "$bin" "$(model_path_for "$model")" "$THREADS" "$CTX" "$BATCH" \
        "${MODEL_PORT[$model]}" "${MODEL_EXTRA[$model]:-}"
}

start_model() {
    local model="$1"
    local session; session=$(session_name "$model")

    # --- Caso especial: gateway (não usa llama.cpp) ---
    if [ "$model" = "gateway" ]; then
        cd "$BASE/gateway" || return 1
        # shellcheck disable=SC1091
        source venv/bin/activate 2>/dev/null || true
        tmux new-session -d -s gateway "uvicorn gateway_server:app --host 0.0.0.0 --port 9000"
        echo "🌐 Gateway (Router) iniciado na porta 9000"
        cd "$BASE" || return 1
        return 0
    fi

    if [ -z "${MODEL_FILE[$model]:-}" ]; then
        echo "Alvo desconhecido: '$model'"
        echo "Alvos: gateway $TARGETS"
        return 2
    fi

    local engine; engine=$(engine_name_for "$model")
    local bin; bin=$(engine_bin_for "$model")
    local weights; weights=$(model_path_for "$model")

    if [ ! -x "$bin" ]; then
        echo "❌ Engine $engine não encontrada: $bin"
        echo "   Rode: ${RUNTIME}/scripts/build_engines.sh $engine"
        echo "   (ou defina LLAMA_${engine^^}_BIN)"
        return 1
    fi
    if [ ! -f "$weights" ]; then
        echo "❌ Pesos ausentes: $weights"
        echo "   Baixe com: $BASE/scripts/download_models.sh --alias ${MODEL_FILE[$model]}"
        return 1
    fi

    tmux new-session -d -s "$session" "$(server_cmd_for "$model")"
    echo "✅ ${model} (${engine}) iniciado na porta ${MODEL_PORT[$model]} — sessão ${session}"
}

stop_model() {
    local session; session=$(session_name "$1")
    if tmux kill-session -t "$session" 2>/dev/null; then
        echo "🛑 $1 parado."
    else
        echo "⚠️ $1 não estava rodando."
    fi
}

status() {
    echo "--- Status dos Modelos (sessões TMUX) ---"
    local any=0
    for m in $TARGETS gateway; do
        if tmux has-session -t "$(session_name "$m")" 2>/dev/null; then
            printf '  ✅ %-32s (sessão %s, %s)\n' "$m" "$(session_name "$m")" "$(engine_name_for "$m")"
            any=1
        fi
    done
    [ "$any" = "0" ] && echo "Nenhum serviço rodando no momento."
}

list_models() {
    echo "MODELS_DIR: $MODELS_DIR"
    if [ ! -d "$MODELS_DIR" ]; then
        echo "  (diretório inexistente — rode scripts/00_init_ai_runtime.sh)"
        return 1
    fi
    local total=0 f
    while IFS= read -r f; do
        printf '  %8s  %s\n' "$(du -h "$f" | cut -f1)" "$(basename "$f")"
        total=$((total + 1))
    done < <(find "$MODELS_DIR" -maxdepth 1 -name '*.gguf' | sort)
    echo "  total: $total arquivo(s)"
}

show_engines() {
    local rc=0 name bin
    for pair in "upstream:$LLAMA_UPSTREAM" "prismml:$LLAMA_PRISMML"; do
        name="${pair%%:*}" bin="${pair#*:}"
        if [ -x "$bin" ]; then
            printf '%-9s %s | %s\n' "$name" "$bin" "$("$bin" --version 2>&1 | head -1)"
        else
            printf '%-9s %s | AUSENTE\n' "$name" "$bin"
            rc=1
        fi
    done
    printf '%-9s %s\n' "models" "$MODELS_DIR"
    return "$rc"
}

usage() {
    cat <<EOF
=================================================================
       🤖 LLM STACK MANAGER — GUIA DE COMANDOS 🤖
=================================================================
Uso: ./manage.sh [comando] [alvo]

COMANDOS:
  start [alvo]    - Inicia o serviço em uma sessão TMUX dedicada
  stop [alvo]     - Finaliza um serviço específico e libera a RAM
  stop-all        - Finaliza TODOS os serviços ativos
  status          - Lista os serviços que estão rodando
  list            - Lista os .gguf disponíveis em MODELS_DIR
  engines         - Mostra binários resolvidos e versões

ALVOS DISPONÍVEIS (modelo → engine → porta):
  qwen-coder-3b              upstream  8003   Qwen2.5-Coder 3B Q4_K_M
  qwen-vl-3b-uncensored      upstream  8010   Qwen2.5-VL 3B + mmproj
  bonsai-27b                 prismml   8011   Bonsai 27B 1-bit
  bonsai-27b-nothink         prismml   8013   Bonsai 27B (thinking OFF)
  ternary-bonsai-27b         prismml   8012   Bonsai 2.5 27B ternário
  ternary-bonsai-27b-nothink prismml   8014   Bonsai 2.5 27B ternário (OFF)
  ternary-bonsai-9b          prismml   8016   Bonsai 2 9B ternário
  ternary-bonsai-9b-nothink  prismml   8018   Bonsai 2 9B ternário (OFF)
  gemma-4-e2b                upstream  8021   Gemma 4 E2B
  gemma-4-e2b-nothink        upstream  8023   Gemma 4 E2B (OFF)
  gemma-4-e2b-vision         upstream  8031   Gemma 4 E2B + mmproj
  gemma-4-e2b-vision-nothink upstream  8033   Gemma 4 E2B visão (OFF)
  gemma-4-e4b                upstream  8022   Gemma 4 E4B
  gemma-4-e4b-nothink        upstream  8024   Gemma 4 E4B (OFF)
  gemma-4-e4b-vision         upstream  8032   Gemma 4 E4B + mmproj
  gemma-4-e4b-vision-nothink upstream  8034   Gemma 4 E4B visão (OFF)
  dolphin3-3b                upstream  8041   Dolphin3.0 Llama3.2 3B
  lfm2.5-1.2b                upstream  8061   Liquid LFM 2.5 1.2B
  lfm3-1.7b                  upstream  8062   Liquid LFM3 1.7B
  lfm3-1.7b-nothink          upstream  8064   Liquid LFM3 1.7B (OFF)
  lfm3-vl-2b                 upstream  8015   Liquid LFM3-VL 2B + mmproj
  lfm3-vl-2b-nothink         upstream  8017   Liquid LFM3-VL 2B (OFF)
  nanbeige-3b                upstream  8071   Nanbeige4.2-3B
  nanbeige-3b-nothink        upstream  8073   Nanbeige4.2-3B (OFF)
  minicpm5-1b                upstream  8081   MiniCPM5-1B Nemotron-DPO
  minicpm5-1b-nothink        upstream  8083   MiniCPM5-1B (OFF)
  gateway                    -         9000   Roteador Central (FastAPI)

VARIÁVEIS: AI_RUNTIME_DIR | MODELS_DIR | LLAMA_UPSTREAM_BIN |
           LLAMA_PRISMML_BIN | THREADS | CTX | BATCH

EXEMPLOS:
  ./manage.sh start qwen-coder-3b
  ./manage.sh start ternary-bonsai-27b
  ./manage.sh engines
  ./manage.sh list
  ./manage.sh stop-all
=================================================================
EOF
}

case "${1:-}" in
    start)    start_model "${2:-}" ;;
    stop)     stop_model "${2:-}" ;;
    stop-all)
        echo "Finalizando todos os serviços..."
        for s in $TARGETS gateway; do stop_model "$s" >/dev/null 2>&1; done
        echo "Concluído."
        ;;
    status)   status ;;
    list)     list_models ;;
    engines)  show_engines ;;
    *|help|-h|--help) usage ;;
esac
