# Patch queue

Rules (so ESR point releases apply automatically):

1. New code goes in **new files** in our own paths
   (`xpcom/base/Shizuku*`, `dom/ipc/Shizuku*`, `browser/modules/shizuku/`).
   New files never conflict.
2. Changes to existing Firefox files are **hooks only** — ideally a
   one-line call into our code. One patch per hook, named
   `NNNN-area-what.patch`.
3. No formatting-only changes, no touching lines we do not need.
4. Every patch must apply with `git apply` to a pristine ESR tree;
   CI checks this on each new ESR point release
   (`.github/workflows/esr-check.yml`). A conflict notifies instead
   of silently shipping a stale base.

Planned queue (see docs/PSI-DESIGN.md):

- `0001-xpcom-psi-level-observer.patch` — expose PSI levels
- `0002-dom-self-pageout-ipc.patch` — parent->content pageout IPC
- `0003-browser-pressure-policy.patch` — level actions via TabUnloader order
