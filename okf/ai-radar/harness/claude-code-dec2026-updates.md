---
type: pattern
title: "Claude Code - Dec 2026 harness updates (v2.1.333-2.1.347)"
description: "v2.1.333-347: Interrupt hook event, hooks get model + context_window_size, auto mode ignores approvals from skill/agent hooks and checks edits to hook scripts, sandbox no longer reads SSH/cloud logins by default, accept-edits asks before every mv, cloud scheduled-task retry fixes, auto-compact near 400K on 1M models."
tags: [claude-code, hooks, permissions, scheduled-tasks, changelog]
timestamp: 2026-12-15T00:00:00Z
resource: https://code.claude.com/docs/en/changelog
status: current
supersedes: [harness/claude-code-nov2026-updates]
adoption: awareness
---

# Summary

Official changelog, v2.1.333 (2026-11-30) to v2.1.347 (2026-12-14). Versions 2.1.327-332 and
2.1.336 were not read (page is 1.6M chars, only the first 200k were scanned).

- **2.1.333:** `asyncRewake` hooks stop after 8 consecutive wakes (`CLAUDE_CODE_STOP_HOOK_BLOCK_CAP`);
  `/code-review` follows `REVIEW.md`; SDK sessions end background work when the host is gone.
- **2.1.334:** managed PostToolUse hooks returning a rewrite the tool cannot use now error; cloud
  scheduled tasks gain One-time and Custom cron; auto-compact defaults to near 400K on 1M models;
  `Grep` may show previously hidden files.
- **2.1.335:** new `Interrupt` hook event; `/claude-api harness-audit`.
- **2.1.337:** skills can run in background (`background: false` keeps foreground); `claude -p` exits 1
  with `is_error: true` when auto mode cannot check an action
  (`CLAUDE_CODE_DISABLE_UNCHECKED_ACTIONS_ERROR=1` opts out).
- **2.1.339:** Haiku 5.5 on Bedrock/Vertex/Foundry.
- **2.1.340:** accept-edits mode asks before every `mv` (headless/scheduled runs need `Bash(mv *)`);
  skill/command/agent frontmatter over 64 KB does not load.
- **2.1.341:** sandbox no longer reads saved SSH/cloud logins by default; Windows Bash refuses commands
  whose backslashes a PreToolUse hook doubled; cloud scheduled tasks no longer skipped when the session
  cannot start.
- **2.1.345:** tool/permission/Stop hooks receive `model` and `context_window.context_window_size`; auto
  mode ignores approvals from hooks in skills/commands/agents; cloud one-time and "Run now" runs retried
  on startup problems.
- **2.1.346:** auto mode checks Claude's edits to scripts run by PreToolUse/PermissionRequest hooks.
- **2.1.347:** `CLAUDE_CONFIG_DIR` set -> `~/.claude` instructions no longer load; `Bash(rm *)` /
  `Bash(sed *)` no longer cover `xargs`; `$N` skill-argument parsing narrowed.

Relevance: repo hooks that parse stdin should tolerate the new `model` / `context_window` fields (they
already no-op on unknown keys); `context_budget_gate.py` could read `context_window_size` natively;
the Windows backslash-doubling rule and the 64 KB frontmatter cap are worth a one-time check locally.
