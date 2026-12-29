---
type: Index
title: harness — Claude Code / hook / skill / MCP
description: New capabilities and patterns for the Claude Code agent harness.
tags: [claude-code, hooks, skills, mcp]
timestamp: 2026-11-04T00:00:00Z
---

# harness

Claude Code / hook / skill / MCP capability changes and harness-level patterns.

## Entries

- [claude-code-dec2026-late-updates](/harness/claude-code-dec2026-late-updates.md) - v2.1.348-358 (hooks attachments, mcp_tool onFailure, MCP param rules, Opus/Sonnet 5.6 defaults)

- [claude-code-oct2026-updates](/harness/claude-code-oct2026-updates.md) — fork subagents on by default outside the terminal, new agent.spawn/prompt.change hooks, MCP tool-description/version negotiation changes, idle compaction (v2.1.295-v2.1.318)
- [claude-code-aug2026-updates](/harness/claude-code-aug2026-updates.md) — superseded by claude-code-oct2026-updates
- [claude-code-skill-doctor](/harness/claude-code-skill-doctor.md) — new /skill-doctor command audits skill usage and context cost
- [cursor-self-hosted-machines](/harness/cursor-self-hosted-machines.md) — Cursor's cloud agents can execute on customer-controlled infra; secrets never leave the network
- [context-mode-mcp](/harness/context-mode-mcp.md) — MCP server sandboxing tool output/context budget; directly comparable to this project's own tokenjuice/budget-gate
- [ecc-agent-harness](/harness/ecc-agent-harness.md) — the ECC plugin already installed in this project; now v2.2.3, ~297k stars (still unverified growth), functionality corroborated
- [claude-code-nov2026-updates](/harness/claude-code-nov2026-updates.md) — v2.1.319-2.1.326: sandbox auto-allow opt-in, scheduled-task skill prompts, denyInsteadOfPrompting, /loop ends without reschedule, Fable 5.2 default
- [deepseek-harness](/harness/deepseek-harness.md) — DeepSeek's competing plugin-only agent harness; grown to ~216k stars, self-disclosed as not security-audited
- [openai-codex](/harness/openai-codex.md) — OpenAI's competing terminal coding agent; now defaults to GPT-6 Astra, added plugin tiers and delegation controls
- [mcp-2026-07-28-spec](/harness/mcp-2026-07-28-spec.md) — MCP "stateless core" spec revision; 2026-08-22 roadmap adds agent-identity and progressive-tool-discovery priorities
- [claude-plugins-marketplace](/harness/claude-plugins-marketplace.md) — Anthropic's official + community plugin-directory repos
- [apache-maka](/harness/apache-maka.md) — local-first agent workspace, Apache Incubator; near-daily nightlies, still no formal release
- [spec-driven-dev-tooling](/harness/spec-driven-dev-tooling.md) — github/spec-kit and Fission-AI/OpenSpec, two large spec-driven-development toolkits for coding agents
- [jetbrains-thinkrail](/harness/jetbrains-thinkrail.md) — JetBrains incubator IDE wrapping the pi coding agent, with a living-specs (SPEC.md) system
- [ai-design-slop-skills](/harness/ai-design-slop-skills.md) — Nutlope/hallmark + pbakaus/impeccable "anti-AI-slop" design skills; impeccable's live mode discloses a permission-check bypass (unverified)
- [claude-code-dec2026-updates](/harness/claude-code-dec2026-updates.md) — v2.1.333-2.1.347: Interrupt hook, hooks get model/context size, auto-mode hook-approval limits, sandbox credential isolation, cloud scheduled-task retries
