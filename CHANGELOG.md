# Changelog

All notable changes to this project are documented here, including models that
were added, tested, substituted, or removed over the life of the stack. Each
entry lists the **full Hugging Face repository and the exact GGUF file/quantization**
that was downloaded, to make test traceability easier. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased] — 2026-12-12

### Removed
- Dez pesos antigos de `~/ai-runtime/models/` (~19 GB), para **abrir espaço a
  modelos com melhores resultados em benchmark de código, agentes e tool
  calling** no teto de RAM do WSL2 (~11 GB):
  - `Bonsai-27B-Q1_0.gguf` (Q1_0, 3,6 GB) — alias `bonsai-27b` retirado.
  - `Dolphin3.0-Llama3.2-3B-Q4_K_M.gguf` (Q4_K_M, 1,9 GB) — alias `dolphin3-3b`.
  - `LFM2.5-1.2B-Instruct-Q8_0.gguf` (Q8_0, 1,2 GB) — alias `lfm2.5-1.2b`.
  - `Nanbeige4.2-3B-Q4_K_M.gguf` (Q4_K_M, 2,4 GB) — alias `nanbeige-3b`.
  - `gemma-4-E2B_q4_0-it.gguf` (Q4_0, 3,2 GB) + `gemma-4-E2B-it-mmproj.gguf`
    (942 MB) — alias `gemma-4-e2b` e variantes de visão.
  - `qwen2.5-coder-3b-instruct-q4_k_m.gguf` (Q4_K_M, 2,0 GB) — alias
    `qwen-coder-3b`.
  - `qwen2.5-vl-3b-uncensored-Q4_K_M.gguf` (Q4_K_M, 1,8 GB) +
    `qwen2.5-vl-3b-uncensored-mmproj-Q8_0.gguf` (Q8_0, 1,3 GB) — alias
    `qwen-vl-3b-uncensored`.
  - `gemma-4-E4B-it-mmproj.gguf` (946 MB) — a variante de visão do
    `gemma-4-e4b` fica indisponível; o texto permanece.
- `Ternary-Bonsai-2-9B-PQ2_0.gguf` **não** foi removido nesta etapa: fica até o
  benchmark de 2026-12-12 decidir (regra: só sai se dois modelos novos o
  superarem claramente em tool calling + código com velocidade aceitável).

### Added
- Dez candidatos baixados em `~/ai-runtime/models/`, registrados no catálogo
  canônico (`~/ai-runtime/catalog/models.json`) e espelhados em
  `config/models.json`, `lab-win/config/models.json`, `scripts/lib_models.sh`,
  `gateway/models.yaml`, `external_config.yaml` e `external/webui-models.ini`:
  - **`qwen3.5-9b`** — HF `unsloth/Qwen3.5-9B-GGUF`, arquivo
    `Qwen3.5-9B-Q4_K_M.gguf` (Q4_K_M, 5,68 GB). Papéis: plan, action, reasoning.
  - **`qwen3.5-4b`** — HF `unsloth/Qwen3.5-4B-GGUF`, arquivo
    `Qwen3.5-4B-Q8_0.gguf` (Q8_0, 4,48 GB). Papéis: fast, action, light.
  - **`seed-coder-8b`** — HF `unsloth/Seed-Coder-8B-Instruct-GGUF`, arquivo
    `Seed-Coder-8B-Instruct-Q4_K_M.gguf` (Q4_K_M, 5,07 GB). Papéis: code,
    code-worker.
  - **`granite-4-h-tiny`** — HF `unsloth/granite-4.0-h-tiny-GGUF`, arquivo
    `granite-4.0-h-tiny-Q4_K_M.gguf` (Q4_K_M, 4,25 GB). Papéis: tool, router,
    fast.
  - **`xlam-2-8b`** — HF `Salesforce/Llama-xLAM-2-8b-fc-r-gguf`, arquivo
    `Llama-xLAM-2-8B-fc-r-Q4_K_M.gguf` (Q4_K_M, 4,92 GB). Papéis: tool, plan.
  - **`ministral-3-8b`** — HF `unsloth/Ministral-3-8B-Instruct-2512-GGUF`,
    arquivo `Ministral-3-8B-Instruct-2512-Q4_K_M.gguf` (Q4_K_M, 5,20 GB).
    Papéis: review, action.
  - **`qwen3-8b`** — HF `Qwen/Qwen3-8B-GGUF`, arquivo `Qwen3-8B-Q4_K_M.gguf`
    (Q4_K_M, 5,03 GB). Papéis: action, plan.
  - **`deepseek-r1-qwen3-8b`** — HF
    `unsloth/DeepSeek-R1-0528-Qwen3-8B-GGUF`, arquivo
    `DeepSeek-R1-0528-Qwen3-8B-Q4_K_M.gguf` (Q4_K_M, 5,03 GB). Papéis:
    escalation, reasoning.
  - **`nemotron-nano-8b`** — HF
    `unsloth/Llama-3.1-Nemotron-Nano-8B-v1-GGUF`, arquivo
    `Llama-3.1-Nemotron-Nano-8B-v1-Q4_K_M.gguf` (Q4_K_M, 4,92 GB). Papéis:
    action, review.
  - **`opencoder-8b`** — HF `bartowski/OpenCoder-8B-Instruct-GGUF`, arquivo
    `OpenCoder-8B-Instruct-Q4_K_M.gguf` (Q4_K_M, 4,74 GB). Papéis: code,
    code-worker.
