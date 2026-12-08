# play1 — LARPSTOOP v1.0 — night driving (worst case) — full analysis

- **Session:** 2026-12-08 00:58 (`session.txt`), launched via `series-s.cmd`
- **Build:** `LARPSTOOP v1.0 (fork of LarpCity)` — identity line confirmed in
  `logs/play.log`; base **LarpCity v1.2.4 + upstream v1.2.5-rc.1 stability
  reverts**, compiler deltas only (see `releases/v1.0/BUILD.txt`)
- **Hardware snapshot:** `hardware.json` — Ryzen 5 5600 · RTX 3070 8 GB ·
  32 GB DDR4-2667 · Win11 · driver 621.47 · HAGS on
- **Scenario:** night city driving, then the coastal/sea section — the user-
  reported purple surface-noise window (session screenshots 01:26–01:28,
  archived locally) sits minutes after the one ERROR of the session.

## Data quality — read this first

| source | coverage | verdict |
|---|---|---|
| `gpu.csv` | 2408 samples over the full session (~1.5 s cadence) | **session-wide, reliable** |
| `frames.csv` | 355 samples in a **0.6 s window** (t 1827.6→1828.3) | launcher v2 end-dump bug — describes only the dumped window (heavy driving), fix queued for launcher v2.1 |
| `logs/*.log` | full session, per-category | reliable |

Log counts (ANSI-stripped): **ERROR ×1**, WARN ×195 (189× `streamline`
dlfgPresent timers — known benign, 3× larp_gpu, 2× larp, 1× larp_hle).
`pipeline.log` and `shaders.log`: clean.

## Headline numbers

### Frame window (`frames.csv`, the heavy driving dump)

| metric | value |
|---|---|
| avg / median fps | 25.3 / 25.3 |
| p95 / p99 | 30.0 / 30.0 |
| 1% low / min | 14.5 / 13.7 |
| samples ≥ 29.9 (cap locked) | 77 = **21.7%** |
| samples < 20 fps | 34 = 9.6% |
| samples < 15 fps | 3 = 0.8% |
| draws/frame avg / max | 4 003 / **11 383** |
| `preparing` avg / max | 7.6 ms / **37.4 ms** |

### Session-wide GPU (`gpu.csv`)

| metric | value | reading |
|---|---|---|
| GPU utilization | **52% avg** (max 100) | **CPU-bound confirmed** — GPU idles waiting for submit |
| power | 104 W avg (cap 220) | no power limit |
| temp | 49 °C avg / 63 max | no thermal issue |
| HW slowdown / thermal / power-brake flags | **0 samples** | zero hardware throttling |
| VRAM used | 4808 MB avg · **7814 MB peak (95.6% of 8192)** | **at the ceiling** |
| VRAM > 90% | **1279/2408 samples = 53.1% of the session** | VRAM pressure is **chronic**, not a one-off peak |

### The purple-noise event

`01:24:18` — the session's only ERROR:
`larp_gpu::regions: title memory read inside a buffer the GPU owns`
(`shadow.rs:3093`, GPU-owned buffer read returning bytes the GPU doesn't hold).
Screenshots with the purple/blue vegetation noise: taken at 01:26:01,
01:26:52 and 01:28:17 (archived locally, not in this repo) — **2–4 minutes
after the error**, same coastal section, **while VRAM was in its >90% zone**.
Working hypothesis: stale GPU-owned buffer read under extreme VRAM pressure.
This is v1.1 fix #1.

### Frame Generation check

Overlay in the screenshots: **24 base → ~49 display fps** — MFG unlocker
working at ~2×, base stays capped at 30 as designed. The startup WARN about
`0xBAD00004` (DLSS-SR breaking under NGX detours) **did not occur** this
session; keep watching `errors.log`.

## vs stock LarpCity v1.2.4

- **Reference line: v1.2.4.** Upstream no longer ships v1.2.4 binaries; the
  stock copy for the A/B is the **archived official package, SHA-256-pinned**
  (`FEDAD17E1312DBD43CED5534C3F766C4B52FD7ABC42A477ED6FF1CB60E022F67` — see
  `../../vs-v1.2.4.md`).
- **Same-route A/B is pending** (play2 with the archived stock exe via
  `stoop-launcher/tools/use-stock.cmd`, same route/spot/settings). The tables
  stay honest until it lands.
- Historical stock v1.2.4 sessions (earlier, **lighter** route): 16.4–30 fps
  envelope, worst windows 16–18 fps.
- Honest expectation for a compiler-only fork: median +2–6%, lows +5–12%.
  The big jumps are expected from the v1.1 behavior fixes, not from v1.0.

## Conclusions → v1.1 worklist (priority order)

1. **VRAM ceiling + purple noise** (first-party, documented here): kept-mips
   guard experiment (`LARP_KEPT_MIPS_MB=512`), investigate
   `regions`/`shadow.rs:3093` under VRAM pressure.
2. **Draw-submit wall** (CPU-bound, proven): hot-PSO residency,
   `LARP_PIPELINE_WAIT_MS=8` A/B, submit-batching study. Driving peaks of
   11.4k draws with 37 ms `preparing` are the target.
3. **Launcher v2.1**: stream `frames.csv` during the session (this analysis's
   blind spot), add a fixed-route bench mode for clean A/B.
4. **MFG stability watch**: 0xBAD00004 absent this session; streamline WARNs
   benign; keep checking every session.
