#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
mkdir -p build logs cache .cache/plutana-assets
# Keep live-build package/stage caches between workflow runs. Do not purge them here.

# Start from the version-controlled live-build configuration.
rm -rf config
mkdir -p config
cp -a distro/config/. config/

# Debian's live-build bootloader templates contain absolute symlinks into
# /usr/lib. live-build copies these templates into the chroot and then
# dereferences them there, where the host packages are not installed.
# Stage real files in the local bootloader override so the chroot copy works.
mkdir -p config/bootloaders/isolinux config/bootloaders/syslinux_common
for required in \
  /usr/share/live/build/bootloaders/isolinux/isolinux.bin \
  /usr/share/live/build/bootloaders/syslinux_common/vesamenu.c32; do
  if [[ ! -e "$required" ]]; then
    echo "Required live-build bootloader template is missing: $required" >&2
    exit 1
  fi
done
cp -aL /usr/share/live/build/bootloaders/isolinux/. \
  config/bootloaders/isolinux/
cp -aL /usr/share/live/build/bootloaders/syslinux_common/. \
  config/bootloaders/syslinux_common/
test -s config/bootloaders/isolinux/isolinux.bin
test -s config/bootloaders/syslinux_common/vesamenu.c32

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

# Use the exact client files committed in this repository. Copy them over the
# cache on every run so stale cached release assets can never replace these files.
ASSET_CACHE="$ROOT/.cache/plutana-assets"
LOCAL_ASSETS="$ROOT/assets/plutana"
mkdir -p "$ASSET_CACHE"
for name in Plutana-1.16.5.jar Plutana-1.16.5.json; do
  if [[ ! -s "$LOCAL_ASSETS/$name" ]]; then
    echo "Required repository asset is missing: assets/plutana/$name" >&2
    exit 1
  fi
  cp "$LOCAL_ASSETS/$name" "$ASSET_CACHE/$name"
done
cp "$ASSET_CACHE/Plutana-1.16.5.jar" "$VERSION_DIR/Plutana-1.16.5.jar"
cp "$ASSET_CACHE/Plutana-1.16.5.json" "$VERSION_DIR/Plutana-1.16.5.json"
python3 - "$VERSION_DIR" <<'PY'
import hashlib, json, pathlib, sys, zipfile
root = pathlib.Path(sys.argv[1])
jar_path = root / "Plutana-1.16.5.jar"
json_path = root / "Plutana-1.16.5.json"
meta = json.loads(json_path.read_text())
assert meta.get("id") == "Plutana-1.16.5", "Mismatched Plutana version JSON"
assert meta.get("mainClass"), "Version JSON has no mainClass"
assert meta.get("libraries"), "Version JSON has no libraries list"
expected = {
    "Plutana-1.16.5.jar": "833abc0b5e39fcd3c94f82aeb0b378162868bba3bbf450b262d82028c24b11ec",
    "Plutana-1.16.5.json": "26b9128a454564d7c5eaf7438d4dac17afd929e8d3570c6458e3c3d6ea56ecb6",
}
for path in (jar_path, json_path):
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    assert digest == expected[path.name], f"{path.name} SHA256 mismatch: {digest}"
with zipfile.ZipFile(jar_path) as jar:
    assert jar.testzip() is None, "Client JAR CRC check failed"
    assert meta["mainClass"].replace(".", "/") + ".class" in jar.namelist()
print("Verified repository Plutana JAR + JSON and SHA256 checksums.")
PY

# Include a compatible Java 8 runtime so users do not need to install Java.
JAVA_ARCHIVE="$ASSET_CACHE/temurin8-jre-linux-x64.tar.gz"
if [[ ! -s "$JAVA_ARCHIVE" ]]; then
  curl --fail --location --retry 3 \
    "https://api.adoptium.net/v3/binary/latest/8/ga/linux/x64/jre/hotspot/normal/eclipse" \
    -o "$JAVA_ARCHIVE.tmp"
  mv "$JAVA_ARCHIVE.tmp" "$JAVA_ARCHIVE"
fi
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

# Debian moved Contents indexes into each component directory (main/).
# Debian live-build still requests the obsolete suite-root URL; patch its
# linux-image helper so kernel detection uses the current archive layout.
python3 - <<'PY'
from pathlib import Path
roots = [Path("/usr/lib/live/build"), Path("/usr/share/live/build")]
patched = []
old = "/Contents-${LB_ARCHITECTURES}.gz"
new = "/main/Contents-${LB_ARCHITECTURES}.gz"
for root in roots:
    if not root.exists():
        continue
    for path in root.rglob("*"):
        if not path.is_file():
            continue
        try:
            source = path.read_text()
        except (UnicodeDecodeError, OSError):
            continue
        if old in source:
            path.write_text(source.replace(old, new))
            patched.append(str(path))
if not patched:
    raise SystemExit("Could not locate live-build Contents index URL to patch")
print("Patched live-build Contents index URL in:", ", ".join(patched))
PY

lb config \
  --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --binary-images iso-hybrid \
  --initsystem systemd \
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