- Novas portas em `scripts/lib_models.sh` (8101–8110) e roteamento no gateway
  para os dez aliases.

### Changed
- Catálogo canônico em `version 3` com 17 modelos (7 mantidos + 10 novos).
- `gemma-4-e4b` permanece como texto; a variante de visão foi marcada como
  indisponível porque o `mmproj` foi removido.
- `qwen-coder-7b` e `ternary-bonsai-9b` permanecem temporariamente até a
  decisão do benchmark.

### Benchmark
- Resultados reais em `docs/BENCHMARK_2026-12-12.md` (a criar com a execução de
  2026-12-12). O relatório anterior, `docs/BENCHMARK_2026-12-08.md`, fica
  marcado como **sucedido** por esta rodada.

## [Unreleased] — 2026-12-07

### Added
- **Liquid LFM3 family** (collection `LiquidAI/lfm3`) integrated into the stack:
  - `LFM3-1.7B` → `models/text/LFM3-1.7B-Q8_0.gguf`
    - HF: `LiquidAI/LFM3-1.7B-GGUF` — file `LFM3-1.7B-Q8_0.gguf` (Q8_0, ~1.85 GB)
    - short names: `lfm3-1.7b` (port 8062), `lfm3-1.7b-nothink` (port 8064)
    - URL: `https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF/resolve/main/LFM3-1.7B-Q8_0.gguf`
  - `LFM3-VL-2B` → `models/vision/`
    - HF: `LiquidAI/LFM3-VL-2B-GGUF` — file `LFM3-VL-2B-Q4_K_M.gguf` (Q4_K_M, ~1.1 GB)
    - HF: `LiquidAI/LFM3-VL-2B-GGUF` — file `mmproj-LFM3-VL-2B-Q8_0.gguf` (mmproj Q8_0, ~0.2 GB)
    - short names: `lfm3-vl-2b` (port 8015), `lfm3-vl-2b-nothink` (port 8017)
    - URLs: `https://huggingface.co/LiquidAI/LFM3-VL-2B-GGUF/resolve/main/LFM3-VL-2B-Q4_K_M.gguf` and `.../mmproj-LFM3-VL-2B-Q8_0.gguf`
  - Registered in `gateway/models.yaml`, `external_config.yaml` and `external/webui-models.ini`; added to `scripts/manage.sh`, `scripts/chat.sh` and `scripts/test_models.sh`.
  - Reason: add the LFM3 generation (agentic text + vision) to the local stack.
  - Note: `LFM3-1.7B` is a general text/agent model (not code-specific), hence `models/text/`. `LFM3-VL-2B` is a vision model, hence `models/vision/`.
