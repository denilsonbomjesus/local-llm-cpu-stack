# PrismML llama.cpp fork — required for the Bonsai models

> **Português abaixo / Portuguese below.**

The three Bonsai models shipped in this stack — **Bonsai 27B (1-bit)**,
**Ternary-Bonsai-2.5 27B (PTQ1_0)** and **Ternary-Bonsai-2 9B (PQ2_0)** — do
**not** run on the stock `ggml-org/llama.cpp` build. They need the
[PrismML-Eng/llama.cpp](https://github.com/PrismML-Eng/llama.cpp) fork, which
adds the custom quantization kernels (Q1_0_g128, PTQ1_0 dense trits, PQ2_0
2-bit slots) and the Hadamard-rotated ternary matmul paths.

- Stock `llama.cpp` only understands the **Q2_0** packing (and rejects PTQ1_0 /
  PQ2_0 as unknown types). The Q1_0_g128 type used by the 1-bit Bonsai is also
  a PrismML addition.
- Only the Q2_0 file of each model runs on upstream `llama.cpp` (b11556+).

## How to build the PrismML fork (CPU)

```bash
# 1. Clone the fork (instead of ggml-org/llama.cpp)
git clone https://github.com/PrismML-Eng/llama.cpp.git ~/llm-stack/llama.cpp-prism
cd ~/llm-stack/llama.cpp-prism

# 2. Build the CPU binary (native optimizations)
cmake -S . -B build -DGGML_NATIVE=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release -j"$(nproc)"

# 3. Point the stack at the fork binary
#    Edit scripts/manage.sh and set:
#      LLAMA="$BASE/llama.cpp-prism/build/bin/llama-server"
#    (and the matching llama-cli path used by scripts/chat.sh)
```

After rebuilding, `./scripts/manage.sh start ternary-bonsai-27b` (and the 9B
variant) will load correctly. MTP/DSpark speculative decoding and the DFlash2
drafter also require this fork.

## Referências / References

- PrismML fork: https://github.com/PrismML-Eng/llama.cpp
- Releases (pre-built binaries): https://github.com/PrismML-Eng/llama.cpp/releases
- Formats & runtime support: https://docs.prismml.com/download/formats.md

---

# Fork do llama.cpp da PrismML — obrigatório para os modelos Bonsai

Os três modelos Bonsai do stack — **Bonsai 27B (1-bit)**,
**Ternary-Bonsai-2.5 27B (PTQ1_0)** e **Ternary-Bonsai-2 9B (PQ2_0)** —
**não** rodam no build padrão do `ggml-org/llama.cpp`. Eles precisam do fork
[PrismML-Eng/llama.cpp](https://github.com/PrismML-Eng/llama.cpp), que adiciona
os kernels de quantização customizados (Q1_0_g128, trits densos PTQ1_0, slots
de 2 bits PQ2_0) e os caminhos de matmul ternário com rotação de Hadamard.

- O `llama.cpp` padrão entende apenas o packing **Q2_0** (e rejeita PTQ1_0 /
  PQ2_0 como tipos desconhecidos). O tipo Q1_0_g128 usado pelo Bonsai 1-bit
  também é uma adição da PrismML.
- Apenas o arquivo Q2_0 de cada modelo roda no `llama.cpp` upstream (b11556+).

## Como compilar o fork da PrismML (CPU)

```bash
# 1. Clone o fork (em vez do ggml-org/llama.cpp)
git clone https://github.com/PrismML-Eng/llama.cpp.git ~/llm-stack/llama.cpp-prism
cd ~/llm-stack/llama.cpp-prism

# 2. Compile o binário CPU (otimizações nativas)
cmake -S . -B build -DGGML_NATIVE=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release -j"$(nproc)"

# 3. Aponte o stack para o binário do fork
#    Edite scripts/manage.sh e defina:
#      LLAMA="$BASE/llama.cpp-prism/build/bin/llama-server"
#    (e o caminho do llama-cli usado pelo scripts/chat.sh)
```

Após recompilar, `./scripts/manage.sh start ternary-bonsai-27b` (e a variante
9B) carregarão corretamente. A decodificação especulativa MTP/DSpark e o
drafter DFlash2 também exigem esse fork.

## Referências

- Fork PrismML: https://github.com/PrismML-Eng/llama.cpp
- Releases (binários pré-compilados): https://github.com/PrismML-Eng/llama.cpp/releases
- Formatos e suporte de runtime: https://docs.prismml.com/download/formats.md
