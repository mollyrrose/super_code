---
type: pattern
title: "Claude Code - Nov 2026 harness updates (v2.1.319-2.1.326)"
description: "v2.1.323-326 added: sandbox auto-allow now opt-in, scheduled tasks and /loop ask before skills with allowed-tools or hooks, hook block decision tightened, unknown model ids assume 1M context. Earlier: denyInsteadOfPrompting setting, MCP tasks backgrounded, /loop self-paced now ends without reschedule, Fable 5.2 default, MCP OAuth redirect secret-leak fix."
tags: [claude-code, hooks, mcp, loop, changelog]
timestamp: 2026-11-17T00:00:00Z
resource: https://code.claude.com/docs/en/changelog
status: superseded
supersedes: [harness/claude-code-oct2026-updates]
---

# Summary

Official changelog (first ~100k chars only), v2.1.319 (2026-11-06) to v2.1.326 (2026-11-16).

- **2.1.319:** MCP tasks background in the terminal (`CLAUDE_CODE_DISABLE_MCP_TASK_BACKGROUND` to wait);
  new `permissions.denyInsteadOfPrompting` (deny rather than block on a permission prompt);
  auto mode with telemetry/feature flags off no longer falls back to the built-in classifier
  (`CLAUDE_CODE_AUTO_MODE_SERVER=0` restores it); **self-paced `/loop` now ends when a turn does not
  reschedule** (`CLAUDE_CODE_LOOP_KEEPALIVE=1` = old behaviour); `/claude-api latency-optimize`.
- **2.1.321:** `claude-fable-5-2` is the default Fable model (1M ctx, $8/$40 per Mtok); saved Fable 5.1
  picks move to `fable`. Mods Claude writes no longer self-enable in auto/bypass modes. Fixed MCP OAuth
  sending refresh tokens to another host after a redirect, and a read-only Bash command running unsandboxed
  without a prompt. `claude remote-control --settings <file>`.
- **2.1.322:** fast mode on Vertex (global/us/eu).
- **2.1.323 (11-12):** experimental Code Mode (Claude writes JS to call tools); plugins can declare
  `engines["claude-code"]`; `claude plugin validate` type-checks TS hooks modules; unknown model ids now
  assume 1M context (was 200K; `CLAUDE_CODE_DISABLE_1M_CONTEXT=1` keeps 200K); `subagentStatusLine`
  removed; after a PreToolUse "allow", a failing permission check decides as if no hook answered.
- **2.1.325 (11-13):** BREAKING: sandboxed Bash follows the normal permission flow; set
  `sandbox.autoAllowBashIfSandboxed: true` to keep auto-allow. Scheduled tasks and `/loop` now ask before
  running a skill that declares `allowed-tools` or hooks (add `Skill(name)` to `permissions.allow` for
  unattended runs). `.mcp.json` approvals must match the exact server name.
- **2.1.326 (11-16):** a hook's `"decision": "block"` holds in more cases (a hook that always prints it may
  start blocking); HTTP hook headers ignore Content-Length/Transfer-Encoding; clearer hook failure display.
- Opus 4.8 fast mode removal still due 2026-11-30 (secondary sources).

Relevance: 2.1.325 skill-permission change affects unattended routines that invoke skills; 2.1.326 hook block change is worth a smoketest pass on repo hooks.

Earlier relevance: any `/loop`-based repo workflow must set `CLAUDE_CODE_LOOP_KEEPALIVE=1` or reschedule explicitly;
`denyInsteadOfPrompting` suits unattended routines.
