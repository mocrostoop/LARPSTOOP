# releases/

One folder per released version, mirroring upstream LarpCity's asset layout.
**The zips live on the GitHub Releases page** (binaries never go into git);
this folder keeps the small text identity docs for each release.

## v1.0 — published (base: LarpCity v1.2.4 + upstream rc1 stability reverts)

Text docs here:

| File | What it is |
|---|---|
| `BUILD.txt` | build identity: base commit, our deltas, exe hash |
| `README-v1.0.md` | what changed + benchmark evidence |

On the Releases page for v1.0:

| Asset | What it is |
|---|---|
| `larp-v1.0-windows-FULL.zip` | complete package — fresh install |
| `larp-v1.0-windows-UPDATE.zip` | drop-in over an existing LarpCity install (settings/saves/cache/logs untouched) |
| `mfg-unlocker-helper.zip` | Frame Generation on RTX 20/30 — steps + reference `menu_style.ini` (external unlocker never shipped) |
| `sha256.txt` | SHA-256 of both zips + of `larp.exe` (same format upstream uses) |
| `source-code.zip` / `.tar.gz` | exact source of this build (`git archive` of the tag) |

Cut rules: the release carries the exact tagged commit; binaries are
path-anonymized (no personal filesystem paths); benchmarks live in
`../benchmarks/` and every claim there points at a recorded session.
Regenerate end-to-end with `tools/make-release.ps1`.
