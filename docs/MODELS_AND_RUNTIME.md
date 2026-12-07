# Runtime compartilhado e catálogo de modelos

Este repositório não carrega pesos nem binários. Tudo o que é grande vive em um
**runtime compartilhado** fora do Git, no `ext4` do WSL2, consumido por três
projetos: `lab-wsl` (este), `lab-win` (`local-ai-control-center`) e
`autocode-micro-harness` (`local-ai-agent-harness`).

```
~/ai-runtime/                      # AI_RUNTIME_DIR
├── engines/
│   ├── llama-upstream/llama-server (estático, AVX2 + FMA)
│   ├── llama-prismml/llama-server  (estático, AVX2 + FMA)
│   └── ...
├── models/*.gguf                  # MODELS_DIR
├── scripts/{build_engines,switch_engine,stop_engine,status_engine,init_runtime}.sh
├── catalog/models.json            # catálogo canônico (cópia de config/models.json)
├── state/                         # engine.pid / engine.json do slot ativo
└── logs/                          # logs do llama-server e da WebUI
```

## Contrato de variáveis

Nenhum caminho pessoal é versionado. A resolução é sempre:

| Variável | Default | Fallback no repositório |
|---|---|---|
| `AI_RUNTIME_DIR` | `~/ai-runtime` | — |
| `MODELS_DIR` | `${AI_RUNTIME_DIR}/models` | `./models` |
| `LLAMA_UPSTREAM_BIN` | `${AI_RUNTIME_DIR}/engines/llama-upstream/llama-server` | `./engines/llama-upstream/llama-server` |
| `LLAMA_PRISMML_BIN` | `${AI_RUNTIME_DIR}/engines/llama-prismml/llama-server` | `./engines/llama-prismml/llama-server` |

`scripts/lib_models.sh` centraliza essa resolução e é carregado por
`manage.sh`, `chat.sh`, `webui.sh` e `download_models.sh`. Se o binário do
runtime não existir, ele cai para o binário relativo do repositório (e
vice-versa).

## Bootstrap

```bash
bash scripts/00_init_ai_runtime.sh              # cria a árvore e injeta o bloco no ~/.bashrc
bash scripts/00_init_ai_runtime.sh --check      # valida sem escrever
bash scripts/00_init_ai_runtime.sh --print-env  # mostra o bloco de export
bash ~/ai-runtime/scripts/build_engines.sh all  # compila upstream + prismml (estáticos)
```

O `00_init_ai_runtime.sh` é **idempotente**: usa os marcadores
`# >>> ai-runtime >>>` / `# <<< ai-runtime <<<` no `~/.bashrc` e substitui o
bloco existente em vez de duplicá-lo.

## Catálogo canônico (`config/models.json`)

Estrutura de cada entrada:

| Campo | Significado |
|---|---|
| `alias` | nome curto usado por `switch_engine.sh`, CLI e benchmarks |
| `engine` | `upstream` ou `prismml` (obrigatório para os Bonsai/Ternary) |
| `file` | nome do `.gguf` dentro de `MODELS_DIR` |
| `family` / `params` / `quantization` | metadados para relatórios |
| `size_gib` / `min_available_gib` | uso estimado e RAM mínima para carregar |
| `context_size` | contexto recomendado |
| `roles` | papéis no harness (`plan`, `code`, `vision`, `light`, ...) |
| `mmproj` | arquivo multimodal que deve acompanhar o modelo |
| `download_url` | origem para `download_models.sh` |

O mesmo arquivo é copiado para `~/ai-runtime/catalog/models.json` e lido pelo
`switch_engine.sh`, que resolve `alias → arquivo → engine`.

## Seleção de engine

| Família | Engine | Binário |
|---|---|---|
| Bonsai / Ternary | `prismml` | `$LLAMA_PRISMML_BIN` |
| Gemma / Qwen / LFM / Dolphin / Nanbeige / MiniCPM | `upstream` | `$LLAMA_UPSTREAM_BIN` |

A regra está em `lib_models.sh:engine_name_for` e é espelhada no
`switch_engine.sh` (heurística por nome quando o catálogo não traz `engine`).

## Fluxo rápido

```bash
./scripts/manage.sh engines                                  # versões e caminhos resolvidos
./scripts/manage.sh list                                     # .gguf disponíveis
./scripts/manage.sh start ternary-bonsai-27b                 # Bonsai -> PrismML
./scripts/webui.sh start --engine upstream                   # WebUI (porta 8091)
~/ai-runtime/scripts/switch_engine.sh --model bonsai-2.5-27b --ctx 24576
~/ai-runtime/scripts/status_engine.sh --json
~/ai-runtime/scripts/stop_engine.sh
```

## Limpeza e espaço

O histórico `llama.cpp/build/CPU` (build compartilhado, ~977 MB) foi substituído
pelos binários estáticos em `~/ai-runtime/engines`. Depois de validar os dois
engines, o diretório `llama.cpp/` deste repositório pode ser removido — ele é
`gitignore` e não é mais referenciado por nenhum script.

## RAM

| Modelo | Pesos | Mínimo p/ carregar |
|---|---|---|
| Bonsai 2.5 27B (PTQ1_0) | 5,58 GiB | 8,0 GiB |
| Gemma 4 E4B | 4,80 GiB | 6,5 GiB |
| Bonsai 27B (Q1_0) | 3,54 GiB | 5,5 GiB |
| Gemma 4 E2B | 3,12 GiB | 4,6 GiB |
| Bonsai 2 9B (PQ2_0) | 2,25 GiB | 4,0 GiB |

O slot único em `switch_engine.sh` usa `-ctk/-ctv q8_0`, `-fa on` e impõe um
piso de RAM antes de carregar (pode ser ignorado com `--force`).
