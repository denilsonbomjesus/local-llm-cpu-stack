#!/usr/bin/env bash
# ============================================================================
# LLM Terminal Chat — modo interativo do llama-cli.
#
#   Os pesos e o binário vêm de MODELS_DIR / LLAMA_*_BIN (ver lib_models.sh).
#   Modelos Bonsai/Ternary usam o fork PrismML; os demais, o upstream.
#
#   Uso: ./chat.sh [modelo]      (sem argumento lista os modelos)
# ============================================================================

# shellcheck source=./lib_models.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib_models.sh"

show_help() {
    echo "================================================================="
    echo "       💬 LLM TERMINAL CHAT - MODO INTERATIVO 💬"
    echo "================================================================="
    echo "Uso: ./chat.sh [modelo]"
    echo ""
    echo "MODELS_DIR: $MODELS_DIR"
    echo "engines   : upstream=$LLAMA_UPSTREAM"
    echo "            prismml =$LLAMA_PRISMML"
    echo ""
    echo "MODELOS DISPONÍVEIS:"
    for m in $TARGETS; do
        printf '  %-34s %-9s %s\n' "$m" "[$(engine_name_for "$m")]" "${MODEL_FILE[$m]}"
    done
    echo ""
    echo "EXEMPLOS:"
    echo "  ./chat.sh qwen-coder-3b"
    echo "  ./chat.sh ternary-bonsai-27b-nothink"
    echo "================================================================="
}

run_chat() {
    local model="$1"

    if [ -z "${MODEL_FILE[$model]:-}" ]; then
        echo "Modelo desconhecido: $model"
        show_help
        return 2
    fi

    # Verifica se o servidor desse modelo já está rodando no manage.sh
    if tmux has-session -t "$(session_name "$model")" 2>/dev/null; then
        echo "⚠️ ERRO: O servidor '$model' está ativo no manage.sh!"
        echo "Pare o servidor primeiro com: ./manage.sh stop $model"
        return 1
    fi

    local cli; cli=$(engine_tool_for llama-cli "$model")
    local weights; weights=$(model_path_for "$model")

    if [ ! -x "$cli" ]; then
        echo "❌ llama-cli ausente: $cli"
        echo "   Rode: ${RUNTIME}/scripts/build_engines.sh $(engine_name_for "$model")"
        return 1
    fi
    if [ ! -f "$weights" ]; then
        echo "❌ Pesos ausentes: $weights"
        echo "   Baixe com: $BASE/scripts/download_models.sh --alias $model"
        return 1
    fi

    local log_file="/tmp/llama-chat-${model}.log"
    : >"$log_file" 2>/dev/null || log_file="/dev/null"

    # -lv 4 ativa o memory breakdown no encerramento (LOG_TRC).
    # shellcheck disable=SC2086
    "$cli" -m "$weights" -t "$THREADS" -c "$CTX" -b "$BATCH" ${MODEL_EXTRA[$model]:-} -lv 4 2>>"$log_file"

    # --- RESUMO DE CONTEXTO/MEMÓRIA AO ENCERRAR ---
    if [ -s "$log_file" ]; then
        echo ""
        echo "═══════════════════════════════════════════"
        echo "   📊 RESUMO DE CONTEXTO / MEMÓRIA"
        echo "═══════════════════════════════════════════"
        grep "slot print_timing" "$log_file" | tail -5
        echo ""
        grep "common_memory_breakdown_print" "$log_file" | tail -4
        echo "═══════════════════════════════════════════"
    fi
}

if [ -z "${1:-}" ]; then
    show_help
    exit 0
fi
run_chat "$1"
