# LARPSTOOP v1.0 — release notes

Base: **LarpCity v1.2.4 (latest stable)** + upstream's v1.2.5-rc.1 stability
reverts (exact commit in `BUILD.txt`) + build-profile deltas.
**Zero logic changes** — identity + compiler tuning only.

| File | SHA-256 |
|---|---|
| `larp-v1.0-windows-FULL.zip` | see `sha256.txt` |
| `larp-v1.0-windows-UPDATE.zip` | see `sha256.txt` |
| `larp.exe` (inside the zips) | see `sha256.txt` — upstream rc1 reference: `E2E9F8CC…` |

## Benchmark — first session (driving, worst case)

Hardware: Ryzen 5 5600 (Zen 3) · RTX 3070 8 GB · 1080p · Windows 10.
Session `benchmarks/rtx3070-zen3-1080p/play1` — the heavy night-driving window
(355 frame samples, 2408 GPU samples, full category logs):

| metric | value |
|---|---|
| median fps | **25.3** |
| p95 / p99 | 30.0 / 30.0 (the 30 fps cap locked in light scenes ✓) |
| 1% low | **14.5** |
| min | 13.7 |
| draws/frame | 4.0k avg · up to **11.4k** |
| preparing spikes | up to **37.4 ms** |
| GPU utilization | **52% avg** (max 100) → confirmed CPU-bound |
| GPU power / temp | 104 W avg (limit 220) / 49 °C avg — no throttling |
| VRAM | 4.8 GB avg · **peak 7814 / 8192 MB (95.6%)** · >90% during 53% of session |

## vs stock — the honest A/B picture

**Reference line: LarpCity v1.2.4** — the stable base this project benchmarks
against. Upstream no longer ships v1.2.4 on its releases page; our stock copy
is the **archived official package, hash-pinned**:

```
larp-v1.2.4-windows-FULL.zip
SHA-256: FEDAD17E1312DBD43CED5534C3F766C4B52FD7ABC42A477ED6FF1CB60E022F67
```

The same-route A/B (play2 — the archived stock v1.2.4 exe, same route / same
spot / same settings as play1) is pending; the table fills only after it runs.
Historical stock v1.2.4 envelope (earlier sessions, **lighter** route —
context only, not same-route): 16.4–30 fps, worst windows 16–18 fps.

| metric | stock v1.2.4 (play2) | LARPSTOOP v1.0 (play1) | delta |
|---|---|---|---|
| median fps | _pending_ | 25.3 | — |
| 1% low fps | _pending_ | 14.5 | — |
| worst 10s window | _pending_ | ~14–16 | — |

Rule of the house: **no claim without this table filled.**

## Known issues carried into v1.1

See the main README ("Known issues — v1.1 must-fix list"): sea/coastal purple
noise (VRAM 95.6% peak + `regions` error), the draw-submission wall, MFG helper.
