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

# Assemble the Linux-native Plutana application into the live filesystem.
APP_ROOT="config/includes.chroot/opt/plutana"
VERSION_DIR="$APP_ROOT/versions/Plutana-1.16.5"
BIN_DIR="config/includes.chroot/usr/lib/plutana"
mkdir -p "$VERSION_DIR" "$APP_ROOT/runtime" "$BIN_DIR" \
  config/includes.chroot/usr/bin \
  config/includes.chroot/usr/share/applications

command -v go >/dev/null || { echo "Go is required to build the Linux Plutana launcher." >&2; exit 1; }
command -v g++ >/dev/null || { echo "g++ is required to build the native hardware diagnostic." >&2; exit 1; }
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
# Build a small native C++ diagnostic; it reads procfs/sysfs and makes no changes.
g++ -std=c++17 -O2 -pipe -Wall -Wextra -Wpedantic -Werror -static-libstdc++ -static-libgcc \
  -o config/includes.chroot/usr/bin/ps-hardware-check app/ps-hardware-check/main.cpp
chmod 0755 config/includes.chroot/usr/bin/ps-hardware-check
config/includes.chroot/usr/bin/ps-hardware-check > /tmp/ps-hardware-check-smoke.txt
grep -q "Ps-◇ Hardware & Compatibility Report" /tmp/ps-hardware-check-smoke.txt
install -m 0755 app/plutana-launcher/plutana config/includes.chroot/usr/bin/plutana
install -m 0644 app/plutana-launcher/plutana.desktop \
  config/includes.chroot/usr/share/applications/plutana.desktop
install -m 0644 app/ps-hardware-check/ps-hardware-check.desktop \
  config/includes.chroot/usr/share/applications/ps-hardware-check.desktop

# Ps-◇ local account utility. It is user-invoked from the System menu; it does
# not interrupt first boot with dialogs or silently create a shared password.
install -D -m 0755 app/ps-account-setup/create-local-user.sh \
  config/includes.chroot/usr/local/sbin/ps-create-local-user
install -m 0644 app/ps-account-setup/ps-account-setup.desktop \
  config/includes.chroot/usr/share/applications/ps-account-setup.desktop

# Windows EXE compatibility tools and the KDE Compatibility Center.
install -D -m 0755 app/ps-compatibility/ps-run-exe \\
  config/includes.chroot/usr/bin/ps-run-exe
install -D -m 0755 app/ps-compatibility/ps-compatibility-center \\
  config/includes.chroot/usr/bin/ps-compatibility-center
install -m 0644 app/ps-compatibility/ps-compatibility-center.desktop \\
  config/includes.chroot/usr/share/applications/ps-compatibility-center.desktop
install -m 0644 app/ps-compatibility/ps-run-exe.desktop \\
  config/includes.chroot/usr/share/applications/ps-run-exe.desktop
install -D -m 0644 app/ps-compatibility/mimeapps.list \\
  config/includes.chroot/etc/skel/.config/mimeapps.list

# A consistent near-black / purple terminal and shell prompt for new and
# existing users. Keep the prompt short: exactly "Ps-◇$" for normal users.
install -D -m 0644 app/ps-branding/ps-prompt.sh \
  config/includes.chroot/etc/profile.d/ps-prompt.sh
install -D -m 0644 app/ps-branding/Ps-Obsidian.colorscheme \
  config/includes.chroot/usr/share/konsole/Ps-Obsidian.colorscheme
install -D -m 0644 app/ps-branding/Ps-Obsidian.colors \
  config/includes.chroot/usr/share/color-schemes/Ps-Obsidian.colors
install -D -m 0644 app/ps-branding/Ps-Obsidian.profile \
  config/includes.chroot/etc/skel/.local/share/konsole/Ps-Obsidian.profile
install -D -m 0644 app/ps-branding/Ps-Obsidian.profile \
  config/includes.chroot/usr/share/konsole/Ps-Obsidian.profile
mkdir -p config/includes.chroot/etc/skel/.config config/includes.chroot/etc/xdg
cat > config/includes.chroot/etc/skel/.config/konsolerc <<'EOF'
[Desktop Entry]
DefaultProfile=Ps-Obsidian.profile
[KonsoleWindow]
RememberWindowSize=false
[MainWindow]
MenuBar=Disabled
EOF
cat > config/includes.chroot/etc/xdg/kdeglobals <<'EOF'
[General]
ColorScheme=Ps-Obsidian
[KDE]
widgetStyle=Breeze
EOF
# Debian's default bashrc sources /etc/bash.bashrc. Append the short prompt
# after the distro defaults so it is consistent for live and installed users.
cat >> config/includes.chroot/etc/bash.bashrc <<'EOF'

# Ps-◇ shell identity
if [ -r /etc/profile.d/ps-prompt.sh ]; then
  . /etc/profile.d/ps-prompt.sh
fi
EOF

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
if patched:
    print("Patched legacy live-build Contents index URL in:", ", ".join(patched))
else:
    print("No legacy Contents URL found; using the installed live-build implementation.")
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

# Validate the ISO's El Torito entries before publishing it. A hybrid image
# must expose a BIOS boot image and an EFI boot image.
xorriso -indev "$ISO" -report_el_torito as_mkisofs 2>&1 | tee logs/eltorito-report.log
grep -Eqi 'eltorito.*(boot|image)|-b .*isolinux' logs/eltorito-report.log
grep -Eqi 'efi|platform_id.*0xef' logs/eltorito-report.log

cp "$ISO" build/ps-geo-amd64.iso
sha256sum build/ps-geo-amd64.iso > build/SHA256SUMS
printf 'Built and structurally verified: %s\n' "$ROOT/build/ps-geo-amd64.iso"
