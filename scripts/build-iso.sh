#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
mkdir -p build logs cache .cache/plutana-assets

# Keep live-build's downloaded package cache between runs, but never reuse a
# previous ISO as the output of this build.
rm -f ./*.iso
rm -rf config
mkdir -p config
cp -a distro/config/. config/

APP_ROOT="config/includes.chroot/opt/plutana"
VERSION_DIR="$APP_ROOT/versions/Plutana-1.16.5"
BIN_DIR="config/includes.chroot/usr/lib/plutana"
mkdir -p "$VERSION_DIR" "$APP_ROOT/runtime" "$BIN_DIR" \
  config/includes.chroot/usr/bin \
  config/includes.chroot/usr/share/applications

for tool in go g++ curl tar python3; do
  command -v "$tool" >/dev/null || { echo "Required build tool missing: $tool" >&2; exit 1; }
done

# Use only the exact, checksum-pinned client assets committed to this repo.
ASSET_CACHE="$ROOT/.cache/plutana-assets"
LOCAL_ASSETS="$ROOT/assets/plutana"
mkdir -p "$ASSET_CACHE"
for name in Plutana-1.16.5.jar Plutana-1.16.5.json; do
  test -s "$LOCAL_ASSETS/$name" || { echo "Missing assets/plutana/$name" >&2; exit 1; }
  cp "$LOCAL_ASSETS/$name" "$ASSET_CACHE/$name"
done
cp "$ASSET_CACHE/Plutana-1.16.5.jar" "$VERSION_DIR/Plutana-1.16.5.jar"
cp "$ASSET_CACHE/Plutana-1.16.5.json" "$VERSION_DIR/Plutana-1.16.5.json"
python3 - "$VERSION_DIR" <<'PY'
import hashlib, json, pathlib, sys, zipfile
root = pathlib.Path(sys.argv[1])
jar_path, json_path = root / "Plutana-1.16.5.jar", root / "Plutana-1.16.5.json"
meta = json.loads(json_path.read_text())
assert meta.get("id") == "Plutana-1.16.5", "Mismatched version JSON"
assert meta.get("mainClass") and meta.get("libraries"), "Incomplete version JSON"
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
print("Verified Plutana JAR/JSON checksums and archive integrity.")
PY

# Bundle a Java 8 runtime; users do not need to install Java separately.
JAVA_ARCHIVE="$ASSET_CACHE/temurin8-jre-linux-x64.tar.gz"
if [[ ! -s "$JAVA_ARCHIVE" ]]; then
  curl --fail --location --retry 3 --retry-all-errors \
    "https://api.adoptium.net/v3/binary/latest/8/ga/linux/x64/jre/hotspot/normal/eclipse" \
    -o "$JAVA_ARCHIVE.tmp"
  mv "$JAVA_ARCHIVE.tmp" "$JAVA_ARCHIVE"
fi
tar -xzf "$JAVA_ARCHIVE" --strip-components=1 -C "$APP_ROOT/runtime"
test -x "$APP_ROOT/runtime/bin/java"

GOOS=linux GOARCH=amd64 CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" \
  -o "$BIN_DIR/plutana-launcher" ./app/plutana-launcher/main.go
chmod 0755 "$BIN_DIR/plutana-launcher"

g++ -std=c++17 -O2 -pipe -Wall -Wextra -Wpedantic -Werror \
  -static-libstdc++ -static-libgcc \
  -o config/includes.chroot/usr/bin/ps-hardware-check app/ps-hardware-check/main.cpp
chmod 0755 config/includes.chroot/usr/bin/ps-hardware-check
config/includes.chroot/usr/bin/ps-hardware-check > /tmp/ps-hardware-check-smoke.txt
grep -q "Ps-◇ Hardware & Compatibility Report" /tmp/ps-hardware-check-smoke.txt

install -m 0755 app/plutana-launcher/plutana config/includes.chroot/usr/bin/plutana
install -m 0644 app/plutana-launcher/plutana.desktop config/includes.chroot/usr/share/applications/
install -m 0644 app/ps-hardware-check/ps-hardware-check.desktop config/includes.chroot/usr/share/applications/
install -D -m 0755 app/ps-account-setup/create-local-user.sh config/includes.chroot/usr/local/sbin/ps-create-local-user
install -m 0644 app/ps-account-setup/ps-account-setup.desktop config/includes.chroot/usr/share/applications/

# Windows EXE launcher, MIME association and compatibility dashboard.
install -D -m 0755 app/ps-compatibility/ps-run-exe config/includes.chroot/usr/bin/ps-run-exe
install -D -m 0755 app/ps-compatibility/ps-compatibility-center config/includes.chroot/usr/bin/ps-compatibility-center
install -m 0644 app/ps-compatibility/ps-compatibility-center.desktop config/includes.chroot/usr/share/applications/
install -m 0644 app/ps-compatibility/ps-run-exe.desktop config/includes.chroot/usr/share/applications/
install -D -m 0644 app/ps-compatibility/mimeapps.list config/includes.chroot/etc/skel/.config/mimeapps.list
install -m 0644 distro/config/includes.chroot/usr/share/applications/ps-install.desktop config/includes.chroot/usr/share/applications/

# Ensure the live image always has a usable desktop account before SDDM starts.
# live-config creates the live user during boot, but SDDM does not reliably
# configure autologin for every Plasma session name. This live-only fallback
# creates the same user if needed and writes an explicit X11 autologin drop-in.
mkdir -p config/includes.chroot/usr/local/sbin \
  config/includes.chroot/usr/lib/systemd/system \
  config/includes.chroot/etc/systemd/system/display-manager.service.wants
cat > config/includes.chroot/usr/local/sbin/ps-live-session-setup <<'EOF'
#!/bin/sh
set -eu

# Never enable automatic login on an installed system.
if ! grep -Eq '(^| )boot=live( |$)' /proc/cmdline; then
  exit 0
fi

if ! id pslive >/dev/null 2>&1; then
  useradd --create-home --shell /bin/bash --user-group pslive
fi

for group in sudo audio video plugdev netdev users; do
  if getent group "$group" >/dev/null 2>&1; then
    usermod -aG "$group" pslive
  fi
done

install -d -o pslive -g pslive /home/pslive
if [ -d /etc/skel ]; then
  cp -an /etc/skel/. /home/pslive/
fi
chown -R pslive:pslive /home/pslive

install -d -m 0755 /etc/sddm.conf.d
cat > /etc/sddm.conf.d/90-ps-live-autologin.conf <<'SDDM'
[Autologin]
User=pslive
Session=plasmax11.desktop
Relogin=false
SDDM
EOF
chmod 0755 config/includes.chroot/usr/local/sbin/ps-live-session-setup
cat > config/includes.chroot/usr/lib/systemd/system/ps-live-session-setup.service <<'EOF'
[Unit]
Description=Prepare Ps-◇ live desktop account and SDDM autologin
DefaultDependencies=no
After=local-fs.target
Before=display-manager.service

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/ps-live-session-setup
RemainAfterExit=yes

[Install]
WantedBy=display-manager.service
EOF
ln -sfn /usr/lib/systemd/system/ps-live-session-setup.service \
  config/includes.chroot/etc/systemd/system/display-manager.service.wants/ps-live-session-setup.service

# Ps-Obsidian terminal and KDE color defaults.
install -D -m 0644 app/ps-branding/ps-prompt.sh config/includes.chroot/etc/profile.d/ps-prompt.sh
install -D -m 0644 app/ps-branding/Ps-Obsidian.colorscheme config/includes.chroot/usr/share/konsole/Ps-Obsidian.colorscheme
install -D -m 0644 app/ps-branding/Ps-Obsidian.colors config/includes.chroot/usr/share/color-schemes/Ps-Obsidian.colors
install -D -m 0644 app/ps-branding/Ps-Obsidian.profile config/includes.chroot/etc/skel/.local/share/konsole/Ps-Obsidian.profile
install -D -m 0644 app/ps-branding/Ps-Obsidian.profile config/includes.chroot/usr/share/konsole/Ps-Obsidian.profile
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
cat >> config/includes.chroot/etc/bash.bashrc <<'EOF'

# Ps-◇ shell identity
if [ -r /etc/profile.d/ps-prompt.sh ]; then
  . /etc/profile.d/ps-prompt.sh
fi
EOF
chmod 0755 "$APP_ROOT/runtime/bin/java"
find config/hooks -type f -name "*.hook.chroot" -exec chmod 0755 {} +

# Debian moved Contents indexes into component directories. Older live-build
# releases still query the suite-root URL while detecting kernel packages.
python3 - <<'PY'
from pathlib import Path
roots = [Path("/usr/lib/live/build"), Path("/usr/share/live/build")]
old = "/Contents-${LB_ARCHITECTURES}.gz"
new = "/main/Contents-${LB_ARCHITECTURES}.gz"
patched = []
for root in roots:
    if not root.exists():
        continue
    for path in root.rglob("*"):
        if not path.is_file():
            continue
        try:
            data = path.read_text()
        except (UnicodeDecodeError, OSError):
            continue
        if old in data:
            path.write_text(data.replace(old, new))
            patched.append(str(path))
if patched:
    print("Patched legacy Debian Contents index paths:", ", ".join(patched))
else:
    print("No legacy Contents index path found; continuing with installed live-build.")
PY

# Configure a hybrid amd64 live image: GRUB/ISOLINUX BIOS and EFI boot paths
# are generated by live-build. Cache the installed chroot for matching weekly
# builds and use fast Zstandard SquashFS compression instead of xz.
lb config \
  --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free non-free-firmware" \
  --binary-images iso-hybrid \
  --initsystem systemd \
  --bootappend-live "boot=live components username=pslive hostname=ps-geo" \
  --apt-recommends false \
  --security true \
  --updates true \
  --cache true \
  --cache-packages true \
  --cache-stages bootstrap,chroot \
  --chroot-squashfs-compression-type zstd \
  --chroot-squashfs-compression-level 3 \
  --iso-application "Ps-◇ Live" \
  --iso-volume "PS_GEO_LIVE" \
  --iso-publisher "Ps-◇ Project" \
  --iso-preparer "Debian live-build"

lb build 2>&1 | tee logs/live-build.log
ISO="$(find . -maxdepth 1 -type f -name '*.iso' -print -quit)"
if [[ -z "$ISO" || ! -s "$ISO" ]]; then
  echo "ERROR: live-build did not produce a non-empty ISO." >&2
  exit 1
fi

# Structural boot checks: the image must contain both BIOS and EFI El Torito
# boot entries, not merely a filesystem with a .iso extension.
xorriso -indev "$ISO" -report_el_torito as_mkisofs 2>&1 | tee logs/eltorito-report.log
grep -Eqi 'eltorito.*(boot|image)|-b ' logs/eltorito-report.log
grep -Eqi 'efi|platform_id.*0xef' logs/eltorito-report.log
file "$ISO" | tee logs/iso-file-report.log
grep -Eqi 'ISO 9660|bootable' logs/iso-file-report.log

install -m 0644 "$ISO" build/ps-geo-amd64.iso
sha256sum build/ps-geo-amd64.iso > build/SHA256SUMS
printf 'Built and structurally verified: %s\n' "$ROOT/build/ps-geo-amd64.iso"
