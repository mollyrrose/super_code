# Media tools (video + music) - how to run

Two local tools installed on 2026-12-31, both outside this repo. Usable from any
project. Nothing runs automatically.

| Tool | Job | Where | Used through |
|---|---|---|---|
| Concat 0.2.15 (`jub0t/Concat`) | video editing + export | `C:/Users/[USER]/AppData/Local/Programs/Concat/` | user-scope MCP server `concat` (`mcp__concat__*`) |
| ACE Music 0.4.4 (`ACE-Music/ACE-Music-V1-Flash`) | text -> song | `~/.local/bin/acemusic.exe`; models `~/.local/share/acemusic/` (8.55 GiB); runtime `C:/Users/[USER]/AppData/Local/acemusic/` | CLI, plugin `acemusic@acemusic` |

## Concat

- Flow: `project_create` -> `media_import` -> `clip_add` / `title_add` ->
  `export_start` -> `export_wait` -> `project_close` with `save: true`.
- `CONCAT_MCP_ROOTS=D:\Projects` replaces the default (home folder) root, so it
  works on files under `D:\Projects` only.
- Tested: 30 s 1080p clip with a title and a music track, h264 + aac.

## ACE Music

```
acemusic service start --staged --json
acemusic run "warm lo-fi piano, soft drums, 80 BPM" --duration 30 --seed 42 -o song.flac
acemusic service stop          # ALWAYS, see below
```

`acemusic.exe` is not assumed to be on PATH; use the full path if needed.
`--staged` is required on the 8 GB laptop GPU: the language model and the audio
model take turns, so each song reloads both.

Measured on 2026-12-31 (RTX 4070 laptop, 31.7 GB RAM, several other windows busy):

- First service start: 66 min, 50 of them the first language-model load.
- Next 30 s song: 14 min, 10 of them the second language-model load. Token
  generation itself ran at about 80 tokens/s.
- The audio worker held about 9 GB of RAM.

**Stop the service after use, and do not start it while other windows run heavy
work.** During the test the machine ran out of memory and Claude Code killed
background jobs in this window; jobs in two other windows were killed for low
memory in the same period.

Not verified: the CLI's own `-o` export. Its client was killed just after the
song finished, so the test FLAC was converted by hand from the service's raw
output (32-bit float, stereo, 48 kHz):
`ffmpeg -f f32le -ar 48000 -ac 2 -i C:/Users/[USER]/AppData/Local/outputs/versions/<id>/audio.f32 song.flac`

The online mode (`acemusic-api`) is billed per song. Never use it without an
explicit ask.

## Licences

- Concat: AGPL-3.0. Use it as a separate program; do not vendor its source.
- ACE Music: code Apache-2.0; weights under a Community License (commercial use up
  to USD 500k annual revenue; a music-generation service needs a separate licence;
  products others can access must show an "ACE Music" link). Read the licence
  before shipping generated music in a product.

## Security notes

- skillspector scored both repos 100/CRITICAL. Sampled HIGH findings were judged
  false positives and the owner overrode the block; coverage was partial and the
  release binaries were not inspected. Logged in `~/.claude/.skillspector_log.jsonl`.
- The Concat installer matched GitHub's SHA256 but is not code-signed.
- ACE's Windows runtime uses an unofficial third-party vLLM wheel
  (`aivrar/vllm-windows-build`), hash-pinned in `uv.lock`, contents not examined.

## Kill switch / uninstall

- Concat: `claude mcp remove concat -s user`, then uninstall from Windows apps.
- ACE: `acemusic service stop`; `claude plugin uninstall acemusic@acemusic`;
  `claude plugin marketplace remove acemusic`; then delete the folders in the table,
  plus `~/.config/acemusic/` and `C:/Users/[USER]/AppData/Local/outputs/`.
