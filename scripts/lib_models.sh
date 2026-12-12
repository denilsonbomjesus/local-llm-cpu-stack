#!/usr/bin/env bash
# ============================================================================
# lib_models.sh — tabela única de modelos e resolução de infraestrutura.
#
#   Carregada por manage.sh, chat.sh e test_models.sh para que exista uma única
#   fonte de verdade (arquivo -> porta -> flags -> engine).
#
#   Variáveis respeitadas (com fallback relativo, portável no GitHub):
#     AI_RUNTIME_DIR      ~/ai-runtime
#     MODELS_DIR          ${AI_RUNTIME_DIR}/models  (fallback ./models)
#     LLAMA_UPSTREAM_BIN  ./engines/llama-upstream/llama-server
#     LLAMA_PRISMML_BIN   ./engines/llama-prismml/llama-server
#     THREADS / CTX / BATCH
# ============================================================================

BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNTIME="${AI_RUNTIME_DIR:-$HOME/ai-runtime}"
MODELS_DIR="${MODELS_DIR:-${RUNTIME}/models}"
LLAMA_UPSTREAM="${LLAMA_UPSTREAM_BIN:-${BASE}/engines/llama-upstream/llama-server}"
LLAMA_PRISMML="${LLAMA_PRISMML_BIN:-${BASE}/engines/llama-prismml/llama-server}"

# Fallback: engines ausentes no repo -> usa a infraestrutura compartilhada.
[ -x "$LLAMA_UPSTREAM" ] || LLAMA_UPSTREAM="${RUNTIME}/engines/llama-upstream/llama-server"
[ -x "$LLAMA_PRISMML" ] || LLAMA_PRISMML="${RUNTIME}/engines/llama-prismml/llama-server"

export LANG=C.UTF-8
export LC_ALL=C.UTF-8

THREADS="${THREADS:-8}"
CTX="${CTX:-4096}"
BATCH="${BATCH:-256}"

declare -A MODEL_FILE=(
    [qwen-coder-7b]="qwen2.5-coder-7b-instruct-q3_k_m.gguf"
    [qwen-coder-7b-nothink]="qwen2.5-coder-7b-instruct-q3_k_m.gguf"
    [ternary-bonsai-27b]="Ternary-Bonsai-2.5-27B-PTQ1_0.gguf"
    [ternary-bonsai-27b-nothink]="Ternary-Bonsai-2.5-27B-PTQ1_0.gguf"
    [ternary-bonsai-9b]="Ternary-Bonsai-2-9B-PQ2_0.gguf"
    [ternary-bonsai-9b-nothink]="Ternary-Bonsai-2-9B-PQ2_0.gguf"
    [gemma-4-e4b]="gemma-4-E4B_q4_0-it.gguf"
    [gemma-4-e4b-nothink]="gemma-4-E4B_q4_0-it.gguf"
    [lfm3-1.7b]="LFM3-1.7B-Q8_0.gguf"
    [lfm3-1.7b-nothink]="LFM3-1.7B-Q8_0.gguf"
    [lfm3-vl-2b]="LFM3-VL-2B-Q4_K_M.gguf"
    [lfm3-vl-2b-nothink]="LFM3-VL-2B-Q4_K_M.gguf"
    [minicpm5-1b]="MiniCPM5-1B-Agentic-Tooluse-Nemotron-DPO.Q8_0.gguf"
    [minicpm5-1b-nothink]="MiniCPM5-1B-Agentic-Tooluse-Nemotron-DPO.Q8_0.gguf"
)
    [qwen3.5-9b]="Qwen3.5-9B-Q4_K_M.gguf"
    [qwen3.5-4b]="Qwen3.5-4B-Q8_0.gguf"
    [seed-coder-8b]="Seed-Coder-8B-Instruct-Q4_K_M.gguf"
    [granite-4-h-tiny]="granite-4.0-h-tiny-Q4_K_M.gguf"
    [xlam-2-8b]="Llama-xLAM-2-8B-fc-r-Q4_K_M.gguf"
    [ministral-3-8b]="Ministral-3-8B-Instruct-2512-Q4_K_M.gguf"
    [qwen3-8b]="Qwen3-8B-Q4_K_M.gguf"
    [deepseek-r1-qwen3-8b]="DeepSeek-R1-0528-Qwen3-8B-Q4_K_M.gguf"
    [nemotron-nano-8b]="Llama-3.1-Nemotron-Nano-8B-v1-Q4_K_M.gguf"
    [opencoder-8b]="OpenCoder-8B-Instruct-Q4_K_M.gguf"

