# Benchmarks — RTX 3070 / Ryzen 5 5600 / 1080p

Reference benchmark data for LARPSTOOP releases on this machine. Each session
folder is a STOOP LAUNCHER run, unmodified: `frames.csv` / `gpu.csv` /
`cpu.csv` carry per-second detail, `logs\` holds the per-category layer logs,
`hardware.json` snapshots the machine at session start, and `ANALYSIS.md`
is the written read-out with conclusions.

## Sessions

| folder | build | scenario | status |
|---|---|---|---|
| `rtx3070-zen3-1080p/play1/` | LARPSTOOP v1.0 (base v1.2.4 + rc1 reverts) | night driving + coast (worst case) | ✅ analyzed — see its `ANALYSIS.md` |
| `rtx3070-zen3-1080p/play2/` | stock LarpCity v1.2.4 | same route, same spot | ⏳ pending — same-route A/B |

Personal paths are scrubbed from published copies (`<install-dir>` /
`<user-dir>`); the unmodified originals stay on the bench machine only.

## Criteria

`worst10s_avg_fps` and `one_pct_low_fps` decide; `median_fps` is the sanity
check. The 30 fps **cap never moves** until it holds 100% stable in the
hardest scenes — that is Phase 1 (Xbox Series S parity). Only then do we
raise graphics toward PS5 level, then native (DLAA, no DLSS).

## Key findings so far (play1)

- CPU-bound confirmed: GPU 52% avg utilization, zero throttle flags
- VRAM chronic pressure: >90% of 8 GB in 53% of session samples
- purple-noise ERROR (`shadow.rs:3093`) = v1.1 fix #1, see play1 `ANALYSIS.md`
