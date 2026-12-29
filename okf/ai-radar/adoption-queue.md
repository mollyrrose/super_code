---
type: Queue
title: AI Radar — adoption queue
description: Findings that should change this repo, with status. The routine's Adopt step reads and updates this file; the user approves/rejects by editing status.
timestamp: 2026-12-29T00:00:00Z
---

# Adoption queue

Status flow: `proposed` -> (`approved` by user) -> `branch-pushed` -> `done`,
or `rejected`. Class A = docs/config text, B = code with smoketest, C = needs
the user. To approve or reject, change `status:` and optionally add `reason:`.

## Open

### graphifyy installed version is unaudited
- status: done (2026-11-04: user chose "newest"; 0.9.102 audited by hand + skillspector, installed, memory-graph query verified)
- class: C
- source: [knowledge/graphify](/knowledge/graphify.md)
- what: Local `graphifyy` is **0.9.31**, but the last manual audit
  (`~/.claude/.skillspector_log.jsonl`, 2026-07-31) covered **0.8.37**. Upstream
  is at 0.9.102 with ~100 point releases in 3 months. Either re-audit 0.9.31 or
  pin back to 0.8.37 (`pip install graphifyy==0.8.37`).
- risk: supply-chain drift on a package that reads every memory file.
- revisit_if: next graphifyy upgrade past 0.9.102 needs its own audit row in `~/.claude/.skillspector_log.jsonl`.

### Stale model ids in the global tiering doc
- status: done (2026-11-04, applied locally in the interactive session)
- class: A
- source: [models/claude-opus-5-5](/models/claude-opus-5-5.md)
- what: `~/.claude/CLAUDE.md` + `home_dotclaude/CLAUDE.md` "Subagent model
  routing" listed `claude-opus-4-8` / `claude-sonnet-4-6` / `claude-fable-5`.
  Updated to the current ids. Opus 4.8 fast mode is removed 2026-11-30.

### Cloud routine: install SkillSpector in the sandbox
- status: done (2026-11-04, written into ROUTINE.md guardrail 2)
- class: A
- source: [devsec-tools/skillspector-nvidia](/devsec-tools/skillspector-nvidia.md)
- what: Confirmed `NVIDIA/skillspector` is the same tool installed locally at
  `~/.claude/tools/skillspector`. The cloud run now installs it with `uv tool
  install` before scanning, instead of marking every repo `unverified`.

### Routine silent-failure detection
- status: done (2026-11-04, user-approved: `scripts/radar_health.py` + smoketest; qRem step 4 runs it every session)
- class: B
- source: 2026-09-15..2026-11-03 run logs (403 `authentication_failed`, 8 runs)
- what: `RemoteTrigger` reports these runs as finished, so nobody noticed for 8
  weeks. Add a check to `/radar-check` (or qRem orientation): if the newest
  `okf/ai-radar/log.md` entry is older than 10 days, print one line saying the
  radar routine is not landing.
- revisit_if: n/a.

### Switch routine model to Sonnet 5.5
- status: done (2026-11-04, user-approved: id `claude-sonnet-5-5` confirmed on platform.claude.com models overview; trigger updated; tiering doc now sonnet-5-5 / haiku-5-5)
- class: C
- source: [models/claude-sonnet-5-5](/models/claude-sonnet-5-5.md)
- what: Same price as Sonnet 5, ~30% faster. The exact API model id was not
  confirmed from a primary source, and a wrong id would break the routine
  silently. Confirm the id, then update the trigger's `model`.
- revisit_if: the id appears on the official models page.

