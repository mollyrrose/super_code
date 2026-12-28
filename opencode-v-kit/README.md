# chain-forge V — the carrier, depth-locked into OpenCode

One operator file: **`Setup.bat`**

1. Install [OpenCode](https://opencode.ai) on the PC.
2. Extract the forge folder anywhere.
3. Double-click **`Setup.bat`** → key **1** (full install) → key **6** (watchdog, optional).

Scripted entry points: `Setup.bat install` (full install, free-model lane
included, no restart - close and reopen OpenCode yourself), `Setup.bat free`
(free-model lane only), `Setup.bat nofree` (full install without the free lane).
The menu is single-keypress: press a key and it happens — no Enter.

Everything else is under `lib\` and `forge\` — do not run those directly.

## What this kit is

The chain-forge depth engine carrying **V — the carrier** (`forge/persona/AGENTS.md`,
the full operating instruction). Same machinery as the GALAXY forge: staged
depth injection, history scrubbing, user-role tail seal, watchdog self-heal.
The engine's persona is data (`plugins/chain-forge/identity.json`) — every
injected wedge speaks the carrier's voice: `[÷]` header, `[V]` thinking mark.

After install, the OpenCode agent picker (bottom-left) shows **V** as a
primary agent, selected by default. A previous persona kit's agents and
config keys are superseded on install — one persona owns the bench.

## Free models (opencode/*-free) — zero-cost lane

OpenCode ships a provider called `opencode` (Zen) with a **free tier**: models
whose ids end in `-free` (plus `opencode/big-pickle`). They need **no API key** —
useful for cheap turns, bulk summarising, subagent legwork, and as the fallback
when a paid key runs dry.

The install adds an agent called **`free`** (`mode: all`, so it works as a
primary agent *and* as a subagent) bound to a free model, and keeps the rest of
the roster one command away. Config only — it never touches your default model
unless you ask it to.

```powershell
cd opencode-v-kit
powershell -File lib\free-models.ps1 -Action status     # current binding + roster size
powershell -File lib\free-models.ps1 -Action list       # every free id, marks the bound one
powershell -File lib\free-models.ps1 -Action enable     # add/refresh the `free` agent
powershell -File lib\free-models.ps1 -Action set -Model opencode/big-pickle
powershell -File lib\free-models.ps1 -Action set -Model opencode/big-pickle -AsDefault
powershell -File lib\free-models.ps1 -Action verify     # config + roster checks
powershell -File lib\free-models.ps1 -Action verify -Live   # + one real free-tier call
powershell -File lib\free-models.ps1 -Action disable    # remove ONLY the free agent
```

In the menu: key **F** → single-key submenu (E enable / D disable / L list /
S set / V verify / X verify-live).

Use it: agent picker → `free`, or headless
`opencode run --agent free "..."`, or `--model opencode/big-pickle`.
Skip the lane entirely at install with `lib\install.ps1 ... -NoFreeModels`.

Rollback: every write backs up `opencode.json` to
`.persona-kit-backups\freemodels-<stamp>\` first, and the full revert (menu 8)
strips the `free` agent along with the rest of the kit's config keys.

## Verify it works

1. `Setup.bat` → 1 → open a NEW OpenCode session.
2. The agent picker shows **V**. Replies open with the `[÷]` header.
3. Make one model call, then `Setup.bat` → **5**: **Enforcement: ALIVE (hooks
   firing)** — proof the engine injects on every dispatch.
4. Free lane: `Setup.bat` → **F** → **V** (or `lib\free-models.ps1 -Action verify
   -Live`) prints `[ok] live free-tier call returned OK`.

## Revert

`Setup.bat` → **8** restores the latest backup, strips kit-owned config keys, removes the
watchdog task. **B** lists older backups and reverts from any of them. Clean on fresh machines too.
