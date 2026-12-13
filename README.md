# Shizuku Browser (working name)

Liquid Glass look, PSI-aware memory behaviour, Firefox ESR base.
Goal: a browser that is light *when the machine needs it to be* —
it watches Linux PSI (`/proc/pressure/memory`) and only compresses /
unloads background tabs under real memory pressure. Under no pressure
it does nothing at all.

## Design rules

1. **ESR base, minimal patch queue.** New code lives in new files in
   our own directory; changes to existing Firefox files are tiny hooks.
   ESR point releases rarely touch our lines, so patches apply
   automatically (CI verifies).
2. **PSI-triggered, staged response.**
   - Level 0 (no pressure): nothing.
   - Level 1 (PSI some avg10 rising): GC/CC in background tabs,
     discard decoded media.
   - Level 2 (sustained pressure): background content processes
     page themselves out (`MADV_PAGEOUT` on own memory — no privilege
     needed, unlike the external warmtab daemon).
   - Level 3 (severe): unload oldest background tabs.
   Foreground / audible / pinned tabs are never touched; tab state is
   known exactly inside the browser (no CPU inference).
3. **Liquid Glass UI via userChrome CSS first** (src/userChrome.css),
   no engine patches for looks. Blur is GPU-composited and limited to
   chrome surfaces (tab bar, urlbar, menus) to keep the cost bounded.
4. **Verifiable lightness.** Publish idle PSS, per-tab PSS and PSI
   behaviour measurements with each release.

## Status

Scaffold v1 (2026-12-13). Not built yet: a full Firefox build needs
~30 GB disk and more RAM than the authoring VM has; first build runs
on the G16 (32 GB). See docs/BUILD.md.

## Layout

- `src/userChrome.css` — Liquid Glass chrome theme
- `src/user.js` — default prefs (tab unload, process limits, telemetry off)
- `docs/PSI-DESIGN.md` — pressure levels, thresholds, patch points
- `docs/BUILD.md` — Gluon setup answers and build steps (fish)
- `patches/` — patch queue (see patches/README.md)
- `scripts/check_esr.py` — detect new ESR point releases
- `.github/workflows/` — CI: patch-apply check + build

## CI

GitHub Actions builds it: Actions -> Build Shizuku -> Run workflow
(blank ESR version = latest). Tag `v*` also publishes a Release.
First build is cold-cache and slow (Firefox is big); sccache and the
source-tarball cache make later runs faster.