### Benchmark rtk against tokenjuice
- status: done (2026-11-04: rtk v1.1.0-oss scanned clean, telemetry off by default. Clean-case savings rtk 18.7% vs tokenjuice ~0%, but tokenjuice's git-log rule was LOSSY (head-truncate dropped 15 of 20 commits). Fixed: new `git_log_commits` strategy, git log -20 now 64.5% saved with every commit kept. Kept tokenjuice (zero deps, opt-in); rtk would need a new PreToolUse(Bash) auto-rewrite hook + jq. Follow-up same day: ported rtk's git status / ls / diff-header formats into tokenjuice + a never-grow guard. Final head-to-head (tokenjuice vs rtk): git status 77/78%, git log -20 64/62%, git log --stat 40/0%, diff --stat 5/22%, full diff 2/27% but rtk drops ~36% of added lines (351 of 549 kept) so its lead is lossy, ls 54/64%, big grep 84/78%. Verdict: rtk is not better overall; stay on tokenjuice.)
- revisit_if: more lossy or 0%-saving tokenjuice rules turn up in daily use
- class: C
- source: [source digest](/agent-tooling/source-thenextnewthingai-2026-11.md)
- what: SkillSpector-scan `rtk-ai/rtk`, then run both on the same 10 noisy
  commands (git status/log, test runs, builds) and compare chars saved and
  signal kept. Adopt rtk's rules into tokenjuice or switch, whichever wins.
- revisit_if: n/a.

### Evaluate context-mode against the tool-result hard limit
- status: rejected (2026-11-04: Elastic License 2.0, not OSI-open (GitHub shows no license because its detector misses ELv2); its "sandbox" is a temp dir + timeout with full host fs/network access; needs Node 24.15+ and an always-on MCP server. It would solve the limit, but not worth that footprint now.)
- class: C
- source: [context-mode-mcp](/harness/context-mode-mcp.md)
- revisit_if: a Read/Grep/MCP output volume problem shows up that tokenjuice + condense cannot handle.
- what: tokenjuice cannot shrink Read/Grep/MCP results (hooks cannot rewrite
  them). Check whether context-mode's sandboxed-MCP approach actually keeps big
  outputs out of context in this harness, after a SkillSpector scan. No license
  file on GitHub: confirm terms first.
- revisit_if: n/a.

### Zero-shot forecasting baseline with TimesFM
- status: approved (2026-11-04, user: written into the project TODO as a usefulness check)
- class: C
- source: [source digest](/agent-tooling/source-thenextnewthingai-2026-11.md)
- what: Run google-research/timesfm as a baseline against the existing
  forecasting models on a held-out window; keep only if it beats them
  out-of-sample. Local-only details in the private inventory.
- revisit_if: n/a.

### Machine-translation QA with LanguageTool
- status: approved (2026-11-04, user: written into the project TODO as a pilot; LT covers ~half the locales, an LLM/Hunspell path for the rest)
- class: C
- source: [source digest](/agent-tooling/source-thenextnewthingai-2026-11.md)
- what: Self-hosted LanguageTool server as an automated grammar/style pass
  over translated content before publish; check coverage for every target
  language first (it is uneven across languages).
- revisit_if: n/a.

### Consolidate side-by-side TTS stacks
- status: rejected (2026-11-04: voicebox has no Hungarian engine and wraps the same Chatterbox engine already in use; adds nothing)
- class: C
- source: [source digest](/agent-tooling/source-thenextnewthingai-2026-11.md)
- what: Four local TTS/voice-clone stacks are installed in parallel. A/B
  jamiepine/voicebox (MIT) against the current best on the same scripts and
  keep one. VoiceStudio is AGPL with an implausible star curve: skip unless
  voicebox fails.
- revisit_if: n/a.

### Pin the floating timescaledb `latest` image tag
- status: approved (2026-11-04, user: written into the project TODO to verify and pin)
- class: C
- source: local inventory (2026-11-04)
- what: A `timescale/timescaledb:latest` tag means a rebuild can silently jump
  a Postgres major. Pin to the running version.
- revisit_if: n/a.

### Update model-id list in tiering doc for claude-fable-5-2
- status: branch-pushed (2026-12-29: `radar/adopt-2026-12-29-model-ids` updates the repo mirror `home_dotclaude/CLAUDE.md` to opus-5-6 / sonnet-5-6 / fable-5-2; the live `~/.claude/CLAUDE.md` still needs the same one-line edit locally)
- class: A
- source: [models/claude-fable-5-2](/models/claude-fable-5-2.md)
- what: Local `~/.claude/CLAUDE.md` and `home_dotclaude/CLAUDE.md` "Subagent model routing" should list `claude-fable-5-2`. Cloud cannot see the local file; one-line ask.
- revisit_if: n/a.

