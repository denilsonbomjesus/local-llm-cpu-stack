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

# 2. Build llama.cpp
cd llama.cpp && mkdir -p build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
cmake --build . -j"$(nproc)"

# 3. Download a model (example: Dolphin 3B)
mkdir -p ~/llm-stack/models/text
cd ~/llm-stack/models/text
wget -O Dolphin3.0-Llama3.2-3B-Q4_K_M.gguf \
  https://huggingface.co/bartowski/Dolphin3.0-Llama3.2-3B-GGUF/resolve/main/Dolphin3.0-Llama3.2-3B-Q4_K_M.gguf

# 4. Start the gateway
./scripts/manage.sh start gateway

# 5. (optional) Open the WebUI
./scripts/webui.sh start   # http://localhost:8091
```

## Project Structure

```
~/llm-stack
├── llama.cpp/        # source + compiled binaries
├── models/           # .gguf by category (text, code, vision, bonsai)
├── gateway/          # FastAPI router (port 9000)
├── scripts/          # manage.sh, chat.sh, webui.sh
├── external/         # WebUI model catalog
├── docs/             # detailed guides
└── external_config.yaml
```

## Models

20+ models are supported, including Gemma 4 (E2B/E4B), Qwen2.5-Coder, LFM 2.5, LFM3 (1.7B text + 2B vision), Nanbeige, MiniCPM5, Dolphin 3B, Bonsai 27B (1-bit), Ternary-Bonsai-2.5 (27B) and Ternary-Bonsai-2 (9B). Each has a short name and port. See the [detailed guide](docs/DETAILED_GUIDE_EN.md) for the full list and RAM requirements.

> **Note:** the three Bonsai models require the [PrismML llama.cpp fork](docs/PRISMML_LLAMA_CPP_FORK.md) (they do not run on stock `ggml-org/llama.cpp`).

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