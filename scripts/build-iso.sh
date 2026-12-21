#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
lb clean --purge || true
mkdir -p build logs

# Start from the version-controlled live-build configuration.
rm -rf config
mkdir -p config
cp -a distro/config/. config/

# Assemble the Linux-native Plutana application into the live filesystem.
APP_ROOT="config/includes.chroot/opt/plutana"
VERSION_DIR="$APP_ROOT/versions/Plutana-1.16.5"
BIN_DIR="config/includes.chroot/usr/lib/plutana"
mkdir -p "$VERSION_DIR" "$APP_ROOT/runtime" "$BIN_DIR" \
  config/includes.chroot/usr/bin \
  config/includes.chroot/usr/share/applications

command -v go >/dev/null || { echo "Go is required to build the Linux Plutana launcher." >&2; exit 1; }
command -v curl >/dev/null || { echo "curl is required." >&2; exit 1; }
command -v tar >/dev/null || { echo "tar is required." >&2; exit 1; }

# Pull the exact standalone JAR + matching JSON published by 1.16.5-Cli.
RELEASE="https://github.com/Plutana-eng-hash/1.16.5-Cli/releases/download/plutana-client-1.16.5-standalone"
curl --fail --location --retry 3 "$RELEASE/Plutana-1.16.5.jar" -o "$VERSION_DIR/Plutana-1.16.5.jar"
curl --fail --location --retry 3 "$RELEASE/Plutana-1.16.5.json" -o "$VERSION_DIR/Plutana-1.16.5.json"
python3 - "$VERSION_DIR" <<'PY'
import json, pathlib, sys, zipfile
root = pathlib.Path(sys.argv[1])
meta = json.loads((root / "Plutana-1.16.5.json").read_text())
assert meta.get("id") == "Plutana-1.16.5", "Mismatched Plutana version JSON"
assert meta.get("mainClass"), "Version JSON has no mainClass"
assert meta.get("libraries"), "Version JSON has no libraries list"
assert "downloads" not in meta, "Custom JSON must not overwrite the custom JAR with vanilla"
with zipfile.ZipFile(root / "Plutana-1.16.5.jar") as jar:
    assert jar.testzip() is None, "Client JAR CRC check failed"
    assert meta["mainClass"].replace(".", "/") + ".class" in jar.namelist()
PY

# Include a compatible Java 8 runtime so users do not need to install Java.
JAVA_ARCHIVE="$(mktemp)"
trap 'rm -f "$JAVA_ARCHIVE"' EXIT
curl --fail --location --retry 3 \
  "https://api.adoptium.net/v3/binary/latest/8/ga/linux/x64/jre/hotspot/normal/eclipse" \
  -o "$JAVA_ARCHIVE"
tar -xzf "$JAVA_ARCHIVE" --strip-components=1 -C "$APP_ROOT/runtime"
test -x "$APP_ROOT/runtime/bin/java"

# Compile the upstream Go launch engine for Linux (the Windows Forms GUI is not used).
GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" \
  -o "$BIN_DIR/plutana-launcher" ./app/plutana-launcher/main.go
chmod 0755 "$BIN_DIR/plutana-launcher"
install -m 0755 app/plutana-launcher/plutana config/includes.chroot/usr/bin/plutana
install -m 0644 app/plutana-launcher/plutana.desktop \
  config/includes.chroot/usr/share/applications/plutana.desktop

# Keep the launcher's Java runtime executable after live-build copies the tree.
chmod 0755 "$APP_ROOT/runtime/bin/java"

find config/hooks -type f -name "*.hook.chroot" -exec chmod 0755 {} +

lb config \
  --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --binary-images iso-hybrid \
  --debian-installer none \
  --bootappend-live "boot=live components username=pslive hostname=ps-geo" \
  --apt-recommends false \
  --security false \
  --iso-application "Ps-◇ Live" \
  --iso-volume "PS_GEO_LIVE" \
  --iso-publisher "Ps-◇ Project" \
  --iso-preparer "live-build"

lb build 2>&1 | tee "logs/live-build.log"
ISO="$(find . -maxdepth 1 -type f -name '*.iso' -print -quit)"
if [[ -z "$ISO" ]]; then
  echo "ERROR: live-build completed without producing an ISO" >&2
  exit 1
fi
cp "$ISO" build/ps-geo-amd64.iso
sha256sum build/ps-geo-amd64.iso > build/SHA256SUMS
printf 'Built: %s\n' "$ROOT/build/ps-geo-amd64.iso"
