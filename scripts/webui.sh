#!/usr/bin/env bash
# ============================================================================
# WebUI do llama.cpp — interface gráfica de chat (ChatGPT-like)
#
#   Roda o llama-server em MODO ROUTER: um único processo serve o catálogo
#   (external/webui-models*.ini) e carrega cada modelo sob demanda.
#
#   Como Bonsai/Ternary exigem o fork PrismML e os demais usam o upstream,
#   a engine é escolhida por -e/--engine (default: upstream). Só é possível
#   uma engine por vez na mesma porta.
#
#   Uso: ./scripts/webui.sh [start|stop|restart|status|logs] [--engine upstream|prismml]
#
#   IMPORTANTE: a RAM é compartilhada com o manage.sh. Pare os servidores
#   conflitantes antes de carregar modelos pesados: ./scripts/manage.sh stop-all
# ============================================================================

# shellcheck source=./lib_models.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib_models.sh"

PORT="${WEBUI_PORT:-8091}"
SESSION="webui"
LOG="$RUNTIME/logs/webui.log"
ENGINE="upstream"
ACTION="start"

while [ $# -gt 0 ]; do
    case "$1" in
        start|stop|restart|status|logs) ACTION="$1" ;;
        -e|--engine) shift; ENGINE="${1:-}" ;;
        -p|--port) shift; PORT="${1:-}" ;;
        -h|--help) ACTION="help" ;;
        *) echo "argumento desconhecido: $1" >&2; exit 2 ;;
    esac
    shift
done

case "$ENGINE" in
    upstream) SERVER="$LLAMA_UPSTREAM"; TEMPLATE="$BASE/external/webui-models.ini" ;;
    prismml)  SERVER="$LLAMA_PRISMML";  TEMPLATE="$BASE/external/webui-models-prismml.ini" ;;
    *) echo "engine inválida: $ENGINE (use upstream|prismml)" >&2; exit 2 ;;
esac

PRESET="$RUNTIME/logs/webui-models-${ENGINE}.ini"

render_preset() {
    mkdir -p "$RUNTIME/logs"
    if command -v envsubst >/dev/null 2>&1; then
        MODELS_DIR="$MODELS_DIR" envsubst '${MODELS_DIR}' <"$TEMPLATE" >"$PRESET"
    else
        sed "s|\${MODELS_DIR}|${MODELS_DIR}|g" "$TEMPLATE" >"$PRESET"
    fi
}

start_webui() {
    if tmux has-session -t "$SESSION" 2>/dev/null; then
        echo "⚠️  A WebUI já está rodando na porta ${PORT}."
        echo "   Abra: http://localhost:${PORT}"
        echo "   Para reiniciar: ./scripts/webui.sh stop && ./scripts/webui.sh start"
        return 1
    fi

    if [ ! -x "$SERVER" ]; then
        echo "❌ llama-server ($ENGINE) não encontrado em: $SERVER"
        echo "   Rode: ${RUNTIME}/scripts/build_engines.sh $ENGINE"
        return 1
    fi
    if [ ! -f "$TEMPLATE" ]; then
        echo "❌ Catálogo de modelos não encontrado: $TEMPLATE"
        return 1
    fi

    render_preset

    echo "🎨 Iniciando WebUI ($ENGINE) na porta ${PORT}..."
    tmux new-session -d -s "$SESSION" \
        "$SERVER --models-preset '$PRESET' --models-max 2 --host 0.0.0.0 --port $PORT > '$LOG' 2>&1"

    for _ in $(seq 1 30); do
        if curl -s -o /dev/null --max-time 1 "http://localhost:${PORT}/models"; then
            echo "✅ WebUI ativa! (engine: $ENGINE)"
            echo ""
            echo "   🌐 Interface : http://localhost:${PORT}"
            echo "   📋 Preset    : $PRESET"
            echo "   📝 Log       : $LOG  (ou: tmux attach -t $SESSION)"
            echo ""
            echo "   Dica: o modelo só é carregado na RAM quando você envia"
            echo "   a primeira mensagem com ele selecionado (autoload)."
            return 0
        fi
        sleep 0.5
    done

    echo "❌ O servidor não respondeu a tempo. Veja o log:"
    tail -20 "$LOG"
    tmux kill-session -t "$SESSION" 2>/dev/null
    return 1
}

stop_webui() {
    if tmux kill-session -t "$SESSION" 2>/dev/null; then
        echo "🛑 WebUI parada (porta ${PORT} liberada, RAM liberada)."
    else
        echo "⚠️  A WebUI não estava rodando."
    fi
}

status_webui() {
    if tmux has-session -t "$SESSION" 2>/dev/null; then
        echo "🎨 WebUI RODANDO na porta ${PORT} → http://localhost:${PORT}"
        echo ""
        echo "Modelos disponíveis no catálogo (status on-demand):"
        curl -s --max-time 2 "http://localhost:${PORT}/models" \
            | grep -o '"id":"[^"]*"' | sed 's/"id":"/  • /;s/"//' || echo "  (sem resposta do servidor)"
    else
        echo "💤 WebUI parada. Inicie com: ./scripts/webui.sh start [--engine prismml]"
    fi
}

logs_webui() {
    if [ -f "$LOG" ]; then
        tail -f "$LOG"
    else
        echo "⚠️  Sem log ainda. Inicie com: ./scripts/webui.sh start"
    fi
}

case "$ACTION" in
    start)   start_webui ;;
    stop)    stop_webui ;;
    restart) stop_webui; start_webui ;;
    status)  status_webui ;;
    logs)    logs_webui ;;
    *)
        cat <<EOF
=================================================================
   🎨 LLM STACK — WEBUI DO LLAMA.CPP (interface gráfica) 🎨
=================================================================
Uso: ./scripts/webui.sh [comando] [--engine upstream|prismml] [--port 8091]

COMANDOS:
  start    - Inicia a WebUI em sessão tmux '$SESSION'
  stop     - Para a WebUI e libera a RAM
  restart  - Reinicia a WebUI
  status   - Mostra se está ativa e lista os modelos do catálogo
  logs     - Mostra o log do servidor em tempo real (Ctrl+C para sair)

ENGINES:
  upstream - modelos Gemma/Qwen/LFM/Dolphin/Nanbeige/MiniCPM (default)
  prismml  - modelos Bonsai/Ternary (fork PrismML)

ATENÇÃO:
  • A RAM é compartilhada com o manage.sh (portas 80xx).
  • Bonsai 27B usa ~5-8 GB: feche os outros antes.
  • Os caminhos do preset são resolvidos a partir de MODELS_DIR.
=================================================================
EOF
        ;;
esac
