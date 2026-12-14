#!/usr/bin/env bash
# CI build: fetch ESR source, apply patch queue, build, package.
# Runs on GitHub Actions ubuntu-latest; also usable locally.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ESR_VERSION="${ESR_VERSION:-$(python3 "$ROOT/scripts/check_esr.py")}"
# check_esr.py prints e.g. 153.9.0esr ; tarball name uses that verbatim.
echo "Building Shizuku on Firefox ESR ${ESR_VERSION}"

WORK="${WORK:-$ROOT/work}"
mkdir -p "$WORK"
cd "$WORK"

TARBALL="firefox-${ESR_VERSION}.source.tar.xz"
if [ ! -f "$TARBALL" ]; then
  curl -fL -o "$TARBALL" \
    "https://ftp.mozilla.org/pub/firefox/releases/${ESR_VERSION}/source/${TARBALL}" \
  || curl -fL -o "$TARBALL" \
    "https://archive.mozilla.org/pub/firefox/releases/${ESR_VERSION}/source/${TARBALL}"
fi

if [ ! -d engine ]; then
  mkdir engine
  tar -xf "$TARBALL" -C engine --strip-components=1
fi
cd engine

# Apply patch queue (must apply cleanly; fail loudly otherwise).
shopt -s nullglob
for p in "$ROOT"/patches/*.patch; do
  echo "applying $p"
  git apply --check "$p"
  git apply "$p"
done

cp "$ROOT/config/mozconfig" .mozconfig
export MOZCONFIG="$PWD/.mozconfig"
export MOZBUILD_STATE_PATH="${MOZBUILD_STATE_PATH:-$WORK/.mozbuild}"

# Bootstrap build dependencies (non-interactive).
./mach --no-interactive bootstrap --application-choice=browser

./mach build
./mach package

# Collect artifacts; inject distribution/policies.json into the
# packaged tarball so defaults (no sponsored tiles, telemetry off,
# userChrome enabled) apply on first run without manual setup.
mkdir -p "$ROOT/dist"
PKG="$(find obj-shizuku/dist -maxdepth 1 -name '*.tar.*' | head -1)"
STAGE="$(mktemp -d)"
tar -xf "$PKG" -C "$STAGE"
APP_DIR="$(find "$STAGE" -maxdepth 1 -mindepth 1 -type d | head -1)"
mkdir -p "$APP_DIR/distribution"
cp -v "$ROOT/config/policies.json" "$APP_DIR/distribution/policies.json"
tar -cJf "$ROOT/dist/shizuku-linux-x86_64.tar.xz" -C "$STAGE" "$(basename "$APP_DIR")"
cp -v "$ROOT/src/userChrome.css" "$ROOT/src/user.js" "$ROOT/dist/"
ls -lh "$ROOT/dist"
echo "done: ESR ${ESR_VERSION}"
