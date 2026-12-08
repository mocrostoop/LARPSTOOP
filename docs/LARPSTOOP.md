# LARPSTOOP v1 — fork notes

**LARPSTOOP** is a fork of [LarpCity](https://github.com/larpcity/larp) (GPL-3.0-or-later),
built on upstream `main` at commit `371c2afc494554425a1ffbfdae38da6c24828836`
(2026-12-07, "stop quiet title watchdog before image unload" — newer than the
v1.2.4 release tag). All upstream work is kept; we only continue it.

## Changes vs upstream main (this fork)
1. **Build profile tuned for one machine (Ryzen 5 5600 / Windows / NVIDIA RTX 3070):**
   - `lto = "fat"` (was `thin`) — maximum cross-crate inlining over the HLE → GPU boundary
   - `codegen-units = 1` — better dead-code elimination and inlining
   - `target-cpu=native` (`.cargo/config.toml`) — AVX2/BMI2 Zen 3 codegen instead of generic x86-64
2. **Identity:** `LARP_BUILD = "v1"` + window caption / overlay / first log line say
   `LARPSTOOP v1 (fork of LarpCity)`. F10 settings export header mentions the fork.
   No logic changes — 3 string literals only.

No new `LARP_*` env vars, no `options.ini` switches, no behavior changes.

## Rules we follow (from upstream AGENTS.md)
- No perf claim without A/B numbers (session reports from STOOP LAUNCHER).
- Never touch `crates/larp-shader/`, shader cache or blob keys (Cache: NONE milestone).
- Goal 1 = fps/frame-pacing only (`goal:frame-pacing-perf`). Visual work = goal 2, later.

## Build
```
cargo build --release -p larp
copy target\release\larp.exe <game>\Larp\bin\larp.exe
```
Keep the stock exe as `larp.exe.stock-v1.2.4` next to it for A/B.

## License
GPL-3.0-or-later, inherited from LarpCity / VIctory / CNF-Larp. This fork's
source must be published with any binaries (the license requires it).

## Publishing (takedown resilience — see docs/research/ports-ecosystem.md §2)
Take-Two DMCA'd the Leonida (3,007 forks) and VIctory (~7,900 repos) families
in Nov–Dec 2026; GitHub ToS-removed the top AMD build. Surviving forks
distribute accordingly. When LARPSTOOP is published:
- Source-only releases + SHA-256 manifests; never binaries-in-repo, never game
  content or trademarks
- Mirror strategy like the survivors: Fluxer + off-GitHub copy (+ LarpCity's
  Radicle P2P mirror as upstream precedent)
- Attribute upstream lineage (VIctory → CNF larp → LarpCity → LARPSTOOP) and
  keep the GPL license file untouched
- Never absorb code from GPL-2.0-only projects (XCL) or nuked repos — survivors
  and GPL-3.0 forks only
