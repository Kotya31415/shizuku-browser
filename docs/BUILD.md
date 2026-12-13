# Build (first time, on the G16)

Needs: ~30 GB free disk, Node/npm, and time (first build ~1-1.5 h
on a fast machine; later builds are cached/incremental).
Commands are fish syntax.

## 1. Install Gluon and scaffold

```fish
npm install -g gluon-build@next
mkdir -p ~/src/shizuku
cd ~/src/shizuku
gluon setup-project
```

Answers for the prompts:

- Product to fork: **Firefox extended support (newer)**
- Version: accept the default (latest ESR)
- Product name: `Shizuku`
- Binary name: `shizuku-browser`
- Vendor: `Kotya31415`
- Appid: `io.github.kotya31415.shizuku`
- UI template: **User Chrome**

## 2. Drop in our files

Copy from this scaffold into the generated project:

- `src/userChrome.css` -> the project's userChrome location
  (Gluon UserChrome template puts it under `src/`; check the
  generated tree and place it where the template expects)
- `src/user.js` -> profile defaults / prefs file of the template
- `patches/*.patch` -> applied by `gluon import` flow

## 3. Download, bootstrap, import, build, run

```fish
cd ~/src/shizuku
gluon download
gluon bootstrap
gluon import
gluon build
gluon run
```

Expected: `gluon download` fetches the ESR source into `engine/`;
`bootstrap` installs build deps (may ask for sudo); `build` is the
long step. If `wasm-ld` errors appear on Fedora: `sudo dnf install lld`.

## 4. Measure (before claiming anything)

- Idle PSS of the built browser vs stock ESR and Zen
  (same profile state, 1 tab).
- Build wall time and disk use.
- Whether content-process sandbox permits self-`MADV_PAGEOUT`
  (small test patch / about:memory experiment).

Report these numbers back before the PSI patches are written.