- WebUI server port changed from 8080 to 8091 (`scripts/webui.sh`).

### Added
- **Qwen2.5 Coder 7B (Q3_K_M)** integrado ao stack: `qwen2.5-coder-7b` (porta
  8005) e `qwen2.5-coder-7b-nothink` (8007), com o peso
  `qwen2.5-coder-7b-instruct-q3_k_m.gguf` (3,55 GiB) em `~/ai-runtime/models`.
  - HF: `Qwen/Qwen2.5-Coder-7B-Instruct-GGUF` — arquivo
    `qwen2.5-coder-7b-instruct-q3_k_m.gguf`
  - Registrado em `config/models.json`, `scripts/lib_models.sh`,
    `gateway/models.yaml`, `external_config.yaml` e `external/webui-models.ini`.
  - Benchmark real (autocode, 4096/8192): ~3,16 tok/s de geração, ~5,2 GB de RSS.

### Added
- **Benchmark dos 5 modelos do autocode** (2026-12-08) em
  `docs/BENCHMARK_2026-12-08.md`: Qwen 7B 3,55 tok/s; Nanbeige 3B 3,62;
  Bonsai 9B 3,64; Bonsai 27B Q1 2,11; Bonsai 2.5 27B 0,71. Inclui roteamento
  plano/ação/escalada e limites de RAM.

### Changed
- **Runtime compartilhado `~/ai-runtime`** (WSL2/ext4): os 17 arquivos `.gguf`
  saíram de `models/` e vivem em `~/ai-runtime/models`; as duas engines
  `llama.cpp` estáticas (upstream `v1.1.1`/`1579b02` e fork PrismML
  `prism`/`ba8becb`) ficam em `~/ai-runtime/engines`. O catálogo canônico é
  `~/ai-runtime/catalog/models.json`, espelhado em `config/models.json`.
- `manage.sh`, `chat.sh`, `webui.sh` e `test_models.sh` passam a resolver
  modelos/binários por `scripts/lib_models.sh` e pelas variáveis
  `AI_RUNTIME_DIR`, `MODELS_DIR`, `LLAMA_UPSTREAM_BIN` e `LLAMA_PRISMML_BIN`,
  com fallback para o layout antigo (`./models`, `./engines`).
- Adicionados `scripts/00_init_ai_runtime.sh`, `scripts/download_models.sh`,
  `.env.example` e `docs/MODELS_AND_RUNTIME.md`; os `.ini` do WebUI usam
  `${MODELS_DIR}` em vez de caminhos absolutos.
- **Ternary Bonsai 27B → Ternary-Bonsai-2.5-27B**: the old `Ternary-Bonsai-27B-Q2_g64.gguf` was replaced by `Ternary-Bonsai-2.5-27B-Q2_0.gguf` in `models/bonsai/`.
  - Old: HF `prism-ml/Ternary-Bonsai-27B-gguf` — file `Ternary-Bonsai-27B-Q2_g64.gguf` (Q2_0_g64, ~7.2 GB)
  - New: HF `prism-ml/Ternary-Bonsai-2.5-27B-GGUF` — file `Ternary-Bonsai-2.5-27B-Q2_0.gguf` (Q2_0, ~7.67 GB, stock llama.cpp compatible)
  - URL: `https://huggingface.co/prism-ml/Ternary-Bonsai-2.5-27B-GGUF/resolve/main/Ternary-Bonsai-2.5-27B-Q2_0.gguf`
  - Short names/ports unchanged: `ternary-bonsai-27b` (8012), `ternary-bonsai-27b-nothink` (8014).
  - Reason: upgrade to the newer Ternary-Bonsai-2.5 release (same ternary 27B family, newer checkpoint).