declare -A MODEL_PORT=(
    [qwen-coder-7b]=8005
    [qwen-coder-7b-nothink]=8007
    [ternary-bonsai-27b]=8012
    [ternary-bonsai-27b-nothink]=8014
    [ternary-bonsai-9b]=8016
    [ternary-bonsai-9b-nothink]=8018
    [gemma-4-e4b]=8022
    [gemma-4-e4b-nothink]=8024
    [lfm3-1.7b]=8062
    [lfm3-1.7b-nothink]=8064
    [lfm3-vl-2b]=8015
    [lfm3-vl-2b-nothink]=8017
    [minicpm5-1b]=8081
    [minicpm5-1b-nothink]=8083
)
    [qwen3.5-9b]=8101
    [qwen3.5-4b]=8102
    [seed-coder-8b]=8103
    [granite-4-h-tiny]=8104
    [xlam-2-8b]=8105
    [ministral-3-8b]=8106
    [qwen3-8b]=8107
    [deepseek-r1-qwen3-8b]=8108
    [nemotron-nano-8b]=8109
    [opencoder-8b]=8110

declare -A MODEL_EXTRA=(
    [ternary-bonsai-27b-nothink]="--jinja --reasoning off"
    [ternary-bonsai-9b-nothink]="--jinja --reasoning off"
    [gemma-4-e4b-nothink]="--jinja --reasoning off"
    [lfm3-1.7b-nothink]="--jinja --reasoning off"
    [lfm3-vl-2b]="--mmproj ${MODELS_DIR}/mmproj-LFM3-VL-2B-Q8_0.gguf"
    [lfm3-vl-2b-nothink]="--mmproj ${MODELS_DIR}/mmproj-LFM3-VL-2B-Q8_0.gguf --jinja --reasoning off"
    [minicpm5-1b-nothink]="--jinja --reasoning off"
    [qwen3.5-9b]="--jinja"
    [qwen3.5-4b]="--jinja"
    [granite-4-h-tiny]="--jinja"
    [xlam-2-8b]="--jinja"
    [ministral-3-8b]="--jinja"
    [qwen3-8b]="--jinja"
    [deepseek-r1-qwen3-8b]="--jinja"
    [nemotron-nano-8b]="--jinja"
)

TARGETS="$(printf '%s\n' "${!MODEL_FILE[@]}" | sort | tr '\n' ' ')"

session_name() { echo "${1//./_}"; }

engine_name_for() {
    case "${MODEL_FILE[$1]:-}" in
        *Bonsai*|*bonsai*|*Ternary*) echo "prismml" ;;
        *) echo "upstream" ;;
    esac
}

engine_bin_for() {
    if [ "$(engine_name_for "$1")" = "prismml" ]; then
        echo "$LLAMA_PRISMML"
    else
        echo "$LLAMA_UPSTREAM"
    fi
}

# Nome do binário (llama-server/llama-cli) da engine correta para um alvo.
engine_tool_for() {
    local tool="$1" bin
    bin=$(engine_bin_for "$2")
    echo "$(dirname "$bin")/$tool"
}

model_path_for() { echo "${MODELS_DIR}/${MODEL_FILE[$1]:-}"; }
