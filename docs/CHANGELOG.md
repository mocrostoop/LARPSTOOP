# Changelog — LARPSTOOP

All notable changes to the fork. Versions follow the scheme: the current
published build is v1.0; community-reported fixes and improvements go to v1.1+.
Comparisons: the next release (v1.1, in progress) will be benchmarked against
v1.0 — v1.0's recorded numbers are the baseline (`benchmarks/`).

## [v1.0] — first fork build

Base: **LarpCity v1.2.4** (latest stable) plus upstream's v1.2.5-rc.1 stability
reverts (2 commits; exact: `cb5d7f63daea6511946979887c7ffceb70fa6669`).

Changes vs upstream:
- Build profile: `lto = "fat"`, `codegen-units = 1` (max cross-crate inlining
  over the HLE → GPU boundary)
- `.cargo/config.toml`: `target-cpu=native` (Zen 3 / AVX2 codegen) + rustc path
  remaps so shipped binaries carry no personal filesystem paths
- Identity: `LARP_BUILD = "v1.0"` — window caption, perf overlay and first log
  line show `LARPSTOOP v1.0 (fork of LarpCity)`; F10 settings export header
  mentions the fork (3 string literals, zero logic changes)
- No new `LARP_*` env vars, no `options.ini` switches, no behavior changes

Companion tooling (separate project, not part of the fork binary):
- STOOP LAUNCHER v2 — session evidence folders (play1, play2, ...) with
  per-category logs, deep NVML telemetry, CPU/RAM sampling, hardware diag with
  console-proximity scoring (PS5/PS5 Pro/XSS/XSX)

### First bench findings (play1 — night driving, worst case)
- median 25.3 fps, 1% low 14.5, cap 30.0 locked in light scenes (p95/p99 = 30)
- GPU 52% avg utilization, 104 W avg / 220 W cap, 49 °C → **CPU-bound confirmed**
- draws 4.7k avg → **11.4k peak**; `preparing` spikes **up to 37 ms** → the wall
- **VRAM peak 7814/8192 MB (95.6%)** — at the ceiling
- `larp_gpu::regions` ERROR once (`title memory read inside a buffer the GPU
  owns`, shadow.rs:3093) during the same window as the reported
  **purple/blue surface noise** in sea/coastal scenes (session screenshots
  archived locally)

## [Unreleased] — planned for v1.1 (in progress)

Ranked from evidence + community research (docs/research/*.md) — each needs its
own A/B session before landing:

1. **Sea/coastal purple surface noise** (first-party, reported with session
   screenshots) —
   correlate with VRAM ceiling; test `LARP_KEPT_MIPS_MB` kept-mips guard;
   investigate the `regions` error (`shadow.rs:3093`, GPU-owned buffer read)
2. **Draw-submission wall** — hot-PSO residency (`used-pipelines.txt` approach
   from ReVictory-RDNA3: 1% lows 3→32 fps on AMD), submit batching, pipeline
   wait budget experiment (`LARP_PIPELINE_WAIT_MS=8`, community-confirmed)
3. **Stutter/cache** — deferred cache writes + per-GPU+driver cache keys
   (Darner-style)
4. **Shader-heap automation** — NVIDIA 0x887A0005 = 512 MiB shader-heap
   overflow; community fix `nv-profile --mb 2048/1024` (4 crashes in our
   history; upstream's fix matches this mechanism)
5. **Audio** — `LARP_AUDIO_LOCK=1` fix; audio crackle reports
6. **FG safety** — MFG Unlocker can deadlock with Reflex=boost (our exact
   combo — watch errors.log every session); vendor-swapchain routing
   (larp-amd 4.5) kills ghosting
7. **PGO builds** — Darner's auto-play profile-guided pipeline (after v1.0
   is proven)
8. **Self-learning crash fix** — larp-amd's DRED-breadcrumb flow
9. **Artifact tooling** — descriptor/VRAM dashboards
