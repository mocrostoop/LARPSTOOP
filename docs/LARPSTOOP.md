# LARPSTOOP v1.0 — fork notes

**LARPSTOOP** is a fork of [LarpCity](https://github.com/larpcity/larp) (GPL-3.0-or-later).

**Base: LarpCity v1.2.4 (latest stable)** plus upstream's v1.2.5-rc.1 stability
reverts — exact head commit `cb5d7f63daea6511946979887c7ffceb70fa6669`
(v1.2.4 lineage + 2 rc1 commits, incl. the #484 `LARP_HOST_FLOAT` revert that
returns in upstream v1.3.0). All upstream work is kept; we only continue it.
**v1.2.4 is the reference line we benchmark against** (see
`benchmarks/vs-v1.2.4.md`; the stock copy is the archived official package,
SHA-256-pinned there).

## Changes vs upstream (this fork, v1.0)
1. **Build profile tuned for the bench machine (Ryzen 5 5600 / RTX 3070):**
   - `lto = "fat"` (was `thin`) — maximum cross-crate inlining over the HLE → GPU boundary
   - `codegen-units = 1` — better dead-code elimination and inlining
   - `target-cpu=native` (`.cargo/config.toml`) — AVX2/BMI2 Zen 3 codegen instead of generic x86-64
2. **Path hygiene:** the workspace is built from a neutral path (junction
   `C:\larp-fork-build` → real folder) and rustc remaps that prefix, so
   shipped binaries and this repo carry no personal filesystem paths. If you
   build from a personal directory, add your own `--remap-path-prefix` lines
   locally — keep them out of the committed `.cargo/config.toml`.
3. **Identity:** `LARP_BUILD` + window caption / perf overlay / first log line
   show `LARPSTOOP` and the build version (`v1.0`). F10 settings export header
   mentions the fork. No logic changes — 3 string literals only.
4. **Release tooling (not part of the binary):** `tools/make-release.ps1`
   packages FULL/UPDATE zips in upstream's exact layout from the upstream
   templates + our exe, plus `tools/mfg-helper/` (Frame Generation setup for
   RTX 20/30). Binaries live only on the GitHub Releases page — never in git.

No new `LARP_*` env vars, no `options.ini` switches, no behavior changes.

## Rules we follow (from upstream AGENTS.md)
- No perf claim without A/B numbers (session reports from STOOP LAUNCHER).
- Never touch `crates/larp-shader/`, shader cache or blob keys (Cache: NONE milestone).
- Goal 1 = fps/frame-pacing only (`goal:frame-pacing-perf`). Visual work = goal 2, later.
- The 30 fps cap never moves until it is 100% stable everywhere (project rule).

## Build
```
cargo build --release -p larp        # run from the neutral path (see Path hygiene)
copy target\release\larp.exe <game>\Larp\bin\larp.exe
```
Keep the stock exe as `larp.exe.stock-v1.2.4` next to it for A/B.

## License
GPL-3.0-or-later, inherited from LarpCity / VIctory / CNF-Larp. This fork's
source must be published with any binaries (the license requires it) — the
tag archives on the Releases page serve exactly that.

## Publishing (takedown resilience — see docs/research/ports-ecosystem.md)
Take-Two DMCA'd the Leonida (3,007 forks) and VIctory (~7,900 repos) families
in Nov–Dec 2026; GitHub ToS-removed the top AMD build. Surviving forks
distribute accordingly. LARPSTOOP therefore:
- keeps the repo **source + docs + benchmark evidence only** — no binaries in
  git, no game content, no trademarks, no game screenshots
- ships binaries as Release assets (FULL / UPDATE / MFG helper / sha256.txt /
  BUILD.txt), mirroring upstream's layout
- uses GitHub's auto-generated tag archives as the published source
- attributes upstream lineage (VIctory → CNF larp → LarpCity → LARPSTOOP) and
  keeps the GPL license file untouched
- never absorbs code from GPL-2.0-only projects (XCL) or nuked repos —
  survivors and GPL-3.0 forks only
- mirrors (Fluxer / off-GitHub) are the next step if/when needed