- **llama.cpp rebuilt** (pulled `master` and rebuilt `build/CPU`, version 1.1.1-dev build 13035) to support the `lfm3` model architecture required by the new LFM3 GGUFs.
- **Ternary-Bonsai-2.5-27B: Q2_0 → PTQ1_0 (packing)**: the ternary checkpoint `models/bonsai/Ternary-Bonsai-2.5-27B-Q2_0.gguf` was replaced by `Ternary-Bonsai-2.5-27B-PTQ1_0.gguf` in `models/bonsai/`.
  - Old: HF `prism-ml/Ternary-Bonsai-2.5-27B-GGUF` — file `Ternary-Bonsai-2.5-27B-Q2_0.gguf` (Q2_0, ~7.67 GB, stock llama.cpp compatible)
  - New: HF `prism-ml/Ternary-Bonsai-2.5-27B-GGUF` — file `Ternary-Bonsai-2.5-27B-PTQ1_0.gguf` (PTQ1_0, ~5.93 GB, dense trits, 1.76 bits/weight, requires the PrismML llama.cpp fork)
  - URL: `https://huggingface.co/prism-ml/Ternary-Bonsai-2.5-27B-GGUF/resolve/main/Ternary-Bonsai-2.5-27B-PTQ1_0.gguf`
  - Short names/ports unchanged: `ternary-bonsai-27b` (8012), `ternary-bonsai-27b-nothink` (8014).
  - Reason: higher decode throughput (tok/s) and smaller footprint (5.93 GB vs 7.67 GB, ~22% less VRAM) at negligible quality loss — PTQ1_0 is the dense-trit packing of the same ternary weights (1.76 bits/weight, ~77.2/100 agentic tool-calling average, FP16-level), i.e. better inference speed with minimal quality degradation. Requires the PrismML llama.cpp fork (stock llama.cpp rejects PTQ1_0 as an unknown type).
- **Ternary-Bonsai-2 9B (novo modelo)**: adicionado `Ternary-Bonsai-2-9B-PQ2_0.gguf` ao stack em `models/bonsai/`.
  - HF: `prism-ml/Ternary-Bonsai-2-9B-gguf` — file `Ternary-Bonsai-2-9B-PQ2_0.gguf` (PQ2_0, ~2.42 GB, ~2.16 bits/weight, slots de 2 bits)
  - URL: `https://huggingface.co/prism-ml/Ternary-Bonsai-2-9B-gguf/resolve/main/Ternary-Bonsai-2-9B-PQ2_0.gguf`
  - Short names/portas: `ternary-bonsai-9b` (8016), `ternary-bonsai-9b-nothink` (8018).
  - mmproj opcional: `Ternary-Bonsai-2-9B-mmproj-Q8_0.gguf` (~0.62 GB) para suporte a visão.
  - Reason: adicionar a variante ternária 9B (base Qwen3.5-9B, com suporte a visão) ao stack local; o PQ2_0 roda no fork PrismML do llama.cpp (o llama.cpp padrão suporta apenas o packing Q2_0).
