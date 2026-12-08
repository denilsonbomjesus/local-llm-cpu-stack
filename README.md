# 🚀 LLM Local Stack — Local AI Infrastructure

[Português (BR)](README_PT-BR.md)

> Run a complete local AI stack on **WSL2 (Ubuntu)**: CPU inference with `llama.cpp`, an OpenAI-compatible **FastAPI Gateway**, and convenience scripts for daily use. 100% offline — no data leaves your machine.

## 📑 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Project Structure](#project-structure)
- [Models](#models)
- [Usage](#usage)
- [Documentation](#documentation)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)

## Overview

LLM Local Stack bundles everything needed to run small-to-medium LLMs locally on a CPU: compiled `llama.cpp` binaries, GGUF models organized by category, a routing gateway, and shell scripts to start/stop services. It targets an i5-class CPU with 8–16 GB RAM under WSL2.

## Features

- 🧠 **CPU inference** via `llama.cpp` (native GGML, no GPU required)
- 🔀 **OpenAI-compatible Gateway** (FastAPI, port 9000) routing by `model` name
- 🖼️ **Multimodal vision** models (Qwen2.5-VL, Gemma 4) via `image_url`
- 💬 **WebUI** (llama.cpp router mode, port 8091) with on-demand model loading
- 🛠️ **Manage scripts**: `manage.sh`, `chat.sh`, `webui.sh`
- 📦 **20+ models** ready: text, code, vision, and 27B Bonsai variants

## Prerequisites

- Windows 10/11 with WSL2 (Ubuntu 22.04+)
- 8 GB RAM minimum (16 GB recommended)
- ~30 GB free disk for models
- Build tools: `build-essential`, `cmake`, `git`, `python3`

See the [detailed guide](docs/DETAILED_GUIDE_EN.md) for full system setup.

## Quick Start

```bash
# 1. Clone
git clone https://github.com/denilsonbomjesus/local-llm-cpu-stack.git
cd local-llm-cpu-stack
# recommended: place at ~/llm-stack

# 2. Provision the shared runtime (~/ai-runtime) and build both engines
bash scripts/00_init_ai_runtime.sh          # creates the tree + exports env vars
bash ~/ai-runtime/scripts/build_engines.sh  # static upstream + PrismML (AVX2/FMA)

# 3. Download a model (example: Dolphin 3B)
./scripts/download_models.sh --alias dolphin3-3b
# or: ./scripts/download_models.sh --list

# 4. Start the gateway
./scripts/manage.sh start gateway

# 5. (optional) Open the WebUI
./scripts/webui.sh start   # http://localhost:8091
```

> **Paths are not hardcoded.** Engines and weights live in a single shared
> runtime (`~/ai-runtime` by default) and are resolved through environment
> variables with relative fallbacks, so the repo itself stays portable:
>
> | Variable | Default | Purpose |
> |---|---|---|
> | `AI_RUNTIME_DIR` | `~/ai-runtime` | runtime root (engines, models, logs) |
> | `MODELS_DIR` | `${AI_RUNTIME_DIR}/models` | `.gguf` files |
> | `LLAMA_UPSTREAM_BIN` | `./engines/llama-upstream/llama-server` | stock engine |
> | `LLAMA_PRISMML_BIN` | `./engines/llama-prismml/llama-server` | PrismML fork |
>
> See [docs/MODELS_AND_RUNTIME.md](docs/MODELS_AND_RUNTIME.md) for the full contract.

## Project Structure

```
~/ai-runtime                 # shared, not versioned (ext4)
├── engines/llama-upstream/  # static llama-server (AVX2 + FMA)
├── engines/llama-prismml/   # static PrismML fork
├── models/                  # flat .gguf pool
├── scripts/                 # build/switch/stop/status helpers
└── logs/

~/llm-stack                  # this repository
├── config/models.json       # canonical model catalogue
├── gateway/                 # FastAPI router (port 9000)
├── scripts/                 # manage, chat, webui, test_models, download_models
├── external/                # WebUI model presets
├── docs/                    # detailed guides
└── external_config.yaml
```

## Models

20+ models are supported, including Gemma 4 (E2B/E4B), Qwen2.5-Coder 3B/7B (Q3_K_M), LFM 2.5, LFM3 (1.7B text + 2B vision), Nanbeige, MiniCPM5, Dolphin 3B, Bonsai 27B (1-bit), Ternary-Bonsai-2.5 (27B) and Ternary-Bonsai-2 (9B). Each has a short name and port. See the [detailed guide](docs/DETAILED_GUIDE_EN.md) for the full list and RAM requirements.

> **Note:** the three Bonsai models require the [PrismML llama.cpp fork](docs/PRISMML_LLAMA_CPP_FORK.md) (they do not run on stock `ggml-org/llama.cpp`).

Benchmark real dos 5 modelos usados pelo autocode (plano/ação/escalada) e
roteamento recomendado: [docs/BENCHMARK_2026-12-08.md](docs/BENCHMARK_2026-12-08.md).

## Usage

```bash
# Start a model
./scripts/manage.sh start qwen-coder-3b

# Chat via gateway
curl http://localhost:9000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen-coder-3b","messages":[{"role":"user","content":"Hello"}]}'

# Status / stop
./scripts/manage.sh status
./scripts/manage.sh stop-all
```

Interactive terminal chat: `./scripts/chat.sh [model]` (model must be stopped in manage.sh first).

## Documentation

- 📘 [Detailed guide (English)](docs/DETAILED_GUIDE_EN.md) — full installation, models, gateway, optimization, troubleshooting
- 📗 [Detailed guide (Português)](docs/DETAILED_GUIDE_PT-BR.md)
- 🇧🇷 [README em Português](README_PT-BR.md)

## Troubleshooting

Common issues (out of memory, port in use, model not loading, gateway 400) are covered in the [detailed guide](docs/DETAILED_GUIDE_EN.md).

## Contributing

Contributions are welcome. Please open an issue or pull request. Keep commits atomic and write clear, descriptive commit messages.

---

Made for running AI locally. 🤖
"