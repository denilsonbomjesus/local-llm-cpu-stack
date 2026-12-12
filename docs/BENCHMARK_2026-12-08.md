# Benchmark e roteamento de modelos — 2026-12-08

> **Sucedido pelo benchmark de 2026-12-12** (`docs/BENCHMARK_2026-12-12.md`).
> Os modelos abaixo foram removidos ou reavaliados na rodada de 12/12; este
> documento fica como registro histórico da baseline anterior.

Execução real no runtime `~/ai-runtime` (WSL2, 6 vCPU, i5-1235U, 16 GB, sem GPU),
contexto 4096, tarefas `code` e `refactor`, 128 tokens por tarefa.

| Modelo | eval tok/s | prompt tok/s | RAM pico | 2 tarefas |
|---|---|---|---|---|
| `qwen2.5-coder-7b` (Q3_K_M) | **3,55** | 11,77 | 5,1 GB | 107 s |
| `nanbeige-3b` (Q4_K_M) | **3,62** | 10,28 | 4,4 GB | 129 s |
| `bonsai-2-9b` (PQ2) | **3,64** | 8,32 | 3,0 GB | 120 s |
| `bonsai-27b` (Q1) | **2,11** | 3,68 | 8,3 GB | 248 s |
| `bonsai-2.5-27b` (PTQ1) | **0,71** | 0,83 | 7,4 GB | 775 s |

## Como ler

- **Qualidade de código** não é o mesmo que **qualidade de agente**. Qwen 7B é um
  ótimo especialista em código, mas não é o modelo mais forte em tool calling;
  Nanbeige 3B declara foco agentic/terminal/MCP; Bonsai 27B Q1 tem BFCL v3 70,72
  e bom raciocínio.
- **Quantização importa**: os benchmarks oficiais dos Bonsai/Qwen não se
  transferem automaticamente para PTQ1/Q3_K_M/Q4_K_M. Os números acima são
  throughput real nesta máquina, não score de qualidade.
- **RAM**: o teto prático do WSL2 é ~11 GB. O Bonsai 27B Q1 chega a 8,3 GB;
  não rode outro 27B junto. O 2.5 27B (7,4 GB) é o mais lento.

## Roteamento recomendado

| Papel | Modelo | Por quê |
|---|---|---|
| Plano | `qwen2.5-coder-7b` | JSON estruturado, 3,55 tok/s, 5,1 GB |
| Ação | `nanbeige-3b` | foco agentic/terminal, 3,62 tok/s, 4,4 GB |
| Escalada | `bonsai-27b` | raciocínio/tool calling fortes, 2,11 tok/s, 8,3 GB |
| Reserva | `bonsai-2.5-27b` | qualidade máxima, 0,71 tok/s; só offline |
| Visão | `lfm3-vl-2b` / `qwen2.5-vl-3b` | screenshots/OCR; parear com um LLM textual |

No `autocode`, os aliases acima controlam o `llama-server`; `pi.model` continua
`autocode/local`.

## Reproduzir

```bash
cd ~/ai-labs-workspace/autocode-micro-harness
.venv/bin/python benchmarks/bench_models.py \
  --models bonsai-27b,nanbeige-3b,qwen2.5-coder-7b,bonsai-2.5-27b,bonsai-2-9b \
  --contexts 4096 --tasks code,refactor --max-tokens 128
```

Relatório detalhado: `autocode-micro-harness/benchmarks/results/bench-5-modelos-20261208.md`.

## Limitações

- Tool calling não foi medido nesta rodada (512 tokens tornariam o 27B
  proibitivo); a recomendação agentic usa os benchmarks publicados.
- Uma execução por tarefa; variância de ±10–20%.
- Números de uma máquina específica.
