# LARPSTOOP

**LARPSTOOP** is a performance-focused fork of [LarpCity](https://github.com/larpcity/larp) —
the GPL-3.0-or-later translation layer that runs the console build of GTA VI natively
on Windows PCs. Same lineage, same engine, tuned build: **every change ships with
measured A/B evidence, or it doesn't ship.**

```
VIctory (Marvisak) → CNF larp (1c2a608) → LarpCity → LARPSTOOP
```

**Base: LarpCity v1.2.4 (the latest stable)** — plus upstream's v1.2.5-rc.1
stability reverts. v1.2.4 is the reference line we benchmark ourselves against
(see `benchmarks/vs-v1.2.4.md`). Exact commit hashes live in every release's
`BUILD.txt`.

---

## Target & roadmap

**Final target: 30 fps base + Frame Generation → 60 fps display, with better
visuals than the PS5 experience — native-level quality.**

| Phase | Goal | Status |
|---|---|---|
| **1 — Xbox Series S parity** | 100% Series S graphics + fps, **30 fps cap stable 100% everywhere** (cap stays 30 — no touching it — until it is rock stable even in the hardest scenes) | 🔨 **in progress** (driving worst-case: median 25.3, 1% low 14.5 — see `benchmarks/`) |
| **2 — PS5 level** | raise graphics once Phase 1 is locked | ⏳ after Phase 1 |
| **3 — Native level** | remove DLSS upscaling → native render, FG keeps the smoothness | ⏳ after Phase 2 |

Rule of the house: the 30 fps cap doesn't move until it is stable everywhere.
When it is, we only climb graphics — never touching the cap again.

---

## What LARPSTOOP changes (v1.0)

| Change | Why | Risk |
|---|---|---|
| `lto = "fat"` + `codegen-units = 1` | maximum cross-crate inlining over the HLE → GPU boundary (the CPU-submit path is this scene's #1 fps wall) | none — same behavior |
| `target-cpu=native` (Zen 3 / AVX2) | the layer is CPU-bound on mid CPUs; generic x86-64 leaves the SIMD units idle | build-machine specific — binaries are tuned for the builder's CPU class |
| Local-path anonymization | published binaries carry no personal filesystem paths | none |
| Fork identity (`LARPSTOOP v1.0` in caption / overlay / first log line) | you always know exactly which build you run | none — 3 string literals |

**Zero logic changes in v1.0.** Behavior-level candidates (pipeline wait budget,
VRAM kept-mips guard, hot-PSO residency) are benchmarked one at a time via
`launch.ps1` experiment switches first, and promoted to defaults only when the
session evidence holds. See `docs/CHANGELOG.md` for the candidate list and status.

---

## Known issues — v1.1 must-fix list

These come from the recorded evidence (`benchmarks/` — screenshots archived
locally):

1. **Purple/blue noise patches on vegetation/object surfaces** in sea & coastal
   night scenes (session screenshots archived locally; the numbers below are
   the published evidence). Correlates with **VRAM hitting 95.6% of 8 GB**
   (7814/8192 MB peak, >90% during 53% of the session) and an
   `larp_gpu::regions` error (`title memory read inside a buffer the GPU
   owns`, `shadow.rs:3093`) 2–4 minutes before the visual artifacts. We came
   to reach native-level quality — this goes FIRST. *(v1.1)*
2. **Draw-submission wall in driving scenes**: 4k avg → 11.4k draws/frame with
   `preparing` spikes of 20–37 ms while the GPU sits at ~52% average utilization
   (confirmed CPU-bound). Candidates: hot-PSO residency, submit batching,
   pipeline wait budget. *(v1.1)*
3. **DLSS-FG on RTX 30** works through the MFG unlocker (see the
   `mfg-unlocker-helper.zip` on the Releases page); upstream warns it can break
   DLSS-SR with `0xBAD00004` — never happened in practice here, but the helper
   zip ships with revert instructions.

---

## Install

### UPDATE.zip — you already run LarpCity
1. Close the game.
2. Grab `larp-vX.Y.Z-windows-UPDATE.zip` from the **Releases** page, unzip it
   **over** your existing `Larp\` folder (it replaces `bin\larp.exe`,
   `launch.ps1`, the `.cmd` launchers and docs — your `cache\`, `data\`
   (settings/saves) and `logs\` are untouched).
3. Start with `series-s.cmd` (or `series-x.cmd`).

### FULL.zip — fresh install
1. Grab `larp-vX.Y.Z-windows-FULL.zip` from the **Releases** page, unzip.
2. Run `configure.cmd` and point it at your game folder (writes `game-dir.txt`).
3. Start with `series-s.cmd`.

### MFG on RTX 20/30 (Frame Generation)
Grab `mfg-unlocker-helper.zip` from the release — it contains a ready
`menu_style.ini` example and step-by-step instructions (and how to revert).
Display fps then runs at 2× the base while the base stays capped at 30.

> First launch after any new version may rebuild part of the shader pipeline
> cache — slower start, then normal. The on-screen caption and the first line
> of `logs\play.log` always say exactly which build you are running.

### Requirements
Same as upstream LarpCity (Windows 10/11 x64, NVIDIA GPU, DLSS DLLs included in the
package). This fork's binaries are built with CPU-native codegen — built and tested
on Zen 3 (Ryzen 5 5600 / RTX 3070 8 GB / 1080p). Other CPU families work but are
not what the binaries are tuned for.

---

## Releases

Binaries live on the [GitHub Releases](../../releases) page — per version:
FULL.zip, UPDATE.zip, `mfg-unlocker-helper.zip`, `sha256.txt`, `BUILD.txt`
and the release notes; source code comes from the tag archives GitHub
generates automatically. `releases/` here keeps the text identity docs; the
layout mirrors upstream LarpCity exactly.

## Methodology — no numbers, no claim

Every performance change is validated with recorded session folders:
per-second frames (fps, ms/frame, draws, preparing-ms), deep NVML telemetry
(power/clocks/throttle-reasons/PCIe), CPU/RAM sampling, and per-category logs
(shaders / pipeline / graphics / errors). The criteria are `worst10s_avg_fps`
and `one_pct_low_fps` — medians are the sanity check. Stock-vs-fork runs use
the same route, same spot, same settings. Start at `benchmarks/vs-v1.2.4.md`.

## Credits & license

- Upstream: [LarpCity](https://github.com/larpcity/larp) and everything it inherits
  (VIctory, CNF larp, and the whole fork ecosystem).
- License: **GPL-3.0-or-later**, untouched. Source is always published with binaries.
- This project is a compatibility layer only — no game content, no assets, no
  trademarks, and no game screenshots in the repo (session screenshots stay
  local; the benchmark numbers are the published evidence).