### /loop keepalive in loop-based workflows
- status: proposed
- class: C
- source: [harness/claude-code-nov2026-updates](/harness/claude-code-nov2026-updates.md) (superseded by dec2026 entry)
- what: Claude Code 2.1.319 ends self-paced /loop when a turn does not reschedule. If any local loop/until workflow relied on that, set `CLAUDE_CODE_LOOP_KEEPALIVE=1` in settings env (settings.json is off-limits to the routine).
- revisit_if: n/a.

### Claude Code 2.1.325/2.1.326 permission and hook changes
- status: proposed
- class: C
- source: [harness/claude-code-nov2026-updates](/harness/claude-code-nov2026-updates.md) (superseded by dec2026 entry)
- what: (1) Scheduled tasks and `/loop` now ask before running a skill with `allowed-tools` or hooks; unattended routines may stall unless `Skill(name)` is in `permissions.allow`. (2) Sandboxed Bash no longer auto-allows unless `sandbox.autoAllowBashIfSandboxed: true`. (3) A hook printing `"decision": "block"` blocks in more cases; re-run hook smoketests after upgrading. All are settings.json changes, which the routine may not touch.
- revisit_if: n/a.

### Claude Sonnet 4.5 API retirement 2026-11-30 (now retired)
- status: proposed
- class: C
- source: claude.com/changelog (Sonnet 4.5 retired entry), platform.claude.com model-deprecations, 2026-12-15
- what: `claude-sonnet-4-5-20250929` is retired as of 2026-11-30 (replacement `claude-sonnet-5-5`); API calls now error. Grep local configs/projects for the old id and migrate.
- revisit_if: n/a.

### Claude Code Dec 2026 permission/hook changes
- status: proposed
- class: C
- source: [harness/claude-code-dec2026-updates](/harness/claude-code-dec2026-updates.md)
- what: (1) Accept-edits/headless runs need `Bash(mv *)`; (2) `Bash(rm *)`/`Bash(sed *)` no longer cover `xargs`; (3) sandbox no longer reads SSH/cloud logins by default; (4) hooks now get `model` and `context_window_size` (could simplify `context_budget_gate.py`); (5) on Windows, PreToolUse hooks that double backslashes are now refused. All local settings.json / script changes.
- revisit_if: n/a.

### Move the routine trigger to claude-sonnet-5-6
- status: proposed
- class: C
- source: [models/claude-sonnet-5-6](/models/claude-sonnet-5-6.md)
- what: Sonnet 5.6 ($2/$10, id `claude-sonnet-5-6`) is on the official models page; the trigger is on `claude-sonnet-5-5`. Same price. Update the trigger model if desired.
- revisit_if: n/a.

### Claude Code 2.1.348-358 hook/permission notes
- status: proposed
- class: C
- source: [harness/claude-code-dec2026-late-updates](/harness/claude-code-dec2026-late-updates.md)
- what: `disableAllHooks` in user settings now overrides project settings; `git status/diff/log` ask in auto mode outside the repo (may stall unattended runs); optional MCP-parameter deny rules. All settings.json, so local only. Re-run hook smoketests after upgrading.
- revisit_if: n/a.

## Rejected

### Hook `onFailure: "block"`
- status: rejected
- class: B
- source: [harness/claude-code-oct2026-updates](/harness/claude-code-oct2026-updates.md)
- reason: Opposite of this repo's silent-no-op hook contract (a broken hook
  must never block every Write/Edit).
- revisit_if: a hook becomes a real security gate where failing open is worse
  than blocking.

### Short `mcp__<prefix>` allow-rules
- status: rejected (no-op)
- class: A
- source: [harness/claude-code-oct2026-updates](/harness/claude-code-oct2026-updates.md)
- reason: Checked 2026-11-04: no `mcp__` allow-rules exist in `settings.json`,
  so the breaking change does not affect this setup.
- revisit_if: MCP allow-rules are added.

## Watch (no action yet)

- Idle compaction (200K+ tokens, ~54 min idle) overlaps the
  `context_budget_gate.py` qUpd-flush tier; check whether it fires before the
  flush does next time the gate is touched.
- Hook concurrency caps (12-24 per event) are a native backstop for the
  358-hung-hooks incident; `proc_registry.py reap-hooks` stays.
- Dreaming/consolidation counter-evidence supports memgraph-ingest's
  non-destructive design; no change.
