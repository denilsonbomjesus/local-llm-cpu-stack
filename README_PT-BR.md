# 🚀 LLM Local Stack — Infraestrutura de IA Local

[English](README.md)

> Execute um stack completo de IA local no **WSL2 (Ubuntu)**: inferência em CPU com `llama.cpp`, um **Gateway FastAPI** compatível com OpenAI e scripts de conveniência para o dia a dia. 100% offline — nenhum dado sai da sua máquina.

## 📑 Índice

- [Visão geral](#visão-geral)
- [Funcionalidades](#funcionalidades)
- [Pré-requisitos](#pré-requisitos)
- [Início rápido](#início-rápido)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Modelos](#modelos)
- [Uso](#uso)
- [Documentação](#documentação)
- [Solução de problemas](#solução-de-problemas)
- [Contribuição](#contribuição)

## Visão geral

O LLM Local Stack reúne tudo o que é necessário para rodar LLMs pequenos e médios localmente em CPU: binários compilados do `llama.cpp`, modelos GGUF organizados por categoria, um gateway de roteamento e scripts shell para iniciar/parar serviços. Foca em CPU i5 com 8–16 GB de RAM no WSL2.

## Funcionalidades

- 🧠 **Inferência em CPU** via `llama.cpp` (GGML nativo, sem GPU)
- 🔀 **Gateway compatível com OpenAI** (FastAPI, porta 9000) roteando por nome de `model`
- 🖼️ **Modelos de visão multimodal** (Qwen2.5-VL, Gemma 4) via `image_url`
- 💬 **WebUI** (modo router do llama.cpp, porta 8091) com carregamento sob demanda
- 🛠️ **Scripts de gerenciamento**: `manage.sh`, `chat.sh`, `webui.sh`
- 📦 **20+ modelos** prontos: texto, código, visão e variantes Bonsai 27B

## Pré-requisitos

- Windows 10/11 com WSL2 (Ubuntu 22.04+)
- Mínimo de 8 GB de RAM (16 GB recomendado)
- ~30 GB livres para modelos
- Ferramentas de build: `build-essential`, `cmake`, `git`, `python3`

Veja o [guia detalhado](docs/DETAILED_GUIDE_PT-BR.md) para a configuração completa do sistema.

## Início rápido

```bash
# 1. Clonar
git clone https://github.com/denilsonbomjesus/local-llm-cpu-stack.git
cd local-llm-cpu-stack
# recomendado: alocar em ~/llm-stack

# 2. Compilar o llama.cpp
cd llama.cpp && mkdir -p build && cd build
cmake .. -DCMAKE_BUILD_TYPE=Release
cmake --build . -j"$(nproc)"

# 3. Baixar um modelo (exemplo: Dolphin 3B)
mkdir -p ~/llm-stack/models/text
cd ~/llm-stack/models/text
wget -O Dolphin3.0-Llama3.2-3B-Q4_K_M.gguf \
  https://huggingface.co/bartowski/Dolphin3.0-Llama3.2-3B-GGUF/resolve/main/Dolphin3.0-Llama3.2-3B-Q4_K_M.gguf

# 4. Iniciar o gateway
./scripts/manage.sh start gateway

# 5. (opcional) Abrir a WebUI
./scripts/webui.sh start   # http://localhost:8091
```

## Estrutura do projeto

```
~/llm-stack
├── llama.cpp/        # código-fonte + binários compilados
├── models/           # .gguf por categoria (text, code, vision, bonsai)
├── gateway/          # roteador FastAPI (porta 9000)
├── scripts/          # manage.sh, chat.sh, webui.sh
├── external/         # catálogo de modelos da WebUI
├── docs/             # guias detalhados
└── external_config.yaml
```

## Modelos

Mais de 20 modelos são suportados, incluindo Gemma 4 (E2B/E4B), Qwen2.5-Coder, LFM 2.5, Nanbeige, MiniCPM5, Dolphin 3B, Bonsai 27B (1-bit e ternário) e Ternary-Bonsai-2 (9B). Cada um tem um short name e uma porta. Veja o [guia detalhado](docs/DETAILED_GUIDE_PT-BR.md) para a lista completa e requisitos de RAM.

> **Nota:** os três modelos Bonsai exigem o [fork da PrismML do llama.cpp](docs/PRISMML_LLAMA_CPP_FORK.md) (não rodam no `ggml-org/llama.cpp` padrão).

## Uso

```bash
# Iniciar um modelo
./scripts/manage.sh start qwen-coder-3b

# Chat via gateway
curl http://localhost:9000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"qwen-coder-3b","messages":[{"role":"user","content":"Olá"}]}'

# Status / parar
./scripts/manage.sh status
./scripts/manage.sh stop-all
```

Chat interativo no terminal: `./scripts/chat.sh [modelo]` (o modelo precisa estar parado no manage.sh antes).

## Documentação

- 📘 [Guia detalhado (Inglês)](docs/DETAILED_GUIDE_EN.md)
- 📗 [Guia detalhado (Português)](docs/DETAILED_GUIDE_PT-BR.md)
- 🇺🇸 [README in English](README.md)

## Solução de problemas

Problemas comuns (falta de memória, porta em uso, modelo não carregando, gateway 400) estão cobertos no [guia detalhado](docs/DETAILED_GUIDE_PT-BR.md).

## Contribuição

Contribuições são bem-vindas. Abra uma issue ou pull request. Mantenha commits atômicos e escreva mensagens de commit claras e descritivas.

---

Feito para rodar IA localmente. 🤖
"