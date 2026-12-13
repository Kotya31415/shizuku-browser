# PSI-aware memory behaviour — design

## Why PSI, not a fixed budget

Measured 2026-12-12 (warmtab experiments): compressing background
tabs saves ~65% of their PSS at ~2.8x zram ratio, restore is
imperceptible. But on a 32 GB machine with no memory pressure that
saving buys nothing — free RAM is page cache. Compression only pays
under pressure, where the alternative is the kernel reclaiming
*hot* pages reactively. So: watch pressure, act only then, and
pre-decide the sacrifice order (coldest background tabs first).

## Signals

- `/proc/pressure/memory`: `some avg10/avg60`, `full avg10/avg60`.
  `some` = at least one task stalled on memory; `full` = all
  non-idle tasks stalled (the painful one).
- `MemAvailable` from `/proc/meminfo` as a secondary signal
  (Firefox already polls this in AvailableMemoryWatcherLinux).
- Firefox already reads PSI for crash annotation/telemetry
  (`xpcom/base/AvailableMemoryWatcherLinux.cpp`, ~146+), so the
  reader exists; we wire it to action.

## Levels (initial thresholds, to be tuned by measurement)

| Level | Trigger | Action |
|---|---|---|
| 0 | some avg10 < 1% | nothing |
| 1 | some avg10 >= 1% for 10 s | GC/CC + decoded-media discard in background tabs |
| 2 | some avg10 >= 5% or full avg10 >= 1% | background content processes self-`MADV_PAGEOUT` their anon ranges, coldest first, until pressure eases |
| 3 | full avg10 >= 5% or MemAvailable < 5% | unload oldest background tabs (existing TabUnloader) |

Hysteresis: step down only after 60 s below the lower threshold.
Cooldown per process after pageout: 120 s (warmtab-proven value).
Never touch: foreground tab, audible tabs, pinned tabs, tabs with
unsaved form input, WebRTC-active tabs.

## Patch points (keep each patch tiny)

1. `xpcom/base/AvailableMemoryWatcherLinux.cpp` — expose PSI levels
   to observers (reuse existing ReadPSIFile); threshold prefs
   `shizuku.psi.*`. Hook only; logic in new file
   `xpcom/base/ShizukuPressurePolicy.{h,cpp}`.
2. Content-process self-pageout: new IPC message parent->content
   "page out your anon ranges"; implementation in new file
   `dom/ipc/ShizukuSelfPageout.cpp`. Self-madvise needs no
   CAP_SYS_NICE — this removes warmtab's sudo requirement.
   Verify content-process sandbox allows madvise(MADV_PAGEOUT)
   on own memory (expected yes; confirm in first build).
3. Tab selection: reuse `browser/modules/TabUnloader.sys.mjs`
   ordering (last-accessed) for levels 2-3; exact tab state
   replaces warmtab's CPU-rate inference.

## Evaluation plan (pre-agreed)

A/B on G16: Windows VM (12 GB) + browser with ~30 tabs + heavy page,
Shizuku vs stock ESR. Metrics: PSI full avg60 integral, foreground
tab switch latency, PSS total, refault counts, any misfire
(foreground/audible touched = fail). Success: lower PSI integral
and no worse foreground latency; idle (no pressure) behaviour must
be indistinguishable from stock.
