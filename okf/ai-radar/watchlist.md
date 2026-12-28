---
type: Watchlist
title: AI Radar — anonymous dependency watchlist
description: OSS packages, tools and model ids the user's projects run, with no project names. The cloud routine checks each row for new majors, CVEs and retirement dates (ROUTINE.md step 1c). qClose step 5b keeps it current.
timestamp: 2026-11-04T00:00:00Z
---

# Watchlist

Anonymous by design (ROUTINE.md guardrail 8): no project names, paths or
business terms. Packages whose name alone would reveal what a private project
does are tracked only in the local inventory (`~/.ai-radar/projects/`) and
checked by the local `/radar-scan`, not here.

| name | version | kind | changed |
|------|---------|------|---------|
| graphifyy | 0.9.102 | pypi | 2026-11-04 |
| semgrep | latest | pypi | 2026-11-04 |
| NVIDIA/skillspector | git main | github | 2026-11-04 |
| optuna | 4.8.0 | pypi | 2026-11-04 |
| fastapi | 0.118.0 | pypi | 2026-11-04 |
| uvicorn | 0.48.0 | pypi | 2026-11-04 |
| numba | ? | pypi | 2026-11-04 |
| cupy | ? | pypi | 2026-11-04 |
| duckdb | ? | pypi | 2026-11-04 |
| bandit | ? | pypi | 2026-11-04 |
| ruff | ? | pypi | 2026-11-04 |
| astro | ^5.12.0 | npm | 2026-11-04 |
| react | 19.3.0 | npm | 2026-11-04 |
| solid-js | ^1.9.12 | npm | 2026-11-04 |
| @supabase/supabase-js | ^2.117.3 | npm | 2026-11-04 |
| pdf-lib | 1.17.1 | npm | 2026-11-04 |
| playwright | ? | npm | 2026-11-04 |
| puppeteer | ^24.40.0 | npm | 2026-11-04 |
| bullmq | ^5.70.4 | npm | 2026-11-04 |
| nodemailer | ? | npm | 2026-11-04 |
| expo | 57.0.4 | npm | 2026-11-04 |
| react-native | 0.86.0 | npm | 2026-11-04 |
| inngest | ^4.12.1 | npm | 2026-11-04 |
| frappe/erpnext | v15 | docker | 2026-11-25 |
| mariadb | 10.6 (+ 10.11 on one instance since 2026-11-26, version-floor bump for a dependent app) | docker | 2026-11-26 |
| vite | ? | npm | 2026-11-25 |
| recharts | ? | npm | 2026-11-25 |
| timescale/timescaledb | latest (floating tag) | docker | 2026-11-04 |
| clickhouse | ? | docker | 2026-11-04 |
| questdb | ? | docker | 2026-11-04 |
| redis | ? | docker | 2026-11-04 |
| vllm | ? | pypi | 2026-11-04 |
| ollama | ? | tool | 2026-11-04 |
| ComfyUI | ? | github | 2026-11-04 |
| OpenVoice v2 / Coqui XTTS / MeloTTS / Chatterbox | ? | github (TTS) | 2026-11-04 |
| gpt-5.2 | model id | model | 2026-11-04 |
| gpt-image-1 | model id | model | 2026-11-04 |
| deepseek-v4-pro | model id | model | 2026-11-04 |
| mixtral:8x22b | model id (ollama) | model | 2026-11-04 |
| claude-opus-5-5 / claude-sonnet-5-5 / claude-haiku-5-5 | model id | model | 2026-11-04 |
| gemini-2.5-pro-tts | model id | model | 2026-11-25 |
| fal-client | 1.0.3 | pypi | 2026-11-25 |
| @fal-ai/client | ^1.11.0 | npm | 2026-11-25 |
| qwen2.5:7b-instruct | ollama tag | LLM model | 2026-11-25 |
| pypdf | >=5.0 | python package | 2026-11-25 |
| ghcr.io/ggml-org/llama.cpp:server | server-b13258 | container image | 2026-12-14 |
| ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF (IQ3_XXS + ngram Q8_0) | unpinned (HF main) | LLM model | 2026-12-14 |