- **Documentação do fork PrismML do llama.cpp**: adicionado `docs/PRISMML_LLAMA_CPP_FORK.md` explicando que os três modelos Bonsai (Bonsai 27B 1-bit, Ternary-Bonsai-2.5 27B, Ternary-Bonsai-2 9B) exigem o fork [PrismML-Eng/llama.cpp](https://github.com/PrismML-Eng/llama.cpp) (kernels Q1_0_g128/PTQ1_0/PQ2_0) e como compilá-lo; referenciado nos READMEs e guias EN/PT-BR.

### Removed
- Old ternary checkpoint file `models/bonsai/Ternary-Bonsai-27B-Q2_g64.gguf` (superseded by `Ternary-Bonsai-2.5-27B-Q2_0.gguf`).
- Old ternary checkpoint file `models/bonsai/Ternary-Bonsai-2.5-27B-Q2_0.gguf` (superseded by `Ternary-Bonsai-2.5-27B-PTQ1_0.gguf`).

## [2026-09-18]

### Added
- WebUI (llama.cpp router mode) on port 8091 (initially 8080): `scripts/webui.sh`, `external/webui-models.ini` (20 short names, on-demand loading, `models-max 2`).

### Changed
- Documentation: new section 11.3 describing WebUI usage, router mode, shared RAM with `manage.sh` and troubleshooting.

## [2026-08-03]

### Changed
- `chat.sh` now runs with `-lv 4` (TRACE) and prints a context/memory summary on `/exit`.
- Consolidated vision into the gateway: removed legacy Python `vision/` server (`qwen_vl_server.py` + venv); all vision models use `/v1/chat/completions` with `image_url`.

### Removed
- OpenVINO backend fully removed (build `ReleaseOV` deleted, ~137 MB freed); all models run on the native GGML CPU build. Reason: OpenVINO had encoding/shape bugs (UTF-8 corruption, tensor shape mismatches) and every model fell back to CPU anyway.

## [2026-07-29]

### Added
- `Dolphin3.0-Llama3.2-3B` → `models/text/Dolphin3.0-Llama3.2-3B-Q4_K_M.gguf`
  - HF: `bartowski/Dolphin3.0-Llama3.2-3B-GGUF` — file `Dolphin3.0-Llama3.2-3B-Q4_K_M.gguf` (Q4_K_M, ~1.9 GB)
  - short name: `dolphin3-3b` (port 8041)
- `Lexi-Llama-3-8B-Uncensored` → `models/text/Lexi-Llama-3-8B-Uncensored_Q4_K_M.gguf` (later removed)
  - HF: `Orenguteng/Llama-3-8B-Lexi-Uncensored-GGUF` — file `Lexi-Llama-3-8B-Uncensored Q4_K_M` (Q4_K_M, ~4.6 GB)
  - short name: `lexi8b` (port 8051)
- `Liquid LFM 2.5-1.2B-Instruct` → `models/code/LFM2.5-1.2B-Instruct-Q8_0.gguf`
  - HF: `LiquidAI/LFM2.5-1.2B-Instruct-GGUF` — file `LFM2.5-1.2B-Instruct-Q8_0.gguf` (Q8_0, ~1.2 GB)
  - short name: `lfm2.5-1.2b` (port 8061)
- `Nanbeige4.2-3B` + `-nothink` → `models/code/Nanbeige4.2-3B-Q4_K_M.gguf`
  - HF: `owao/Nanbeige4.2-3B-GGUF` — file `Nanbeige4.2-3B-Q4_K_M.gguf` (Q4_K_M, ~2.4 GB)
  - short names: `nanbeige-3b` (port 8071), `nanbeige-3b-nothink` (port 8073)
- `MiniCPM5-1B-Agentic-Tooluse` + `-nothink` → `models/code/MiniCPM5-1B-Agentic-Tooluse-Nemotron-DPO.Q8_0.gguf`
  - HF: `ewinregirgojr/MiniCPM5-1B-Agentic-Tooluse-GGUF` — file `MiniCPM5-1B-Agentic-Tooluse-Nemotron-DPO.Q8_0.gguf` (Q8_0, ~1.1 GB)
  - short names: `minicpm5-1b` (port 8081), `minicpm5-1b-nothink` (port 8083)
- `Gemma 4 E2B` and `E4B` (text + vision, thinking ON/OFF, 8 variants) → `models/text/`
  - HF: `google/gemma-4-E2B-it-qat-q4_0-gguf` — files `gemma-4-E2B_q4_0-it.gguf` (Q4_0, ~3.2 GB) + `gemma-4-E2B-it-mmproj.gguf`
  - HF: `google/gemma-4-E4B-it-qat-q4_0-gguf` — files `gemma-4-E4B_q4_0-it.gguf` (Q4_0, ~4.9 GB) + `gemma-4-E4B-it-mmproj.gguf`
  - short names: `gemma-4-e2b/e4b` (+ `-nothink`, `-vision`, `-vision-nothink`), ports 8021–8034
- `Qwen2.5-Coder` upgraded from 1.5B to 3B (Q4_K_M, ~2.0 GB). Reason: better coding capability.
  - HF: `Qwen/Qwen2.5-Coder-3B-Instruct-GGUF` — file `qwen2.5-coder-3b-instruct-q4_k_m.gguf` (Q4_K_M, ~2.0 GB)
  - short name: `qwen-coder-3b` (port 8003)

### Changed
- `Qwen2.5-VL` replaced: old abliterated IQ4_XS checkpoint + mmproj removed; new `Qwen2.5-VL-3B-Uncensored` Q4_K_M (~1.8 GB) + mmproj Q8_0 (~1.3 GB). Reason: better quality/quantization (Q4_K_M) and uncensored variant. Short name changed to `qwen-vl-3b-uncensored`, port 8010.
  - Old: HF `prithivMLmods/Qwen2.5-VL-Abliterated-Caption-GGUF` — file `qwen2.5-vl-3b-abliterated-caption-it-iq4_xs.gguf` (IQ4_XS, ~1.7 GB) + mmproj Q8_0 (~1.3 GB)
  - New: HF `mradermacher/Qwen2.5-VL-3B-Instruct-abliterated-GGUF` — file `Qwen2.5-VL-3B-Instruct-abliterated.Q4_K_M.gguf` (Q4_K_M, ~1.8 GB) + mmproj from `lmstudio-community/Qwen2.5-VL-3B-Instruct-GGUF` (`mmproj-model-f16.gguf`, loaded as Q8_0)
- Short names standardized to `<fabricante>-<modelo>-<tamanho>[-variante]` across scripts, gateway and external config.

### Removed
- 5 models that did not perform well (~9.5 GB freed): Reason: poor performance/quality on the target hardware.
  - `qwen2.5-1.5b-instruct` (~1 GB, quantização não especificada no histórico) — short name `qwen-text` retired
  - `gemma-2-2b` (~1 GB, quantização não especificada no histórico) — short name `gemma2` retired
  - `Lexi-8B` (~4.6 GB) — HF `Orenguteng/Llama-3-8B-Lexi-Uncensored-GGUF` — `Lexi-Llama-3-8B-Uncensored Q4_K_M` (Q4_K_M) — short name `lexi8b` retired
  - `Ministral-3-3B` (~2 GB) + mmproj (~0.9 GB) — HF `unsloth/Ministral-3-3B-Instruct-2512-GGUF` — file `Ministral-3-3B-Instruct-2512-Q4_K_M.gguf` (Q4_K_M) + mmproj — short names `ministral-agent` / `ministral-vision` retired
- Old `qwen2.5-coder-1.5b-instruct-q4_k_m.gguf` (~1.0 GB, Q4_K_M) superseded by the 3B build (HF `Qwen/Qwen2.5-Coder-1.5B-Instruct-GGUF`).

## [2026-07-28]

### Added
- `Bonsai 27B` (1-bit Q1_0, ~3.6 GB, 89.5% FP16) and `Ternary Bonsai 27B` (Q2_0_g64, ~7.1 GB, 94.6% FP16) → `models/bonsai/`
  - HF: `prism-ml/Bonsai-27B-gguf` — file `Bonsai-27B-Q1_0.gguf` (Q1_0, ~3.6 GB)
  - HF: `prism-ml/Ternary-Bonsai-27B-gguf` — file `Ternary-Bonsai-27B-Q2_g64.gguf` (Q2_0_g64, ~7.2 GB)
  - short names: `bonsai-27b` (port 8011), `ternary-bonsai-27b` (port 8012) (+ `-nothink` variants 8013/8014)
- OpenVINO backend support (Intel Iris Xe) with dual-build fallback (later removed).

### Changed
- `llama.cpp` updated to support Q1_0/Q2_0_g64 quantization natively.
- Thinking-mode suppression fixed for Bonsai (`--reasoning-budget 0` → `--jinja --reasoning off`).

## [2026-06-23]

### Added
- Initial project: documentation (PT-BR + EN), gateway (OpenAI-compatible router), external model catalog (n8n), management/chat scripts.
- Initial models: `qwen-text` (qwen2.5-1.5b-instruct), `gemma2` (gemma-2-2b), `qwen-coder` (qwen2.5-coder), `ministral-agent`, `ministral-vision`, `vision` (Qwen2.5-VL, old abliterated caption IQ4_XS).

### Notes
- `.gguf` binaries are gitignored; this changelog records intended downloads and stack integration, not the binaries themselves.
EOF