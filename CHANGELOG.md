# Changelog

All notable changes to this project are documented here, including models that
were added, tested, substituted, or removed over the life of the stack. The
format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased] — 2026-12-06

### Added
- **Liquid LFM3 family** (collection `LiquidAI/lfm3`) integrated into the stack:
  - `LFM3-1.7B` (Q8_0, ~1.85 GB) → `models/text/LFM3-1.7B-Q8_0.gguf`, short names `lfm3-1.7b` (port 8062) and `lfm3-1.7b-nothink` (port 8064).
    - Download: `https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF/resolve/main/LFM3-1.7B-Q8_0.gguf`
  - `LFM3-VL-2B` (Q4_K_M, ~1.1 GB + `mmproj` Q8_0 ~0.2 GB) → `models/vision/`, short names `lfm3-vl-2b` (port 8015) and `lfm3-vl-2b-nothink` (port 8017).
    - Download (model): `https://huggingface.co/LiquidAI/LFM3-VL-2B-GGUF/resolve/main/LFM3-VL-2B-Q4_K_M.gguf`
    - Download (mmproj): `https://huggingface.co/LiquidAI/LFM3-VL-2B-GGUF/resolve/main/mmproj-LFM3-VL-2B-Q8_0.gguf`
  - Registered in `gateway/models.yaml`, `external_config.yaml` and `external/webui-models.ini`; added to `scripts/manage.sh`, `scripts/chat.sh` and `scripts/test_models.sh`.
  - Reason: add the LFM3 generation (agentic/text + vision) to the local stack.
- WebUI server port changed from 8080 to 8091 (`scripts/webui.sh`).

### Changed
- **Ternary Bonsai 27B → Ternary-Bonsai-2.5-27B**: the old `Ternary-Bonsai-27B-Q2_g64.gguf` (7.2 GB) was replaced by `Ternary-Bonsai-2.5-27B-Q2_0.gguf` (Q2_0, ~7.2 GB on disk, stock llama.cpp compatible) in `models/bonsai/`. Short names (`ternary-bonsai-27b`, `ternary-bonsai-27b-nothink`) and ports (8012/8014) are unchanged. Reason: upgrade to the newer Ternary-Bonsai-2.5 release (same ternary 27B family, newer checkpoint).
  - Download: `https://huggingface.co/prism-ml/Ternary-Bonsai-2.5-27B-GGUF/resolve/main/Ternary-Bonsai-2.5-27B-Q2_0.gguf`
- **llama.cpp rebuilt** (pulled `master` and rebuilt `build/CPU`, version 1.1.1-dev build 13035) to support the `lfm3` model architecture required by the new LFM3 GGUFs.

### Removed
- Old ternary checkpoint file `models/bonsai/Ternary-Bonsai-27B-Q2_g64.gguf` (superseded by `Ternary-Bonsai-2.5-27B-Q2_0.gguf`).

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
- `Dolphin3.0-Llama3.2-3B` (Q4_K_M, ~1.9 GB) → `models/text/`, port 8041.
- `Lexi-Llama-3-8B-Uncensored` (Q4_K_M, ~4.6 GB) → `models/text/`, port 8051. (Later removed — see 2026-07-29 removals.)
- `Liquid LFM 2.5-1.2B-Instruct` (Q8_0, ~1.2 GB) → `models/code/`, port 8061.
- `Nanbeige4.2-3B` (Q4_K_M, ~2.4 GB) + `-nothink` variant → `models/code/`, ports 8071/8073.
- `MiniCPM5-1B-Agentic-Tooluse` (Q8_0, ~1.1 GB) + `-nothink` variant → `models/code/`, ports 8081/8083.
- `Gemma 4 E2B` and `E4B` (text + vision, thinking ON/OFF, 8 variants) → `models/text/`, ports 8021–8034.
- `Qwen2.5-Coder` upgraded from 1.5B to 3B (Q4_K_M, ~2.0 GB). Reason: better coding capability.

### Changed
- `Qwen2.5-VL` replaced: old abliterated IQ4_XS checkpoint + mmproj removed; new `Qwen2.5-VL-3B-Uncensored` Q4_K_M (~1.8 GB) + mmproj Q8_0 (~1.3 GB). Reason: better quality/quantization (Q4_K_M) and uncensored variant. Short name changed to `qwen-vl-3b-uncensored`, port 8010.
- Short names standardized to `<fabricante>-<modelo>-<tamanho>[-variante]` across scripts, gateway and external config.

### Removed
- 5 models that did not perform well (~9.5 GB freed): `qwen2.5-1.5b-instruct` (~1 GB), `gemma-2-2b` (~1 GB), `Lexi-8B` (~4.6 GB), `Ministral-3-3B` (~2 GB) + mmproj (~0.9 GB). Reason: poor performance/quality on the target hardware. (`qwen-text`, `gemma2`, `ministral-agent`, `ministral-vision`, `lexi8b` short names retired.)
- Old `qwen2.5-coder-1.5b-instruct-q4_k_m.gguf` (~1.0 GB) superseded by the 3B build.

## [2026-07-28]

### Added
- `Bonsai 27B` (1-bit Q1_0, ~3.6 GB, 89.5% FP16) and `Ternary Bonsai 27B` (Q2_0_g64, ~7.1 GB, 94.6% FP16) → `models/bonsai/`, ports 8011/8012 (+ `-nothink` variants 8013/8014).
- OpenVINO backend support (Intel Iris Xe) with dual-build fallback (later removed).

### Changed
- `llama.cpp` updated to support Q1_0/Q2_0_g64 quantization natively.
- Thinking-mode suppression fixed for Bonsai (`--reasoning-budget 0` → `--jinja --reasoning off`).

## [2026-06-23]

### Added
- Initial project: documentation (PT-BR + EN), gateway (OpenAI-compatible router), external model catalog (n8n), management/chat scripts.
- Initial models: `qwen-text`, `gemma2`, `qwen-coder`, `ministral-agent`, `ministral-vision`, `vision` (Qwen2.5-VL).

### Notes
- `.gguf` binaries are gitignored; this changelog records intended downloads and stack integration, not the binaries themselves.
