---
type: pattern
title: "Claude Code - late Dec 2026 harness updates (v2.1.348-2.1.358)"
description: "v2.1.348-358: UserPromptSubmit gets attachments, mcp_tool hook onFailure semantics, MCP tool parameter permission rules, sandbox.filesystem.ask, subagent limit 64, Opus/Sonnet 5.6 defaults, /goal 8000 chars."
tags: [claude-code, hooks, permissions, changelog]
timestamp: 2026-12-29T00:00:00Z
resource: https://code.claude.com/docs/en/changelog
status: current
supersedes: []
adoption: awareness
---

# Summary

Official changelog, v2.1.348 (2026-12-15) to v2.1.358 (2026-12-24). Continues
[claude-code-dec2026-updates](/harness/claude-code-dec2026-updates.md) (v2.1.333-347).

- **Hooks:** 2.1.348 `UserPromptSubmit` input gains `attachments`; 2.1.349
  PostToolUse hooks get little output from a `sleep` that moves to background;
  2.1.353 `mcp_tool` hooks may block when their server drops (`onFailure`),
  `disableAllHooks` in user settings overrides project settings; 2.1.354
  `mcp_tool` hooks retry (may run twice), managed PostToolUse can no longer turn
  a failed tool into success.
- **Permissions:** 2.1.349 sandbox network prompts fail immediately, `git status/diff/log`
  ask in auto mode outside the repo; 2.1.352 deny/ask rules on one MCP tool
  parameter; 2.1.353 auto mode sees deny/soft_deny/hard_deny rules; 2.1.354
  `sandbox.filesystem.ask`; 2.1.358 Windows Git Bash `rm` checks in auto mode.
- **Other:** 2.1.349 default subagent limit 64, MCP event subscriptions (beta);
  2.1.352 `/code-review --stack`; 2.1.353 MCP-server skills GA; 2.1.354 Opus 5.6 /
  Sonnet 5.6 defaults, `/goal` up to 8,000 chars, `/loop` double-run fix.
- Coverage: only the top ~100k chars of the 1.7M-char page were read.
