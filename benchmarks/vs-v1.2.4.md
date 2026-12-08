# LARPSTOOP v1.0 vs LarpCity v1.2.4 — the comparison file

**v1.2.4 is the benchmark reference line** — it is what we measure ourselves
against, always. This file holds every number, honest gaps included.
Updated after every recorded session (`playN/` folders here).

> **Availability note:** upstream no longer ships v1.2.4 on its releases page.
> Our stock copy is the **archived official package, hash-pinned** —
> `larp-v1.2.4-windows-FULL.zip`,
> SHA-256 `FEDAD17E1312DBD43CED5534C3F766C4B52FD7ABC42A477ED6FF1CB60E022F67`.
> Every stock number we publish comes from that exact binary.

## What v1.0 actually is, relative to 1.2.4

| | LarpCity v1.2.4 | LARPSTOOP v1.0 |
|---|---|---|
| Logic / behavior | reference | **identical — zero logic changes** |
| Stability commits | v1.2.4 tag | + upstream's v1.2.5-rc.1 reverts (2 commits, `cb5d7f6` head) |
| Compiler | generic release profile | `lto=fat`, `codegen-units=1`, `target-cpu=native` (Zen 3) |
| Identity | LarpCity | `LARPSTOOP v1.0` caption/overlay/log line |
| Exe | upstream build | ours, path-anonymized |

## Measured — LARPSTOOP v1.0 (`play1`, heavy night driving, worst case)

| metric | v1.0 |
|---|---|
| median fps | **25.3** |
| p95 / p99 (cap check) | 30.0 / 30.0 |
| 1% low / min | 14.5 / 13.7 |
| draws/frame avg→max | 4 003 → 11 383 |
| `preparing` avg→max | 7.6 → 37.4 ms |
| GPU util avg | 52% (max 100) — **CPU-bound** |
| VRAM | 4.8 GB avg · 7.8 GB peak (**95.6%**) · **>90% during 53% of session** |
| HW throttling | **0 samples** (no thermal, no power brake) |

Full detail: `rtx3070-zen3-1080p/play1/ANALYSIS.md`.

## Reference — stock v1.2.4 on this machine

Historical sessions (earlier, **lighter** route — not same-route comparable):
16.4–30 fps envelope, worst windows 16–18 fps, `preparing` 7–17 ms on this
Ryzen 5 5600.

## Honest expectation for the compiler delta (until play2 lands)

| metric | expected v1.0 vs 1.2.4 | why |
|---|---|---|
| median | **+2–6%** | cross-crate inlining on the CPU submit path |
| 1% low | **+5–12%** | LTO flattens the call chains behind spikes |
| worst window | **+5–15%** | same + native SIMD in layer memory paths |
| GPU-limited scenes | **±0%** | the GPU side is untouched |
| The big jumps | **not in v1.0** | they come from v1.1 behavior fixes (VRAM guard, draw-submit) |

## Same-route A/B — ⏳ PENDING (play2)

Protocol: install the archived stock v1.2.4 exe (SHA-256 pinned above) via
`stoop-launcher/tools/use-stock.cmd` → **same route, same spot, same
settings** → session `play2` → fill this table → then `use-fork.cmd` to come
back.

| metric | stock v1.2.4 (play2) | LARPSTOOP v1.0 (play1) | delta |
|---|---|---|---|
| median fps | _pending_ | 25.3 | — |
| 1% low | _pending_ | 14.5 | — |
| worst window | _pending_ | ~14–16 | — |
| preparing max | _pending_ | 37.4 ms | — |

**Rule of the house: no claim without this table filled.** The +10% gate for
"v1.0 proven" is judged on `worst10s_avg_fps` + `one_pct_low_fps` from this
same-route pair.
